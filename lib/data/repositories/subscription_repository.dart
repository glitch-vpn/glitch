// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../net/address_policy.dart';
import '../net/subscription_move.dart';
import 'repository_failure.dart';
import 'store_failure.dart';

/// A projection rather than the row: `Subscription`'s generated `toString`
/// spells the url, which is what authorises the fetch, and a widget that logs
/// what it was handed would carry it out of the app.
class SubscriptionWithProvider {
  const SubscriptionWithProvider({
    required this.providerId,
    required this.providerName,
    required this.state,
    required this.hideTraffic,
    required this.insecure,
    required this.subscriptionScheme,
    required this.subscriptionHost,
    this.subscriptionPort,
    required this.announceEnabled,
    this.announce,
    this.announceReceivedAt,
    this.announceReading = AnnouncementReading.unread,
    this.lastSuccessAt,
    this.updateIntervalHours,
    this.refreshInterval = RefreshInterval.auto,
    this.autoroutingUrl,
    this.supportUrl,
    this.webPageUrl,
    this.trafficUp,
    this.trafficDown,
    this.trafficTotal,
    this.expiresAt,
    this.refillAt,
  });

  final int providerId;
  final String providerName;
  final SubscriptionState state;
  final bool hideTraffic;

  /// True when the subscription is fetched over plain `http`. The URL itself is
  /// a credential and stays out of the projection; only this fact leaves it.
  final bool insecure;

  /// The scheme, host and port of the subscription address, which name no
  /// token; the scheme and host are what a link in [announce] is judged
  /// against.
  final String subscriptionScheme;
  final String subscriptionHost;
  final int? subscriptionPort;

  /// The provider's announcement as the last response carried it, plain text.
  final String? announce;
  final bool announceEnabled;

  /// When [announce] first arrived, and what the user has done with it.
  final DateTime? announceReceivedAt;
  final AnnouncementReading announceReading;

  /// Whether the notification centre lists this provider: it has a text, the
  /// user has not switched it off and has not removed its card.
  bool get announcementShown =>
      announce != null &&
      announceEnabled &&
      announceReading != AnnouncementReading.dismissed;
  final DateTime? lastSuccessAt;
  final int? updateIntervalHours;

  final RefreshInterval refreshInterval;

  /// The routing profile address the last response named, kept to be shown.
  final String? autoroutingUrl;
  final String? supportUrl;
  final String? webPageUrl;
  final int? trafficUp;
  final int? trafficDown;
  final int? trafficTotal;
  final DateTime? expiresAt;
  final DateTime? refillAt;

  /// Whether a link inside [announce] is opened rather than shown as text.
  bool announceLinkOpens(String link) => announceLinkIsLive(
    link,
    subscriptionScheme: subscriptionScheme,
    subscriptionHost: subscriptionHost,
    supportUrl: supportUrl,
    webPageUrl: webPageUrl,
  );
}

class SubscriptionRepository {
  SubscriptionRepository(this._db);

  final AppDatabase _db;

  Stream<List<SubscriptionWithProvider>> watchAll() =>
      _joined().watch().map(_rows).reportingReadFailures();

  Future<Subscription?> read(int providerId) =>
      guardedRead(() => _find(providerId));

  /// What the fetcher dials. Kept off [watchAll] and asked for one group at a
  /// time, so the address reaches nothing that only means to draw a card.
  Future<String> subscriptionUrl(int providerId) =>
      guardedRead(() async => (await _find(providerId))!.url);

  /// The group is named after the host until a fetch carries a title, so the
  /// card has something to show before the first response arrives.
  Future<Result<Subscription, RepositoryFailure>> createSubscription(
    String url,
  ) async {
    final address = url.trim();
    final host = Uri.tryParse(address)?.host ?? '';
    if (host.isEmpty) return const Err(SubscriptionUrlInvalid());
    if (!isFetchableUrl(address)) return const Err(UrlSchemeUnsupported());

    return guardedWrite(
      () => _db.transaction<Result<Subscription, RepositoryFailure>>(() async {
        final providerId = await _db
            .into(_db.providers)
            .insert(
              ProvidersCompanion.insert(
                name: host,
                kind: ProviderKind.subscription,
              ),
            );

        return Ok(
          await _db
              .into(_db.subscriptions)
              .insertReturning(
                SubscriptionsCompanion.insert(
                  providerId: Value(providerId),
                  url: address,
                ),
              ),
        );
      }),
    );
  }

  /// Every optional is written as it arrives: a header that stopped coming
  /// un-sets what it used to carry, because the row states what the last fetch
  /// said rather than everything ever said.
  ///
  /// The three fields the response controls are taken as far as they can be
  /// rather than refused: a title longer than `providers.name` takes, or a
  /// support address the app would not open, would otherwise fail the whole
  /// refresh over a field the design draws as optional.
  Future<Result<void, RepositoryFailure>> applySuccess(
    int providerId, {
    required DateTime at,
    String? etag,
    String? lastModified,
    String? title,
    String? supportUrl,
    String? webPageUrl,
    String? fallbackUrl,
    String? autoroutingUrl,
    int? updateIntervalHours,
    int? trafficUp,
    int? trafficDown,
    int? trafficTotal,
    DateTime? expiresAt,
    DateTime? refillAt,
    bool hideTraffic = false,
    String? announce,
    bool paymentRequired = false,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final existing = await _find(providerId);
      if (existing == null) return Err(ProviderMissing(providerId));

      // The same text again is the same announcement: it keeps its time and
      // what the user did with it. A different one starts unread.
      final sameAnnouncement =
          announce != null && announce == existing.announce;

      await _update(
        providerId,
        SubscriptionsCompanion(
          state: Value(
            paymentRequired
                ? SubscriptionState.paymentRequired
                : SubscriptionState.ok,
          ),
          lastFetchAt: Value(at),
          lastSuccessAt: Value(at),
          etag: Value(etag),
          lastModified: Value(lastModified),
          updateIntervalHours: Value(updateIntervalHours),
          supportUrl: Value(_openableUrl(supportUrl)),
          webPageUrl: Value(_openableUrl(webPageUrl)),
          // A fallback that authorises a fetch has to clear the same http(s)
          // bar the primary URL does; a bad one is dropped, not a refresh
          // failure, because the fallback is optional.
          fallbackUrl: Value(
            fallbackUrl != null && isFetchableUrl(fallbackUrl)
                ? fallbackUrl.trim()
                : null,
          ),
          autoroutingUrl: Value(
            autoroutingUrl != null && isFetchableUrl(autoroutingUrl)
                ? autoroutingUrl.trim()
                : null,
          ),
          trafficUp: Value(trafficUp),
          trafficDown: Value(trafficDown),
          trafficTotal: Value(trafficTotal),
          expiresAt: Value(expiresAt),
          refillAt: Value(refillAt),
          hideTraffic: Value(hideTraffic),
          announce: Value(announce),
          announceReceivedAt: Value(
            announce == null
                ? null
                : sameAnnouncement
                ? existing.announceReceivedAt ?? at
                : at,
          ),
          announceReading: Value(
            sameAnnouncement
                ? existing.announceReading
                : AnnouncementReading.unread,
          ),
        ),
      );

      final name =
          title == null
              ? null
              : clampedForDisplay(title, maximum: Providers.nameLimit);
      if (name != null && name.isNotEmpty) {
        await (_db.update(_db.providers)..where(
          (p) => p.id.equals(providerId),
        )).write(ProvidersCompanion(name: Value(name)));
      }

      return const Ok(null);
    }),
  );

  Future<Result<void, RepositoryFailure>> applyFailure(
    int providerId, {
    required DateTime at,
    required SubscriptionState state,
  }) {
    assert(state != SubscriptionState.ok, 'a failed fetch is not an ok state');

    return guardedWrite(
      () => _db.transaction<Result<void, RepositoryFailure>>(() async {
        final row = await _find(providerId);
        if (row == null) return Err(ProviderMissing(providerId));

        await _update(
          providerId,
          SubscriptionsCompanion(state: Value(state), lastFetchAt: Value(at)),
        );
        return const Ok(null);
      }),
    );
  }

  /// A `304 Not Modified`: the list stands and only the "updated" time moves.
  /// It cannot go through [applySuccess], which writes every metadata field as
  /// it arrives and would wipe the title and URLs a 304 carries none of.
  Future<Result<void, RepositoryFailure>> touchFetched(
    int providerId,
    DateTime at,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      if (await _find(providerId) == null) {
        return Err(ProviderMissing(providerId));
      }

      await _update(
        providerId,
        SubscriptionsCompanion(
          state: const Value(SubscriptionState.ok),
          lastFetchAt: Value(at),
          lastSuccessAt: Value(at),
        ),
      );
      return const Ok(null);
    }),
  );

  Future<Result<void, RepositoryFailure>> setAnnounceEnabled(
    int providerId, {
    required bool enabled,
  }) => guardedWrite(() async {
    if (await _find(providerId) == null) {
      return Err(ProviderMissing(providerId));
    }

    await _update(
      providerId,
      SubscriptionsCompanion(announceEnabled: Value(enabled)),
    );
    return const Ok(null);
  });

  /// Marks the announcements the centre showed as read.
  Future<Result<void, RepositoryFailure>> markAnnouncementsRead(
    Iterable<int> providerIds,
  ) => guardedWrite(() async {
    await (_db.update(_db.subscriptions)..where(
      (s) =>
          s.providerId.isIn(providerIds) &
          s.announceReading.equals(AnnouncementReading.unread.name),
    )).write(
      const SubscriptionsCompanion(
        announceReading: Value(AnnouncementReading.read),
      ),
    );
    return const Ok(null);
  });

  /// Removes the announcement's card until a different text arrives.
  Future<Result<void, RepositoryFailure>> dismissAnnouncement(int providerId) =>
      guardedWrite(() async {
        if (await _find(providerId) == null) {
          return Err(ProviderMissing(providerId));
        }

        await _update(
          providerId,
          const SubscriptionsCompanion(
            announceReading: Value(AnnouncementReading.dismissed),
          ),
        );
        return const Ok(null);
      });

  Future<Result<void, RepositoryFailure>> setRefreshInterval(
    int providerId,
    RefreshInterval interval,
  ) => guardedWrite(() async {
    if (await _find(providerId) == null) {
      return Err(ProviderMissing(providerId));
    }

    await _update(
      providerId,
      SubscriptionsCompanion(refreshIntervalHours: Value(interval.hours)),
    );
    return const Ok(null);
  });

  /// Stores the address [proposal] names, judged again against the address
  /// stored now and whether the fetch that named it stayed on the user's
  /// network: a target that is not to be offered, or a refused one, changes
  /// nothing. The validators, the fallback address and the routing profile
  /// address were named by the address being replaced, so they go with it and
  /// the next fetch is a full one; everything else about the subscription
  /// stays.
  Future<Result<void, RepositoryFailure>> applyMove(
    int providerId,
    MoveProposal proposal,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final row = await _find(providerId);
      if (row == null) return Err(ProviderMissing(providerId));

      final stored = Uri.tryParse(row.url);
      final judged =
          stored == null
              ? null
              : judgeMove(
                storedUrl: row.url,
                move: PendingMove(newUrl: proposal.target),
                source: NamingSource(
                  stored,
                  everyHopOnUsersNetwork: proposal.everyHopOnUsersNetwork,
                  anyHopHttps: false,
                ),
              );
      if (judged == null || judged.refused) {
        return const Err(SubscriptionUrlInvalid());
      }

      await _update(
        providerId,
        SubscriptionsCompanion(
          url: Value(judged.target),
          etag: const Value(null),
          lastModified: const Value(null),
          fallbackUrl: const Value(null),
          autoroutingUrl: const Value(null),
        ),
      );
      return const Ok(null);
    }),
  );

  JoinedSelectStatement<HasResultSet, dynamic> _joined() =>
      _db.select(_db.subscriptions).join([
        innerJoin(
          _db.providers,
          _db.providers.id.equalsExp(_db.subscriptions.providerId),
        ),
      ])..orderBy([
        OrderingTerm.desc(_db.providers.pinned),
        OrderingTerm.asc(_db.providers.sortIndex),
        OrderingTerm.asc(_db.providers.id),
      ]);

  List<SubscriptionWithProvider> _rows(List<TypedResult> rows) => [
    for (final row in rows) _projected(row),
  ];

  SubscriptionWithProvider _projected(TypedResult joined) {
    final row = joined.readTable(_db.subscriptions);
    final address = Uri.tryParse(row.url);
    return SubscriptionWithProvider(
      providerId: row.providerId,
      providerName: joined.readTable(_db.providers).name,
      state: row.state,
      hideTraffic: row.hideTraffic,
      insecure: address?.scheme == 'http',
      subscriptionScheme: address?.scheme ?? '',
      subscriptionHost: address?.host ?? '',
      subscriptionPort:
          address != null && address.hasPort ? address.port : null,
      announce: row.announce,
      announceEnabled: row.announceEnabled,
      announceReceivedAt: row.announceReceivedAt,
      announceReading: row.announceReading,
      lastSuccessAt: row.lastSuccessAt,
      updateIntervalHours: row.updateIntervalHours,
      refreshInterval: RefreshInterval.ofHours(row.refreshIntervalHours),
      autoroutingUrl: row.autoroutingUrl,
      supportUrl: row.supportUrl,
      webPageUrl: row.webPageUrl,
      trafficUp: row.trafficUp,
      trafficDown: row.trafficDown,
      trafficTotal: row.trafficTotal,
      expiresAt: row.expiresAt,
      refillAt: row.refillAt,
    );
  }

  /// The public docs promise that an address the app cannot open hides its
  /// button, so a refusal here would break a working refresh over a dead link.
  String? _openableUrl(String? url) =>
      url != null && isFetchableUrl(url) ? url.trim() : null;

  Future<Subscription?> _find(int providerId) =>
      (_db.select(_db.subscriptions)
        ..where((s) => s.providerId.equals(providerId))).getSingleOrNull();

  Future<void> _update(int providerId, SubscriptionsCompanion values) =>
      (_db.update(_db.subscriptions)
        ..where((s) => s.providerId.equals(providerId))).write(values);
}
