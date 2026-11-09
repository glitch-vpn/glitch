// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/net/server_relay_routes.dart';
import 'package:glitch_vpn/data/net/update_route.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn/data/vpn/server_relay.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fake_vpn_service.dart';

const _first = 'vless://uuid@a.example.com:443#A';
const _second = 'vless://uuid@b.example.com:443#B';

class _ThrowingRelayService extends FakeVpnService {
  @override
  Future<Result<ServerRelay, RelayFailure>> openRelay(
    String link, {
    VpnEngine? engine,
  }) async => throw PlatformException(code: 'UNEXPECTED', message: link);
}

void main() {
  late FakeVpnService vpn;
  late DateTime now;
  late ServerRelayRoutes routes;

  setUp(() {
    vpn = FakeVpnService();
    now = DateTime.utc(2026, 11, 9, 12);
    routes = ServerRelayRoutes(vpn: vpn, now: () => now);
  });

  tearDown(() => routes.close());

  ProxyAddress proxyOf(UpdateRoute route) => (route as RelayedUpdates).proxy;

  test('goes through the relay the core opened, at its address', () async {
    vpn.relayAddresses[_first] = 'socks5://me:secret@127.0.0.1:41000';

    final route = await routes.routeThrough(_first, EngineMode.auto);

    expect(vpn.relayLinks, [_first]);
    expect(proxyOf(route).scheme, ProxyScheme.socks5);
    expect(proxyOf(route).host, '127.0.0.1');
    expect(proxyOf(route).port, 41000);
    expect(proxyOf(route).user, 'me');
    expect(proxyOf(route).password, 'secret');
  });

  test('shows none of the login of a relay when it is printed', () async {
    vpn.relayAddresses[_first] = 'socks5://me:secret@127.0.0.1:41000';

    final route = await routes.routeThrough(_first, EngineMode.auto);

    expect(proxyOf(route).toString(), isNot(contains('secret')));
    expect(proxyOf(route).toString(), isNot(contains('me:')));
  });

  test(
    'asks the core for the engine the user pinned, and none for Auto',
    () async {
      await routes.routeThrough(_first, EngineMode.mihomo);
      await routes.routeThrough(_second, EngineMode.auto);

      expect(vpn.relayEngines, [VpnEngine.mihomo, null]);
    },
  );

  group('a relay kept for the next download', () {
    test('is reused until the window is over', () async {
      final first = await routes.routeThrough(_first, EngineMode.auto);
      now = now.add(ServerRelayRoutes.reuseWindow - const Duration(seconds: 1));
      final again = await routes.routeThrough(_first, EngineMode.auto);

      expect(again, first);
      expect(vpn.relayLinks, hasLength(1));
    });

    test('stays inside the time the core keeps an unused one', () {
      expect(ServerRelayRoutes.reuseWindow, lessThan(ServerRelay.idle));
    });

    test('is replaced when the window is over', () async {
      final first = await routes.routeThrough(_first, EngineMode.auto);
      now = now.add(ServerRelayRoutes.reuseWindow);
      final replaced = await routes.routeThrough(_first, EngineMode.auto);

      expect(replaced, isNot(first));
      expect(vpn.relayLinks, hasLength(2));
    });

    test(
      'is left open when it is replaced, for a download still on it',
      () async {
        final first = await routes.routeThrough(_first, EngineMode.auto);
        now = now.add(ServerRelayRoutes.reuseWindow);
        final replaced = await routes.routeThrough(_first, EngineMode.auto);
        await pumpEventQueue();

        expect(vpn.openRelays, [
          proxyOf(first).toStringWithLogin(),
          proxyOf(replaced).toStringWithLogin(),
        ]);
      },
    );

    test(
      'is closed once it has been retired as long as the core keeps an idle one',
      () async {
        final first = await routes.routeThrough(_first, EngineMode.auto);
        now = now.add(ServerRelayRoutes.reuseWindow);
        final second = await routes.routeThrough(_first, EngineMode.auto);

        now = now.add(ServerRelay.idle - const Duration(seconds: 1));
        await routes.routeThrough(_second, EngineMode.auto);
        await pumpEventQueue();

        expect(vpn.openRelays, contains(proxyOf(first).toStringWithLogin()));

        now = now.add(const Duration(seconds: 1));
        await routes.routeThrough(_second, EngineMode.auto);
        await pumpEventQueue();

        expect(
          vpn.openRelays,
          isNot(contains(proxyOf(first).toStringWithLogin())),
        );
        expect(vpn.openRelays, contains(proxyOf(second).toStringWithLogin()));
      },
    );

    test(
      'is left alone while it is younger than that, others closed around it',
      () async {
        final old = await routes.routeThrough(_first, EngineMode.auto);
        now = now.add(ServerRelayRoutes.reuseWindow);
        await routes.routeThrough(_first, EngineMode.auto);
        now = now.add(ServerRelay.idle);
        final young = await routes.routeThrough(_first, EngineMode.auto);
        now = now.add(const Duration(seconds: 1));
        await routes.routeThrough(_first, EngineMode.auto);
        await pumpEventQueue();

        expect(
          vpn.openRelays,
          isNot(contains(proxyOf(old).toStringWithLogin())),
        );
        expect(vpn.openRelays, contains(proxyOf(young).toStringWithLogin()));
      },
    );

    test('keeps few relays open over many reuse windows', () async {
      for (var window = 0; window < 50; window++) {
        await routes.routeThrough(_first, EngineMode.auto);
        now = now.add(ServerRelayRoutes.reuseWindow);
      }
      await routes.routeThrough(_first, EngineMode.auto);
      await pumpEventQueue();

      expect(vpn.openRelays.length, lessThanOrEqualTo(3));
    });

    test(
      'is closed with the rest, once replaced, when the routes are',
      () async {
        await routes.routeThrough(_first, EngineMode.auto);
        now = now.add(ServerRelayRoutes.reuseWindow);
        await routes.routeThrough(_first, EngineMode.auto);

        await routes.close();

        expect(vpn.openRelays, isEmpty);
      },
    );

    test('is one for each server', () async {
      final first = await routes.routeThrough(_first, EngineMode.auto);
      final second = await routes.routeThrough(_second, EngineMode.auto);

      expect(second, isNot(first));
      expect(vpn.openRelays, hasLength(2));
    });

    test('is one for each engine', () async {
      await routes.routeThrough(_first, EngineMode.xray);
      await routes.routeThrough(_first, EngineMode.mihomo);

      expect(vpn.relayEngines, [VpnEngine.xray, VpnEngine.mihomo]);
    });

    test('is opened once for requests made together', () async {
      final routesAsked = await Future.wait([
        routes.routeThrough(_first, EngineMode.auto),
        routes.routeThrough(_first, EngineMode.auto),
        routes.routeThrough(_first, EngineMode.auto),
      ]);

      expect(vpn.relayLinks, hasLength(1));
      expect(routesAsked.toSet(), hasLength(1));
    });

    test('is replaced once a download through it did not connect', () async {
      final first = await routes.routeThrough(_first, EngineMode.auto);

      routes.discard(first);
      final next = await routes.routeThrough(_first, EngineMode.auto);

      expect(next, isNot(first));
      expect(vpn.relayLinks, hasLength(2));
    });

    test('is left open when a download through it did not connect', () async {
      final first = await routes.routeThrough(_first, EngineMode.auto);

      routes.discard(first);
      await pumpEventQueue();

      expect(vpn.openRelays, [proxyOf(first).toStringWithLogin()]);
    });

    test(
      'is the newer one that stays when an older one is discarded',
      () async {
        final older = await routes.routeThrough(_first, EngineMode.auto);
        now = now.add(ServerRelayRoutes.reuseWindow);
        final newer = await routes.routeThrough(_first, EngineMode.auto);

        routes.discard(older);

        expect(await routes.routeThrough(_first, EngineMode.auto), same(newer));
        expect(vpn.relayLinks, hasLength(2));
      },
    );

    test('is handed to requests made together as one route', () async {
      final asked = await Future.wait([
        routes.routeThrough(_first, EngineMode.auto),
        routes.routeThrough(_first, EngineMode.auto),
      ]);

      expect(asked.first, same(asked.last));
    });

    test('is closed with the rest when the routes are', () async {
      await routes.routeThrough(_first, EngineMode.auto);
      await routes.routeThrough(_second, EngineMode.auto);

      await routes.close();

      expect(vpn.openRelays, isEmpty);
    });
  });

  group('a relay that cannot be had', () {
    test('is no route when the core in this build opens none', () async {
      vpn.relayRefusals[_first] = const RelaysNotInBuild();

      expect(
        await routes.routeThrough(_first, EngineMode.auto),
        isA<UnusableUpdateRoute>(),
      );
    });

    test('is no route when the core refuses the link', () async {
      vpn.relayRefusals[_first] = const RelayRefused();

      expect(
        await routes.routeThrough(_first, EngineMode.auto),
        isA<UnusableUpdateRoute>(),
      );
    });

    test('is asked for again at the next download', () async {
      vpn.relayRefusals[_first] = const RelayRefused();
      await routes.routeThrough(_first, EngineMode.auto);

      vpn.relayRefusals.clear();
      final route = await routes.routeThrough(_first, EngineMode.auto);

      expect(route, isA<RelayedUpdates>());
      expect(vpn.relayLinks, hasLength(2));
    });

    test(
      'is no route when the plugin fails in a way it does not name',
      () async {
        final failing = ServerRelayRoutes(
          vpn: _ThrowingRelayService(),
          now: () => now,
        );
        addTearDown(failing.close);

        expect(
          await failing.routeThrough(_first, EngineMode.auto),
          isA<UnusableUpdateRoute>(),
        );
      },
    );

    test('is closed and no route when its address reads as none', () async {
      vpn.relayAddresses[_first] = 'not an address';

      final route = await routes.routeThrough(_first, EngineMode.auto);

      expect(route, isA<UnusableUpdateRoute>());
      expect(vpn.openRelays, isEmpty);
    });
  });
}

extension on ProxyAddress {
  /// The address as the fake core hands it out, to name the relay still open.
  String toStringWithLogin() => '${scheme.name}://$user:$password@$host:$port';
}
