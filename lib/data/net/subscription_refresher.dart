// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../geo/geo_group_fetcher.dart';
import '../repositories/active_connection.dart';
import '../repositories/config_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/rule_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/store_failure.dart';
import '../repositories/subscription_repository.dart';
import '../sources/link_parser.dart' show unsupportedProxySchemes;
import '../sources/parse_failure.dart';
import '../sources/payload_limit.dart';
import '../sources/provider_app_list.dart';
import '../sources/routing_delivery.dart';
import '../sources/routing_link_import.dart';
import '../sources/routing_profile.dart';
import '../sources/rule_content.dart';
import '../sources/subscription_body.dart';
import '../sources/subscription_metadata.dart';
import 'address_policy.dart';
import 'response_policy.dart';
import 'subscription_client.dart';
import 'subscription_move.dart';
import 'update_routes.dart' show ProviderOwner;

/// The success payload of a refresh. [move] is set when the response asked to
/// relocate; [retryAfter] carries a transient response's `Retry-After` so the
/// scheduler can hold this provider back until it elapses. [failure] is set
/// when the fetch did not land: what the response, or its absence, came to.
/// [refused] is each entry of the response that did not parse, with its reason,
/// and [routingRefused] is why the response's routing profile, or an app in
/// its list, was not applied.
class RefreshOutcome {
  const RefreshOutcome({
    this.move,
    this.retryAfter,
    this.failure,
    this.refused = const [],
    this.routingRefused,
  });

  final PendingMove? move;
  final Duration? retryAfter;
  final FetchFailure? failure;
  final List<ParseFailure> refused;
  final RoutingLinkRefusal? routingRefused;
}

/// Runs one subscription's refresh end to end: fetch, classify, and hand the
/// [FetchOutcome] the published contract dictates to the repositories. The
/// timing that decides retries lives in the response policy and the scheduler;
/// this only carries a result to storage.
///
/// The fallback address is read from the stored row and refreshed from a
/// response's `fallback-url` metadata, kept only when `_urlAllowed` takes it.
class SubscriptionRefresher {
  SubscriptionRefresher({
    required SubscriptionTransport transport,
    required SubscriptionRepository subscriptions,
    required ConfigRepository configs,
    required SettingsRepository settings,
    required ActiveConnection active,
    required RuleRepository rules,
    required DateTime Function() nowUtc,
    GeoGroupFetcher? geoFetcher,
    MoveOffers? moveOffers,
  }) : _geoFetcher = geoFetcher,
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
  final ActiveConnection _active;
  final RuleRepository _rules;
  final DateTime Function() _nowUtc;
  final GeoGroupFetcher? _geoFetcher;

  /// Where a response's `new-url` or `new-domain` is offered to the user.
  final MoveOffers? _moveOffers;

  /// [Ok] carries a [RefreshOutcome] — a [PendingMove] when the response asked
  /// to relocate, and a `Retry-After` when a transient response named one. A
  /// store that refuses a write comes back as an [Err] the caller can log or
  /// ignore — a refresh is a background action.
  ///
  /// [background] marks a refresh the schedule started rather than the user: the
  /// geo files it brings along wait for the network the user allows for those.
  Future<Result<RefreshOutcome, RepositoryFailure>> refresh(
    int providerId, {
    bool background = false,
  }) async {
    try {
      final row = await _subscriptions.read(providerId);
      if (row == null) return Err(ProviderMissing(providerId));

      final url = await _subscriptions.subscriptionUrl(providerId);
      final hwid = await _hwid();
      await _active.restored;

      final owner = ProviderOwner(providerId);
      var origin = Uri.parse(url);
      var response = await _transport.get(
        origin,
        owner: owner,
        etag: row.etag,
        lastModified: row.lastModified,
        hwid: hwid,
      );
      var read = await _interpret(response);

      final fallbackUrl = row.fallbackUrl;
      if (fallbackUrl != null &&
          shouldTryFallback(outcome: read.outcome, triedFallback: false)) {
        // The stored validators belong to the primary host, so the fallback is
        // fetched fresh: a 304 to headers it never set would read as an answer.
        origin = Uri.parse(fallbackUrl);
        final fallbackResponse = await _transport.get(
          origin,
          owner: owner,
          hwid: hwid,
        );
        final fallbackRead = await _interpret(fallbackResponse);
        // A fallback's `401`, `403` or `404` must not leave the subscription
        // worse than an answer the primary did give: a stub page followed by a
        // `404` stays transient. A `410` is the provider saying it is over.
        final primaryAnswered =
            read.outcome is Transient && response.status is StatusCode;
        final fallbackOutcome = fallbackRead.outcome;
        if (primaryAnswered &&
            fallbackOutcome is Rejected &&
            !fallbackOutcome.stopsImmediately) {
          origin = Uri.parse(url);
        } else {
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
      // Whether a profile waits for the tap is the stored address's word: a
      // fallback or an autorouting address is never more secure than the
      // subscription that named it.
      final applied = await _apply(
        providerId,
        row,
        response,
        read,
        source,
        waitsForTap: Uri.parse(url).scheme != 'https',
      );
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
    NamingSource source, {
    required bool waitsForTap,
  }) async {
    final now = _nowUtc();
    final outcome = read.outcome;
    final parsed = read.parsed;
    final metadata = read.metadata;

    switch (outcome) {
      case ApplyBody(:final paymentRequired):
        // The only body that parses to no servers and still applies is one whose
        // links are all unsupported; the contract keeps the previous list there.
        if (parsed!.servers.isNotEmpty) {
          final written = await _configs.refreshServers(
            providerId,
            parsed.servers,
            isConnected: _active.carries,
          );
          if (written case Err(:final failure)) return Err(failure);
        }
        return _then(
          await _applySuccess(
            providerId,
            now,
            row,
            response,
            metadata,
            source,
            waitsForTap: waitsForTap,
            paymentRequired: paymentRequired,
          ),
          (routingRefused) => RefreshOutcome(
            move: _offerMove(providerId, row, metadata, source),
            refused: parsed.failures,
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
            waitsForTap: waitsForTap,
            paymentRequired: paymentRequired,
          ),
          (routingRefused) => RefreshOutcome(
            move: _offerMove(providerId, row, metadata, source),
            refused: parsed?.failures ?? const [],
            routingRefused: routingRefused,
          ),
        );

      case NotModified():
        // The subscription is unchanged, but the rules at the address it named
        // are the provider's to change on their own: a `304` reads no headers,
        // so the address comes from the row.
        final kept = row.autoroutingUrl;
        final attached =
            kept == null
                ? null
                : await _applyProfileAt(
                  providerId,
                  kept,
                  source,
                  waitsForTap: waitsForTap,
                );

        return _then(
          await _subscriptions.touchFetched(providerId, now),
          (_) => RefreshOutcome(routingRefused: attached?.refusal),
        );

      case Transient(:final retryAfter):
        return _then(
          await _subscriptions.applyFailure(
            providerId,
            at: now,
            state: SubscriptionState.transient,
          ),
          (_) => RefreshOutcome(
            retryAfter: retryAfter,
            failure: fetchFailureOf(response.status),
            refused: read.parsed?.failures ?? const [],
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
          ),
          (_) => RefreshOutcome(failure: fetchFailureOf(response.status)),
        );
    }
  }

  Future<Result<RoutingLinkRefusal?, RepositoryFailure>> _applySuccess(
    int providerId,
    DateTime now,
    Subscription row,
    FetchResponse response,
    SubscriptionMetadata metadata,
    NamingSource source, {
    required bool waitsForTap,
    required bool paymentRequired,
  }) async {
    final applied = await _applyRoutingCarrier(
      providerId,
      metadata,
      source,
      waitsForTap: waitsForTap,
    );
    final appList = await _applyAppList(
      providerId,
      metadata,
      waitsForTap: waitsForTap,
    );
    final setAside = applied.carrier == _Carrier.setAside || appList.setAside;
    final traffic = metadata.userinfo;
    final hidden = traffic?.hidden ?? false;

    final written = await _subscriptions.applySuccess(
      providerId,
      at: now,
      etag: setAside ? row.etag : response.etag,
      lastModified: setAside ? row.lastModified : response.lastModified,
      title: metadata.title,
      supportUrl: metadata.supportUrl,
      webPageUrl: metadata.webPageUrl,
      fallbackUrl: _allowedFallback(metadata.fallbackUrl, source),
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
    );
    return switch (written) {
      Ok() => Ok(applied.refusal ?? appList.refusal),
      Err(:final failure) => Err(failure),
    };
  }

  /// What the `routing` carrier asked for is applied best-effort: it rides a
  /// body-applying response but never fails it. A carrier that is absent, a
  /// payload that is not a profile, or a store that refuses the write all leave
  /// the refresh's own result untouched. Saying nothing leaves a delivered group
  /// standing, because silence is not the same as taking it back.
  ///
  /// Taking it back empties the group: a profile carries the provider's rules,
  /// its geo sources, its DNS and its domain strategy, so a withdrawal withdraws
  /// all of them. The row itself stays, because it holds the switch the user set
  /// on it. `routing-enable` is read first, so a response spelling it both ways
  /// withdraws rather than attaches.
  ///
  /// A group the user switched off still takes a withdrawal, and nothing else.
  ///
  /// The `autorouting` address a response names comes back with the outcome, so
  /// the row keeps what the last response said: no address when it named none or
  /// withdrew its rules.
  Future<_AppliedCarrier> _applyRoutingCarrier(
    int providerId,
    SubscriptionMetadata metadata,
    NamingSource source, {
    required bool waitsForTap,
  }) async {
    if (metadata.routingEnabled == false) {
      await _rules.clearProviderGroup(providerId);
      return const _AppliedCarrier(_Carrier.read);
    }

    final carrier = metadata.routing;
    if (carrier == null) return const _AppliedCarrier(_Carrier.read);

    final delivery = routingDeliveryFrom(carrier);
    if (delivery == null) return const _AppliedCarrier(_Carrier.read);

    switch (delivery) {
      case RoutingWithdrawn():
        await _rules.clearProviderGroup(providerId);
        return const _AppliedCarrier(_Carrier.read);
      case RoutingProfileDelivered(:final json):
        if (await _switchedOff(providerId)) {
          return const _AppliedCarrier(_Carrier.setAside);
        }
        final attached = await _attachProfile(
          providerId,
          json,
          source,
          waitsForTap: waitsForTap,
        );
        return _AppliedCarrier(attached.carrier, refusal: attached.refusal);
      case RoutingProfileAt(:final url):
        final attached = await _applyProfileAt(
          providerId,
          url,
          source,
          waitsForTap: waitsForTap,
        );
        return _AppliedCarrier(
          attached.carrier,
          autoroutingUrl: _urlAllowed(url, source) ? url : null,
          refusal: attached.refusal,
        );
    }
  }

  /// The first dropped entry, and whether the list is set aside for a retry.
  Future<({RoutingLinkRefusal? refusal, bool setAside})> _applyAppList(
    int providerId,
    SubscriptionMetadata metadata, {
    required bool waitsForTap,
  }) async {
    final list = providerAppListFrom(
      mode: metadata.perAppProxyMode,
      list: metadata.perAppProxyList,
    );
    // Waits for the tap beside the profile, on the same origin rule.
    final written =
        waitsForTap
            ? await _rules.parkProviderAppList(
              providerId,
              list.apps,
              outcome: list.outcome,
            )
            : await _rules.replaceProviderAppList(
              providerId,
              list.apps,
              outcome: list.outcome,
            );
    return (
      refusal:
          list.refused.isEmpty
              ? null
              : RoutingLinkRuleRefused(list.refused.first),
      setAside: switch (written) {
        Ok(value: ProviderGroupReplacement.replaced) => false,
        Ok(value: ProviderGroupReplacement.refusedSwitchedOff) || Err() => true,
      },
    );
  }

  /// A group switched off is not dialled.
  Future<_AppliedCarrier> _applyProfileAt(
    int providerId,
    String url,
    NamingSource source, {
    required bool waitsForTap,
  }) async {
    if (await _switchedOff(providerId)) {
      return const _AppliedCarrier(_Carrier.setAside);
    }
    final fetched = await _profileAt(providerId, url, source);
    if (fetched == null) return const _AppliedCarrier(_Carrier.read);
    return _attachProfile(
      providerId,
      fetched.json,
      fetched.source,
      waitsForTap: waitsForTap,
    );
  }

  /// A store that cannot say reads as off: the carrier is best-effort, and
  /// dialling an address the user may have refused is the worse failure.
  Future<bool> _switchedOff(int providerId) async {
    try {
      return await _rules.providerGroupSwitchedOff(providerId);
    } on StoreFailure {
      return true;
    }
  }

  Future<_AppliedCarrier> _attachProfile(
    int providerId,
    String json,
    NamingSource source, {
    required bool waitsForTap,
  }) async {
    // The profile is as large as its sender cares to make it, and a header
    // carries no cap of its own.
    final read =
        await parseOnWorker(json, readProviderProfile) ??
        const Err<RuleGroupContent, RoutingProfileFailure>(
          RoutingProfileMalformed(),
        );
    switch (read) {
      case Err(:final failure):
        return _AppliedCarrier(
          _Carrier.read,
          refusal: RoutingLinkProfileRefused(failure),
        );
      case Ok(:final value):
        switch (_dialableContent(value, source)) {
          case Err(:final failure):
            return _AppliedCarrier(_Carrier.read, refusal: failure);
          case Ok(value: final content):
            final replaced = await _deliver(
              providerId,
              content,
              waitsForTap: waitsForTap,
            );
            return switch (replaced) {
              Ok(value: ProviderGroupReplacement.refusedSwitchedOff) =>
                const _AppliedCarrier(_Carrier.setAside),
              Ok(value: ProviderGroupReplacement.replaced) =>
                const _AppliedCarrier(_Carrier.read),
              Err() => const _AppliedCarrier(_Carrier.read),
            };
        }
    }
  }

  /// A profile from a subscription that is not served over https waits for the
  /// user's tap unless it is the very profile they already applied, which is
  /// applied again as an https one is. Keyed on the stored subscription address,
  /// not on the host that answered or how the profile was fetched: a fallback or
  /// an https address an http response named is still that response's word.
  Future<Result<ProviderGroupReplacement, RepositoryFailure>> _deliver(
    int providerId,
    RuleGroupContent content, {
    required bool waitsForTap,
  }) async {
    if (!waitsForTap ||
        content.digest == await _rules.appliedProfileDigest(providerId)) {
      return _rules.replaceProviderGroup(providerId, content);
    }
    return _rules.parkProviderProfile(providerId, content);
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
    final json = await parseOnWorker(response.text, _deliveredProfile);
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
  Future<_Read> _interpret(FetchResponse response) async {
    final header = parseMetadataHeaders(response.headers);
    final status = response.status;
    if (status is StatusCode && (status.value == 200 || status.value == 402)) {
      final text = response.text;
      final body = await parseOnWorker(text, parseSubscriptionBody);
      final parsed =
          body != null && !_signed(response.headers, body.metadata)
              ? withoutSignedOnlyServers(body)
              : body;
      if (parsed == null) {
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
          metadata: mergeMetadata(header, SubscriptionMetadata.empty),
        );
      }
      return (
        outcome: outcomeFor(
          status: status,
          body: _classify(
            parsed,
            signed: _signed(response.headers, parsed.metadata),
          ),
          retryAfter: response.retryAfter,
        ),
        parsed: parsed,
        metadata: mergeMetadata(header, parsed.metadata),
      );
    }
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
      metadata: mergeMetadata(header, SubscriptionMetadata.empty),
    );
  }
}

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
/// anything [signed], lines with no scheme or only an unsupported one leave the
/// list standing, and malformed links clear it.
ResponseBody _classify(SubscriptionBody parsed, {required bool signed}) {
  if (parsed.servers.isNotEmpty) return ResponseBody.servers;
  if (parsed.failures.isEmpty) {
    return signed ? ResponseBody.metadataOnly : ResponseBody.unsignedEmpty;
  }

  // A link of a proxy scheme this app does not speak is a provider's own line.
  // A line of any other scheme, or of none, is a page, not a link.
  final namesUnsupportedLink = parsed.failures.any(
    (failure) =>
        failure is UnsupportedScheme &&
        unsupportedProxySchemes.contains(failure.scheme),
  );
  if (!signed && !namesUnsupportedLink) return ResponseBody.unsignedUnreadable;

  return parsed.failures.every((failure) => failure is UnsupportedScheme)
      ? ResponseBody.unsupportedOnly
      : ResponseBody.empty;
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

typedef _Read =
    ({
      FetchOutcome outcome,
      SubscriptionBody? parsed,
      SubscriptionMetadata metadata,
    });

/// A carrier set aside for the user's switch keeps the response's validators
/// out of the store: once the group is back on, a `304` to them would answer for
/// a carrier this refresh never applied.
enum _Carrier { read, setAside }

class _AppliedCarrier {
  const _AppliedCarrier(this.carrier, {this.autoroutingUrl, this.refusal});

  final _Carrier carrier;

  /// The address the response named and the app may dial, as it was written.
  final String? autoroutingUrl;

  final RoutingLinkRefusal? refusal;
}

String? _deliveredProfile(String text) => switch (routingDeliveryFrom(text)) {
  RoutingProfileDelivered(:final json) => json,
  RoutingProfileAt() || RoutingWithdrawn() || null => null,
};
