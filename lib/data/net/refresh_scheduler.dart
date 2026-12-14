// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_group_fetcher.dart';
import '../repositories/notice_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/subscription_repository.dart';
import 'response_policy.dart';
import 'subscription_refresh_interval.dart';
import 'subscription_refresher.dart';

/// How soon a subscription that has never fetched successfully is tried again,
/// until its first success.
const firstSuccessRetryInterval = Duration(hours: 1);

/// How often the scheduler re-evaluates which subscriptions are due. It gates
/// nothing on the network by itself — a tick only reads the rows and fetches the
/// ones whose interval has elapsed.
const defaultSchedulerTick = Duration(minutes: 15);

/// Whether a subscription's interval has elapsed and it still refreshes on its
/// own. Manual refresh ignores this.
///
/// A subscription that never fetched successfully uses
/// [firstSuccessRetryInterval], whatever its last failure was.
/// Only once it has succeeded does an `ended` subscription stop for good; after
/// that its interval is the user's, else the provider's, else
/// [fallbackInterval]. A `rejected` one waits at least [rejectedRetryInterval].
/// A debug override replaces the intervals, but does not restart an ended
/// subscription.
bool refreshDue(
  Subscription row,
  DateTime now, {
  required Duration fallbackInterval,
  Duration? Function() debugInterval = debugRefreshInterval,
}) {
  final hasSucceeded = row.lastSuccessAt != null;
  if (hasSucceeded && row.state == SubscriptionState.ended) return false;
  final lastFetch = row.lastFetchAt;
  if (lastFetch == null) return true;

  return now.difference(lastFetch) >=
      refreshIntervalOf(
        hasSucceeded ? row : null,
        fallback: hasSucceeded ? fallbackInterval : firstSuccessRetryInterval,
        minimum:
            hasSucceeded && row.state == SubscriptionState.rejected
                ? rejectedRetryInterval
                : null,
        debugInterval: debugInterval,
      );
}

/// Drives [SubscriptionRefresher] on the subscription's own schedule: once when
/// started and then on a timer, for as long as the app holds it. On Android the
/// periodic job runs [refreshDueNow] in the interface's engine, or a sweep of
/// its own in a headless one, while the app is not on screen.
class RefreshScheduler {
  RefreshScheduler({
    required SubscriptionRepository subscriptions,
    required SubscriptionRefresher refresher,
    required NoticeRepository notices,
    required DateTime Function() nowUtc,
    Duration tick = defaultSchedulerTick,
    Duration fallbackInterval = defaultRefreshInterval,
    Duration? Function() debugInterval = debugRefreshInterval,
    GeoGroupFetcher? geoFetcher,
    bool Function()? windowsAutomaticTrafficAllowed,
  }) : _geoFetcher = geoFetcher,
       _windowsAutomaticTrafficAllowed = windowsAutomaticTrafficAllowed,
       _subscriptions = subscriptions,
       _refresher = refresher,
       _notices = notices,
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
  final NoticeRepository _notices;
  final DateTime Function() _nowUtc;
  final Duration _tick;
  final Duration _fallbackInterval;
  final Duration? Function() _debugInterval;
  final GeoGroupFetcher? _geoFetcher;
  final bool Function()? _windowsAutomaticTrafficAllowed;

  Timer? _timer;
  StreamSubscription<void>? _rulesWatch;

  /// The providers a fetch is open for, so neither a resume landing mid-sweep
  /// nor a manual tap dials one a second time.
  final Set<int> _inFlight = {};

  /// A `Retry-After` a transient response asked for, held only in memory: a
  /// restart forgets it and may retry once early, which is no worse than the
  /// schedule-only behaviour it replaces.
  final Map<int, DateTime> _notBefore = {};

  void start() {
    _timer?.cancel();
    _rulesWatch?.cancel();
    _rulesWatch = _geoFetcher?.watchRules();
    unawaited(refreshDueNow());
    _timer = Timer.periodic(_tick, (_) => unawaited(refreshDueNow()));
  }

  /// The manual refresh button. Ignores the schedule, so a fix on the
  /// provider's side is picked up at once, even after a `410` ended the
  /// automatic refresh.
  Future<Result<RefreshOutcome, RepositoryFailure>> refreshNow(
    int providerId,
  ) async {
    if (!_inFlight.add(providerId)) return const Ok(RefreshOutcome());
    try {
      final result = await _refresher.refresh(providerId);
      _recordBackoff(providerId, result);
      return result;
    } on Object {
      // A thrown error becomes a failed outcome, as the sweep's does.
      return const Ok(
        RefreshOutcome(failure: FetchFailure(FetchFailureKind.other)),
      );
    } finally {
      _inFlight.remove(providerId);
    }
  }

  Future<void> refreshDueNow() async {
    final now = _nowUtc();
    // A provider's files ride on its own refresh; the user's groups have none.
    final allowed = _windowsAutomaticTrafficAllowed?.call() ?? true;
    if (allowed) {
      _geoFetcher
        ?..scheduleDefaultGroup(onlyDue: true)
        ..scheduleImportedGroups(onlyDue: true);
    }
    final due = allowed ? await _dueProviderIds(now) : const <int>[];
    for (final providerId in due) {
      if (!(_windowsAutomaticTrafficAllowed?.call() ?? true)) break;
      if (!_inFlight.add(providerId)) continue;
      try {
        _recordBackoff(
          providerId,
          await _refresher.refresh(providerId, background: true),
        );
      } on Object {
        // One provider never takes the sweep with it: the response it came from
        // is a stranger's.
      } finally {
        _inFlight.remove(providerId);
      }
    }
    // After the fetches, so a renewal that moved an expiry is judged by its
    // new date and not by the one it replaced.
    await _judgeEndings(_nowUtc());
  }

  void stop() {
    _rulesWatch?.cancel();
    _rulesWatch = null;
    _timer?.cancel();
    _timer = null;
  }

  void _recordBackoff(
    int providerId,
    Result<RefreshOutcome, RepositoryFailure> result,
  ) {
    final retryAfter = switch (result) {
      Ok(:final value) => value.retryAfter,
      Err() => null,
    };
    if (retryAfter != null) _notBefore[providerId] = _nowUtc().add(retryAfter);
  }

  bool _heldBack(int providerId, DateTime now) {
    final until = _notBefore[providerId];
    return until != null && now.isBefore(until);
  }

  /// Thresholds pass with the clock, not with a response, so every tick judges
  /// each expiry the store holds.
  Future<void> _judgeEndings(DateTime now) async {
    try {
      for (final projection in await _subscriptions.watchAll().first) {
        final row = await _subscriptions.read(projection.providerId);
        if (row?.expiresAt == null) continue;
        await _notices.recordEnding(projection.providerId, now: now);
      }
    } on Object {
      // A store that will not answer is judged again on the next tick.
    }
  }

  Future<List<int>> _dueProviderIds(DateTime now) async {
    try {
      final due = <int>[];
      for (final projection in await _subscriptions.watchAll().first) {
        final row = await _subscriptions.read(projection.providerId);
        if (row != null &&
            refreshDue(
              row,
              now,
              fallbackInterval: _fallbackInterval,
              debugInterval: _debugInterval,
            ) &&
            !_heldBack(projection.providerId, now)) {
          due.add(projection.providerId);
        }
      }
      return due;
    } on Object {
      // A store that will not answer is retried on the next tick, not surfaced
      // out of a background sweep.
      return const [];
    }
  }
}
