// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_group_fetcher.dart';
import '../repositories/carried_servers.dart';
import '../repositories/config_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/store_failure.dart';
import '../repositories/subscription_repository.dart';
import '../sources/link_parser.dart' show unsupportedProxySchemes;
import '../sources/parse_failure.dart';
import '../sources/parsed_server.dart';
import '../sources/payload_limit.dart';
import '../sources/provider_app_list.dart';
import '../sources/routing_delivery.dart';
import '../sources/routing_link_import.dart';
import '../sources/routing_profile.dart';
import '../sources/rule_content.dart';
import '../sources/subscription_body.dart';
import '../sources/subscription_metadata.dart';
import 'address_policy.dart';
import 'fetch_leave.dart';
import 'no_servers.dart';
import 'response_policy.dart';
import 'retry_holds.dart';
import 'routed_http_client.dart' show maximumRedirects;
import 'subscription_client.dart';
import 'subscription_move.dart';
import 'update_route.dart' show ServerSearch;
import 'update_routes.dart' show ProviderOwner;

/// The success payload of a refresh. [retryAfter] carries a transient
/// response's `Retry-After`, and [held] is what still holds the provider's next
/// try back after this one. [failure] is set when the fetch did not land: what the response, or its absence, came to.
/// [noServers] is set when the answer, or its absence, brought no servers,
/// whether or not the ones from before still stand: why, as kept with the
/// subscription. [refused] holds unreadable entries with their reasons. A 402
/// without servers carries the plan's status alone. [routingRefused] is why
/// the response's routing profile, or an app in its list, was not applied.
/// [wasCutOff] says that no answer came and, for a part of the try, the Windows
/// kill switch let nothing out or the VPN was not yet known to carry anything.
class RefreshOutcome {
  const RefreshOutcome({
    this.retryAfter,
    this.held,
    this.failure,
    this.createdRefusalNotice = false,
    this.noServers,
    this.refused = const [],
    this.routingRefused,
    this.wasCutOff = false,
    this.isOvertaken = false,
    required this.providerId,
  });

  final Duration? retryAfter;
  final RetryHold? held;
  final FetchFailure? failure;
  final bool createdRefusalNotice;
  final NoServers? noServers;
  final List<ParseFailure> refused;
  final RoutingLinkRefusal? routingRefused;
  final bool wasCutOff;
  final bool isOvertaken;

  /// The group that remains after any same-address join.
  final int providerId;
}

/// Runs one subscription's refresh end to end: fetch, classify, and hand the
/// [FetchOutcome] the published contract dictates to the repositories. The
/// timing that decides retries lives in the response policy and the scheduler;
/// this only carries a result to storage.
///
/// Only the primary address can change its `fallback-url`.
class SubscriptionRefresher {
  SubscriptionRefresher({
    required SubscriptionTransport transport,
    required SubscriptionRepository subscriptions,
    required ConfigRepository configs,
    required SettingsRepository settings,
    required CarriedServers active,
    required RuleRepository rules,
    required DateTime Function() nowUtc,
    GeoGroupFetcher? geoFetcher,
    bool recordsNoAnswer = true,
    int maximumServers = maximumAnsweredServers,
    Future<bool> Function() isOffline = _neverOffline,
    int? Function() trafficSpell = _oneSpell,
    bool Function() isKnownToPass = _alwaysPasses,
  }) : _isOffline = isOffline,
       _trafficSpell = trafficSpell,
       _isKnownToPass = isKnownToPass,
       _recordsNoAnswer = recordsNoAnswer,
       _maximumServers = maximumServers,
       _geoFetcher = geoFetcher,
       _transport = transport,
       _subscriptions = subscriptions,
       _configs = configs,
       _settings = settings,
       _active = active,
       _rules = rules,
       _nowUtc = nowUtc;

  final SubscriptionTransport _transport;
  final SubscriptionRepository _subscriptions;
  final ConfigRepository _configs;
  final SettingsRepository _settings;
  final CarriedServers _active;
  final RuleRepository _rules;
  final DateTime Function() _nowUtc;
  final GeoGroupFetcher? _geoFetcher;

  /// Whether a fetch that reached no server is written to the subscription as a
  /// transient failure. The background run leaves the row alone then: a device
  /// with no network at that moment says nothing about the subscription.
  final bool _recordsNoAnswer;

  final int _maximumServers;

  /// Whether the system says that the device has no network at all.
  final Future<bool> Function() _isOffline;

  /// The stretch of time, by number, for which the Windows kill switch has let
  /// downloads out without a break; null while it does not.
  final int? Function() _trafficSpell;

  static int? _oneSpell() => 0;

  /// Whether downloads are known to get out: false in the first seconds of a VPN
  /// under the Windows kill switch, and for as long as its link reports nothing.
  final bool Function() _isKnownToPass;

  static bool _alwaysPasses() => true;

  /// The spell in which each provider's failure before the VPN was known to
  /// carry anything was last left out of its fetches. One in a spell is: the
  /// link may never report, and a dead address would stay due at every tick.
  final Map<int, int> _excusedIn = {};

  /// Whether downloads are known to get past the Windows kill switch now.
  bool get isLetOut => _trafficSpell() != null && _isKnownToPass();

  /// [Ok] carries a [RefreshOutcome], with a `Retry-After` when a transient
  /// response named one. A
  /// store that refuses a write comes back as an [Err] the caller can log or
  /// ignore — a refresh is a background action.
  ///
  /// [background] marks a refresh the schedule started rather than the user: the
  /// geo files it brings along wait for the network the user allows for those.
  /// [scheduledTries] is how many tries in a row the schedule will have made
  /// with this one, which sets when a subscription with no servers is next tried.
  /// [held] is the hold still standing from an earlier answer: an answer
  /// replaces it, and a try that got none leaves it.
  ///
  /// With [letThrough] this one download goes past the kill switch, to the new
  /// address too, and the leave ends with it. The backup, profile and geo files
  /// wait.
  ///
  /// With [throughItsServers], for a press while the kill switch holds, the
  /// provider's own servers may carry the refresh within that time. One that
  /// brings no answer to keep is not recorded: the person is asked for the direct
  /// way next.
  ///
  /// The rules its answer brought wait, so a landed one leaves no validators and
  /// no time of a fetch, and the next refresh is due at once and answered in full.
  Future<Result<RefreshOutcome, RepositoryFailure>> refresh(
    int providerId, {
    bool background = false,
    int scheduledTries = 0,
    RetryHold? held,
    FetchLeave? letThrough,
    ServerSearch? throughItsServers,
  }) async {
    final isLetThrough = letThrough != null;
    final startedIn = _trafficSpell();
    final wasKnownToPass = _isKnownToPass();
    late Subscription row;
    try {
      final initial = await _subscriptions.read(providerId);
      if (initial == null) return Err(ProviderMissing(providerId));
      row = initial;
      final empty = (await _subscriptions.withoutServers()).any(
        (subscription) => subscription.providerId == providerId,
      );
      final hwid = await _hwid();
      await _active.restored;

      Future<T> guarded<T>(
        Future<Result<T, RepositoryFailure>> Function() write,
      ) async {
        final result = await _configs.announcingMoves(
          () => _subscriptions.whileAt(row, write),
        );
        switch (result) {
          case Err(:final failure):
            throw failure;
          case Ok(value: null):
            throw const _Overtaken();
          case Ok(value: final applied?):
            row = applied.row;
            return applied.value;
        }
      }

      final owner = ProviderOwner(
        providerId,
        throughItsServers: throughItsServers,
      );
      final elapsed = letThrough?.taken ?? (Stopwatch()..start());
      Duration timeLeft() => _transport.totalTimeout - elapsed.elapsed;
      final asked = <Uri>{};
      final fetched = SubscriptionRepository.fetchedAddress;
      final primary = fetched(row.url)!;
      final backup = row.fallbackUrl;
      var pending = row.moveUrl;

      Future<_Answer> ask(
        String url, {
        bool fromFallback = false,
        bool destination = false,
      }) async {
        final origin = Uri.parse(url);
        asked.add(fetched(url)!);
        final remaining = {
          if (!isLetThrough && !fromFallback && !destination && backup != null)
            fetched(backup),
          if (pending != null) fetched(pending!),
        }..removeAll(asked);
        final direct = !destination && !fromFallback && !empty && !isLetThrough;
        final (response, read) = await _interpret(
          await _transport.get(
            origin,
            owner: owner,
            within: timeLeft() ~/ (1 + remaining.length),
            etag: direct ? row.etag : null,
            lastModified: direct ? row.lastModified : null,
            hwid: hwid,
            letThrough: letThrough,
          ),
          origin,
        );
        final source = NamingSource(
          origin,
          everyHopOnUsersNetwork: response.everyHopOnUsersNetwork,
          anyHopHttps: response.anyHopHttps,
        );
        String? judge(PendingMove move) {
          final target = judgeMove(
            storedUrl: destination ? url : row.url,
            move: move,
            source: source,
          );
          if (target == null || fetched(target) == primary) return null;
          return target;
        }

        final redirect = response.redirectMove;
        final header =
            judge(
              PendingMove(
                newUrl: read.metadata.newUrl,
                newDomain: read.metadata.newDomain,
              ),
            ) ??
            (redirect == null ? null : judge(redirect));
        final permanent =
            fromFallback || response.movedTo == null
                ? null
                : judge(PendingMove(newUrl: response.movedTo.toString()));
        final servers = read.hasServers;
        if (permanent != null) asked.add(fetched(permanent)!);
        final reached =
            permanent != null &&
            (header == null || fetched(header) == fetched(permanent));
        if (header != null) {
          pending = header;
        } else if (permanent != null) {
          // A closed panel can redirect every path to its home page.
          if (servers || pending == null) pending = permanent;
        } else if (!fromFallback && !destination && servers) {
          pending = null;
        }
        return _Answer(
          response,
          read,
          source,
          fromFallback: fromFallback,
          destination:
              reached
                  ? permanent
                  : destination
                  ? url
                  : null,
        );
      }

      Future<void> checkpoint() =>
          guarded(() => _subscriptions.nameMove(row, pending));
      var answer = await ask(row.url);
      if (!isLetThrough &&
          backup != null &&
          !asked.contains(fetched(backup)) &&
          shouldTryFallback(
            outcome: answer.read.outcome,
            triedFallback: false,
          )) {
        await checkpoint();
        final isDestination =
            pending != null && fetched(backup) == fetched(pending!);
        final fallback = await ask(
          backup,
          fromFallback: !isDestination,
          destination: isDestination,
        );
        answer = answer.or(fallback);
      }
      // A host that cuts its connections looks like the service's cut, and the
      // new address may still answer.
      bool leaveStands() => switch (letThrough?.end) {
        null => true,
        BrokenOff() => !letThrough!.isCancelled,
        _ => false,
      };
      while (!(answer.destination != null && answer.read.hasServers) &&
          pending != null &&
          asked.length < maximumRedirects &&
          !asked.contains(fetched(pending!)) &&
          leaveStands()) {
        await checkpoint();
        letThrough?.end = null;
        answer = answer.or(await ask(pending!, destination: true));
      }
      if (letThrough?.end != null) {
        if (letThrough!.isCancelled || !answer.read.hasServers) {
          return Ok(
            RefreshOutcome(
              providerId: providerId,
              held: held,
              failure: fetchFailureOf(answer.response.status),
            ),
          );
        }
        // The new address was not reached, but the one before it brought servers.
        letThrough.end = null;
      }

      if (throughItsServers != null && !answer.read.outcome.accepted) {
        return Ok(
          RefreshOutcome(
            providerId: providerId,
            held: held,
            failure: fetchFailureOf(answer.response.status),
          ),
        );
      }

      final response = answer.response;
      final source = answer.source;
      var read = answer.read;
      final moved = answer.destination != null && read.hasServers;
      final failedMove = answer.destination != null && !moved;
      final nextMove =
          moved &&
                  pending != null &&
                  fetched(pending!) != fetched(answer.destination!)
              ? pending
              : null;
      if (moved) pending = answer.destination;
      if (pending != row.moveUrl ||
          pending != null && row.state == SubscriptionState.ended) {
        await checkpoint();
      }
      if (failedMove && read.outcome is! Transient) {
        read = read.passing;
      } else if (pending != null) {
        read = read.keepingServers;
      } else if (backup != null && !answer.fromFallback) {
        if (read.outcome case Rejected(stopsImmediately: true)) {
          read = read.passing;
        }
      }

      _SecondList? secondList;
      if (!isLetThrough && await _missesServers(providerId, response, read)) {
        await checkpoint();
        final origin =
            answer.destination == null
                ? source.origin
                : Uri.parse(answer.destination!);
        secondList = await _listAgain(
          () => _transport.get(
            origin,
            owner: owner,
            within: timeLeft(),
            hwid: hwid,
          ),
          origin,
        );
      }
      if (moved) {
        final target = answer.destination!;
        await guarded(() async {
          await _subscriptions.moveTo(row, target, _nowUtc(), next: nextMove);
          final listed = await _writeAppList(
            providerId,
            _appListIn(read.metadata),
          );
          if (listed is Err) return listed;
          return _writeList(providerId, response, read, secondList);
        });
        pending = row.moveUrl;
      }
      final profileUrl = read.profileUrl(row);
      _Profile? profile;
      if (!isLetThrough && profileUrl != null) {
        await checkpoint();
        profile = await _profileAt(owner, profileUrl, source, timeLeft());
      }
      final now = _nowUtc();
      final heldNext = _holdAfter(response, read.outcome, held, now);
      final noServers = await _noServersFor(
        row,
        response,
        read,
        now,
        empty: empty,
        scheduledTries: scheduledTries,
        heldUntil: heldNext?.until,
        isLetThrough: isLetThrough,
      );
      final gotNoAnswer = !isLetThrough && response.status is TransportFailed;
      final lostItsWay =
          gotNoAnswer && (startedIn == null || startedIn != _trafficSpell());
      final beganTooEarly = gotNoAnswer && !lostItsWay && !wasKnownToPass;
      final isExcused =
          beganTooEarly && _excusedIn[row.providerId] != startedIn;
      if (isExcused) _excusedIn[row.providerId] = startedIn!;
      final applied = await guarded(
        () => _apply(
          row,
          response,
          read,
          secondList,
          source,
          now,
          heldNext,
          noServers,
          moved: moved,
          profile: profile,
          failedMove: failedMove,
          isLetThrough: isLetThrough,
          fromFallback: answer.fromFallback,
          wasCutOff: lostItsWay || beganTooEarly,
          countsAsFetch: !lostItsWay && !isExcused,
          owesRules: !empty && row.lastFetchAt == null,
        ),
      );
      // A later delivery can resolve a conflict between provider rule groups.
      if (read.outcome.accepted) {
        await _configs.joinSameAddress(at: row.url);
      }
      final survivor =
          await _subscriptions.read(providerId) ??
          await _subscriptions.storedAt(row.url);
      if (survivor == null) return Err(ProviderMissing(providerId));
      if (survivor.providerId != providerId && read.hasServers) {
        _subscriptions.noteNoServers(survivor.providerId, null);
      }
      if (!isLetThrough) {
        _geoFetcher?.scheduleProvider(
          survivor.providerId,
          background: background,
          allowed: (url) => _urlAllowed(url, source),
        );
      }
      return Ok(applied(survivor.providerId));
    } on _Overtaken {
      return Ok(RefreshOutcome(isOvertaken: true, providerId: providerId));
    } on ProviderMissing catch (failure) {
      try {
        final survivor = await _subscriptions.storedAt(row.url);
        if (survivor == null) return Err(failure);
        return Ok(
          RefreshOutcome(isOvertaken: true, providerId: survivor.providerId),
        );
      } on StoreFailure catch (failure) {
        return Err(StoreUnavailable(failure));
      }
    } on RepositoryFailure catch (failure) {
      return Err(failure);
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    } finally {
      letThrough?.cancel();
    }
  }

  Future<Result<void, RepositoryFailure>> _writeList(
    int providerId,
    FetchResponse response,
    _Read read,
    _SecondList? secondList,
  ) async {
    final servers = read.parsed!.servers;
    final written = await _configs.refreshServers(
      providerId,
      servers,
      isConnected: _active.carries,
      mayBeCut: response.mayBeCut,
      maximumServers: _maximumServers,
    );
    if (written is Err || secondList == null) return written;
    return _configs.refreshServers(
      providerId,
      secondList.servers,
      isConnected: _active.carries,
      mayBeCut: secondList.mayBeCut,
      askedBefore: servers,
      maximumServers: _maximumServers,
    );
  }

  /// Whether a list that may be cut lacks a server the subscription holds. One
  /// with no server at all is not asked about: something on the way may cut the
  /// page at the same byte every time, and that must not clear the list.
  Future<bool> _missesServers(
    int providerId,
    FetchResponse response,
    _Read read,
  ) async {
    final listed = read.parsed?.servers ?? const [];
    if (!response.mayBeCut || read.outcome is! ApplyBody || listed.isEmpty) {
      return false;
    }
    final held = await _configs.loadProvider(providerId);
    return held?.servers.any(
          (server) =>
              !server.pendingRemoval && !listsServer(listed, server.rawLink),
        ) ??
        false;
  }

  /// The page's list a second time, null where it brought none.
  Future<_SecondList?> _listAgain(
    Future<FetchResponse> Function() ask,
    Uri origin,
  ) async {
    final (response, read) = await _interpret(await ask(), origin);
    final servers = read.parsed?.servers ?? const [];
    return read.outcome is ApplyBody && servers.isNotEmpty
        ? (servers: servers, mayBeCut: response.mayBeCut)
        : null;
  }

  static RetryHold? _holdAfter(
    FetchResponse response,
    FetchOutcome outcome,
    RetryHold? held,
    DateTime now,
  ) => switch ((response.status, outcome)) {
    (TransportFailed(), _) => held,
    (AnswerTooLarge(), _) => (
      until: now.add(rejectedRetryInterval),
      status: null,
    ),
    (StatusCode(:final value), Transient(:final retryAfter?)) => (
      until: now.add(retryAfter),
      status: value,
    ),
    _ => null,
  };

  /// Why the answer brought no servers, or null when it brought some or said
  /// that the ones held still stand.
  Future<NoServers?> _noServersFor(
    Subscription row,
    FetchResponse response,
    _Read read,
    DateTime now, {
    required bool empty,
    required int scheduledTries,
    required DateTime? heldUntil,
    required bool isLetThrough,
  }) async {
    final outcome = read.outcome;
    if ((outcome is NotModified && !empty) || read.hasServers) {
      return null;
    }
    final offline = response.status is TransportFailed && await _isOffline();
    final why = noServersIn(
      status: response.status,
      offline: offline,
      headers: response.headers,
      metadata: read.metadata,
      now: now,
      document: read.document,
      storedExpiry: row.expiresAt,
      refusalText: read.refusalText,
    );
    final keepsServers = !empty && outcome is! ClearServers;
    final stoppedForGood =
        row.lastSuccessAt != null &&
        outcome is Rejected &&
        outcome.stopsImmediately;
    return why.scheduled(
      tries: scheduledTries,
      keepsServers: keepsServers,
      letThrough: isLetThrough,
      nextTryAt:
          // Behind a kill switch the app tries nothing by itself.
          isLetThrough || offline || keepsServers || stoppedForGood
              ? null
              : nextNoServersTry(
                now,
                scheduledTries: scheduledTries,
                heldUntil: heldUntil,
              ),
    );
  }

  Future<Result<_AppliedRefresh, RepositoryFailure>> _apply(
    Subscription row,
    FetchResponse response,
    _Read read,
    _SecondList? secondList,
    NamingSource source,
    DateTime now,
    RetryHold? held,
    NoServers? noServers, {
    required bool isLetThrough,
    required bool fromFallback,
    required bool wasCutOff,
    required bool countsAsFetch,
    required bool owesRules,
    required bool moved,
    required bool failedMove,
    required _Profile? profile,
  }) async {
    final providerId = row.providerId;
    final outcome = read.outcome;
    final metadata = read.metadata;

    switch (outcome) {
      case ApplyBody(:final paymentRequired) ||
          ClearServers(:final paymentRequired):
        final clear = outcome is ClearServers;
        if (clear || read.hasServers && !moved) {
          final written =
              clear
                  ? await _configs.clearServers(
                    providerId,
                    isConnected: _active.carries,
                  )
                  : await _writeList(providerId, response, read, secondList);
          if (written case Err(:final failure)) return Err(failure);
        }
        return _then(
          await _applySuccess(
            now,
            row,
            response,
            metadata,
            source,
            fromFallback: fromFallback,
            profile: profile,
            listUpdated: clear || read.hasServers,
            paymentRequired: paymentRequired,
            noServers: noServers,
            isLetThrough: isLetThrough,
          ),
          (owner, routingRefused) => RefreshOutcome(
            providerId: owner,
            noServers: noServers,
            refused: read.refused,
            routingRefused: routingRefused,
          ),
        );

      case NotModified():
        // The subscription is unchanged, but the rules at the address it named
        // are the provider's to change on their own: a `304` reads no headers,
        // so the address comes from the row.
        final attached =
            profile == null ? null : await _attachProfile(providerId, profile);

        return _then(
          await _subscriptions.touchFetched(
            providerId,
            now,
            noServers: noServers,
            dueAgain: isLetThrough,
          ),
          (owner, _) => RefreshOutcome(
            providerId: owner,
            noServers: noServers,
            routingRefused: attached?.refusal,
          ),
        );

      case Transient(:final retryAfter):
        if (!_recordsNoAnswer && response.status is TransportFailed) {
          return Ok(
            (owner) => RefreshOutcome(
              providerId: owner,
              retryAfter: retryAfter,
              held: held,
              failure: fetchFailureOf(response.status),
              noServers: noServers,
            ),
          );
        }
        return _then(
          await _subscriptions.applyFailure(
            providerId,
            at: now,
            state:
                failedMove && _statusOf(response) == 402
                    ? SubscriptionState.paymentRequired
                    : SubscriptionState.transient,
            // Rules a let-through answer left are still owed.
            dueAgain: owesRules && response.status is! AnswerTooLarge,
            countsAsFetch: countsAsFetch,
            statusCode: _statusOf(response),
            responseText: read.refusalText,
            supportUrl: metadata.supportUrl,
            webPageUrl: metadata.webPageUrl,
            expiresAt: metadata.userinfo?.expiresAt,
            noServers: noServers,
          ),
          (owner, createdRefusalNotice) => RefreshOutcome(
            providerId: owner,
            createdRefusalNotice: createdRefusalNotice,
            retryAfter: retryAfter,
            held: held,
            failure: fetchFailureOf(response.status),
            noServers: noServers,
            refused: read.refused,
            wasCutOff: wasCutOff,
          ),
        );

      case Rejected(:final stopsImmediately):
        return _then(
          await _subscriptions.applyFailure(
            providerId,
            at: now,
            state:
                stopsImmediately
                    ? SubscriptionState.ended
                    : SubscriptionState.rejected,
            statusCode: _statusOf(response),
            responseText: read.refusalText,
            supportUrl: metadata.supportUrl,
            webPageUrl: metadata.webPageUrl,
            expiresAt: metadata.userinfo?.expiresAt,
            noServers: noServers,
          ),
          (owner, createdRefusalNotice) => RefreshOutcome(
            providerId: owner,
            createdRefusalNotice: createdRefusalNotice,
            failure: fetchFailureOf(response.status),
            noServers: noServers,
          ),
        );
    }
  }

  int? _statusOf(FetchResponse response) => switch (response.status) {
    StatusCode(:final value) => value,
    TransportFailed() || InsecureRedirect() || AnswerTooLarge() => null,
  };

  Future<Result<RoutingLinkRefusal?, RepositoryFailure>> _applySuccess(
    DateTime now,
    Subscription row,
    FetchResponse response,
    SubscriptionMetadata metadata,
    NamingSource source, {
    required bool fromFallback,
    required bool listUpdated,
    required _Profile? profile,
    required bool paymentRequired,
    required NoServers? noServers,
    required bool isLetThrough,
  }) async {
    final providerId = row.providerId;
    final applied =
        isLetThrough
            ? _AppliedCarrier(autoroutingUrl: row.autoroutingUrl)
            : await _applyRoutingCarrier(providerId, metadata, source, profile);
    final appList = await _applyAppList(providerId, metadata);
    final setAside = applied.setAside || appList.setAside;
    final traffic = metadata.userinfo;
    final hidden = traffic?.hidden ?? false;

    // Validators of an answer with no servers would bring a `304`, which says
    // nothing of why there were none, and those of an answer that was let
    // through one that leaves its rules unread. Those of a cut list would keep
    // the rest of it away for good.
    final fromStoredAddress = !fromFallback && !response.redirected;
    final forgetsValidators =
        !fromStoredAddress ||
        noServers != null ||
        isLetThrough ||
        response.mayBeCut;
    final written = await _subscriptions.applySuccess(
      providerId,
      at: now,
      listUpdated: listUpdated,
      etag:
          fromStoredAddress && setAside
              ? row.etag
              : (forgetsValidators ? null : response.etag),
      lastModified:
          fromStoredAddress && setAside
              ? row.lastModified
              : (forgetsValidators ? null : response.lastModified),
      title: metadata.title,
      supportUrl: metadata.supportUrl,
      webPageUrl: metadata.webPageUrl,
      fallbackUrl:
          fromFallback
              ? row.fallbackUrl
              : _allowedFallback(metadata.fallbackUrl, source) ??
                  (row.moveUrl == null ? null : row.fallbackUrl),
      autoroutingUrl: applied.autoroutingUrl,
      updateIntervalHours: metadata.updateIntervalHours,
      trafficUp: hidden ? null : traffic?.up,
      trafficDown: hidden ? null : traffic?.down,
      // `total=0` is the provider's word for no limit, which the store keeps as none.
      trafficTotal:
          hidden || (traffic?.total ?? 0) <= 0 ? null : traffic?.total,
      expiresAt: hidden ? null : traffic?.expiresAt,
      // Not gated on `hidden`: the date arrives on a header of its own, so it is
      // not one of the traffic figures the response asked to withhold.
      refillAt: metadata.nextRefillAfter(now),
      hideTraffic: hidden,
      announce: metadata.announce,
      paymentRequired: paymentRequired,
      noServers: noServers,
      dueAgain: isLetThrough,
    );
    return switch (written) {
      Ok() => Ok(applied.refusal ?? appList.refusal),
      Err(:final failure) => Err(failure),
    };
  }

  /// What the `routing` carrier asked for is applied best-effort: it rides a
  /// body-applying response but never fails it. A carrier that is absent, a
  /// payload that is not a profile, or a store that refuses the write all leave
  /// the refresh's own result untouched. A refused write also keeps the stored
  /// validators, so the next refresh is answered in full and tries again. Saying nothing leaves a delivered group
  /// standing, because silence is not the same as taking it back.
  ///
  /// Taking it back empties the group: a profile carries the provider's rules,
  /// its geo sources, its DNS and its domain strategy, so a withdrawal withdraws
  /// all of them. The row itself stays, because it holds the switch the user set
  /// on it. `routing-enable` is read first, so a response spelling it both ways
  /// withdraws rather than attaches.
  ///
  /// A group the user switched off takes all of it: the switch is the user's
  /// and a delivery never writes it.
  ///
  /// The `autorouting` address a response names comes back with the outcome, so
  /// the row keeps what the last response said: no address when it named none or
  /// withdrew its rules.
  Future<_AppliedCarrier> _applyRoutingCarrier(
    int providerId,
    SubscriptionMetadata metadata,
    NamingSource source,
    _Profile? profile,
  ) async {
    if (metadata.routingEnabled == false) return _withdrawProfile(providerId);

    final carrier = metadata.routing;
    if (carrier == null) return const _AppliedCarrier();

    final delivery = routingDeliveryFrom(carrier);
    if (delivery == null) return const _AppliedCarrier();

    switch (delivery) {
      case RoutingWithdrawn():
        return _withdrawProfile(providerId);
      case RoutingProfileDelivered(:final json):
        return _attachProfile(providerId, (payload: Ok(json), source: source));
      case RoutingProfileAt(:final url):
        final attached =
            profile == null
                ? const _AppliedCarrier()
                : await _attachProfile(providerId, profile);
        return _AppliedCarrier(
          autoroutingUrl: _urlAllowed(url, source) ? url : null,
          refusal: attached.refusal,
          setAside: attached.setAside,
        );
    }
  }

  Future<_AppliedCarrier> _withdrawProfile(int providerId) async {
    final written = await _rules.clearProviderGroup(
      providerId,
      withdrawn: true,
    );
    return _AppliedCarrier(setAside: written is Err);
  }

  static ProviderAppList _appListIn(SubscriptionMetadata metadata) =>
      providerAppListFrom(
        mode: metadata.perAppProxyMode,
        list: metadata.perAppProxyList,
      );

  Future<Result<void, RepositoryFailure>> _writeAppList(
    int providerId,
    ProviderAppList list,
  ) => _rules.replaceProviderAppList(
    providerId,
    list.apps,
    outcome: list.outcome,
  );

  /// The first dropped entry, and whether the list is set aside for a retry.
  Future<({RoutingLinkRefusal? refusal, bool setAside})> _applyAppList(
    int providerId,
    SubscriptionMetadata metadata,
  ) async {
    final list = _appListIn(metadata);
    final written = await _writeAppList(providerId, list);
    return (
      refusal:
          list.refused.isEmpty
              ? null
              : RoutingLinkRuleRefused(list.refused.first),
      setAside: written is Err,
    );
  }

  Future<_AppliedCarrier> _attachProfile(
    int providerId,
    _Profile profile,
  ) async {
    final read = switch (profile.payload) {
      Ok(value: final json) =>
        await parseOnWorker(json, readProviderProfile) ??
            const Err<RuleGroupContent, RoutingProfileFailure>(
              RoutingProfileMalformed(),
            ),
      Err(:final failure) => Err<RuleGroupContent, RoutingProfileFailure>(
        failure,
      ),
    };
    switch (read) {
      case Err(:final failure):
        return _AppliedCarrier(refusal: RoutingLinkProfileRefused(failure));
      case Ok(:final value):
        switch (_dialableContent(value, profile.source)) {
          case Err(:final failure):
            return _AppliedCarrier(refusal: failure);
          case Ok(value: final content):
            final written = await _rules.replaceProviderGroup(
              providerId,
              content,
            );
            return _AppliedCarrier(setAside: written is Err);
        }
    }
  }

  /// The profile with what it may not name taken out, each counted among the
  /// entries it left out: a geo address that is not dialable, a resolver, a
  /// domain strategy the engine does not list. The rules that named the address
  /// stay and read the default geo files, as a group naming none does
  /// (`docs/code-style.md` §4.6). A [RoutingLinkProfileRefused] when nothing is
  /// left.
  Result<RuleGroupContent, RoutingLinkRefusal> _dialableContent(
    RuleGroupContent content,
    NamingSource source,
  ) {
    var dropped = content.droppedEntryCount;

    String? dialableAddress(String? url) {
      if (url == null || (isFetchableUrl(url) && _urlAllowed(url, source))) {
        return url;
      }
      dropped++;
      return null;
    }

    final geoipUrl = dialableAddress(content.geoipUrl);
    final geositeUrl = dialableAddress(content.geositeUrl);

    final servers = _allowedResolvers(content.dnsServers, source);
    final directServers = _allowedResolvers(content.dnsDirectServers, source);
    dropped += servers.dropped + directServers.dropped;

    final strategy = content.domainStrategy;
    final listedStrategy =
        strategy != null && linkDomainStrategyAllowed(strategy)
            ? strategy
            : null;
    if (strategy != null && listedStrategy == null) dropped++;

    final dialable = RuleGroupContent(
      rules: content.rules,
      name: content.name,
      geoipUrl: geoipUrl,
      geositeUrl: geositeUrl,
      domainStrategy: listedStrategy,
      dnsServers: servers.encoded,
      dnsDirectServers: directServers.encoded,
      droppedEntryCount: dropped,
    );
    // A profile accepted only for what it may not name carries nothing.
    if (dialable.isEmpty) {
      return const Err(RoutingLinkProfileRefused(RoutingProfileEmpty()));
    }
    return Ok(dialable);
  }

  ({String? encoded, int dropped}) _allowedResolvers(
    String? encoded,
    NamingSource source,
  ) {
    if (encoded == null) return (encoded: null, dropped: 0);

    final Object? decoded;
    try {
      decoded = jsonDecode(encoded);
    } on FormatException {
      return (encoded: encoded, dropped: 0);
    }
    if (decoded is! List) return (encoded: encoded, dropped: 0);

    final kept = [
      for (final entry in decoded)
        if (entry is! String || source.allowsResolver(entry)) entry,
    ];
    final dropped = decoded.length - kept.length;
    if (dropped == 0) return (encoded: encoded, dropped: 0);
    return (encoded: kept.isEmpty ? null : jsonEncode(kept), dropped: dropped);
  }

  String? _allowedFallback(String? url, NamingSource source) =>
      _urlAllowed(url, source) ? url : null;

  /// Held to the transport as well as the address, because a stored second
  /// address is dialled on every failed fetch and the provider decides when a
  /// fetch fails: without this, answering `404` on an https subscription moves
  /// the app onto a cleartext one it named itself, carrying the token and the
  /// identifier. An address that will not parse is refused for the same reason.
  bool _urlAllowed(String? url, NamingSource source) {
    if (url == null) return true;
    final address = Uri.tryParse(url.trim());
    return address != null && source.allowsAddress(address);
  }

  /// Reads the profile an `autorouting` carrier named. The address arrives on the
  /// subscription's own response, so it is the provider naming where its rules
  /// live rather than a stranger choosing what this app dials — but it is held
  /// to the same bar as every other address a response names, and a body that
  /// names another address is not followed: one hop, or nothing.
  Future<_Profile?> _profileAt(
    ProviderOwner owner,
    String url,
    NamingSource source,
    Duration within,
  ) async {
    if (!isFetchableUrl(url) || !_urlAllowed(url, source)) return null;

    final response = await _transport.get(
      Uri.parse(url),
      owner: owner,
      within: within,
    );
    final status = response.status;
    if (status is AnswerTooLarge) {
      return (payload: _profileTooLarge, source: source);
    }
    if (status is! StatusCode || status.value != 200) return null;

    // Read on a worker for the reason the subscription body is: it arrives under
    // the same 8 MB ceiling, and this runs on a sweep the user did not ask for.
    final payload = await parseBytesOnWorker(
      response.body,
      _deliveredProfile,
      allowMalformed: true,
      tooLarge: _profileTooLarge,
    );
    if (payload == null) return null;
    return (
      payload: payload,
      source: source.after(
        everyHopOnUsersNetwork: response.everyHopOnUsersNetwork,
        anyHopHttps: response.anyHopHttps,
      ),
    );
  }

  Future<String?> _hwid() async {
    final preferences = await _settings.watch().first;
    return preferences.shareHwid ? await _settings.hwid() : null;
  }

  /// The body is read on a worker isolate. It runs to megabytes, the parsers
  /// walk it line by line, and the scheduler sweeps at launch and on every
  /// resume — so parsing here would stall the interface with no user action
  /// behind it.
  ///
  /// Whatever the worker could not finish — a body the parsers choke on, an
  /// isolate that would not spawn, its time running out — comes back as a
  /// response whose body did not come whole. Letting it throw would leave this
  /// refresh's only handler, for store failures, to miss it and abandon the rest
  /// of the sweep. More servers than an answer gives are [AnswerTooLarge], as a
  /// body over the byte cap is.
  Future<(FetchResponse, _Read)> _interpret(
    FetchResponse response,
    Uri origin,
  ) async {
    final header = parseMetadataHeaders(response.headers);
    final status = response.status;
    if (status is StatusCode && (status.value == 200 || status.value == 402)) {
      final reading = await parseBytesOnWorker(
        response.body,
        _bodyReaderFor(
          response.headers,
          now: _nowUtc(),
          paymentRequired: status.value == 402,
          asked: response.asked,
          maximumServers: _maximumServers,
        ),
        allowMalformed: true,
        tooLarge: _tooLarge,
      );
      if (reading == null) {
        return _interpret(
          response.unreadAs(
            const TransportFailed(TransportFailure.unreachable),
          ),
          origin,
        );
      }
      final answer = reading.document;
      if (answer == null) {
        return _interpret(response.unreadAs(const AnswerTooLarge()), origin);
      }
      final parsed = answer.body;
      final metadata = mergeMetadata(header, parsed.metadata);
      final outcome = outcomeFor(
        status: status,
        body:
            // The web server that sends a page can add the panel's headers to it.
            answer.isPage
                ? ResponseBody.unsignedUnreadable
                : _classify(
                  parsed,
                  signed: _signed(response.headers, parsed.metadata),
                  // No hop of an `https` address goes over anything else.
                  secure: origin.isScheme('https'),
                ),
        retryAfter: response.retryAfter,
      );
      final read = (
        outcome: switch (outcome) {
          // The servers may have been in the part that did not come.
          ClearServers(:final paymentRequired) when response.mayBeCut =>
            ApplyBody(paymentRequired: paymentRequired),
          _ => outcome,
        },
        document: answer,
        refusalText: null,
        metadata:
            answer.isWebPage && status.value == 200
                ? SubscriptionMetadata(
                  supportUrl: metadata.supportUrl,
                  webPageUrl: metadata.webPageUrl,
                )
                : metadata,
      );
      return (response, read);
    }
    final refusal = await _refusal(response);
    final read = (
      outcome: outcomeFor(
        status: status,
        body:
            _signed(response.headers, SubscriptionMetadata.empty)
                ? ResponseBody.empty
                : ResponseBody.unsignedEmpty,
        retryAfter: response.retryAfter,
      ),
      document: null,
      refusalText: refusal,
      metadata: mergeMetadata(header, SubscriptionMetadata.empty),
    );
    return (response, read);
  }

  Future<String?> _refusal(FetchResponse response) async {
    final status = _statusOf(response);
    if (status == null || status < 400 || response.body.isEmpty) {
      return null;
    }
    return parseBytesOnWorker<String?>(
      response.body,
      _refusalReaderFor(response.asked),
      allowMalformed: true,
    );
  }
}

Future<bool> _neverOffline() async => false;

String? Function(String) _refusalReaderFor(List<Uri> asked) =>
    (text) => refusalWords(text, asked: asked);

/// What the worker read, with no document where the body holds more than an
/// answer may.
typedef _Reading = ({SubscriptionDocument? document});

const _Reading _tooLarge = (document: null);

/// Reads a body that came with [headers] and lists at most [maximumServers].
/// Top-level, so the function sent to the worker holds the headers alone and not
/// the refresher.
_Reading Function(String) _bodyReaderFor(
  Map<String, String> headers, {
  required DateTime now,
  required bool paymentRequired,
  required List<Uri> asked,
  required int maximumServers,
}) => (text) {
  final read = parseSubscriptionBody(
    text,
    headers: parseMetadataHeaders(headers),
    now: now,
  );
  // Links to nowhere count too, since a real server may follow them.
  final listed = read.servers.length + read.placeholders.length;
  if (listed > maximumServers) return _tooLarge;
  return (
    document: SubscriptionDocument(
      text,
      read,
      signed: _signed(headers, read.metadata),
      paymentRequired: paymentRequired,
      asked: asked,
    ),
  );
};

/// Whether a provider vouches for the answer: a subscription header, or a
/// metadata line in the body. `Content-Disposition` is generic HTTP, so it may
/// name the subscription but vouches for nothing.
bool _signed(Map<String, String> headers, SubscriptionMetadata fromBody) {
  final named = {
    for (final header in headers.entries)
      if (header.key.trim().toLowerCase() != 'content-disposition')
        header.key: header.value,
  };
  return mergeMetadata(parseMetadataHeaders(named), fromBody) !=
      SubscriptionMetadata.empty;
}

/// A body with no server and nothing from a provider — empty, or lines nothing
/// here can read, like a captive portal's page — is no provider's answer
/// ([ResponseBody.unsignedEmpty], [ResponseBody.unsignedUnreadable]). With
/// anything [signed], lines that are no readable server leave the list standing,
/// whatever is wrong with them: only a body without any is a list with none.
/// Links to nowhere are the panel's word that there are no servers when the
/// answer is [signed] or came over a [secure] connection; anybody on the way
/// could have written others.
ResponseBody _classify(
  SubscriptionBody parsed, {
  required bool signed,
  required bool secure,
}) {
  if (parsed.servers.isNotEmpty) return ResponseBody.servers;
  if (parsed.placeholders.isNotEmpty) {
    if (!signed && !secure) return ResponseBody.unsignedUnreadable;
    if (parsed.failures.isEmpty) return ResponseBody.metadataOnly;
  }
  if (parsed.failures.isEmpty) {
    return signed ? ResponseBody.metadataOnly : ResponseBody.unsignedEmpty;
  }

  // A link of a proxy scheme this app does not speak is a provider's own line.
  // A line of any other scheme, or of none, is a page, not a link.
  final namesUnsupportedLink = parsed.failures.any(
    (failure) =>
        failure is UnsupportedServer ||
        failure is UnsupportedScheme &&
            unsupportedProxySchemes.contains(failure.scheme),
  );
  if (!signed && !namesUnsupportedLink) return ResponseBody.unsignedUnreadable;

  return ResponseBody.unreadable;
}

typedef _AppliedRefresh = RefreshOutcome Function(int providerId);

Result<_AppliedRefresh, RepositoryFailure> _then<T>(
  Result<T, RepositoryFailure> written,
  RefreshOutcome Function(int providerId, T value) outcome,
) => switch (written) {
  Ok(:final value) => Ok((owner) => outcome(owner, value)),
  Err(:final failure) => Err(failure),
};

class _Overtaken implements Exception {
  const _Overtaken();
}

class _Answer {
  _Answer(
    this.response,
    this.read,
    this.source, {
    required this.fromFallback,
    required this.destination,
  });
  final FetchResponse response;
  final _Read read;
  final NamingSource source;
  final bool fromFallback;
  final String? destination;

  /// Only a new list can supersede an accepted answer. Of two failures,
  /// prefer an actual response and respect a request to wait. A backup's
  /// ordinary refusal cannot turn a transient failure into a rejection, and
  /// where it leads or how much it holds says nothing of the link itself. A link
  /// that leads to plain `http` keeps that reason whatever a backup without
  /// servers answers, and one whose answer is too large is not asked again
  /// sooner for what another address without servers says.
  _Answer or(_Answer next) {
    if (next.read.hasServers) return next;
    final outcome = read.outcome;
    if (outcome.accepted) return this;
    if (next.response.status is InsecureRedirect) return this;
    if (response.status is InsecureRedirect && next.fromFallback) return this;
    if (response.status is AnswerTooLarge) return this;
    if (next.response.status is AnswerTooLarge && next.fromFallback) {
      return this;
    }
    if (response.status is TransportFailed) return next;
    if (outcome is Transient && outcome.retryAfter != null) return this;
    return switch (next.read.outcome) {
      Transient() when next.response.status is TransportFailed => this,
      Rejected(stopsImmediately: false) when outcome is Transient => this,
      _ => next,
    };
  }
}

typedef _ProfilePayload = Result<String, RoutingProfileFailure>;
typedef _Profile = ({_ProfilePayload payload, NamingSource source});

const _profileTooLarge = Err<String, RoutingProfileFailure>(
  RoutingProfileTooLarge(),
);

typedef _SecondList = ({List<ParsedServer> servers, bool mayBeCut});

typedef _Read =
    ({
      FetchOutcome outcome,
      SubscriptionDocument? document,
      String? refusalText,
      SubscriptionMetadata metadata,
    });

extension on _Read {
  SubscriptionBody? get parsed => document?.body;

  bool get hasServers =>
      outcome is ApplyBody && (parsed?.servers.isNotEmpty ?? false);

  String? profileUrl(Subscription row) {
    if (outcome is NotModified) return row.autoroutingUrl;
    if (outcome is! ApplyBody && outcome is! ClearServers) return null;
    final carrier = metadata.routing;
    if (metadata.routingEnabled == false || carrier == null) return null;
    return switch (routingDeliveryFrom(carrier)) {
      RoutingProfileAt(:final url) => url,
      _ => null,
    };
  }

  _Read get keepingServers => switch (outcome) {
    ClearServers(:final paymentRequired) => (
      outcome: ApplyBody(paymentRequired: paymentRequired),
      document: document,
      refusalText: refusalText,
      metadata: metadata,
    ),
    Rejected() => passing,
    _ => this,
  };

  List<ParseFailure> get refused => switch ((outcome, document)) {
    (ApplyBody(paymentRequired: true), SubscriptionDocument(:final body))
        when body.servers.isEmpty =>
      const [],
    (_, SubscriptionDocument(isList: true, :final body)) => body.failures,
    _ => const [],
  };

  /// The same answer, taken for one that a later try may not repeat.
  _Read get passing => (
    outcome: const Transient(),
    document: document,
    refusalText: refusalText,
    metadata: metadata,
  );
}

class _AppliedCarrier {
  const _AppliedCarrier({
    this.autoroutingUrl,
    this.refusal,
    this.setAside = false,
  });

  /// The address the response named and the app may dial, as it was written.
  final String? autoroutingUrl;

  final RoutingLinkRefusal? refusal;

  /// Whether the store refused the write, which the next refresh tries again.
  final bool setAside;
}

_ProfilePayload? _deliveredProfile(String text) => switch (routingDeliveryFrom(
  text,
)) {
  RoutingProfileDelivered(:final json) => Ok(json),
  RoutingProfileAt() || RoutingWithdrawn() || null => null,
};
