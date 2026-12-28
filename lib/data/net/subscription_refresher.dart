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
import 'subscription_client.dart';
import 'subscription_move.dart';
import 'update_routes.dart' show ProviderOwner;

/// The success payload of a refresh. [move] is set when the response asked to
/// relocate; [retryAfter] carries a transient response's `Retry-After`, and
/// [held] is what still holds the provider's next try back after this one. [failure] is set
/// when the fetch did not land: what the response, or its absence, came to.
/// [noServers] is set when the answer, or its absence, brought no servers,
/// whether or not the ones from before still stand: why, as kept with the
/// subscription. [refused] holds unreadable entries with their reasons. A 402
/// without servers carries the plan's status alone. [routingRefused] is why
/// the response's routing profile, or an app in its list, was not applied.
/// [wasCutOff] says that no answer came and the
/// Windows kill switch let nothing out for a part of the try.
class RefreshOutcome {
  const RefreshOutcome({
    this.move,
    this.retryAfter,
    this.held,
    this.failure,
    this.createdRefusalNotice = false,
    this.noServers,
    this.refused = const [],
    this.routingRefused,
    this.wasCutOff = false,
  });

  final PendingMove? move;
  final Duration? retryAfter;
  final RetryHold? held;
  final FetchFailure? failure;
  final bool createdRefusalNotice;
  final NoServers? noServers;
  final List<ParseFailure> refused;
  final RoutingLinkRefusal? routingRefused;
  final bool wasCutOff;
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
    MoveOffers? moveOffers,
    bool recordsNoAnswer = true,
    Future<bool> Function() isOffline = _neverOffline,
    int? Function() trafficSpell = _oneSpell,
  }) : _isOffline = isOffline,
       _trafficSpell = trafficSpell,
       _recordsNoAnswer = recordsNoAnswer,
       _geoFetcher = geoFetcher,
       _moveOffers = moveOffers,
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

  /// Where a response's `new-url` or `new-domain` is offered to the user.
  final MoveOffers? _moveOffers;

  /// Whether the system says that the device has no network at all.
  final Future<bool> Function() _isOffline;

  /// The stretch of time, by number, for which the Windows kill switch has let
  /// downloads out without a break; null while it does not.
  final int? Function() _trafficSpell;

  static int? _oneSpell() => 0;

  /// Whether the Windows kill switch lets downloads out now.
  bool get isLetOut => _trafficSpell() != null;

  /// [Ok] carries a [RefreshOutcome] — a [PendingMove] when the response asked
  /// to relocate, and a `Retry-After` when a transient response named one. A
  /// store that refuses a write comes back as an [Err] the caller can log or
  /// ignore — a refresh is a background action.
  ///
  /// [background] marks a refresh the schedule started rather than the user: the
  /// geo files it brings along wait for the network the user allows for those.
  /// [scheduledTries] is how many tries in a row the schedule will have made
  /// with this one, which sets when a subscription with no servers is next tried.
  /// [held] is the `Retry-After` still standing from an earlier answer: an answer
  /// replaces it, and a try that got none leaves it.
  ///
  /// With [letThrough] the subscription's own address is asked past the kill
  /// switch and nothing else is: no fallback, no routing profile, no geo file.
  /// The rules its answer brought wait, so a landed one leaves no validators and
  /// no time of a fetch, and the next refresh is due at once and answered in full.
  Future<Result<RefreshOutcome, RepositoryFailure>> refresh(
    int providerId, {
    bool background = false,
    int scheduledTries = 0,
    RetryHold? held,
    FetchLeave? letThrough,
  }) async {
    final isLetThrough = letThrough != null;
    final startedIn = _trafficSpell();
    try {
      final row = await _subscriptions.read(providerId);
      if (row == null) return Err(ProviderMissing(providerId));

      final url = await _subscriptions.subscriptionUrl(providerId);
      final empty = (await _subscriptions.withoutServers()).any(
        (subscription) => subscription.providerId == providerId,
      );
      final hwid = await _hwid();
      await _active.restored;

      final owner = ProviderOwner(providerId);
      var origin = Uri.parse(url);
      final fallbackUrl = row.fallbackUrl;
      var fromFallback = false;
      var asking = Stopwatch()..start();
      var response = await _transport.get(
        origin,
        owner: owner,
        sharesTime: fallbackUrl != null,
        // A `304` says that the list stands, which is no answer to a
        // subscription that holds none.
        etag: empty || isLetThrough ? null : row.etag,
        lastModified: empty || isLetThrough ? null : row.lastModified,
        hwid: hwid,
        letThrough: letThrough,
      );
      if (letThrough?.end != null) {
        return Ok(
          RefreshOutcome(held: held, failure: fetchFailureOf(response.status)),
        );
      }
      var read = await _interpret(response, origin);

      if (isLetThrough) {
        // Nothing is over while the provider's second address is unheard.
        if (read.outcome case Rejected(
          stopsImmediately: true,
        ) when fallbackUrl != null) {
          read = read.passing;
        }
      } else if (fallbackUrl != null &&
          shouldTryFallback(outcome: read.outcome, triedFallback: false)) {
        // The stored validators belong to the primary host, so the fallback is
        // fetched fresh: a 304 to headers it never set would read as an answer.
        origin = Uri.parse(fallbackUrl);
        asking = Stopwatch()..start();
        final fallbackResponse = await _transport.get(
          origin,
          owner: owner,
          sharesTime: true,
          hwid: hwid,
        );
        final fallbackRead = await _interpret(fallbackResponse, origin);
        if (_primaryStands(
          response,
          read.outcome,
          fallbackResponse,
          fallbackRead.outcome,
        )) {
          origin = Uri.parse(url);
          // Nothing is over while the provider's second address is unheard.
          if (read.outcome case Rejected(stopsImmediately: true)) {
            read = read.passing;
          }
        } else {
          fromFallback = true;
          response = fallbackResponse;
          read = fallbackRead;
        }
      }

      // The host that answered, not the primary: what a response may name is
      // measured against where it came from, and the two differ on a fallback.
      // The hops the answer took count too, so a local host that redirects out
      // does not lend the host it lands on its own freedom.
      final source = NamingSource(
        origin,
        everyHopOnUsersNetwork: response.everyHopOnUsersNetwork,
        anyHopHttps: response.anyHopHttps,
      );
      final secondList =
          isLetThrough || !await _missesServers(providerId, response, read)
              ? null
              : await _listAgain(
                () => _transport.get(
                  origin,
                  owner: owner,
                  sharesTime: fallbackUrl != null,
                  spent: asking.elapsed,
                  hwid: hwid,
                ),
                origin,
              );
      final now = _nowUtc();
      final heldNext = _holdAfter(response, read.outcome, held, now);
      final applied = await _apply(
        providerId,
        row,
        response,
        read,
        secondList,
        source,
        now,
        heldNext,
        await _noServersFor(
          row,
          response,
          read,
          now,
          empty: empty,
          scheduledTries: scheduledTries,
          heldUntil: heldNext?.until,
          isLetThrough: isLetThrough,
        ),
        isLetThrough: isLetThrough,
        fromFallback: fromFallback,
        wasCutOff:
            !isLetThrough &&
            response.status is TransportFailed &&
            (startedIn == null || startedIn != _trafficSpell()),
        owesRules: !empty && row.lastFetchAt == null,
      );
      if (isLetThrough) return applied;
      // Whatever the response, the group's files are revalidated on this
      // refresh's cadence, off the refresh; a group switched off fetches nothing.
      _geoFetcher?.scheduleProvider(
        providerId,
        background: background,
        allowed: (url) => _urlAllowed(url, source),
      );
      return applied;
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    }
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
    final response = await ask();
    final read = await _interpret(response, origin);
    final servers = read.parsed?.servers ?? const [];
    return read.outcome is ApplyBody && servers.isNotEmpty
        ? (servers: servers, mayBeCut: response.mayBeCut)
        : null;
  }

  /// Whether the answer of a primary that failed counts rather than the one of
  /// a [fallback] that failed as well. An answer goes before none, and one that
  /// asked to wait before another failure. A fallback's `401`, `403` or `404`
  /// must not leave the subscription worse than the primary did: a stub page
  /// followed by a `404` stays transient. A `410` is the provider saying it is
  /// over.
  static bool _primaryStands(
    FetchResponse primary,
    FetchOutcome primaryOutcome,
    FetchResponse fallback,
    FetchOutcome fallbackOutcome,
  ) =>
      primary.status is StatusCode &&
      switch (fallbackOutcome) {
        Transient() =>
          fallback.status is TransportFailed ||
              (primaryOutcome is Transient &&
                  primaryOutcome.retryAfter != null),
        Rejected(:final stopsImmediately) =>
          !stopsImmediately && primaryOutcome is Transient,
        ApplyBody() || ClearServers() || NotModified() => false,
      };

  static RetryHold? _holdAfter(
    FetchResponse response,
    FetchOutcome outcome,
    RetryHold? held,
    DateTime now,
  ) => switch ((response.status, outcome)) {
    (TransportFailed(), _) => held,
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
    if ((outcome is NotModified && !empty) ||
        (outcome is ApplyBody && read.parsed!.servers.isNotEmpty)) {
      return null;
    }
    final offline = response.status is TransportFailed && await _isOffline();
    final why = noServersIn(
      status: response.status,
      offline: offline,
      headers: response.headers,
      metadata: read.metadata,
      now: now,
      body: read.parsed,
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

  /// A response that carries no move withdraws one still waiting; a `304` reads
  /// no headers, so it neither offers nor withdraws.
  PendingMove? _offerMove(
    int providerId,
    Subscription row,
    SubscriptionMetadata metadata,
    NamingSource source,
  ) {
    final move = _moveFrom(metadata);
    _moveOffers?.consider(providerId, row.url, move, source);
    return move;
  }

  Future<Result<RefreshOutcome, RepositoryFailure>> _apply(
    int providerId,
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
    required bool owesRules,
  }) async {
    final outcome = read.outcome;
    final parsed = read.parsed;
    final metadata = read.metadata;

    switch (outcome) {
      case ApplyBody(:final paymentRequired):
        // A body that parses to no servers and still applies is one the app
        // cannot read or one that may be cut; the previous list stands there.
        if (parsed!.servers.isNotEmpty) {
          final written = await _configs.refreshServers(
            providerId,
            parsed.servers,
            isConnected: _active.carries,
            mayBeCut: response.mayBeCut,
          );
          if (written case Err(:final failure)) return Err(failure);
          if (secondList != null) {
            final confirmed = await _configs.refreshServers(
              providerId,
              secondList.servers,
              isConnected: _active.carries,
              mayBeCut: secondList.mayBeCut,
              askedBefore: parsed.servers,
            );
            if (confirmed case Err(:final failure)) return Err(failure);
          }
        }
        return _then(
          await _applySuccess(
            providerId,
            now,
            row,
            response,
            metadata,
            source,
            fromFallback: fromFallback,
            listUpdated: parsed.servers.isNotEmpty,
            paymentRequired: paymentRequired,
            noServers: noServers,
            isLetThrough: isLetThrough,
          ),
          (routingRefused) => RefreshOutcome(
            move: _offerMove(providerId, row, metadata, source),
            noServers: noServers,
            refused:
                paymentRequired && parsed.servers.isEmpty
                    ? const []
                    : parsed.failures,
            routingRefused: routingRefused,
          ),
        );

      case ClearServers(:final paymentRequired):
        final cleared = await _configs.clearServers(
          providerId,
          isConnected: _active.carries,
        );
        if (cleared case Err(:final failure)) return Err(failure);

        return _then(
          await _applySuccess(
            providerId,
            now,
            row,
            response,
            metadata,
            source,
            fromFallback: fromFallback,
            listUpdated: true,
            paymentRequired: paymentRequired,
            noServers: noServers,
            isLetThrough: isLetThrough,
          ),
          (routingRefused) => RefreshOutcome(
            move: _offerMove(providerId, row, metadata, source),
            noServers: noServers,
            refused: paymentRequired ? const [] : parsed?.failures ?? const [],
            routingRefused: routingRefused,
          ),
        );

      case NotModified():
        // The subscription is unchanged, but the rules at the address it named
        // are the provider's to change on their own: a `304` reads no headers,
        // so the address comes from the row.
        final kept = isLetThrough ? null : row.autoroutingUrl;
        final attached =
            kept == null
                ? null
                : await _applyProfileAt(providerId, kept, source);

        return _then(
          await _subscriptions.touchFetched(
            providerId,
            now,
            noServers: noServers,
            dueAgain: isLetThrough,
          ),
          (_) => RefreshOutcome(
            noServers: noServers,
            routingRefused: attached?.refusal,
          ),
        );

      case Transient(:final retryAfter):
        if (!_recordsNoAnswer && response.status is TransportFailed) {
          return Ok(
            RefreshOutcome(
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
            state: SubscriptionState.transient,
            // Rules a let-through answer left are still owed.
            dueAgain: owesRules,
            countsAsFetch: !wasCutOff,
            statusCode: _statusOf(response),
            responseText: read.refusalText,
            supportUrl: metadata.supportUrl,
            webPageUrl: metadata.webPageUrl,
            noServers: noServers,
          ),
          (createdRefusalNotice) => RefreshOutcome(
            createdRefusalNotice: createdRefusalNotice,
            retryAfter: retryAfter,
            held: held,
            failure: fetchFailureOf(response.status),
            noServers: noServers,
            refused: read.parsed?.failures ?? const [],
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
            noServers: noServers,
          ),
          (createdRefusalNotice) => RefreshOutcome(
            createdRefusalNotice: createdRefusalNotice,
            failure: fetchFailureOf(response.status),
            noServers: noServers,
          ),
        );
    }
  }

  int? _statusOf(FetchResponse response) => switch (response.status) {
    StatusCode(:final value) => value,
    TransportFailed() => null,
  };

  Future<Result<RoutingLinkRefusal?, RepositoryFailure>> _applySuccess(
    int providerId,
    DateTime now,
    Subscription row,
    FetchResponse response,
    SubscriptionMetadata metadata,
    NamingSource source, {
    required bool fromFallback,
    required bool listUpdated,
    required bool paymentRequired,
    required NoServers? noServers,
    required bool isLetThrough,
  }) async {
    final applied =
        isLetThrough
            ? _AppliedCarrier(autoroutingUrl: row.autoroutingUrl)
            : await _applyRoutingCarrier(providerId, metadata, source);
    final appList = await _applyAppList(providerId, metadata);
    final setAside = applied.setAside || appList.setAside;
    final traffic = metadata.userinfo;
    final hidden = traffic?.hidden ?? false;

    // Validators of an answer with no servers would bring a `304`, which says
    // nothing of why there were none, and those of an answer that was let
    // through one that leaves its rules unread. Those of a cut list would keep
    // the rest of it away for good.
    final direct = !fromFallback && !response.redirected;
    final forgetsValidators =
        !direct || noServers != null || isLetThrough || response.mayBeCut;
    final written = await _subscriptions.applySuccess(
      providerId,
      at: now,
      listUpdated: listUpdated,
      etag:
          direct && setAside
              ? row.etag
              : (forgetsValidators ? null : response.etag),
      lastModified:
          direct && setAside
              ? row.lastModified
              : (forgetsValidators ? null : response.lastModified),
      title: metadata.title,
      supportUrl: metadata.supportUrl,
      webPageUrl: metadata.webPageUrl,
      fallbackUrl:
          fromFallback
              ? row.fallbackUrl
              : _allowedFallback(metadata.fallbackUrl, source),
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
      refillAt: metadata.refillAt,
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
        return _attachProfile(providerId, json, source);
      case RoutingProfileAt(:final url):
        final attached = await _applyProfileAt(providerId, url, source);
        return _AppliedCarrier(
          autoroutingUrl: _urlAllowed(url, source) ? url : null,
          refusal: attached.refusal,
          setAside: attached.setAside,
        );
    }
  }

  Future<_AppliedCarrier> _withdrawProfile(int providerId) async {
    final written = await _rules.clearProviderGroup(providerId);
    return _AppliedCarrier(setAside: written is Err);
  }

  /// The first dropped entry, and whether the list is set aside for a retry.
  Future<({RoutingLinkRefusal? refusal, bool setAside})> _applyAppList(
    int providerId,
    SubscriptionMetadata metadata,
  ) async {
    final list = providerAppListFrom(
      mode: metadata.perAppProxyMode,
      list: metadata.perAppProxyList,
    );
    final written = await _rules.replaceProviderAppList(
      providerId,
      list.apps,
      outcome: list.outcome,
    );
    return (
      refusal:
          list.refused.isEmpty
              ? null
              : RoutingLinkRuleRefused(list.refused.first),
      setAside: written is Err,
    );
  }

  Future<_AppliedCarrier> _applyProfileAt(
    int providerId,
    String url,
    NamingSource source,
  ) async {
    final fetched = await _profileAt(providerId, url, source);
    if (fetched == null) return const _AppliedCarrier();
    return _attachProfile(providerId, fetched.json, fetched.source);
  }

  Future<_AppliedCarrier> _attachProfile(
    int providerId,
    String json,
    NamingSource source,
  ) async {
    // The profile is as large as its sender cares to make it, and a header
    // carries no cap of its own.
    final read =
        await parseOnWorker(json, readProviderProfile) ??
        const Err<RuleGroupContent, RoutingProfileFailure>(
          RoutingProfileMalformed(),
        );
    switch (read) {
      case Err(:final failure):
        return _AppliedCarrier(refusal: RoutingLinkProfileRefused(failure));
      case Ok(:final value):
        switch (_dialableContent(value, source)) {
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
  Future<({String json, NamingSource source})?> _profileAt(
    int providerId,
    String url,
    NamingSource source,
  ) async {
    if (!isFetchableUrl(url) || !_urlAllowed(url, source)) return null;

    final response = await _transport.get(
      Uri.parse(url),
      owner: ProviderOwner(providerId),
    );
    final status = response.status;
    if (status is! StatusCode || status.value != 200) return null;

    // Read on a worker for the reason the subscription body is: it arrives under
    // the same 8 MB ceiling, and this runs on a sweep the user did not ask for.
    final json = await parseBytesOnWorker(
      response.body,
      _deliveredProfile,
      allowMalformed: true,
    );
    if (json == null) return null;
    return (
      json: json,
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
  Future<_Read> _interpret(FetchResponse response, Uri origin) async {
    final header = parseMetadataHeaders(response.headers);
    final status = response.status;
    if (status is StatusCode && (status.value == 200 || status.value == 402)) {
      final answer = await parseBytesOnWorker(
        response.body,
        _bodyReaderFor(
          response.headers,
          now: _nowUtc(),
          paymentRequired: status.value == 402,
        ),
        allowMalformed: true,
      );
      if (answer == null) {
        // Whatever the worker could not finish — a body the parsers choke on, an
        // isolate that would not spawn — reads as a response that did not
        // arrive. Letting it throw would leave this refresh's only handler, for
        // store failures, to miss it and abandon the rest of the sweep.
        return (
          outcome: outcomeFor(
            status: const TransportFailed(TransportFailure.unreachable),
            body: ResponseBody.empty,
            retryAfter: response.retryAfter,
          ),
          parsed: null,
          refusalText: null,
          metadata: mergeMetadata(header, SubscriptionMetadata.empty),
        );
      }
      final parsed = answer.body;
      final outcome = outcomeFor(
        status: status,
        body: _classify(
          parsed,
          signed: _signed(response.headers, parsed.metadata),
          // No hop of an `https` address goes over anything else.
          secure: origin.isScheme('https'),
        ),
        retryAfter: response.retryAfter,
      );
      return (
        outcome: switch (outcome) {
          // The servers may have been in the part that did not come.
          ClearServers(:final paymentRequired) when response.mayBeCut =>
            ApplyBody(paymentRequired: paymentRequired),
          _ => outcome,
        },
        parsed: parsed,
        refusalText: answer.words,
        metadata: mergeMetadata(header, parsed.metadata),
      );
    }
    final refusal = await _refusal(response);
    return (
      outcome: outcomeFor(
        status: status,
        body:
            _signed(response.headers, SubscriptionMetadata.empty)
                ? ResponseBody.empty
                : ResponseBody.unsignedEmpty,
        retryAfter: response.retryAfter,
      ),
      parsed: null,
      refusalText: refusal,
      metadata: mergeMetadata(header, SubscriptionMetadata.empty),
    );
  }

  Future<String?> _refusal(FetchResponse response) async {
    final status = _statusOf(response);
    if (status == null ||
        status < 400 ||
        response.body.isEmpty ||
        _isMarkup(response.headers)) {
      return null;
    }
    return parseBytesOnWorker<String?>(
      response.body,
      refusalWords,
      allowMalformed: true,
    );
  }
}

bool _isMarkup(Map<String, String> headers) => switch (headers['content-type']
    ?.split(';')
    .first
    .trim()
    .toLowerCase()) {
  'text/html' || 'application/xhtml+xml' => true,
  _ => false,
};

Future<bool> _neverOffline() async => false;

/// Reads a body that came with [headers]. Top-level, so the function sent to the
/// worker holds the headers alone and not the refresher. `words` is what a
/// [paymentRequired] answer says in place of a list.
({SubscriptionBody body, String? words}) Function(String) _bodyReaderFor(
  Map<String, String> headers, {
  required DateTime now,
  required bool paymentRequired,
}) => (text) {
  final read = parseSubscriptionBody(
    text,
    headers: parseMetadataHeaders(headers),
    now: now,
  );
  final body =
      _signed(headers, read.metadata) ? read : withoutSignedOnlyServers(read);
  // A list's own lines are links that carry keys, and never words.
  final isText =
      paymentRequired &&
      !_isMarkup(headers) &&
      body.servers.isEmpty &&
      body.placeholders.isEmpty &&
      body.metadata == SubscriptionMetadata.empty &&
      unreadServerKinds(body).isEmpty;
  return (body: body, words: isText ? refusalWords(text) : null);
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

PendingMove? _moveFrom(SubscriptionMetadata metadata) =>
    metadata.newUrl == null && metadata.newDomain == null
        ? null
        : PendingMove(newUrl: metadata.newUrl, newDomain: metadata.newDomain);

Result<RefreshOutcome, RepositoryFailure> _then<T>(
  Result<T, RepositoryFailure> written,
  RefreshOutcome Function(T value) outcome,
) => switch (written) {
  Ok(:final value) => Ok(outcome(value)),
  Err(:final failure) => Err(failure),
};

typedef _SecondList = ({List<ParsedServer> servers, bool mayBeCut});

typedef _Read =
    ({
      FetchOutcome outcome,
      SubscriptionBody? parsed,

      String? refusalText,
      SubscriptionMetadata metadata,
    });

extension on _Read {
  /// The same answer, taken for one that a later try may not repeat.
  _Read get passing => (
    outcome: const Transient(),
    parsed: parsed,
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

String? _deliveredProfile(String text) => switch (routingDeliveryFrom(text)) {
  RoutingProfileDelivered(:final json) => json,
  RoutingProfileAt() || RoutingWithdrawn() || null => null,
};
