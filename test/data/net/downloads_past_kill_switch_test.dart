// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/let_through_offer.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/link_verdicts.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';
import '../../support/seed_servers.dart';
import '../../support/spent_time.dart';

final _address = Uri.parse('https://sub.example.com/sub');

String _encrypted(String host) =>
    'vless://uuid@$host:443?security=tls&sni=$host';
String _inTheClear(String host) => 'vless://uuid@$host:443';
String _asksForEchKey(String host) =>
    '${_encrypted(host)}&ech=any-name.test%2Budp%3A%2F%2F192.168.1.1%3A53';
String _xrayWireGuard(String host) {
  const key = 'AQIDBAUGBwgJCgsMDQ4PEBESExQVFhcYGRobHB0eHyA=';
  final document =
      '[{"protocol":"wireguard","settings":{"address":["10.0.0.2/32"],'
      '"peers":[{"endpoint":"$host:443","publicKey":"$key"}],'
      '"secretKey":"$key"}}]';
  return 'xray://${base64Url.encode(utf8.encode(document)).replaceAll('=', '')}';
}

/// Asks [routes] as the real transport does, and brings a list by the first
/// that a relay carries unless [reaches] is false.
class _RoutedTransport implements SubscriptionTransport {
  _RoutedTransport(this.routes);

  final UpdateRoutes routes;
  bool reaches = true;

  /// How long each download takes.
  Duration takes = Duration.zero;
  final asked = <int>[];
  var together = 0;
  var mostTogether = 0;

  @override
  Duration get totalTimeout => subscriptionTimeout;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #get) return super.noSuchMethod(invocation);
    return _get(
      invocation.positionalArguments.single as Uri,
      invocation.namedArguments[#owner] as UpdateOwner,
    );
  }

  Future<FetchResponse> _get(Uri url, UpdateOwner owner) async {
    asked.add((owner as ProviderOwner).providerId);
    mostTogether = ++together > mostTogether ? together : mostTogether;
    try {
      return await attemptAcross(
        routes.attempts(owner, url),
        (route, chosenRoute) async {
          await pumpEventQueue(times: 2);
          if (takes > Duration.zero) await Future<void>.delayed(takes);
          final came = reaches && route is RelayedUpdates;
          return (
            outcome:
                came
                    ? fetchResponse(200, body: oneServerLink)
                    : FetchResponse.failed(
                      TransportFailed(
                        TransportFailure.unreachable,
                        chosenRoute: chosenRoute,
                      ),
                    ),
            end: came ? AttemptEnd.answered : AttemptEnd.failed,
          );
        },
        refused:
            () => FetchResponse.failed(
              const TransportFailed(TransportFailure.unreachable),
            ),
      );
    } finally {
      together--;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late KillSwitchHold hold;
  late FakeVpnService vpn;
  late ProviderContainer container;
  late _RoutedTransport transport;
  late int alphaId;
  late int betaId;

  Future<int> subscription(String url) async =>
      valueOf(
        await container
            .read(subscriptionRepositoryProvider)
            .createSubscription(url),
      ).providerId;

  Future<int> add(
    int providerId,
    String host, {
    String Function(String host) link = _encrypted,
  }) => addServer(
    db,
    providerId,
    host,
    link: link(host),
    protocol:
        link == _xrayWireGuard
            ? ServerProtocol.wireguard
            : ServerProtocol.vless,
  );

  void answers(Iterable<String> hosts) =>
      vpn.pingDelays = {
        for (final host in hosts) ...{
          _encrypted(host): 50,
          _inTheClear(host): 50,
        },
      };

  Future<void> begin({
    bool carriesRelays = true,
    ConnectionPhase phase = ConnectionPhase.disconnected,
    SpentTime? time,
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    db = AppDatabase.inMemory();
    hold = KillSwitchHold(carriesRelays: carriesRelays, phase: phase);
    vpn = hold.vpn;
    container = makeContainer(
      db,
      overrides: [
        ...hold.overrides,
        firstFetchWaitProvider.overrideWithValue((_) async {}),
        if (time != null)
          newStopwatchProvider.overrideWithValue(time.newStopwatch),
        subscriptionTransportProvider.overrideWith(
          (ref) =>
              transport = _RoutedTransport(ref.watch(updateRoutesProvider)),
        ),
      ],
    );
    container.read(subscriptionTransportProvider);
    alphaId = await subscription('https://alpha.example.com/sub');
    betaId = await subscription('https://beta.example.com/sub');
  }

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await db.close();
  });

  SettingsRepository settings() => container.read(settingsRepositoryProvider);
  HomeController home() => container.read(homeControllerProvider.notifier);

  Future<void> choose(ServerSelection selection) async {
    valueOf(await settings().setUpdateServer(selection));
    // As the refresh lifecycle does while the switch holds.
    container.listen(chosenServerCarriesPastKillSwitchProvider, (_, _) {});
    await container.read(chosenServerCarriesPastKillSwitchProvider.future);
    await pumpEventQueue();
  }

  Future<List<UpdateRoute>> tried(UpdateOwner owner) =>
      container.read(updateRoutesProvider).attempts(owner, _address).toList();

  Future<DateTime?> lastFetchOf(int id) async =>
      (await container
          .read(subscriptionRepositoryProvider)
          .read(id))!.lastFetchAt;

  List<String> hostsPinged() => [
    for (final link in vpn.pingedLinks.expand((links) => links))
      Uri.parse(link).host,
  ];
  List<String> hostsRelayed() => [
    for (final link in vpn.relayLinks) Uri.parse(link).host,
  ];

  group('through the server chosen for downloads', () {
    test('downloads go on, by the schedule too, and nobody is asked', () async {
      await begin();
      final server = await add(betaId, 'beta.test');
      expect(container.read(windowsDownloadsAllowedProvider), isFalse);
      expect(container.read(windowsDownloadsHeldProvider), isTrue);

      await choose(SelectedServer(server));

      expect(container.read(windowsDownloadsAllowedProvider), isTrue);
      expect(container.read(windowsDownloadsHeldProvider), isFalse);
      container.listen(letThroughOfferedProvider, (_, _) {});
      hold.vpn.supportsFetchPass = true;
      await container.read(fetchPassSupportedProvider.future);
      expect(container.read(letThroughOfferedProvider), isFalse);

      final updated = valueOf(await home().refreshSubscription(alphaId));
      expect(updated.fetchFailed, isFalse);
      expect(hostsRelayed(), ['beta.test']);
      expect(vpn.openRelays, isEmpty, reason: 'the service has four to give');
    });

    test('a server that does not answer is named', () async {
      await begin();
      await choose(SelectedServer(await add(betaId, 'beta.test')));
      transport.reaches = false;

      final updated = valueOf(await home().refreshSubscription(alphaId));

      expect(updated.fetchFailed, isTrue);
      expect(updated.chosenRoute, UpdateRouteChoice.server);
      expect(await lastFetchOf(alphaId), isNotNull);
    });

    for (final (name, link) in [
      ('in the clear', _inTheClear),
      ('whose ECH key is asked for', _asksForEchKey),
      ('of an Xray document with WireGuard', _xrayWireGuard),
    ]) {
      test('one $name carries nothing, and the question stays', () async {
        await begin();
        await choose(
          SelectedServer(await add(betaId, 'beta.test', link: link)),
        );

        expect(container.read(windowsDownloadsAllowedProvider), isFalse);
        container.listen(letThroughOfferedProvider, (_, _) {});
        hold.vpn.supportsFetchPass = true;
        await container.read(fetchPassSupportedProvider.future);
        expect(container.read(letThroughOfferedProvider), isTrue);
        expect(
          failureOf(await home().refreshSubscription(alphaId)),
          isA<KillSwitchHolding>(),
        );
        expect(vpn.relayLinks, isEmpty);
      });
    }

    test('one that the pinned engine does not carry does not either', () async {
      await begin();
      vpn.stubVerdicts[_encrypted('beta.test')] = linkVerdictResult(
        mihomo: false,
      );
      await choose(SelectedServer(await add(betaId, 'beta.test')));
      expect(container.read(windowsDownloadsAllowedProvider), isTrue);

      await settings().setEngineMode(EngineMode.mihomo);
      await pumpEventQueue();

      expect(container.read(windowsDownloadsAllowedProvider), isFalse);
      expect(container.read(windowsDownloadsHeldProvider), isTrue);
      expect(
        failureOf(await home().refreshSubscription(alphaId)),
        isA<KillSwitchHolding>(),
      );
      expect(vpn.relayLinks, isEmpty);

      await settings().setEngineMode(EngineMode.auto);
      await pumpEventQueue();
      expect(
        valueOf(await home().refreshSubscription(alphaId)).fetchFailed,
        isFalse,
      );
      expect(vpn.relayEngines, [VpnEngine.xray]);
    });

    test('a check the core refused counts once it is made', () async {
      await begin();
      vpn.linkCheckFailed = true;
      await choose(SelectedServer(await add(betaId, 'beta.test')));
      expect(container.read(windowsDownloadsAllowedProvider), isFalse);

      vpn.linkCheckFailed = false;
      await vpn.ensureLinkVerdicts([_encrypted('beta.test')]);
      await pumpEventQueue();

      expect(container.read(windowsDownloadsAllowedProvider), isTrue);
    });

    test('of a pool those in the clear are not even pinged', () async {
      await begin();
      await add(betaId, 'clear.test', link: _inTheClear);
      await add(betaId, 'beta.test');
      answers(['clear.test', 'beta.test']);
      await choose(SelectedBalancer.ofProvider(betaId));

      final routes = await tried(const UserOwner());

      expect(routes, [isA<RelayedUpdates>()]);
      expect(hostsPinged(), ['beta.test']);
    });

    test('a kept relay goes with every report of the switch', () async {
      await begin(phase: ConnectionPhase.connected);
      await choose(SelectedServer(await add(betaId, 'beta.test')));
      final routes = container.read(updateRoutesProvider);
      Future<void> download() =>
          routes.attempts(const UserOwner(), _address).take(1).drain();
      await download();
      await download();
      expect(vpn.relayLinks, hasLength(1));

      vpn.reportBlock(on: true, linkRelay: true);
      await pumpEventQueue();
      expect(vpn.openRelays, isEmpty);
      await download();
      expect(vpn.relayLinks, hasLength(2));

      hold.phase = ConnectionPhase.disconnected;
      await pumpEventQueue();
      expect(vpn.openRelays, isEmpty);
    });

    test('an older service and a turn-on not kept yet hold as ever', () async {
      await begin(carriesRelays: false);
      await choose(SelectedServer(await add(betaId, 'beta.test')));
      expect(container.read(windowsDownloadsAllowedProvider), isFalse);
      expect(await tried(const UserOwner()), isEmpty);

      hold.killSwitch.report(
        const WindowsKillSwitchState(
          service: WindowsServicePresence.running,
          on: true,
          linkRelay: true,
          awaitingKeep: 9,
          trial: 1,
          reported: true,
        ),
      );
      expect(container.read(windowsDownloadsAllowedProvider), isFalse);
      expect(await tried(const UserOwner()), isEmpty);
    });

    test('a stopped service is started by a press', () async {
      await begin();
      valueOf(
        await settings().setUpdateServer(
          SelectedServer(await add(betaId, 'beta.test')),
        ),
      );
      hold.killSwitch
        ..report(
          const WindowsKillSwitchState(
            service: WindowsServicePresence.stopped,
            on: true,
          ),
        )
        ..onStart = const WindowsKillSwitchState(
          service: WindowsServicePresence.running,
          on: true,
          linkRelay: true,
          reported: true,
        );
      expect(container.read(windowsDownloadsAllowedProvider), isFalse);
      expect(hold.killSwitch.starts, 0);

      expect(await home().refreshWithoutAsking({alphaId}), isEmpty);
      expect(hold.killSwitch.starts, 1);
      expect(
        valueOf(await home().refreshSubscription(alphaId)).fetchFailed,
        isFalse,
      );
    });
  });

  group('with «Directly» a press', () {
    test('goes through the subscription\'s own servers alone', () async {
      await begin();
      await add(alphaId, 'alpha.test');
      await add(alphaId, 'clear.test', link: _inTheClear);
      await add(betaId, 'beta.test');
      answers(['alpha.test', 'clear.test', 'beta.test']);

      final updating = home().refreshWithoutAsking({alphaId});
      expect(container.read(homeControllerProvider).refreshing, {alphaId});
      final brought = await updating;

      expect(brought.keys, [alphaId]);
      expect(hostsPinged(), ['alpha.test']);
      expect(hostsRelayed(), ['alpha.test']);
      expect(await lastFetchOf(alphaId), isNotNull);
      expect(container.read(homeControllerProvider).refreshing, isEmpty);
      expect(vpn.openRelays, isEmpty);
    });

    test(
      'leaves what none of them brought as it was, for the question',
      () async {
        await begin();
        for (var n = 0; n < 5; n++) {
          await add(alphaId, 'alpha-$n.test');
        }
        answers([for (var n = 0; n < 5; n++) 'alpha-$n.test']);
        transport.reaches = false;
        Future<Subscription?> row() =>
            container.read(subscriptionRepositoryProvider).read(alphaId);
        final before = await row();

        expect(await home().refreshWithoutAsking({alphaId}), isEmpty);

        expect(vpn.relayLinks, hasLength(3));
        expect(await row(), before);
        expect(container.read(homeControllerProvider).refreshing, isEmpty);
      },
    );

    test('asks nobody where there is no server that may carry it', () async {
      await begin();
      vpn.stubVerdicts[_encrypted('neither.test')] = linkVerdictResult(
        xray: false,
        mihomo: false,
      );
      await add(alphaId, 'neither.test');
      await add(alphaId, 'clear.test', link: _inTheClear);
      await add(alphaId, 'ech.test', link: _asksForEchKey);
      await add(alphaId, 'wireguard.test', link: _xrayWireGuard);

      expect(await home().refreshWithoutAsking({alphaId, betaId}), isEmpty);
      expect(vpn.pingedLinks, isEmpty);
      expect(transport.asked, isEmpty);
    });

    test(
      'of all tries a few subscriptions at a time and says which came',
      () async {
        await begin();
        final ids = [
          alphaId,
          for (var n = 0; n < 6; n++)
            await subscription('https://panel-$n.example.com/sub'),
        ];
        for (final id in ids) {
          await add(id, 'server-$id.test');
        }
        answers([for (final id in ids) 'server-$id.test']);

        final brought = await home().refreshWithoutAsking({...ids, betaId});

        expect(brought.keys, unorderedEquals(ids));
        expect(transport.mostTogether, lessThanOrEqualTo(3));
      },
    );

    test('of all begins none after ten seconds, however many came', () async {
      final time = SpentTime();
      await begin(time: time);
      final ids = [
        for (var n = 0; n < 30; n++)
          await subscription('https://panel-$n.example.com/sub'),
      ];
      for (final id in ids) {
        await add(id, 'server-$id.test');
      }
      answers([for (final id in ids) 'server-$id.test']);
      transport.takes = const Duration(seconds: 3);
      late EveryRefresh brought;

      final took = await time.of(() async {
        brought = await home().refreshWithoutAsking({...ids});
      });

      expect(took, const Duration(seconds: 12));
      expect(brought, hasLength(12));
      expect(transport.asked, hasLength(12));
    });

    test('is the only one to: the schedule has no way', () async {
      await begin();
      await add(alphaId, 'alpha.test');
      answers(['alpha.test']);

      expect(container.read(windowsDownloadsAllowedProvider), isFalse);
      expect(await tried(ProviderOwner(alphaId)), isEmpty);
      await container.read(refreshSchedulerProvider).refreshDueNow();
      expect(transport.asked, isEmpty);
      expect(vpn.pingedLinks, isEmpty);
    });

    test('keeps «Through my proxy» to the question', () async {
      await begin();
      await add(alphaId, 'alpha.test');
      answers(['alpha.test']);
      valueOf(
        await settings().setUpdateRoute(
          UpdateRouteChoice.proxy,
          proxy: 'socks5://127.0.0.1:1080',
        ),
      );

      expect(await home().refreshWithoutAsking({alphaId}), isEmpty);
      expect(transport.asked, isEmpty);
    });
  });

  group('a press while a connect runs', () {
    for (final (phase, came) in [
      (ConnectionPhase.connected, isEmpty),
      (ConnectionPhase.error, isNotEmpty),
    ]) {
      test('waits for it, the button turning, and ${phase.name} decides the '
          'way', () async {
        await begin(phase: ConnectionPhase.connecting);
        await add(alphaId, 'alpha.test');
        answers(['alpha.test']);
        var done = false;
        final updating = home().refreshWithoutAsking({alphaId})
          ..whenComplete(() => done = true).ignore();
        await pumpEventQueue();
        expect(done, isFalse);
        expect(container.read(homeControllerProvider).refreshing, {alphaId});
        expect(transport.asked, isEmpty);

        hold.phase = phase;
        expect((await updating).keys, came);
        expect(container.read(homeControllerProvider).refreshing, isEmpty);
      });
    }

    for (final replaces in [false, true]) {
      final name = replaces ? 'a link put in place of another' : 'an add';
      Future<Result<FirstFetch, RepositoryFailure>> press() =>
          replaces
              ? home().replaceSubscriptionLink(alphaId, '$_address')
              : home().addSubscription('$_address');
      Future<Set<String>> addresses() async => {
        for (final row in await db.select(db.subscriptions).get()) row.url,
      };

      test('$name waits too, and one that failed leaves nothing stored '
          'and nothing asked', () async {
        await begin(phase: ConnectionPhase.connecting);
        final before = await addresses();
        var isDone = false;
        final adding = press()..whenComplete(() => isDone = true).ignore();
        await pumpEventQueue();
        expect(isDone, isFalse);
        expect(await addresses(), before);

        hold.phase = ConnectionPhase.error;
        expect(failureOf(await adding), isA<KillSwitchHolding>());
        expect(await addresses(), before);
        expect(transport.asked, isEmpty);
      });

      test('$name goes on once the VPN is up', () async {
        await begin(phase: ConnectionPhase.connecting);
        final adding = press();
        await pumpEventQueue();
        expect(transport.asked, isEmpty);

        hold.phase = ConnectionPhase.connected;
        await adding;
        expect(await addresses(), contains('$_address'));
        expect(transport.asked, isNotEmpty);
      });
    }
  });
}
