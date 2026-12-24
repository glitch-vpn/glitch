// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/address_policy.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/subscription_move.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/kill_switch_step.dart';
import 'package:glitch/features/home/application/let_through_offer.dart';
import 'package:glitch/features/home/application/subscription_updates.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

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
    FakeSubscriptionTransport? transport,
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

  FetchResponse endedBy(LetThroughEnd end) => FetchResponse.failed(
    const TransportFailed(TransportFailure.unreachable),
    letThroughEnd: end,
  );

  Future<int> stored(ProviderContainer container) async =>
      valueOf(
        await container
            .read(subscriptionRepositoryProvider)
            .createSubscription(_url),
      ).providerId;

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
      expect(failed.letThroughEnd, isNull);
      expect(transport.calls, hasLength(1));
      expect(waits, isEmpty);
    });

    test('keeps the subscription and names what its leave ended on', () async {
      final container = over([
        endedBy(NeedsOrigin(letThroughOriginOf('https://cdn.example.com/')!)),
      ]);

      final fetched = valueOf(
        await container
            .read(homeControllerProvider.notifier)
            .addSubscription(_url, letThrough: leave()),
      );

      final failed = fetched as FirstFetchFailed;
      expect(
        (failed.letThroughEnd! as NeedsOrigin).origin.host,
        'cdn.example.com',
      );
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
      'one Allow reaches the address just accepted from the provider',
      () async {
        const target = 'https://new.example.com:8443/list';
        final transport = FakeSubscriptionTransport([
          fetchResponse(200, body: oneServerLink),
        ]);
        final container = over(const [], transport: transport);
        final id = await stored(container);
        container.listen(subscriptionsProvider, (_, _) {});
        await container.read(subscriptionsProvider.future);
        final updates = container.read(subscriptionUpdatesProvider.notifier);
        final proposal =
            judgeMove(
              storedUrl: _url,
              move: const PendingMove(newUrl: target),
              source: NamingSource.direct(Uri.parse(_url)),
            )!;
        final repository = container.read(subscriptionRepositoryProvider);
        valueOf(
          await container
              .read(refreshSchedulerProvider)
              .changeAddress(id, () => repository.applyMove(id, proposal)),
        );

        expect(failureOf(await updates.update(id)), isA<KillSwitchHolding>());
        final offer = (await readUpdatePastKillSwitch(container, id))!;
        expect((offer.step as AskToLetThrough).address, 'new.example.com:8443');
        final result = valueOf(await updates.letThrough(id, offer.leave!));
        expect(result.fetchFailed, isFalse);
        final call = transport.calls.single;
        expect(call.url, Uri.parse(target));
        expect(call.letThrough!.origins, {FetchOrigin.of(call.url)});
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
        final updates = container.read(subscriptionUpdatesProvider.notifier);
        final first = updates.letThrough(id, leave());
        await transport.entered.future;
        final second = updates.letThrough(id, leave());
        transport.release();
        await Future.wait([first, second]);
        expect(transport.calls, hasLength(1));
      },
    );

    test('a failed Android update never asks about Windows passes', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final container = over(const []);
      final id = await stored(container);
      container.listen(subscriptionsProvider, (_, _) {});
      await container.read(subscriptionsProvider.future);
      await readUpdatePastKillSwitch(container, id, unanswered: true);
      expect(container.exists(fetchPassSupportedProvider), isFalse);
    });

    test('goes with a leave alone, and says how it ended', () async {
      final transport = FakeSubscriptionTransport([
        endedBy(const BrokenOff()),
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
      expect(broken.letThroughEnd, isA<BrokenOff>());
      expect(broken.fetchFailed, isTrue);

      final landed = valueOf(
        await home.refreshSubscription(id, letThrough: leave()),
      );
      expect(landed.letThroughEnd, isNull);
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

    test('cancelled while another fetch is open asks nothing', () async {
      final transport = HeldSubscriptionTransport([fetchResponse(503)]);
      final container = over(const [], transport: transport);
      final id = await stored(container);
      final scheduler = container.read(refreshSchedulerProvider);
      final ordinary = scheduler.refreshNow(id);
      await transport.entered.future;

      final given = leave();
      final letThrough = scheduler.refreshNow(id, letThrough: given);
      given.cancel();

      expect(valueOf(await letThrough).letThroughEnd, isA<BrokenOff>());
      transport.release();
      await ordinary;
      expect(transport.calls, hasLength(1));
    });
  });

  group('the offer', () {
    Future<bool> offered({
      WindowsKillSwitchState killSwitch = _on,
      bool afterFailedFetch = false,
      bool connected = false,
      bool proxied = false,
      bool? linkUp,
    }) async {
      final container = over(
        const [],
        killSwitch: killSwitch,
        proxied: proxied,
      );
      final provider = letThroughOfferedProvider(
        afterFailedFetch: afterFailedFetch,
      );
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

    test(
      'under a connected VPN needs a lost link and a failed fetch',
      () async {
        expect(
          await offered(connected: true, linkUp: false, afterFailedFetch: true),
          isTrue,
        );
        expect(await offered(connected: true, linkUp: false), isFalse);
        expect(
          await offered(connected: true, linkUp: true, afterFailedFetch: true),
          isFalse,
        );
      },
    );

    test('under a connected proxy needs a lost link', () async {
      Future<bool> underProxy(bool? linkUp) =>
          offered(connected: true, proxied: true, linkUp: linkUp);

      expect(await underProxy(null), isFalse);
      expect(await underProxy(true), isFalse);
      expect(await underProxy(false), isTrue);
    });
  });
}
