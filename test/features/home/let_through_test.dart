// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode, StandardDns;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/let_through_offer.dart';
import 'package:glitch/features/home/presentation/held_download.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/ended_leave.dart';
import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fake_windows_kill_switch.dart';
import '../../support/fixtures.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

const _url = 'https://panel.example.com/sub/token';
const _on = WindowsKillSwitchState(on: true, reported: true);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeVpnService vpn;
  late List<Duration> waits;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    db = AppDatabase.inMemory();
    vpn = FakeVpnService()..supportsFetchPass = true;
    waits = [];
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await db.close();
  });

  ProviderContainer over(
    List<FetchResponse> responses, {
    SubscriptionTransport? transport,
    WindowsKillSwitchState killSwitch = _on,
    bool proxied = false,
  }) => makeContainer(
    db,
    overrides: [
      vpnServiceProvider.overrideWithValue(vpn),
      subscriptionTransportProvider.overrideWithValue(
        transport ?? FakeSubscriptionTransport(responses),
      ),
      windowsKillSwitchProvider.overrideWith(
        () => FakeWindowsKillSwitch(killSwitch),
      ),
      if (proxied)
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      firstFetchWaitProvider.overrideWithValue(
        (delay) async => waits.add(delay),
      ),
    ],
  );

  FetchLeave leave() => FetchLeave({letThroughOriginOf(_url)!});

  FetchResponse cutBy(LetThroughEnd end) => endedBy(
    FetchResponse.failed(const TransportFailed(TransportFailure.unreachable)),
    end,
  );

  Future<int> stored(ProviderContainer container) async =>
      valueOf(
        await container
            .read(subscriptionRepositoryProvider)
            .createSubscription(_url),
      ).providerId;

  test(
    'a move between two paths on the same host need separate presses, including a service retry',
    () async {
      const target = 'https://panel.example.com/new';
      final transport = FakeSubscriptionTransport([
        fetchResponse(410, headers: const {'new-url': target}),
        cutBy(const NoServiceAnswer()),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final home = container.read(homeControllerProvider.notifier);
      final first = leave();
      final failed =
          valueOf(await home.addSubscription(_url, letThrough: first))
              as FirstFetchFailed;
      expect(first.end, isA<NeedsNewAddress>());
      expect(transport.calls, hasLength(1));
      FetchLeave again(FetchLeave last) =>
          heldDownload(
            AppLocale.en.translations,
            origin: fetchOriginOf(Uri.parse(_url)),
            held: true,
            offered: true,
            holds: true,
            last: last,
          )!.leave()!;
      final second = again(first);
      expect(second.forMove, isTrue);
      valueOf(
        await home.refreshSubscription(failed.providerId, letThrough: second),
      );
      expect(second.end, isA<NoServiceAnswer>());
      final third = again(second);
      expect(third.forMove, isTrue);
      valueOf(
        await home.refreshSubscription(failed.providerId, letThrough: third),
      );
      expect(transport.calls.map((call) => call.url.toString()), [
        _url,
        target,
        target,
      ]);
      expect((await db.select(db.subscriptions).getSingle()).url, target);
    },
  );

  test(
    'Allow asks about the current redirect before a remembered move',
    () async {
      final origin = Uri.parse('https://new.example.com');
      final container = over([cutBy(NeedsOrigin(origin))]);
      final id = await stored(container);
      await (db.update(db.subscriptions)
        ..where((row) => row.providerId.equals(id))).write(
        const SubscriptionsCompanion(
          moveUrl: Value('https://old.example.com/plan'),
        ),
      );
      final given = leave();
      valueOf(
        await container
            .read(homeControllerProvider.notifier)
            .refreshSubscription(id, letThrough: given),
      );
      expect((given.end! as NeedsOrigin).origin, origin);
    },
  );

  group('an add while the kill switch holds', () {
    test('stores and asks nothing until it is let through', () async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final home = container.read(homeControllerProvider.notifier);
      final created = <int>[];

      expect(
        failureOf(await home.addSubscription(_url, onCreated: created.add)),
        isA<KillSwitchHolding>(),
      );
      expect(created, isEmpty);
      expect(
        await container.read(subscriptionRepositoryProvider).watchAll().first,
        isEmpty,
      );
      expect(transport.calls, isEmpty);

      final given = leave();
      final fetched = valueOf(
        await home.addSubscription(
          _url,
          onCreated: created.add,
          letThrough: given,
        ),
      );

      expect((fetched as FirstFetchLanded).added.serverCount, 1);
      expect(created, hasLength(1));
      expect(transport.calls.single.letThrough, same(given));
      await pumpEventQueue();
      expect(vpn.pingedLinks, isEmpty);
    });

    test('is made once, whatever it came to', () async {
      final transport = FakeSubscriptionTransport([fetchResponse(503)]);
      final container = over(const [], transport: transport);

      final fetched = valueOf(
        await container
            .read(homeControllerProvider.notifier)
            .addSubscription(_url, letThrough: leave()),
      );

      final failed = fetched as FirstFetchFailed;
      expect(failed.noServers.failure?.status, 503);
      expect(transport.calls, hasLength(1));
      expect(waits, isEmpty);
    });

    test('keeps the subscription whatever its leave ended on', () async {
      final container = over([
        cutBy(NeedsOrigin(letThroughOriginOf('https://cdn.example.com/')!)),
      ]);

      final fetched = valueOf(
        await container
            .read(homeControllerProvider.notifier)
            .addSubscription(_url, letThrough: leave()),
      );

      final failed = fetched as FirstFetchFailed;
      expect(
        await container
            .read(subscriptionRepositoryProvider)
            .read(failed.providerId),
        isNotNull,
      );
    });
  });

  group('an update while the kill switch holds', () {
    test(
      'one Allow reaches the address just put in place of the old one',
      () async {
        const target = 'https://new.example.com:8443/list';
        final transport = FakeSubscriptionTransport([
          fetchResponse(200, body: oneServerLink),
        ]);
        final container = over(const [], transport: transport);
        final id = await stored(container);
        final home = container.read(homeControllerProvider.notifier);
        final repository = container.read(subscriptionRepositoryProvider);
        valueOf(
          await container
              .read(refreshSchedulerProvider)
              .changeAddress(id, () => repository.replaceAddress(id, target)),
        );

        final held =
            (await readHeldUpdate(
              container,
              AppLocale.en.translations,
              id,
              refused: true,
              last: null,
            ))!;
        expect(held.detail, contains('new.example.com:8443'));
        final given = FetchLeave(held.origins!);
        final result = valueOf(
          await home.refreshSubscription(id, letThrough: given),
        );
        expect(result.fetchFailed, isFalse);
        final call = transport.calls.single;
        expect(call.url, Uri.parse(target));
        expect(call.letThrough!.origins, {fetchOriginOf(call.url)});
      },
    );

    test(
      'a second Allow during the same update sends no second request',
      () async {
        final transport = HeldSubscriptionTransport([
          fetchResponse(200, body: oneServerLink),
        ]);
        final container = over(const [], transport: transport);
        final id = await stored(container);
        final home = container.read(homeControllerProvider.notifier);
        final first = home.refreshSubscription(id, letThrough: leave());
        await transport.entered.future;
        final second = home.refreshSubscription(id, letThrough: leave());
        transport.release();
        await Future.wait([first, second]);
        expect(transport.calls, hasLength(1));
      },
    );

    test('a failed Android update never asks about Windows passes', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final container = over(const []);
      final id = await stored(container);
      await readHeldUpdate(
        container,
        AppLocale.en.translations,
        id,
        refused: false,
        last: null,
      );
      expect(container.exists(fetchPassSupportedProvider), isFalse);
    });

    test('goes with a leave alone', () async {
      final transport = FakeSubscriptionTransport([
        cutBy(const BrokenOff()),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final id = await stored(container);
      final home = container.read(homeControllerProvider.notifier);

      expect(
        failureOf(await home.refreshSubscription(id)),
        isA<KillSwitchHolding>(),
      );
      expect(transport.calls, isEmpty);

      final broken = valueOf(
        await home.refreshSubscription(id, letThrough: leave()),
      );
      expect(broken.fetchFailed, isTrue);

      final landed = valueOf(
        await home.refreshSubscription(id, letThrough: leave()),
      );
      expect(landed.fetchFailed, isFalse);
    });

    test('is not joined to a fetch that is open without its leave', () async {
      final transport = HeldSubscriptionTransport([
        fetchResponse(503),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final id = await stored(container);
      final scheduler = container.read(refreshSchedulerProvider);
      final ordinary = scheduler.refreshNow(id);
      await transport.entered.future;

      final given = leave();
      final letThrough = scheduler.refreshNow(id, letThrough: given);
      transport.release();

      expect(valueOf(await ordinary).failure?.status, 503);
      expect(valueOf(await letThrough).failure, isNull);
      expect(transport.calls.map((call) => call.letThrough), [null, given]);
    });

    test('is not joined to another that waited for the same fetch', () async {
      final transport = HeldSubscriptionTransport([
        fetchResponse(503),
        fetchResponse(200, body: oneServerLink),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final id = await stored(container);
      final scheduler = container.read(refreshSchedulerProvider);
      final ordinary = scheduler.refreshNow(id);
      await transport.entered.future;

      final leaves = [leave(), leave()];
      final letThrough = [
        for (final given in leaves) scheduler.refreshNow(id, letThrough: given),
      ];
      transport.release();
      await Future.wait([ordinary, ...letThrough]);

      expect(transport.calls.map((call) => call.letThrough), [null, ...leaves]);
    });
  });

  test('a pass is asked for with the DNS servers somebody chose', () async {
    final container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    final settings = container.read(settingsRepositoryProvider);
    Future<void> download() => container
        .read(subscriptionTransportProvider)
        .getForUser(Uri.parse(_url), letThrough: leave());

    await download();
    valueOf(await settings.setStandardDns(StandardDns.quad9));
    await download();

    expect(vpn.fetchPassServers, [
      isEmpty,
      ['9.9.9.9'],
    ]);
  });

  group('a DNS server is never taken for none chosen:', () {
    late ProviderContainer container;
    late RuleRepository rules;
    setUp(() {
      container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      rules = container.read(ruleRepositoryProvider);
    });

    Future<List<String>> sent([UpdateOwner owner = const UserOwner()]) async {
      await container
          .read(subscriptionTransportProvider)
          .get(Uri.parse(_url), owner: owner, letThrough: leave());
      return vpn.fetchPassServers.last;
    }

    Future<int> ownGroup() async =>
        (await rules.loadGroups())
            .singleWhere((entry) => entry.group.isDefault)
            .group
            .id;

    for (final server in [
      'h3://9.9.9.9/dns-query',
      'udp://9.9.9.9',
      'https+local://9.9.9.9/dns-query',
      '9.9.9.9#DIRECT',
    ]) {
      test('$server, which the core may not read', () async {
        final settings = container.read(settingsRepositoryProvider);
        valueOf(await settings.setStandardDns(StandardDns.custom));
        valueOf(
          await rules.setGroupDnsServers(await ownGroup(), '["$server"]'),
        );

        expect(await sent(), [server]);
      });
    }

    test('one set for direct traffic alone', () async {
      valueOf(
        await rules.setGroupDnsDirectServers(await ownGroup(), '["9.9.9.9"]'),
      );

      expect(await sent(), ['9.9.9.9']);
    });

    test('a provider\'s, for its own subscription alone', () async {
      const server = 'h3://9.9.9.9/dns-query';
      final settings = container.read(settingsRepositoryProvider);
      valueOf(await settings.setStandardDns(StandardDns.provider));
      final id = await stored(container);
      await db
          .into(db.ruleGroups)
          .insert(
            RuleGroupsCompanion.insert(
              providerId: Value(id),
              position: const Value(1),
              dnsServers: const Value('["$server"]'),
            ),
          );

      expect(await sent(ProviderOwner(id)), [server]);
      expect(await sent(), isEmpty);
    });
  });

  group('the offer', () {
    Future<bool> offered({
      WindowsKillSwitchState killSwitch = _on,
      bool connected = false,
      bool proxied = false,
      bool? linkUp,
    }) async {
      final container = over(
        const [],
        killSwitch: killSwitch,
        proxied: proxied,
      );
      final provider = letThroughOfferedProvider;
      container.listen(provider, (_, _) {});
      await pumpEventQueue();
      if (connected) {
        vpn.emit(VpnStatus.connected);
        await pumpEventQueue();
      }
      if (linkUp != null) {
        vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: linkUp));
        await pumpEventQueue();
      }
      return container.read(provider);
    }

    test('stands while the switch holds with no VPN', () async {
      expect(await offered(), isTrue);
    });

    test('needs a switch that is on and kept', () async {
      expect(
        await offered(killSwitch: const WindowsKillSwitchState(reported: true)),
        isFalse,
      );
      expect(
        await offered(
          killSwitch: const WindowsKillSwitchState(
            on: true,
            reported: true,
            awaitingKeep: 9,
            trial: 1,
          ),
        ),
        isFalse,
      );
    });

    test('needs a core that opens passes, and Windows', () async {
      vpn.supportsFetchPass = false;
      expect(await offered(), isFalse);

      vpn.supportsFetchPass = true;
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(await offered(), isFalse);
    });

    test('under a connected VPN needs a lost link', () async {
      expect(await offered(connected: true, linkUp: false), isTrue);
      expect(await offered(connected: true, linkUp: true), isFalse);
    });

    test('under a connected proxy needs a lost link', () async {
      Future<bool> underProxy(bool? linkUp) =>
          offered(connected: true, proxied: true, linkUp: linkUp);

      expect(await underProxy(null), isFalse);
      expect(await underProxy(true), isFalse);
      expect(await underProxy(false), isTrue);
    });
  });
}
