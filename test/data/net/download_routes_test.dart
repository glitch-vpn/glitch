// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/net/download_routes.dart';
import 'package:glitch/data/net/server_relay_routes.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/update_route_resetter.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/server_relay.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show LinkCheckCode, VpnEngine;
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/link_verdicts.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';
import '../../support/seed_servers.dart';
import '../../support/spent_time.dart';

String _linkOf(String host) => 'vless://uuid@$host:443';

final _subscription = Uri.parse('https://sub.example.com/sub');

void main() {
  late AppDatabase db;
  late FakeVpnService vpn;
  late SettingsRepository settings;
  late ConfigRepository configs;
  late UpdateRouteResetter resetter;
  late ServerRelayRoutes relays;
  late DownloadRoutes routes;
  late DateTime now;
  late int ownId;
  late int alphaId;
  late int betaId;
  late int emptyId;
  final servers = <String, int>{};

  Future<int> providerNamed(String name) => db
      .into(db.providers)
      .insert(
        ProvidersCompanion.insert(name: name, kind: ProviderKind.subscription),
      );

  Future<void> add(int providerId, String host) async =>
      servers[host] = await addServer(
        db,
        providerId,
        host,
        link: _linkOf(host),
      );

  setUp(() async {
    servers.clear();
    db = AppDatabase.inMemory();
    vpn = FakeVpnService(engines: {...VpnEngine.values});
    settings = SettingsRepository(db);
    configs = ConfigRepository(db, ActiveConnection(vpn, settings));
    resetter = UpdateRouteResetter(db, announced: configs.updateRouteResets)
      ..start();
    now = DateTime.utc(2026, 11, 9, 12);
    relays = ServerRelayRoutes(vpn: vpn, now: () => now);
    routes = DownloadRoutes(
      settings: settings,
      configs: configs,
      resetter: resetter,
      relays: relays,
      vpn: vpn,
      now: () => now,
    );
    ownId =
        (await (db.select(db.providers)..where(
              (p) => p.kind.equalsValue(ProviderKind.manual),
            )).getSingle())
            .id;
    alphaId = await providerNamed('Alpha');
    betaId = await providerNamed('Beta');
    emptyId = await providerNamed('Empty');
    await add(ownId, 'own-1.example.com');
    await add(ownId, 'own-2.example.com');
    await add(alphaId, 'alpha-1.example.com');
    await add(alphaId, 'alpha-2.example.com');
    await add(alphaId, 'alpha-3.example.com');
    await add(alphaId, 'alpha-4.example.com');
    await add(betaId, 'beta-1.example.com');
    vpn.pingDelays = {for (final host in servers.keys) _linkOf(host): 100};
  });

  tearDown(() async {
    await relays.close();
    await resetter.close();
    await db.close();
  });

  Future<List<UpdateRoute>> tried(UpdateOwner owner, [Uri? url]) =>
      routes.attempts(owner, url ?? _subscription).toList();

  /// The links the relays went through, in order.
  List<String> hostsRelayed() => [
    for (final link in vpn.relayLinks) Uri.parse(link).host,
  ];

  void answerWith(Map<String, int> delays) =>
      vpn.pingDelays = {
        for (final MapEntry(:key, :value) in delays.entries)
          _linkOf(key): value,
      };

  Future<void> goAdvanced() => settings.setDesktopAdvanced(true);

  Future<void> chooseServer(ServerSelection selection) async =>
      valueOf(await settings.setUpdateServer(selection));

  group('downloading directly', () {
    test('falls back the same way in Advanced', () async {
      await goAdvanced();
      answerWith({'alpha-1.example.com': 80, 'alpha-2.example.com': 20});

      final attempts = await tried(ProviderOwner(alphaId));

      expect(attempts.first, const DirectUpdates());
      expect(attempts.skip(1), everyElement(isA<RelayedUpdates>()));
      expect(hostsRelayed(), ['alpha-1.example.com', 'alpha-2.example.com']);
    });

    test(
      'is the direct route first in Standard, and costs nothing while it connects',
      () async {
        final first =
            await routes.attempts(ProviderOwner(alphaId), _subscription).first;

        expect(first, const DirectUpdates());
        expect(vpn.pingedLinks, isEmpty);
        expect(vpn.relayLinks, isEmpty);
      },
    );

    test(
      'falls back to the provider\'s servers in Standard, as they answer',
      () async {
        answerWith({
          'alpha-1.example.com': 80,
          'alpha-2.example.com': 20,
          'alpha-3.example.com': 50,
        });

        final attempts = await tried(ProviderOwner(alphaId));

        expect(attempts, hasLength(4));
        expect(attempts.first, const DirectUpdates());
        expect(attempts.skip(1), everyElement(isA<RelayedUpdates>()));
        expect(hostsRelayed(), [
          'alpha-1.example.com',
          'alpha-2.example.com',
          'alpha-3.example.com',
        ]);
      },
    );

    test('tries the servers the core could not measure after those that '
        'answered, and never a dead one', () async {
      answerWith({'alpha-4.example.com': 80, 'alpha-3.example.com': 20});
      vpn.unmeasuredLinks = {_linkOf('alpha-1.example.com')};

      await tried(ProviderOwner(alphaId));

      expect(hostsRelayed(), [
        'alpha-3.example.com',
        'alpha-4.example.com',
        'alpha-1.example.com',
      ]);
    });

    test(
      'never lets a provider\'s address reach another provider\'s servers or the user\'s',
      () async {
        await tried(ProviderOwner(alphaId));

        expect(vpn.pingedForCut, everyElement(isFalse));
        expect(vpn.pingedLinks.first, [
          for (final host in servers.keys)
            if (host.startsWith('alpha-')) _linkOf(host),
        ]);
        expect(hostsRelayed(), everyElement(startsWith('alpha-')));
      },
    );

    test(
      'falls back for the user\'s own downloads through the user\'s own servers',
      () async {
        await tried(const UserOwner());

        expect(vpn.pingedLinks.first, [
          _linkOf('own-1.example.com'),
          _linkOf('own-2.example.com'),
        ]);
        expect(hostsRelayed(), everyElement(startsWith('own-')));
      },
    );

    test('pings the user’s probe address', () async {
      await settings.setProbeAddress('https://probe.example.com/204');

      await tried(ProviderOwner(alphaId));

      expect(vpn.pingedProbeUrls.toSet(), {'https://probe.example.com/204'});
    });

    test('goes through three servers at the most', () async {
      final attempts = await tried(ProviderOwner(alphaId));

      expect(attempts, hasLength(1 + DownloadRoutes.maximumServerAttempts));
      expect(vpn.relayLinks, hasLength(DownloadRoutes.maximumServerAttempts));
    });

    group('with servers only the running session still holds', () {
      Future<void> drop(List<String> hosts) => (db.update(db.servers)..where(
        (row) => row.id.isIn([for (final host in hosts) servers[host]!]),
      )).write(const ServersCompanion(pendingRemoval: Value(true)));

      test('asks none of them while there are others', () async {
        await drop(['alpha-1.example.com']);
        answerWith({'alpha-1.example.com': 5, 'alpha-2.example.com': 50});

        await tried(ProviderOwner(alphaId));
        expect(hostsRelayed(), ['alpha-2.example.com']);

        for (final choice in [
          SelectedBalancer.ofProvider(alphaId),
          const SelectedAllProviders(),
        ]) {
          vpn.relayLinks.clear();
          await chooseServer(choice);
          await tried(const UserOwner());
          expect(hostsRelayed(), ['alpha-2.example.com']);
        }
      });

      test('asks them where there are no others', () async {
        await drop(['beta-1.example.com']);

        await tried(ProviderOwner(betaId));
        expect(hostsRelayed(), ['beta-1.example.com']);

        vpn.relayLinks.clear();
        await chooseServer(SelectedBalancer.ofProvider(betaId));
        await tried(const UserOwner());
        expect(hostsRelayed(), ['beta-1.example.com']);
      });

      test('brings a built-in geo file through them only where there are no '
          'others', () async {
        final others = [
          for (final host in servers.keys)
            if (host != 'alpha-3.example.com') host,
        ];
        await drop(others);

        await tried(const UserOwner(), Uri.parse(builtInGeoip.url));
        expect(hostsRelayed(), ['alpha-3.example.com']);

        vpn.relayLinks.clear();
        await drop(['alpha-3.example.com']);
        await tried(const UserOwner(), Uri.parse(builtInGeoip.url));
        expect(vpn.relayLinks, hasLength(DownloadRoutes.maximumServerAttempts));
      });
    });

    test('leaves out a server that does not answer the ping', () async {
      answerWith({'alpha-3.example.com': 40});

      final attempts = await tried(ProviderOwner(alphaId));

      expect(attempts, hasLength(2));
      expect(hostsRelayed(), ['alpha-3.example.com']);
    });

    test(
      'leaves the failure as it was when the provider has no server',
      () async {
        expect(await tried(ProviderOwner(emptyId)), [const DirectUpdates()]);
        expect(vpn.pingedLinks, isEmpty);
      },
    );

    test('leaves the failure as it was when no server answers', () async {
      answerWith({});

      expect(await tried(ProviderOwner(alphaId)), [const DirectUpdates()]);
      expect(vpn.relayLinks, isEmpty);
    });

    test(
      'leaves the failure as it was when the core refuses the ping run',
      () async {
        vpn.pingRunFailed = true;

        expect(await tried(ProviderOwner(alphaId)), [const DirectUpdates()]);
      },
    );

    test('asks a pool once for the downloads of one refresh', () async {
      Future<void> download() =>
          routes
              .attempts(ProviderOwner(alphaId), _subscription)
              .take(2)
              .drain();
      await download();
      now = now.add(const Duration(seconds: 10));
      await download();

      expect(vpn.pingedLinks, hasLength(1));

      now = now.add(ServerRelayRoutes.reuseWindow);
      await download();

      expect(vpn.pingedLinks, hasLength(2));
    });

    test('pings and relays on the engine the user pinned', () async {
      await settings.setEngineMode(EngineMode.mihomo);

      await tried(ProviderOwner(alphaId));

      expect(vpn.pingedEngines.toSet(), {VpnEngine.mihomo});
      expect(vpn.relayEngines, everyElement(VpnEngine.mihomo));
    });

    test('opens another relay for a server that did not connect', () async {
      await tried(ProviderOwner(alphaId));
      final firstRun = vpn.relayLinks.length;

      await tried(ProviderOwner(alphaId));

      expect(vpn.relayLinks, hasLength(2 * firstRun));
    });

    test(
      'closes the relay of a server that did not bring the download',
      () async {
        await tried(ProviderOwner(alphaId));

        expect(vpn.relayLinks, hasLength(DownloadRoutes.maximumServerAttempts));
        expect(vpn.openRelays, isEmpty);
      },
    );

    test('keeps the relay of the server that carried the download', () async {
      final routesAsked = routes
          .attempts(ProviderOwner(alphaId), _subscription)
          .take(2);

      expect(await routesAsked.toList(), hasLength(2));
      expect(vpn.openRelays, hasLength(1));
    });

    test('tries the next server when a relay is refused', () async {
      answerWith({'alpha-1.example.com': 10, 'alpha-2.example.com': 20});
      vpn.relayRefusals[_linkOf('alpha-1.example.com')] = const RelayRefused();

      final attempts = await tried(ProviderOwner(alphaId));

      expect(attempts, [
        const DirectUpdates(),
        const UnusableUpdateRoute(UpdateRouteChoice.server),
        isA<RelayedUpdates>(),
      ]);
    });
  });

  group('goes on the engine that carries the server', () {
    final mihomoOnly = linkVerdictResult(
      xray: false,
      xrayCode: LinkCheckCode.unsafe,
    );
    final alpha1 = _linkOf('alpha-1.example.com');
    final alpha2 = _linkOf('alpha-2.example.com');

    test('of a server chosen for downloads', () async {
      vpn.stubVerdicts[alpha1] = mihomoOnly;
      await chooseServer(SelectedServer(servers['alpha-1.example.com']!));

      expect(await tried(const UserOwner()), [isA<RelayedUpdates>()]);
      expect(vpn.relayEngines, [VpnEngine.mihomo]);
    });

    test('of each server of a pool, pings and relays alike', () async {
      vpn.stubVerdicts[alpha1] = mihomoOnly;
      answerWith({'alpha-1.example.com': 10, 'alpha-2.example.com': 20});

      await tried(ProviderOwner(alphaId));

      for (final (index, links) in vpn.pingedLinks.indexed) {
        expect(
          links.contains(alpha1),
          vpn.pingedEngines[index] == VpnEngine.mihomo,
        );
      }
      expect(Map.fromIterables(vpn.relayLinks, vpn.relayEngines), {
        alpha1: VpnEngine.mihomo,
        alpha2: VpnEngine.xray,
      });
    });

    test('and leaves out one that the pinned engine does not carry', () async {
      vpn.stubVerdicts[alpha1] = mihomoOnly;
      await settings.setEngineMode(EngineMode.xray);

      await tried(ProviderOwner(alphaId));
      expect(vpn.pingedLinks.expand((links) => links), isNot(contains(alpha1)));
      expect(vpn.relayLinks, isNot(contains(alpha1)));
      expect(vpn.relayLinks, hasLength(3));

      vpn.relayLinks.clear();
      await chooseServer(SelectedServer(servers['alpha-1.example.com']!));
      expect(await tried(const UserOwner()), [
        const UnusableUpdateRoute(UpdateRouteChoice.server),
      ]);
      expect(vpn.relayLinks, isEmpty);
    });

    test('and a built-in geo address passes over one of those', () async {
      vpn.stubVerdicts[_linkOf('own-1.example.com')] = mihomoOnly;
      await settings.setEngineMode(EngineMode.xray);

      await tried(const UserOwner(), Uri.parse(builtInGeoip.url));

      expect(hostsRelayed(), [
        'own-2.example.com',
        'alpha-1.example.com',
        'alpha-2.example.com',
      ]);
    });

    test('and tries none where the core does not say which', () async {
      vpn.linkCheckFailed = true;
      expect(await tried(ProviderOwner(alphaId)), [const DirectUpdates()]);
      expect(vpn.pingedLinks, isEmpty);

      vpn.linkCheckFailed = false;
      expect(await tried(ProviderOwner(alphaId)), hasLength(4));
    });
  });

  group('a pool of many servers', () {
    String linkOf(int n, {String? host}) =>
        'vless://uuid-$n@${host ?? 'many-$n.test'}:443?security=tls';
    Future<void> addMany(int count, {String Function(int n)? hostOf}) =>
        db.batch(
          (batch) => batch.insertAll(db.servers, [
            for (var n = 0; n < count; n++)
              ServersCompanion.insert(
                providerId: emptyId,
                rawLink: linkOf(n, host: hostOf?.call(n)),
                protocol: ServerProtocol.vless,
                name: 'Many $n',
                host: hostOf?.call(n) ?? 'many-$n.test',
                port: 443,
                addedAt: DateTime.utc(2026, 8, 2),
              ),
          ]),
        );
    String user(String link) => Uri.parse(link).userInfo;
    void allAnswer(int count) =>
        vpn.pingDelays = {for (var n = 0; n < count; n++) linkOf(n): 50};
    Future<void> measured(int n, {int? milliseconds}) =>
        (db.update(db.servers)
          ..where((row) => row.name.equals('Many $n'))).write(
          ServersCompanion(
            alive: Value(milliseconds != null),
            lastPingMs: Value(milliseconds),
          ),
        );
    Future<SavedServer> many(int n) =>
        (db.select(db.servers)
          ..where((row) => row.name.equals('Many $n'))).getSingle();

    /// Adds the link of [server] to another subscription and gives the row's id.
    Future<int> addToAnother(SavedServer server) => db
        .into(db.servers)
        .insert(
          server
              .toCompanion(false)
              .copyWith(id: const Value.absent(), providerId: Value(betaId)),
        );
    Future<void> download() =>
        routes.attempts(ProviderOwner(emptyId), _subscription).take(2).drain();
    Set<int> asked() => {
      for (final link in vpn.pingedLinks.expand((links) => links))
        int.parse(user(link).substring('uuid-'.length)),
    };
    Set<int> between(int first, int end) => {
      for (var n = first; n < end; n++) n,
    };

    DownloadRoutes routesWhere(DownloadsOut Function() downloadsOut) =>
        DownloadRoutes(
          settings: settings,
          configs: configs,
          resetter: resetter,
          relays: relays,
          vpn: vpn,
          downloadsOut: downloadsOut,
        );
    DownloadRoutes pastTheSwitch() =>
        routesWhere(() => DownloadsOut.throughServers);

    /// What a press on Update tries within [limit] while the kill switch holds
    /// and the question is next.
    Future<List<UpdateRoute>> pressed(Duration limit) =>
        pastTheSwitch()
            .attempts(
              ProviderOwner(
                emptyId,
                throughItsServers: ServerSearch(limit: limit),
              ),
              _subscription,
            )
            .toList();

    test('asks eight of four thousand where one of them answers', () async {
      await addMany(4000);
      allAnswer(4000);
      await download();
      expect(vpn.pingedLinks.single, hasLength(8));

      vpn.pingedLinks.clear();
      await chooseServer(const SelectedAllProviders());
      await routes.attempts(const UserOwner(), _subscription).take(1).drain();
      expect(vpn.pingedLinks.single, hasLength(8));
    });

    test('asks the server used last and the best known before the others, and '
        'those that failed last', () async {
      await addMany(12);
      for (var n = 0; n < 6; n++) {
        await measured(n);
      }
      await measured(8, milliseconds: 90);
      await measured(9, milliseconds: 20);
      final used = await many(11);
      valueOf(await settings.setSelection(SelectedServer(used.id)));

      await download();

      expect(vpn.pingedLinks.first.map(user), [
        for (final n in [11, 9, 8, 6, 7, 10, 0, 1]) 'uuid-$n',
      ]);
    });

    test('asks the server chosen in another subscription first', () async {
      await addMany(12);
      final chosen = await addToAnother(await many(11));
      valueOf(await settings.setSelection(SelectedServer(chosen)));

      await download();

      expect(vpn.pingedLinks.first.first, linkOf(11));
    });

    test('asks different hosts before several servers of one', () async {
      await addMany(30, hostOf: (n) => n < 24 ? 'one.test' : 'host-$n.test');

      await download();

      expect(vpn.pingedLinks.first.map(user), [
        for (final n in [0, 24, 25, 26, 27, 28, 29, 1]) 'uuid-$n',
      ]);
    });

    test(
      'takes the first that answers and ends the pings of the rest',
      () async {
        await addMany(20);
        vpn.holdPingRun = true;
        final attempts = StreamIterator(
          routes.attempts(ProviderOwner(emptyId), _subscription),
        );
        addTearDown(attempts.cancel);
        await attempts.moveNext();
        final next = attempts.moveNext();
        while (vpn.pingedLinks.isEmpty) {
          await Future<void>.delayed(Duration.zero);
        }
        vpn
          ..emitPing(index: 2, alive: false)
          ..emitPing(index: 5, alive: true, delayMs: 900);

        expect(await next, isTrue);
        expect(attempts.current, isA<RelayedUpdates>());
        expect(vpn.pingSubscriptionCancelled, isTrue);
        expect(user(vpn.relayLinks.single), 'uuid-5');
      },
    );

    test('asks the rest again when the first that answered fails', () async {
      await addMany(20);
      allAnswer(20);
      await tried(ProviderOwner(emptyId));

      expect(vpn.pingedLinks.map((links) => links.length), [8, 7, 6]);
      expect(vpn.relayLinks.map(user), ['uuid-0', 'uuid-1', 'uuid-2']);
    });

    test('goes on to the next eight where none answers, and never through the '
        'whole list', () async {
      await addMany(60);

      expect(await tried(ProviderOwner(emptyId)), [const DirectUpdates()]);
      expect(vpn.pingedLinks.map((links) => links.length), List.filled(6, 8));
      expect(asked(), between(0, 48));

      vpn.pingedLinks.clear();
      await tried(ProviderOwner(emptyId));
      expect(vpn.pingedLinks.first.map(user), [
        for (var n = 48; n < 56; n++) 'uuid-$n',
      ]);
      expect(asked(), containsAll(between(48, 60)));
      expect(asked(), containsAll(between(0, 8)), reason: 'then the oldest');
    });

    test('finds the one that lives behind the best known that died', () async {
      await addMany(20);
      for (var n = 0; n < 8; n++) {
        await measured(n, milliseconds: 10 + n);
      }
      vpn.pingDelays = {linkOf(15): 50};

      expect(await tried(ProviderOwner(emptyId)), hasLength(2));
      expect(vpn.relayLinks.map(user), ['uuid-15']);
    });

    test(
      'puts one that answers and brings nothing behind the others',
      () async {
        await addMany(8);
        allAnswer(8);
        await tried(ProviderOwner(emptyId));
        await tried(ProviderOwner(emptyId));
        await tried(ProviderOwner(emptyId));

        expect(vpn.relayLinks.map(user), [
          for (final n in [0, 1, 2, 3, 4, 5, 6, 7]) 'uuid-$n',
          'uuid-0',
        ]);
      },
    );

    test('keeps no failure for the next press', () async {
      await addMany(3);
      expect(await tried(ProviderOwner(emptyId)), [const DirectUpdates()]);

      allAnswer(3);
      now = now.add(const Duration(seconds: 1));

      expect(await tried(ProviderOwner(emptyId)), hasLength(4));
    });

    test('goes by the last ping over every eight, and past the best eight that '
        'gave nothing by the longest ago asked', () async {
      await addMany(120);
      // The slowest stands first in the store.
      for (var n = 0; n < 60; n++) {
        await measured(n, milliseconds: 600 - n);
      }
      final byPing = [
        for (var n = 59; n >= 0; n--) 'uuid-$n',
        for (var n = 60; n < 120; n++) 'uuid-$n',
      ];
      List<String> links() => [
        for (final links in vpn.pingedLinks) ...links.map(user),
      ];

      await tried(ProviderOwner(emptyId));
      expect(links(), byPing.take(48));

      for (final turns in [
        [48, 0, 56, 8, 64, 16],
        [72, 0, 80, 24, 88, 32],
      ]) {
        vpn.pingedLinks.clear();
        await tried(ProviderOwner(emptyId));
        expect(links(), [
          for (final from in turns) ...byPing.skip(from).take(8),
        ]);
      }
    });

    group('after a try without a network', () {
      /// The turn, from one, that found a server, null where none did.
      Future<int?> turnThatFinds(UpdateOwner owner) async {
        now = now.add(const Duration(minutes: 1));
        vpn.pingedLinks.clear();
        vpn.relayLinks.clear();
        await routes.attempts(owner, _subscription).take(2).drain();
        return vpn.relayLinks.isEmpty ? null : vpn.pingedLinks.length;
      }

      void onlyAnswer(Iterable<int> live) =>
          vpn.pingDelays = {for (final n in live) linkOf(n): 50};

      for (final (count, live) in [
        (50, 5),
        (200, 20),
        (1000, 40),
        (4000, 40),
      ]) {
        test('finds the $live of $count that answered before by the second '
            'turn', () async {
          await addMany(count);
          for (var n = 0; n < live; n++) {
            await measured(n, milliseconds: 10 + n);
          }
          final owner = ProviderOwner(emptyId);
          for (var tries = 1; tries <= 3; tries++) {
            onlyAnswer([]);
            expect(await turnThatFinds(owner), isNull);
          }

          onlyAnswer(between(0, live));
          expect(await turnThatFinds(owner), lessThanOrEqualTo(2));
        });
      }

      for (final count in [200, 1000, 4000]) {
        test('finds those of $count behind the best 24, blocked for good, by '
            'the second download', () async {
          await addMany(count);
          for (var n = 0; n < 48; n++) {
            await measured(n, milliseconds: 10 + n);
          }
          final owner = ProviderOwner(emptyId);
          onlyAnswer([]);
          expect(await turnThatFinds(owner), isNull);

          onlyAnswer(between(24, 48));
          await turnThatFinds(owner);
          expect(await turnThatFinds(owner), isNotNull);
        });
      }

      test('asks the server that carried the last download first', () async {
        await addMany(200);
        onlyAnswer([20]);
        expect(await turnThatFinds(ProviderOwner(emptyId)), 3);
        onlyAnswer([]);
        await turnThatFinds(ProviderOwner(emptyId));

        onlyAnswer([20]);
        expect(await turnThatFinds(ProviderOwner(emptyId)), 1);
      });

      test('asks one that answered a ping by hand first', () async {
        await addMany(200);
        onlyAnswer([]);
        await turnThatFinds(ProviderOwner(emptyId));
        await (db.update(db.servers)
          ..where((row) => row.name.equals('Many 30'))).write(
          ServersCompanion(
            alive: const Value(true),
            lastPingMs: const Value(900),
            lastPingAt: Value(now.add(const Duration(seconds: 1))),
          ),
        );

        onlyAnswer([30]);
        expect(await turnThatFinds(ProviderOwner(emptyId)), 1);
      });

      for (final isOfAnother in [false, true]) {
        test(
          'asks the one the session is on first'
          '${isOfAnother ? ', connected from another subscription' : ''}',
          () async {
            await addMany(200);
            onlyAnswer([]);
            await turnThatFinds(ProviderOwner(emptyId));
            final row = await many(30);
            await settings.setConnectedServerIds([
              isOfAnother ? await addToAnother(row) : row.id,
            ]);
            vpn
              ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected)
              ..reportedSelection = VpnServerSelection(
                engine: 'xray',
                strategy: '',
                total: 1,
                selected: VpnServerInfo(
                  index: 0,
                  name: row.name,
                  host: row.host,
                  port: row.port,
                  protocol: 'vless',
                ),
                servers: const [],
                at: now,
              );

            onlyAnswer([30]);
            expect(await turnThatFinds(ProviderOwner(emptyId)), 1);
          },
        );
      }
    });

    test('goes through a pool whose best known are blocked for good, with '
        'eight that answer every ping and bring nothing', () async {
      await addMany(200);
      for (var n = 0; n < 16; n++) {
        await measured(n, milliseconds: 10 + n);
      }
      vpn.pingDelays = {
        for (var n = 8; n < 16; n++) linkOf(n): 10,
        linkOf(199): 50,
      };

      var downloads = 0;
      while (!vpn.relayLinks.contains(linkOf(199))) {
        await tried(ProviderOwner(emptyId));
        expect(++downloads, lessThan(12));
      }
      expect(
        vpn.pingedLinks.map((links) => links.length),
        everyElement(lessThanOrEqualTo(8)),
      );
    });

    test('says nothing of the servers where the run was refused', () async {
      await addMany(20);
      vpn.pingRunFailed = true;
      await tried(ProviderOwner(emptyId));
      await tried(ProviderOwner(emptyId));

      expect(asked(), between(0, 8));
    });

    group('by a clock', () {
      late SpentTime time;
      setUp(() => time = SpentTime());

      Future<Duration> timeOf(
        Future<void> Function(DownloadRoutes routes) download, {
        DownloadsOut out = DownloadsOut.freely,
      }) => time.of(
        () => download(
          DownloadRoutes(
            settings: settings,
            configs: configs,
            resetter: resetter,
            relays: relays,
            vpn: vpn,
            downloadsOut: () => out,
            now: () => now,
            newStopwatch: time.newStopwatch,
          ),
        ),
      );

      Future<void> hanging(
        DownloadRoutes routes,
        List<UpdateRoute> tried, {
        required Duration silence,
      }) => attemptAcross<void>(
        routes.attempts(ProviderOwner(emptyId), _subscription),
        (route, _) async {
          tried.add(route);
          if (route is RelayedUpdates) await Future<void>.delayed(silence);
          return (outcome: null, end: AttemptEnd.failed);
        },
      );

      for (final seconds in [10, 15]) {
        test('three servers that hang have $seconds seconds of silence '
            'each', () async {
          await addMany(3);
          allAnswer(3);
          final tried = <UpdateRoute>[];

          final took = await timeOf(
            (routes) =>
                hanging(routes, tried, silence: Duration(seconds: seconds)),
          );

          expect(tried.skip(1), hasLength(3));
          expect(
            tried.whereType<RelayedUpdates>().map((route) => route.search),
            everyElement(isNull),
          );
          expect(took, Duration(seconds: 3 * seconds));
        });
      }

      test('with the kill switch on, Auto stops after 30 seconds even '
          'with servers left to ask', () async {
        await addMany(48);
        await chooseServer(SelectedBalancer.ofProvider(emptyId));
        vpn.holdPingRun = true;

        final took = await timeOf(
          (routes) =>
              routes.attempts(ProviderOwner(emptyId), _subscription).drain(),
          out: DownloadsOut.throughServers,
        );

        expect(took, const Duration(seconds: 30));
        expect(vpn.pingedLinks.map((links) => links.length), [8, 8, 8]);
      });

      for (final count in [1, 50, 4000]) {
        test('$count servers that never answer hold a download for half a '
            'minute at the most, and the question for ten seconds', () async {
          await addMany(count);
          vpn.holdPingRun = true;

          final took = await timeOf(
            (routes) =>
                routes.attempts(ProviderOwner(emptyId), _subscription).drain(),
          );
          expect(took, Duration(seconds: count == 1 ? 10 : 30));

          final question = await timeOf(
            (routes) =>
                routes
                    .attempts(
                      ProviderOwner(
                        emptyId,
                        throughItsServers: ServerSearch(
                          stopwatch: time.newStopwatch(),
                        ),
                      ),
                      _subscription,
                    )
                    .drain(),
            out: DownloadsOut.throughServers,
          );
          expect(question, const Duration(seconds: 10));
        });
      }
    });

    group('before the question', () {
      Future<void> press(DownloadRoutes routes) =>
          routes
              .attempts(
                ProviderOwner(emptyId, throughItsServers: ServerSearch()),
                _subscription,
              )
              .drain();

      test('asks eight, the same again, which a missing network explains, '
          'then the next', () async {
        await addMany(20);
        final routes = pastTheSwitch();

        await press(routes);
        expect(asked(), between(0, 8));
        await press(routes);
        expect(asked(), between(0, 8));
        await press(routes);
        expect(asked(), between(0, 16));
        expect(vpn.pingedLinks.map((links) => links.length), [8, 8, 8]);
      });

      test(
        'alternates though one that may not carry is known to work',
        () async {
          await addMany(20);
          const inTheClear = 'vless://uuid-0@many-0.test:443';
          await (db.update(db.servers)..where(
            (row) => row.name.equals('Many 0'),
          )).write(const ServersCompanion(rawLink: Value(inTheClear)));
          var out = DownloadsOut.freely;
          final routes = routesWhere(() => out);
          vpn.pingDelays = {inTheClear: 50};
          await routes
              .attempts(ProviderOwner(emptyId), _subscription)
              .take(2)
              .drain();
          expect(vpn.relayLinks, [inTheClear]);
          vpn.pingedLinks.clear();
          vpn.pingDelays = {};
          out = DownloadsOut.throughServers;

          await press(routes);
          await press(routes);
          expect(asked(), between(1, 9));
          await press(routes);
          expect(asked(), between(1, 17));
        },
      );

      test('gives up in time where none answers', () async {
        await addMany(20);
        vpn.holdPingRun = true;

        expect(await pressed(const Duration(milliseconds: 50)), isEmpty);
      });

      test('counts a relay that does not open against that time', () async {
        await addMany(3);
        allAnswer(3);
        vpn.relayOpening = Completer();

        final attempts = await pressed(const Duration(milliseconds: 80));

        expect(attempts, isNotEmpty);
        expect(attempts, everyElement(isA<UnusableUpdateRoute>()));
        vpn.relayOpening!.complete();
        await pumpEventQueue();
        expect(vpn.openRelays, isEmpty);
      });
    });
  });

  group('downloading a built-in geo file directly', () {
    final builtInFiles = [
      for (final address in [builtInGeoip.url, builtInGeosite.url]) ...[
        Uri.parse(address),
        Uri.parse('$address.sha256sum'),
      ],
    ];

    Future<void> deleteOwnServers() =>
        (db.delete(db.servers)..where((s) => s.providerId.equals(ownId))).go();

    test(
      'comes through a subscription\'s server when nothing else connects and '
      'the user has none of their own',
      () async {
        await deleteOwnServers();

        for (final file in builtInFiles) {
          final carriedBy = await attemptAcross(
            routes.attempts(const UserOwner(), file),
            (route, chosenRoute) async {
              expect(chosenRoute, isNull);
              return (
                outcome: route,
                end:
                    route is DirectUpdates
                        ? AttemptEnd.failed
                        : AttemptEnd.answered,
              );
            },
          );

          expect(carriedBy, isA<RelayedUpdates>(), reason: '$file');
          expect(hostsRelayed().toSet(), {'alpha-1.example.com'});
        }
      },
    );

    test('starts no server once the download may not go on', () async {
      var allowed = true;

      final outcome = await attemptAcross<UpdateRoute?>(
        routes.attempts(const UserOwner(), builtInFiles.first),
        (route, _) async {
          allowed = false;
          return (outcome: route, end: AttemptEnd.failed);
        },
        permission: () async => allowed,
        refused: () => null,
      );

      expect(outcome, isA<DirectUpdates>());
      expect(hostsRelayed(), isEmpty);
    });

    test('makes no request once it may not go on while a server '
        'starts', () async {
      await deleteOwnServers();
      final tried = <UpdateRoute>[];

      final outcome = await attemptAcross<UpdateRoute?>(
        routes.attempts(const UserOwner(), builtInFiles.first),
        (route, _) async {
          tried.add(route);
          return (outcome: route, end: AttemptEnd.failed);
        },
        permission: () async => hostsRelayed().isEmpty,
        refused: () => null,
      );

      expect(hostsRelayed(), hasLength(1));
      expect(tried, [const DirectUpdates()]);
      expect(outcome, const DirectUpdates());
    });

    test('takes no route at all where it may not begin', () async {
      final outcome = await attemptAcross<UpdateRoute?>(
        routes.attempts(const UserOwner(), builtInFiles.first),
        (route, _) async => (outcome: route, end: AttemptEnd.answered),
        permission: () async => false,
        refused: () => null,
      );

      expect(outcome, isNull);
      expect(hostsRelayed(), isEmpty);
    });

    test(
      'tries the user\'s own servers first, three in all, and pings none',
      () async {
        final attempts = await tried(const UserOwner(), builtInFiles.first);

        expect(attempts, hasLength(1 + DownloadRoutes.maximumServerAttempts));
        expect(attempts.first, const DirectUpdates());
        expect(hostsRelayed(), [
          'own-1.example.com',
          'own-2.example.com',
          'alpha-1.example.com',
        ]);
        expect(vpn.pingedLinks, isEmpty);
      },
    );

    test('begins the next download after the servers that failed', () async {
      for (var download = 0; download < 3; download++) {
        await tried(const UserOwner(), builtInFiles.first);
        now = now.add(ServerRelayRoutes.reuseWindow);
      }

      expect(hostsRelayed(), [
        'own-1.example.com',
        'own-2.example.com',
        'alpha-1.example.com',
        'alpha-2.example.com',
        'alpha-3.example.com',
        'alpha-4.example.com',
        'beta-1.example.com',
        'own-1.example.com',
        'own-2.example.com',
      ]);
    });

    test(
      'begins the next download with the server that carried the last one',
      () async {
        Future<void> carriedBySecondServer() =>
            routes
                .attempts(const UserOwner(), builtInFiles.first)
                .take(3)
                .drain();

        await carriedBySecondServer();
        now = now.add(ServerRelayRoutes.reuseWindow);
        vpn.relayLinks.clear();
        await carriedBySecondServer();

        expect(hostsRelayed(), ['own-2.example.com', 'alpha-1.example.com']);
      },
    );

    test('begins the next download behind the server that answered with no '
        'file', () async {
      Future<void> answeredByFirstServer(Uri file) =>
          routes.attempts(const UserOwner(), file).take(2).drain();

      await answeredByFirstServer(builtInFiles.first);
      routes.broughtNoFile(builtInFiles.first);
      now = now.add(ServerRelayRoutes.reuseWindow);
      vpn.relayLinks.clear();
      await answeredByFirstServer(builtInFiles.last);

      expect(hostsRelayed(), ['own-2.example.com']);
    });

    test('blames no server for what the direct route answered', () async {
      await routes
          .attempts(const UserOwner(), builtInFiles.first)
          .take(2)
          .drain<void>();
      await routes.attempts(const UserOwner(), builtInFiles.first).first;
      routes.broughtNoFile(builtInFiles.first);
      now = now.add(ServerRelayRoutes.reuseWindow);
      vpn.relayLinks.clear();
      await routes
          .attempts(const UserOwner(), builtInFiles.first)
          .take(2)
          .drain<void>();

      expect(hostsRelayed(), ['own-1.example.com']);
    });

    test('falls back the same way in Advanced', () async {
      await goAdvanced();

      final attempts = await tried(const UserOwner(), builtInFiles.first);

      expect(attempts, hasLength(1 + DownloadRoutes.maximumServerAttempts));
      expect(attempts.first, const DirectUpdates());
    });

    test(
      'never offers another geo address a server of a provider that does not '
      'own it',
      () async {
        await deleteOwnServers();
        final typed = Uri.parse('https://geo.example.com/geoip.dat');

        expect(await tried(const UserOwner(), typed), [const DirectUpdates()]);
        await tried(ProviderOwner(alphaId), typed);
        expect(hostsRelayed(), everyElement(startsWith('alpha-')));
        expect(await tried(ProviderOwner(emptyId), typed), [
          const DirectUpdates(),
        ]);
      },
    );

    test('keeps a provider that names the built-in address to its own '
        'servers', () async {
      expect(await tried(ProviderOwner(emptyId), builtInFiles.first), [
        const DirectUpdates(),
      ]);
    });
  });

  group('going through a server', () {
    test(
      'goes through the chosen server and no other, with nothing measured',
      () async {
        await chooseServer(SelectedServer(servers['alpha-2.example.com']!));

        final attempts = await tried(ProviderOwner(betaId));

        expect(attempts, [isA<RelayedUpdates>()]);
        expect(hostsRelayed(), ['alpha-2.example.com']);
        expect(vpn.pingedLinks, isEmpty);
      },
    );

    test('never falls back to downloading directly, in Standard too', () async {
      await chooseServer(SelectedServer(servers['alpha-2.example.com']!));

      final attempts = await tried(const UserOwner());

      expect(attempts, isNot(contains(const DirectUpdates())));
    });

    test('goes through one provider\'s Auto as its servers answer', () async {
      answerWith({
        'alpha-1.example.com': 90,
        'alpha-2.example.com': 30,
        'beta-1.example.com': 5,
      });
      await chooseServer(SelectedBalancer.ofProvider(alphaId));

      final attempts = await tried(const UserOwner());

      expect(attempts, everyElement(isA<RelayedUpdates>()));
      expect(hostsRelayed(), ['alpha-1.example.com', 'alpha-2.example.com']);
      expect(vpn.pingedLinks.first, [
        for (final host in servers.keys)
          if (host.startsWith('alpha-')) _linkOf(host),
      ]);
    });

    test(
      'goes through every server across providers, the user\'s included',
      () async {
        answerWith({
          'alpha-1.example.com': 90,
          'own-2.example.com': 30,
          'beta-1.example.com': 60,
        });
        await chooseServer(const SelectedAllProviders());

        await tried(ProviderOwner(alphaId));

        expect(hostsRelayed(), [
          'own-2.example.com',
          'alpha-1.example.com',
          'beta-1.example.com',
        ]);
        expect(vpn.pingedLinks.first, hasLength(servers.length));
      },
    );

    test('tries the next server up to three times', () async {
      await chooseServer(SelectedBalancer.ofProvider(alphaId));

      final attempts = await tried(ProviderOwner(alphaId));

      expect(attempts, hasLength(DownloadRoutes.maximumServerAttempts));
    });

    test('stops at the first server that carries the download', () async {
      await chooseServer(SelectedBalancer.ofProvider(alphaId));

      await routes.attempts(ProviderOwner(alphaId), _subscription).first;

      expect(vpn.relayLinks, hasLength(1));
    });

    test('is no route when no server answers the ping', () async {
      answerWith({});
      await chooseServer(SelectedBalancer.ofProvider(alphaId));

      expect(await tried(ProviderOwner(alphaId)), [
        const UnusableUpdateRoute(UpdateRouteChoice.server),
      ]);
    });

    test(
      'is no route when the core refuses the relay of the chosen server',
      () async {
        vpn.relayRefusals[_linkOf('alpha-2.example.com')] =
            const RelaysNotInBuild();
        await chooseServer(SelectedServer(servers['alpha-2.example.com']!));

        expect(await tried(ProviderOwner(alphaId)), [
          const UnusableUpdateRoute(UpdateRouteChoice.server),
        ]);
      },
    );

    test(
      'goes through that provider\'s Auto once its refresh has dropped the server',
      () async {
        await chooseServer(SelectedServer(servers['alpha-2.example.com']!));
        valueOf(await configs.deleteServer(servers['alpha-2.example.com']!));

        final attempts = await tried(const UserOwner());

        expect(attempts, everyElement(isA<RelayedUpdates>()));
        expect(hostsRelayed(), everyElement(startsWith('alpha-')));
        expect(
          (await settings.read()).updateServer,
          SelectedBalancer.ofProvider(alphaId),
        );
      },
    );

    test(
      'goes direct once a server of the user\'s own has been deleted',
      () async {
        await chooseServer(SelectedServer(servers['own-1.example.com']!));
        valueOf(await configs.deleteServer(servers['own-1.example.com']!));

        final attempts = await tried(const UserOwner());

        expect(attempts.first, const DirectUpdates());
        expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
        expect(await resetter.events.first, isA<ResetToDirectly>());
      },
    );
  });

  group('the providers', () {
    ProviderContainer containerOverFake() => makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );

    test('answer for the server the user chose', () async {
      await chooseServer(SelectedServer(servers['beta-1.example.com']!));

      final attempts =
          await containerOverFake()
              .read(updateRoutesProvider)
              .attempts(const UserOwner(), _subscription)
              .toList();

      expect(attempts, [isA<RelayedUpdates>()]);
      expect(hostsRelayed(), ['beta-1.example.com']);
    });

    test(
      'hand over each reset of a server that went, equal ones in a row too',
      () async {
        final container = containerOverFake();
        final heard = <UpdateRouteReset>[];
        container.listen(updateRouteResetsProvider, (_, next) {
          if (next.value case final value?) heard.add(value);
        });
        await pumpEventQueue();
        final configsOfApp = container.read(configRepositoryProvider);

        for (final host in ['own-1.example.com', 'own-2.example.com']) {
          valueOf(
            await container
                .read(settingsRepositoryProvider)
                .setUpdateServer(SelectedServer(servers[host]!)),
          );
          valueOf(await configsOfApp.deleteServer(servers[host]!));
          await pumpEventQueue();
        }

        expect(heard, [isA<ResetToDirectly>(), isA<ResetToDirectly>()]);
      },
    );

    test(
      'hand over a reset an earlier run left, once the app is listening',
      () async {
        await chooseServer(SelectedServer(servers['alpha-1.example.com']!));
        await (db.delete(db.servers)
          ..where((s) => s.id.equals(servers['alpha-1.example.com']!))).go();
        final heard = Completer<UpdateRouteReset>();

        containerOverFake().listen(updateRouteResetsProvider, (_, next) {
          if (next.value case final value? when !heard.isCompleted) {
            heard.complete(value);
          }
        });

        expect(
          await heard.future.timeout(const Duration(seconds: 5)),
          isA<ResetToProviderAuto>().having(
            (reset) => reset.providerName,
            'providerName',
            'Alpha',
          ),
        );
      },
    );
  });

  group('the Windows kill switch, on over a VPN that goes', () {
    late ProviderContainer container;
    late KillSwitchHold hold;
    late StreamIterator<UpdateRoute> attempts;

    Future<void> beginOverVpn() async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      hold = KillSwitchHold(phase: ConnectionPhase.connected);
      container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          ...hold.stateOverrides,
        ],
      );
      attempts = StreamIterator(
        container
            .read(updateRoutesProvider)
            .attempts(ProviderOwner(alphaId), _subscription),
      );
      addTearDown(attempts.cancel);
    }

    Future<void> loseVpn() async {
      hold.phase = ConnectionPhase.disconnected;
      await pumpEventQueue();
    }

    test('before a download leaves it no route', () async {
      await beginOverVpn();
      await loseVpn();

      expect(await attempts.moveNext(), isFalse);
    });

    test('during the direct try pings nobody and opens no relay', () async {
      await beginOverVpn();
      await attempts.moveNext();
      expect(attempts.current, const DirectUpdates());
      await loseVpn();

      expect(await attempts.moveNext(), isFalse);
      expect(vpn.pingedLinks, isEmpty);
      expect(vpn.relayLinks, isEmpty);
    });

    test(
      'during the pings ends them, and the next download pings anew',
      () async {
        await beginOverVpn();
        vpn.pingGate = Completer();
        await attempts.moveNext();
        final next = attempts.moveNext();
        await pumpEventQueue();
        expect(vpn.pingedLinks, hasLength(1));

        await loseVpn();
        expect(vpn.pingSubscriptionCancelled, isTrue);
        expect(await next, isFalse);
        expect(vpn.relayLinks, isEmpty);

        vpn.pingGate = null;
        hold.phase = ConnectionPhase.connected;
        await pumpEventQueue();
        final later =
            await container
                .read(updateRoutesProvider)
                .attempts(ProviderOwner(alphaId), _subscription)
                .toList();
        expect(later, hasLength(4));
        expect(vpn.pingedLinks[1], vpn.pingedLinks[0]);
      },
    );

    test('during a try through a server opens no other relay', () async {
      await beginOverVpn();
      await attempts.moveNext();
      await attempts.moveNext();
      expect(attempts.current, isA<RelayedUpdates>());
      await loseVpn();

      expect(await attempts.moveNext(), isFalse);
      expect(vpn.relayLinks, hasLength(1));
    });

    test(
      'that lost its link keeps the way into the tunnel alone, until the link '
      'is back',
      () async {
        await beginOverVpn();
        Future<List<UpdateRoute>> tried() =>
            container
                .read(updateRoutesProvider)
                .attempts(ProviderOwner(alphaId), _subscription)
                .toList();
        Future<void> tellLink({required bool up}) async {
          vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: up));
          await pumpEventQueue();
        }

        await tellLink(up: false);
        expect(await tried(), [const DirectUpdates()]);
        expect(vpn.pingedLinks, isEmpty);
        expect(vpn.relayLinks, isEmpty);

        await tellLink(up: true);
        expect(await tried(), hasLength(4));
      },
    );

    test('leaves a chosen server unasked', () async {
      await chooseServer(const SelectedAllProviders());
      await beginOverVpn();
      await loseVpn();

      expect(await attempts.moveNext(), isFalse);
      expect(vpn.pingedLinks, isEmpty);
    });
  });

  group('an address on the user\'s own network', () {
    final addresses = [
      for (final host in [
        '192.168.1.10',
        '10.0.0.5',
        '172.16.3.4',
        '127.0.0.1',
        '[::1]',
        '[fe80::1%25eth0]',
        'nas.local',
        'localhost',
        'nas:2096',
        'nas.',
        'box.lan',
        'printer.home.arpa',
        'svc.internal',
        'pc.localdomain',
        'wiki.intranet',
        'erp.corp',
        'files.private',
        'tv.home',
      ])
        Uri.parse('http://$host/sub'),
    ];

    test(
      'is offered no server after a direct download that did not connect',
      () async {
        for (final address in addresses) {
          expect(await tried(ProviderOwner(alphaId), address), [
            const DirectUpdates(),
          ], reason: '$address');
          expect(await tried(const UserOwner(), address), [
            const DirectUpdates(),
          ], reason: '$address');
        }

        expect(vpn.pingedLinks, isEmpty);
        expect(vpn.relayLinks, isEmpty);
      },
    );

    test('is refused, not downloaded, when the user chose a server', () async {
      await chooseServer(SelectedServer(servers['alpha-2.example.com']!));

      for (final address in addresses) {
        expect(await tried(ProviderOwner(alphaId), address), [
          const UnusableUpdateRoute(),
        ], reason: '$address');
      }

      expect(vpn.relayLinks, isEmpty);
    });

    test(
      'is refused for a provider\'s Auto and Auto across providers too',
      () async {
        for (final selection in [
          SelectedBalancer.ofProvider(alphaId),
          const SelectedAllProviders(),
        ]) {
          await chooseServer(selection);

          expect(await tried(const UserOwner(), addresses.first), [
            const UnusableUpdateRoute(),
          ]);
        }

        expect(vpn.pingedLinks, isEmpty);
        expect(vpn.relayLinks, isEmpty);
      },
    );

    test('still goes direct or through the proxy the user typed', () async {
      valueOf(
        await settings.setUpdateRoute(
          UpdateRouteChoice.proxy,
          proxy: 'socks5://127.0.0.1:1080',
        ),
      );

      expect(await tried(const UserOwner(), addresses.first), [
        isA<ProxiedUpdates>(),
      ]);
    });

    test(
      'is not a public name with a LAN word in it, which is carried',
      () async {
        for (final host in [
          'panel.example.com',
          'lan.example.com',
          'internal.example.com',
          'home.example.org',
        ]) {
          final attempts = await tried(
            ProviderOwner(alphaId),
            Uri.parse('https://$host/sub'),
          );

          expect(attempts, hasLength(1 + DownloadRoutes.maximumServerAttempts));
        }
      },
    );
  });

  group('a proxy', () {
    test('is the stored address and no other route', () async {
      valueOf(
        await settings.setUpdateRoute(
          UpdateRouteChoice.proxy,
          proxy: 'socks5://me:pw@127.0.0.1:1080',
        ),
      );

      final attempts = await tried(ProviderOwner(alphaId));

      expect(attempts, hasLength(1));
      expect((attempts.single as ProxiedUpdates).proxy.port, 1080);
      expect(vpn.relayLinks, isEmpty);
    });

    test('is no route when the stored address reads as none', () async {
      valueOf(
        await settings.setUpdateRoute(
          UpdateRouteChoice.proxy,
          proxy: 'not an address',
        ),
      );

      expect(await tried(ProviderOwner(alphaId)), [
        const UnusableUpdateRoute(UpdateRouteChoice.proxy),
      ]);
    });
  });
}
