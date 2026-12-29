// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../net/no_servers.dart';
import 'notice_repository.dart';
import 'repository_failure.dart';
import 'rule_repository.dart';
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
    this.noServers,
    String? refusalText,
    RefusalReason? noticeReason,
    this.lastTryAt,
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
  }) : _refusalText = refusalText,
       _noticeReason = noticeReason;

  final int providerId;
  final String providerName;
  final SubscriptionState state;
  final bool hideTraffic;

  /// True when the subscription is fetched over plain `http`. The URL itself is
  /// a credential and stays out of the projection; only this fact leaves it.
  final bool insecure;

  /// The scheme, host and port of the subscription address, which name no
  /// token; the scheme and host are what a link in an announcement is judged
  /// against.
  final String subscriptionScheme;
  final String subscriptionHost;
  final int? subscriptionPort;

  /// The user's switch for this provider's announcements.
  final bool announceEnabled;

  /// Why the last try brought no servers, whether or not servers from before
  /// still stand. Null where it brought some, and until the first try since the
  /// app started for a list that is empty.
  final NoServers? noServers;

  final String? _refusalText;
  final RefusalReason? _noticeReason;

  /// The notice survives a temporary failure and may describe an older answer.
  String? get refusalText => switch (state) {
    SubscriptionState.rejected || SubscriptionState.ended
        when noServers?.keepsServers != false &&
            noServers?.refusalReason == _noticeReason =>
      _refusalText,
    _ => null,
  };

  /// When the last try ended, whatever it came to.
  final DateTime? lastTryAt;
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
}

/// Checked under the same lock as replacing or removing an empty subscription.
Future<bool> subscriptionHasServers(AppDatabase db, int providerId) async {
  final servers = db.servers;
  final query =
      db.selectOnly(servers)
        ..addColumns([servers.id])
        ..where(
          servers.providerId.equals(providerId) &
              servers.pendingRemoval.equals(false),
        )
        ..limit(1);
  return await query.getSingleOrNull() != null;
}

sealed class AddressChange {
  const AddressChange();
}

final class AddressReplaced extends AddressChange {
  const AddressReplaced();
}

final class HasServers extends AddressChange {
  const HasServers();
}

final class AlreadyStored extends AddressChange {
  const AlreadyStored(this.providerId);

  final int providerId;
}

class SubscriptionRepository {
  SubscriptionRepository(this._db)
    : _notices = NoticeRepository(_db),
      _rules = RuleRepository(_db);

  final AppDatabase _db;
  final NoticeRepository _notices;
  final RuleRepository _rules;

  /// The full answer and retry schedule live only for this process. A reason
  /// over saved servers can outlast it and comes from the row.
  final Map<int, ({NoServers answer, int? revision})> _noServers = {};

  /// When each provider's last try ended, where the kill switch cut it off and
  /// the row keeps the time of the fetch before it.
  final Map<int, DateTime> _cutOffAt = {};

  Stream<List<SubscriptionWithProvider>> watchAll() =>
      _joined().watch().map(_rows).reportingReadFailures();

  Stream<Set<String>> watchHosts() {
    final subscriptions = _db.subscriptions;
    final addresses = [
      subscriptions.url,
      subscriptions.fallbackUrl,
      subscriptions.moveUrl,
      subscriptions.autoroutingUrl,
    ];
    final query = _db.selectOnly(subscriptions)..addColumns(addresses);
    return query
        .watch()
        .map((rows) {
          final hosts = <String>{};
          for (final row in rows) {
            for (final column in addresses) {
              final address = row.read(column);
              final host = address == null ? null : Uri.tryParse(address)?.host;
              if (host != null && host.isNotEmpty) hosts.add(host);
            }
          }
          return hosts;
        })
        .distinct(const SetEquality<String>().equals)
        .reportingReadFailures();
  }

  Future<Subscription?> read(int providerId) =>
      guardedRead(() => _find(providerId));

  /// A refresh can span several downloads and another engine's writes. A null
  /// result means that a newer answer or a pasted link overtook this one.
  Future<Result<({Subscription row, T value})?, RepositoryFailure>> whileAt<T>(
    Subscription expected,
    Future<Result<T, RepositoryFailure>> Function() write,
  ) => guardedWrite(() async {
    try {
      return await _db.transaction<
        Result<({Subscription row, T value})?, RepositoryFailure>
      >(() async {
        final current = await _find(expected.providerId);
        if (current == null) return Err(ProviderMissing(expected.providerId));
        if (current.revision != expected.revision) return const Ok(null);
        switch (await write()) {
          case Err(:final failure):
            // Returning an Err would commit the writes that preceded it.
            throw failure;
          case Ok(:final value):
            return Ok((row: (await _find(expected.providerId))!, value: value));
        }
      });
    } on RepositoryFailure catch (failure) {
      return Err(failure);
    }
  });

  Future<Result<void, RepositoryFailure>> nameMove(
    Subscription row,
    String? target,
  ) async {
    final retry = target != null && row.state == SubscriptionState.ended;
    if (row.moveUrl != target || retry) {
      await _update(
        row.providerId,
        SubscriptionsCompanion(
          revision: Value(row.revision + 1),
          moveUrl: Value(target),
          state:
              retry
                  ? const Value(SubscriptionState.transient)
                  : const Value.absent(),
        ),
      );
    }
    return const Ok(null);
  }

  /// Written with the new list and app list inside [whileAt]. Until its metadata
  /// lands the next fetch is due immediately and asks for the full answer.
  Future<void> moveTo(
    Subscription row,
    String address,
    DateTime at, {
    String? next,
  }) async {
    await _rules.markProfileFromFormerAddress(row.providerId);
    await _update(
      row.providerId,
      _withAnswer(row, null).copyWith(
        url: Value(address),
        moveUrl: Value(next),
        fallbackUrl: const Value(null),
        autoroutingUrl: const Value(null),
        etag: const Value(null),
        lastModified: const Value(null),
        lastFetchAt: const Value(null),
        lastSuccessAt: Value(at),
        state: const Value(SubscriptionState.ok),
      ),
    );
  }

  /// Why the last try of [providerId] brought no servers; see
  /// [SubscriptionWithProvider.noServers].
  NoServers? noServersOf(int providerId) => _noServers[providerId]?.answer;

  /// Updates the in-memory reason outside a fetch write, including when a
  /// joined list supplies this subscription's first servers.
  void noteNoServers(int providerId, NoServers? noServers) {
    _setNoServers(providerId, noServers);
    _db.markTablesUpdated([_db.subscriptions]);
  }

  /// The subscriptions that hold no server. A row that only waits for the
  /// session to end before it goes is none.
  Future<List<Subscription>> withoutServers() => guardedRead(() {
    final servers = _db.servers;
    final held =
        _db.selectOnly(servers)
          ..addColumns([servers.providerId])
          ..where(servers.pendingRemoval.equals(false));
    return (_db.select(_db.subscriptions)
      ..where((s) => s.providerId.isNotInQuery(held))).get();
  });

  /// Only watched while Details shows the unmasked address.
  Stream<String?> watchAddress(int providerId) =>
      (_db.select(_db.subscriptions)
            ..where((row) => row.providerId.equals(providerId)))
          .watchSingleOrNull()
          .map((row) => row?.url)
          .distinct()
          .reportingReadFailures();

  /// What the fetcher dials. Kept off [watchAll] and asked for one group at a
  /// time, so the address reaches nothing that only means to draw a card.
  Future<String> subscriptionUrl(int providerId) =>
      guardedRead(() async => (await _find(providerId))!.url);

  /// Returns the oldest subscription at [url] or creates one. [onCreated]
  /// hears only the id this call created, so Stop leaves existing groups alone.
  ///
  /// The group is named after the host until a fetch carries a title, so the
  /// card has something to show before the first response arrives.
  Future<Result<Subscription, RepositoryFailure>> createSubscription(
    String url, {
    void Function(int providerId)? onCreated,
  }) async {
    final address = url.trim();
    final host = Uri.tryParse(address)?.host ?? '';
    if (host.isEmpty) return const Err(SubscriptionUrlInvalid());
    if (!isFetchableUrl(address)) return const Err(UrlSchemeUnsupported());

    var isNew = false;
    final subscription = await guardedWrite(
      () => _db.transaction<Result<Subscription, RepositoryFailure>>(() async {
        final stored = await _storedAt(address);
        if (stored != null) return Ok(stored);

        final ids = <int>[];
        final providerId = await _db.writeConfigRows(
          ConfigRowsChanged(providerIds: ids),
          () async {
            final id = await _db
                .into(_db.providers)
                .insert(
                  ProvidersCompanion.insert(
                    name: host,
                    kind: ProviderKind.subscription,
                  ),
                );
            ids.add(id);
            return id;
          },
        );

        isNew = true;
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
    if (subscription case Ok(:final value) when isNew) {
      onCreated?.call(value.providerId);
    }
    return subscription;
  }

  /// Every optional is written as it arrives: a header that stopped coming
  /// un-sets what it used to carry, because the row states what the last fetch
  /// said rather than everything ever said.
  ///
  /// The three fields the response controls are taken as far as they can be
  /// rather than refused: a title longer than `providers.name` takes, or a
  /// support address the app would not open, would otherwise fail the whole
  /// refresh over a field the design draws as optional.
  ///
  /// [listUpdated] includes a deliberate empty replacement. An unreadable
  /// answer can update the plan alone.
  /// [dueAgain] leaves the time of the fetch empty, so the next refresh does not
  /// wait for the interval.
  Future<Result<void, RepositoryFailure>> applySuccess(
    int providerId, {
    required DateTime at,
    bool listUpdated = true,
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
    NoServers? noServers,
    bool dueAgain = false,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final row = await _find(providerId);
      if (row == null) return Err(ProviderMissing(providerId));

      _setNoServers(providerId, noServers);
      await _update(
        providerId,
        _withAnswer(row, noServers).copyWith(
          state: Value(
            paymentRequired
                ? SubscriptionState.paymentRequired
                : SubscriptionState.ok,
          ),
          lastFetchAt: Value(dueAgain ? null : at),
          lastSuccessAt: listUpdated ? Value(at) : const Value.absent(),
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
        ),
      );

      await _notices.recordAnnouncement(providerId, announce, at: at);
      await _notices.clearUpdateRefused(providerId, at: at);
      final name =
          title == null
              ? null
              : clampedForDisplay(title, maximum: Providers.nameLimit);
      if (name != null && name.isNotEmpty) {
        await _nameProvider(providerId, name);
      }

      return const Ok(null);
    }),
  );

  /// [statusCode] and [responseText] are what the host answered, when it
  /// answered. A definitive refusal, a 4xx other than 402, 408 and 429, notes
  /// `updateRefused` with them; a network error, a 5xx and the two temporary
  /// 4xx note nothing. 402 is the subscription's own end. A refusal may name
  /// where to turn, so [supportUrl] and [webPageUrl] are kept when it does, and
  /// the end of the plan, so [expiresAt] of a definitive one replaces the saved.
  /// [dueAgain] is [applySuccess]'s. One that does not [countsAsFetch], cut off
  /// by the Windows kill switch, leaves the time of the fetch before it, so what
  /// was due stays due, and [SubscriptionWithProvider.lastTryAt] tells of it.
  /// Returns whether this failure created a refusal notice.
  Future<Result<bool, RepositoryFailure>> applyFailure(
    int providerId, {
    required DateTime at,
    required SubscriptionState state,
    int? statusCode,
    String? responseText,
    String? supportUrl,
    String? webPageUrl,
    DateTime? expiresAt,
    NoServers? noServers,
    bool dueAgain = false,
    bool countsAsFetch = true,
  }) {
    assert(state != SubscriptionState.ok, 'a failed fetch is not an ok state');

    return guardedWrite(
      () => _db.transaction<Result<bool, RepositoryFailure>>(() async {
        final row = await _find(providerId);
        if (row == null) return Err(ProviderMissing(providerId));

        final answer = _withAnswer(row, noServers);
        _setNoServers(
          providerId,
          noServers,
          revision: answer.revision.value,
          cutOffAt: countsAsFetch ? null : at,
        );
        final support = _openableUrl(supportUrl);
        final webPage = _openableUrl(webPageUrl);
        final refused = statusCode != null && isDefinitiveRefusal(statusCode);
        await _update(
          providerId,
          answer.copyWith(
            state: Value(state),
            lastFetchAt:
                countsAsFetch
                    ? Value(dueAgain ? null : at)
                    : const Value.absent(),
            supportUrl: support == null ? const Value.absent() : Value(support),
            webPageUrl: webPage == null ? const Value.absent() : Value(webPage),
            expiresAt:
                refused && expiresAt != null
                    ? Value(expiresAt)
                    : const Value.absent(),
          ),
        );
        if (refused) {
          final created = await _notices.recordUpdateRefused(
            providerId,
            statusCode: statusCode,
            responseText: responseText,
            reason: noServers?.refusalReason,
            at: at,
          );
          return Ok(created);
        }
        return const Ok(false);
      }),
    );
  }

  static bool isDefinitiveRefusal(int statusCode) =>
      statusCode >= 400 &&
      statusCode < 500 &&
      statusCode != 402 &&
      statusCode != 408 &&
      statusCode != 429;

  /// A `304 Not Modified`: the list stands and only the "updated" time moves.
  /// It cannot go through [applySuccess], which writes every metadata field as
  /// it arrives and would wipe the title and URLs a 304 carries none of.
  /// With [noServers] there was no list to validate. Only the try counts.
  Future<Result<void, RepositoryFailure>> touchFetched(
    int providerId,
    DateTime at, {
    NoServers? noServers,
    bool dueAgain = false,
  }) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      final row = await _find(providerId);
      if (row == null) return Err(ProviderMissing(providerId));

      _setNoServers(providerId, noServers);
      await _update(
        providerId,
        _withAnswer(row, noServers).copyWith(
          state:
              noServers == null
                  ? const Value(SubscriptionState.ok)
                  : const Value.absent(),
          lastFetchAt: Value(dueAgain ? null : at),
          lastSuccessAt: noServers == null ? Value(at) : const Value.absent(),
        ),
      );
      if (noServers == null) {
        await _notices.clearUpdateRefused(providerId, at: at);
      }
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

  /// Puts the link the user pasted in place of [providerId]'s address: the same
  /// group, asked at another address. Everything the old address said goes with
  /// it, its name, plan, expiry, routing rules and notices included, since the
  /// new one may be another provider's; what the user chose stays. A link that spells the
  /// address already stored changes nothing.
  Future<Result<AddressChange, RepositoryFailure>> replaceAddress(
    int providerId,
    String url,
  ) async {
    final address = url.trim();
    if ((Uri.tryParse(address)?.host ?? '').isEmpty) {
      return const Err(SubscriptionUrlInvalid());
    }
    if (!isFetchableUrl(address)) return const Err(UrlSchemeUnsupported());

    return guardedWrite(
      () => _db.transaction<Result<AddressChange, RepositoryFailure>>(() async {
        final row = await _find(providerId);
        if (row == null) return Err(ProviderMissing(providerId));
        if (await subscriptionHasServers(_db, providerId)) {
          return const Ok(HasServers());
        }
        final stored = await _storedAt(address);
        if (stored != null && stored.providerId != providerId) {
          return Ok(AlreadyStored(stored.providerId));
        }
        if (fetchedAddress(row.url) == fetchedAddress(address)) {
          return const Ok(AddressReplaced());
        }

        // First, so that a refused write leaves the rest as it was.
        final cleared = await _rules.clearProviderGroup(providerId);
        if (cleared case Err(:final failure)) return Err(failure);

        _setNoServers(providerId, null);
        await _db
            .update(_db.subscriptions)
            .replace(
              Subscription(
                providerId: providerId,
                url: address,
                revision: row.revision + 1,
                state: SubscriptionState.ok,
                hideTraffic: false,
                refreshIntervalHours: row.refreshIntervalHours,
                announceEnabled: row.announceEnabled,
              ),
            );
        await _nameProvider(providerId, Uri.parse(address).host);
        await _notices.withdrawAll(providerId);
        return const Ok(AddressReplaced());
      }),
    );
  }

  Future<void> _nameProvider(int providerId, String name) =>
      _db.writeConfigRows(
        ConfigRowsChanged(providerIds: [providerId]),
        () => (_db.update(_db.providers)..where(
          (p) => p.id.equals(providerId),
        )).write(ProvidersCompanion(name: Value(name))),
      );

  SubscriptionsCompanion _withAnswer(Subscription row, NoServers? answer) {
    final reason =
        answer != null && answer.keepsServers ? answer.refusalReason : null;
    final spent = reason == RefusalReason.trafficUsed;
    return SubscriptionsCompanion(
      revision: Value(row.revision + 1),
      keptListReason: Value(reason),
      refusalExpiresAt: Value(spent ? answer?.expiresAt : null),
      refusalRefillAt: Value(spent ? answer?.refillAt : null),
    );
  }

  NoServers? _answerOf(Subscription row) => switch (row.keptListReason) {
    RefusalReason.tooLarge => const NoServers(
      NoServersReason.tooLarge,
      keepsServers: true,
    ),
    RefusalReason.deviceLimit => const NoServers(
      NoServersReason.deviceLimit,
      keepsServers: true,
    ),
    RefusalReason.trafficUsed => NoServers(
      NoServersReason.trafficUsed,
      keepsServers: true,
      expiresAt: row.refusalExpiresAt,
      refillAt: row.refusalRefillAt,
    ),
    RefusalReason.ended => const NoServers(
      NoServersReason.ended,
      keepsServers: true,
    ),
    RefusalReason.insecureRedirect => const NoServers(
      NoServersReason.insecureRedirect,
      keepsServers: true,
    ),
    null => switch (noServersOf(row.providerId)) {
      NoServers(keepsServers: true) => null,
      final answer => answer,
    },
  };

  void _setNoServers(
    int providerId,
    NoServers? noServers, {
    int? revision,
    DateTime? cutOffAt,
  }) {
    if (cutOffAt == null) {
      _cutOffAt.remove(providerId);
    } else {
      _cutOffAt[providerId] = cutOffAt;
    }
    if (noServers == null) {
      _noServers.remove(providerId);
    } else {
      _noServers[providerId] = (answer: noServers, revision: revision);
    }
  }

  /// The subscription that asks the address [url] spells, if one is stored.
  Future<Subscription?> storedAt(String url) =>
      guardedRead(() => _storedAt(url.trim()));

  Future<Subscription?> _storedAt(String address) async {
    final wanted = fetchedAddress(address);
    if (wanted == null) return null;
    final rows = _db.select(_db.subscriptions)
      ..orderBy([(row) => OrderingTerm.asc(row.providerId)]);
    for (final row in await rows.get()) {
      if (fetchedAddress(row.url) == wanted) return row;
    }
    return null;
  }

  /// The address as the request spells it: two links that ask the same server
  /// for the same thing are one, whatever the case of the host or the name
  /// after `#`.
  static Uri? fetchedAddress(String url) {
    final address = Uri.tryParse(url)?.removeFragment();
    return address == null || address.path.isNotEmpty
        ? address
        : address.replace(path: '/');
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined() =>
      _db.select(_db.subscriptions).join([
          innerJoin(
            _db.providers,
            _db.providers.id.equalsExp(_db.subscriptions.providerId),
          ),
          leftOuterJoin(
            _db.notices,
            _notices.standingRefusal(_db.subscriptions.providerId),
            useColumns: false,
          ),
        ])
        ..addColumns([_db.notices.body, _db.notices.refusalReason])
        ..orderBy([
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
    // A background refresh can replace the answer while this process stays open.
    final current = _noServers[row.providerId];
    final words =
        current?.revision == row.revision ? current?.answer.providerText : null;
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
      announceEnabled: row.announceEnabled,
      noServers: _answerOf(row),
      refusalText: words ?? joined.read(_db.notices.body),
      noticeReason: joined.readWithConverter<RefusalReason?, String>(
        _db.notices.refusalReason,
      ),
      lastTryAt: _cutOffAt[row.providerId] ?? row.lastFetchAt,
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
