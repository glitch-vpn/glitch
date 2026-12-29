// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_group_fetcher.dart';
import '../repositories/repository_failure.dart';
import '../repositories/subscription_repository.dart';
import '../sources/parse_failure.dart';
import '../sources/subscription_metadata.dart';
import 'device_network.dart';
import 'fetch_leave.dart';
import 'no_servers.dart';
import 'response_policy.dart';
import 'retry_holds.dart';
import 'subscription_refresh_interval.dart';
import 'subscription_refresher.dart';
import 'update_route.dart' show ServerSearch;

/// How soon a subscription with no servers is tried again when nothing is known
/// of its last try, as in a run that starts without the interface.
const unknownNoServersRetryInterval = Duration(hours: 1);

/// How often the app's return to the screen may try a subscription with no
/// servers. One that failed for want of a network does not wait for it: it is
/// tried on the first return that finds one.
const returnRetryInterval = Duration(minutes: 1);

/// How often an arriving network may have every subscription with no servers
/// tried, all of them counted together. A network that comes and goes sooner is
/// answered once this has passed.
const arrivalRetryInterval = Duration(seconds: 10);

/// How often the scheduler re-evaluates which subscriptions are due. It gates
/// nothing on the network by itself — a tick only reads the rows and fetches the
/// ones whose interval has elapsed.
const defaultSchedulerTick = Duration(minutes: 15);

/// Whether a subscription's interval has elapsed and it still refreshes on its
/// own. Manual refresh ignores this.
///
/// One that holds no servers is due at [NoServers.nextTryAt], whatever its last
/// failure was, or [unknownNoServersRetryInterval] after its last try where
/// [noServers] is not known. One that holds some keeps its interval: the user's,
/// else the provider's, else [fallbackInterval], and a `rejected` one waits at
/// least [rejectedRetryInterval]. An `ended` subscription that once succeeded
/// stops for good. A debug override replaces the intervals, but does not
/// restart an ended subscription.
bool refreshDue(
  Subscription row,
  DateTime now, {
  required bool hasServers,
  required Duration fallbackInterval,
  NoServers? noServers,
  Duration? Function() debugInterval = debugRefreshInterval,
}) {
  if (row.lastSuccessAt != null && row.state == SubscriptionState.ended) {
    return false;
  }
  final lastFetch = row.lastFetchAt;
  if (lastFetch == null) return true;

  if (!hasServers && noServers != null && debugInterval() == null) {
    // Offline there is no hour to wait for: any tick may find a network whose
    // arrival went unheard.
    final nextTry = noServers.nextTryAt ?? lastFetch.add(returnRetryInterval);
    return !now.isBefore(nextTry);
  }
  return now.difference(lastFetch) >=
      refreshIntervalOf(
        hasServers ? row : null,
        fallback: hasServers ? fallbackInterval : unknownNoServersRetryInterval,
        minimum:
            hasServers && row.state == SubscriptionState.rejected
                ? rejectedRetryInterval
                : null,
        debugInterval: debugInterval,
      );
}

/// What makes the app try a subscription without the person asking.
enum _Occasion { schedule, networkArrived, appReturned }

/// Drives [SubscriptionRefresher] on the subscription's own schedule: once when
/// started and then on a timer, for as long as the app holds it. While it runs, a
/// subscription with no servers is tried as well when a network arrives, when
/// the app returns to the screen and at its own next try. On Android the
/// periodic job runs [refreshDueNow] in the interface's engine, or a sweep of
/// its own in a headless one, while the app is not on screen.
class RefreshScheduler {
  RefreshScheduler({
    required SubscriptionRepository subscriptions,
    required SubscriptionRefresher refresher,
    required DateTime Function() nowUtc,
    Duration tick = defaultSchedulerTick,
    Duration fallbackInterval = defaultRefreshInterval,
    Duration? Function() debugInterval = debugRefreshInterval,
    GeoGroupFetcher? geoFetcher,
    DeviceNetwork network = const UnknownDeviceNetwork(),
    RetryHolds? holds,
    bool Function()? windowsAutomaticTrafficAllowed,
  }) : _holds = holds ?? RetryHolds(),
       _network = network,
       _geoFetcher = geoFetcher,
       _windowsAutomaticTrafficAllowed = windowsAutomaticTrafficAllowed,
       _subscriptions = subscriptions,
       _refresher = refresher,
       _nowUtc = nowUtc,
       _tick = _debugTick(debugInterval()) ?? tick,
       _fallbackInterval = fallbackInterval,
       _debugInterval = debugInterval;

  /// Half the debug interval, and never slower than the release tick, so a
  /// fetch that ends just after a tick is retried within the interval.
  static Duration? _debugTick(Duration? interval) {
    if (interval == null) return null;
    final half = interval ~/ 2;
    return half < defaultSchedulerTick ? half : defaultSchedulerTick;
  }

  final SubscriptionRepository _subscriptions;
  final SubscriptionRefresher _refresher;
  final DateTime Function() _nowUtc;
  final Duration _tick;
  final Duration _fallbackInterval;
  final Duration? Function() _debugInterval;
  final DeviceNetwork _network;
  final RetryHolds _holds;
  final GeoGroupFetcher? _geoFetcher;
  final bool Function()? _windowsAutomaticTrafficAllowed;

  Timer? _timer;
  StreamSubscription<void>? _rulesWatch;
  StreamSubscription<void>? _networkWatch;

  /// Runs for [arrivalRetryInterval] after a network's arrival was answered.
  Timer? _arrivalPause;

  /// Whether a network arrived during [_arrivalPause].
  bool _arrivalWaits = false;

  /// Wakes for the nearest [NoServers.nextTryAt], which falls between ticks.
  Timer? _nextTry;

  /// How long after [NoServers.nextTryAt] the timer wakes: it counts whole
  /// milliseconds and could otherwise wake just before the moment.
  static const _wakeMargin = Duration(seconds: 1);

  /// The fetch open for each provider. Whoever asks for one meanwhile, a resume
  /// landing mid-sweep or a tap, gets its answer, and the provider is not
  /// dialled a second time.
  final Map<int, Future<Result<RefreshOutcome, RepositoryFailure>>> _open = {};

  final ValueNotifier<Set<int>> _trying = ValueNotifier(const {});

  final Map<int, RefreshOutcome> _answers = {};

  RefreshOutcome? lastAnswer(int providerId) => _answers[providerId];

  /// The entries that did not read in the last answer of [providerId], whoever
  /// asked for it.
  List<ParseFailure> refusedOf(int providerId) =>
      _answers[providerId]?.refused ?? const [];

  /// The providers a fetch is open for, whoever asked for it.
  ValueListenable<Set<int>> get trying => _trying;

  /// The providers whose try was cut off with nothing known to get out since.
  final Set<int> _cutOff = {};

  /// The write of a new address under way for a provider, which its next fetch
  /// waits for.
  final Map<int, Future<void>> _addressChanges = {};

  void start() {
    _timer?.cancel();
    _rulesWatch?.cancel();
    _rulesWatch = _geoFetcher?.watchRules();
    _networkWatch?.cancel();
    _networkWatch = _network.arrivals.listen(
      (_) => _networkArrived(),
      onError: (Object _) {},
    );
    _timer = Timer.periodic(_tick, (_) => unawaited(refreshDueNow()));
    _cutOff.clear();
    // The sweep can wait long for one provider while another's hour comes.
    unawaited(_scheduleNextTry());
    unawaited(_sweep(returned: true));
  }

  void _networkArrived() {
    if (_arrivalPause != null) {
      _arrivalWaits = true;
      return;
    }
    _arrivalPause = Timer(arrivalRetryInterval, () {
      _arrivalPause = null;
      if (!_arrivalWaits) return;
      _arrivalWaits = false;
      _networkArrived();
    });
    unawaited(_tryWithoutServers(_Occasion.networkArrived));
  }

  /// The app is on the screen again: whatever kept a subscription without
  /// servers may be settled by now, on the provider's page or on another
  /// network.
  Future<void> appReturned() => _tryWithoutServers(_Occasion.appReturned);

  /// The manual refresh button. Ignores the schedule, so a fix on the
  /// provider's side is picked up at once, even after a `410` ended the
  /// automatic refresh or under a `Retry-After`. A fetch already open for the
  /// provider answers this one too, but not one with [letThrough], which asks
  /// past the kill switch by itself once that one has ended. [throughItsServers]
  /// is [SubscriptionRefresher.refresh]'s.
  Future<Result<RefreshOutcome, RepositoryFailure>> refreshNow(
    int providerId, {
    FetchLeave? letThrough,
    ServerSearch? throughItsServers,
  }) async {
    // Whoever else waited for the open fetch may have started the next one.
    while (letThrough != null && _open.containsKey(providerId)) {
      await _open[providerId];
    }
    return _fetch(
      providerId,
      letThrough: letThrough,
      throughItsServers: throughItsServers,
    );
  }

  /// Runs [write], which puts another address in place of [providerId]'s, once
  /// the fetch open at the old one has written its answer. A fetch asked for
  /// meanwhile waits for the write, so no answer lands under an address it did
  /// not come from. A `Retry-After` was the old address's and goes with it.
  Future<Result<AddressChange, RepositoryFailure>> changeAddress(
    int providerId,
    Future<Result<AddressChange, RepositoryFailure>> Function() write,
  ) async {
    while (true) {
      final open = _open[providerId] ?? _addressChanges[providerId];
      if (open == null) break;
      await open;
    }

    Future<Result<AddressChange, RepositoryFailure>> change() async {
      final written = await write();
      if (written case Ok(value: AddressReplaced())) {
        // Whoever asks for the hold next asks after this.
        unawaited(_holds.replace(providerId, null, now: _nowUtc()));
      }
      return written;
    }

    final changed = change();
    _addressChanges[providerId] = changed.then((_) {}, onError: (_) {});
    try {
      return await changed;
    } finally {
      unawaited(_addressChanges.remove(providerId));
    }
  }

  Future<Result<RefreshOutcome, RepositoryFailure>> _fetch(
    int providerId, {
    bool background = false,
    int scheduledTries = 0,
    FetchLeave? letThrough,
    ServerSearch? throughItsServers,
  }) {
    final open = _open[providerId];
    if (open != null) return open;

    var wasCutOff = false;
    Future<Result<RefreshOutcome, RepositoryFailure>> refresh() async {
      try {
        await _addressChanges[providerId];
        final result = await _refresher.refresh(
          providerId,
          background: background,
          scheduledTries: scheduledTries,
          held: await _holds.standing(providerId, now: _nowUtc()),
          letThrough: letThrough,
          throughItsServers: throughItsServers,
        );
        if (result case Ok(:final value) when !value.isOvertaken) {
          final owner = value.providerId;
          wasCutOff = value.wasCutOff;
          _answers[owner] = value;
          await _holds.replace(owner, value.held, now: _nowUtc());
        }
        return result;
      } on Object {
        // One provider never takes a sweep with it: the response it came from
        // is a stranger's. A thrown error becomes a failed outcome.
        return Ok(
          RefreshOutcome(
            providerId: providerId,
            failure: const FetchFailure(FetchFailureKind.other),
          ),
        );
      }
    }

    final fetch = refresh().whenComplete(() {
      _open.remove(providerId);
      _trying.value = {..._open.keys};
      unawaited(_scheduleNextTry());
      if (wasCutOff) unawaited(_askAfterCut(providerId));
    });
    _open[providerId] = fetch;
    _trying.value = {..._open.keys};
    return fetch;
  }

  /// The connect's sweep passed over [providerId] while the try that the kill
  /// switch cut off was still open, so it is asked for as that try ends. With
  /// nothing known to get out yet, [downloadsPass] or the next sweep asks.
  Future<void> _askAfterCut(int providerId) async {
    if (_timer == null) return;
    if (!_refresher.isLetOut) {
      _cutOff.add(providerId);
      return;
    }
    await _tryIfDue(providerId, _Occasion.appReturned);
    await _tryIfDue(providerId, _Occasion.schedule);
  }

  /// Downloads are known to get out again: what was cut off is asked for.
  void downloadsPass() {
    if (_timer == null || !_refresher.isLetOut) return;
    final cutOff = {..._cutOff};
    _cutOff.clear();
    for (final providerId in cutOff) {
      unawaited(_askAfterCut(providerId));
    }
  }

  /// Tries every subscription with no servers that is due on [occasion], all
  /// together: they are different hosts.
  Future<void> _tryWithoutServers(_Occasion occasion) async {
    // The hour of one can come while the try of another hangs.
    unawaited(_scheduleNextTry());
    try {
      final rows = await _subscriptions.withoutServers();
      await Future.wait([
        for (final row in rows) _tryIfDue(row.providerId, occasion),
      ]);
    } on Object {
      // A store that will not answer is asked again on the next tick.
    }
    await _scheduleNextTry();
  }

  /// The one place that decides whether the app's own try of a subscription is
  /// made. It judges the subscription as it stands when its turn comes, since a
  /// sweep can wait long for the provider before it.
  Future<void> _tryIfDue(int providerId, _Occasion occasion) async {
    final open = _open[providerId];
    if (occasion == _Occasion.networkArrived && open != null) {
      await open;
      // It may have begun before the network was there. An answer came over it.
      final reason = _subscriptions.noServersOf(providerId)?.reason;
      if (reason != NoServersReason.offline &&
          reason != NoServersReason.unreachable) {
        return;
      }
    }
    if (!_automaticTrafficAllowed) return;
    final int scheduledTries;
    try {
      final row = await _subscriptions.read(providerId);
      if (row == null) return;
      final hasServers =
          !(await _subscriptions.withoutServers()).any(
            (empty) => empty.providerId == providerId,
          );
      final now = _nowUtc();
      final held = await _holds.standing(providerId, now: now);
      final noServers = _subscriptions.noServersOf(providerId);
      if (held != null) {
        if (!hasServers && noServers == null) _restoreReason(row, held, now);
        return;
      }
      final due = await _isDue(
        row,
        noServers,
        now,
        occasion,
        hasServers: hasServers,
      );
      if (!due) return;
      scheduledTries =
          occasion == _Occasion.schedule && noServers != null
              ? noServers.scheduledTries + 1
              : 0;
    } on Object {
      // A store that will not answer is asked again on the next tick, not
      // surfaced out of a background try.
      return;
    }
    if (_open.containsKey(providerId)) return;
    await _fetch(providerId, background: true, scheduledTries: scheduledTries);
  }

  Future<bool> _isDue(
    Subscription row,
    NoServers? noServers,
    DateTime now,
    _Occasion occasion, {
    required bool hasServers,
  }) async {
    final lastTry = row.lastFetchAt;
    return switch (occasion) {
      _Occasion.schedule => refreshDue(
        row,
        now,
        hasServers: hasServers,
        noServers: noServers,
        fallbackInterval: _fallbackInterval,
        debugInterval: _debugInterval,
      ),
      _Occasion.networkArrived => !hasServers,
      _Occasion.appReturned =>
        !hasServers &&
            (noServers == null ||
                lastTry == null ||
                now.difference(lastTry) >= returnRetryInterval ||
                (noServers.reason == NoServersReason.offline &&
                    !await _network.isOffline())),
    };
  }

  /// After a restart a held subscription is not asked, so why it has no servers
  /// comes from the answer that asked to wait.
  void _restoreReason(Subscription row, RetryHold held, DateTime now) =>
      _subscriptions.noteNoServers(
        row.providerId,
        noServersIn(
          status: switch (held.status) {
            final status? => StatusCode(status),
            null => const AnswerTooLarge(),
          },
          offline: false,
          headers: const {},
          metadata: SubscriptionMetadata.empty,
          now: now,
          storedExpiry: row.expiresAt,
        ).scheduled(tries: 0, nextTryAt: held.until),
      );

  Future<void> _scheduleNextTry() async {
    if (_timer == null) return;
    final List<Subscription> rows;
    try {
      rows = await _subscriptions.withoutServers();
    } on Object {
      // A store that will not answer is asked again on the next tick.
      return;
    }
    if (_timer == null) return;
    final now = _nowUtc();
    Duration? soonest;
    for (final row in rows) {
      final at = _subscriptions.noServersOf(row.providerId)?.nextTryAt;
      if (at == null) continue;
      final wait = at.add(_wakeMargin).difference(now);
      // One already past waits for the tick: whatever let it pass would let it
      // pass again at once.
      if (wait <= Duration.zero) continue;
      if (soonest == null || wait < soonest) soonest = wait;
    }
    _nextTry?.cancel();
    _nextTry =
        soonest == null
            ? null
            : Timer(
              soonest,
              () => unawaited(_tryWithoutServers(_Occasion.schedule)),
            );
  }

  bool get _automaticTrafficAllowed =>
      _windowsAutomaticTrafficAllowed?.call() ?? true;

  Future<void> refreshDueNow() => _sweep();

  Future<void> _sweep({bool returned = false}) async {
    // A provider's files ride on its own refresh; the user's groups have none.
    if (_automaticTrafficAllowed) _geoFetcher?.scheduleUserGroups();
    if (returned) await appReturned();
    for (final providerId in await _providerIds()) {
      // Cut off a moment ago by the same dead way out: it waits for the link.
      if (returned && _cutOff.contains(providerId)) continue;
      await _tryIfDue(providerId, _Occasion.schedule);
    }
    await _scheduleNextTry();
  }

  void stop() {
    _rulesWatch?.cancel();
    _rulesWatch = null;
    _networkWatch?.cancel();
    _networkWatch = null;
    _arrivalPause?.cancel();
    _arrivalPause = null;
    _arrivalWaits = false;
    _nextTry?.cancel();
    _nextTry = null;
    _timer?.cancel();
    _timer = null;
  }

  Future<List<int>> _providerIds() async {
    try {
      return [
        for (final projection in await _subscriptions.watchAll().first)
          projection.providerId,
      ];
    } on Object {
      // A store that will not answer is retried on the next tick, not surfaced
      // out of a background sweep.
      return const [];
    }
  }
}
