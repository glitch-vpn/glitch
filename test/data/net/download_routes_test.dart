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
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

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

  Future<void> addServer(int providerId, String host) async {
    servers[host] = await db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            providerId: providerId,
            rawLink: _linkOf(host),
            protocol: ServerProtocol.vless,
            name: host,
            host: host,
            port: 443,
            addedAt: DateTime.utc(2026, 8, 2),
          ),
        );
  }

  setUp(() async {
    servers.clear();
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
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
    await addServer(ownId, 'own-1.example.com');
    await addServer(ownId, 'own-2.example.com');
    await addServer(alphaId, 'alpha-1.example.com');
    await addServer(alphaId, 'alpha-2.example.com');
    await addServer(alphaId, 'alpha-3.example.com');
    await addServer(alphaId, 'alpha-4.example.com');
    await addServer(betaId, 'beta-1.example.com');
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
      expect(hostsRelayed(), ['alpha-2.example.com', 'alpha-1.example.com']);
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
      'falls back to the provider\'s servers in Standard, best by ping',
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
          'alpha-2.example.com',
          'alpha-3.example.com',
          'alpha-1.example.com',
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

        expect(vpn.pingedForCut, [false]);
        expect(vpn.pingedLinks.single, [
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

        expect(vpn.pingedLinks.single, [
          _linkOf('own-1.example.com'),
          _linkOf('own-2.example.com'),
        ]);
        expect(hostsRelayed(), everyElement(startsWith('own-')));
      },
    );

    test('ranks through the user’s probe address', () async {
      await settings.setProbeAddress('https://probe.example.com/204');

      await tried(ProviderOwner(alphaId));

      expect(vpn.pingedProbeUrls, ['https://probe.example.com/204']);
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

    test('measures a pool once for the downloads of one refresh', () async {
      await tried(ProviderOwner(alphaId));
      now = now.add(const Duration(seconds: 10));
      await tried(ProviderOwner(alphaId));

      expect(vpn.pingedLinks, hasLength(1));

      now = now.add(ServerRelayRoutes.reuseWindow);
      await tried(ProviderOwner(alphaId));

      expect(vpn.pingedLinks, hasLength(2));
    });

    test('pings and relays on the engine the user pinned', () async {
      await settings.setEngineMode(EngineMode.mihomo);

      await tried(ProviderOwner(alphaId));

      expect(vpn.pingedEngines, [VpnEngine.mihomo]);
      expect(vpn.relayEngines, everyElement(VpnEngine.mihomo));
    });

    test('opens another relay for a server that did not connect', () async {
      await tried(ProviderOwner(alphaId));
      final firstRun = vpn.relayLinks.length;

      await tried(ProviderOwner(alphaId));

      expect(vpn.relayLinks, hasLength(2 * firstRun));
    });

    test(
      'leaves the relay of a server that did not connect to the core',
      () async {
        await tried(ProviderOwner(alphaId));

        expect(vpn.openRelays, hasLength(DownloadRoutes.maximumServerAttempts));

        await relays.close();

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

    test('goes through the best server of one provider\'s Auto', () async {
      answerWith({
        'alpha-1.example.com': 90,
        'alpha-2.example.com': 30,
        'beta-1.example.com': 5,
      });
      await chooseServer(SelectedBalancer.ofProvider(alphaId));

      final attempts = await tried(const UserOwner());

      expect(attempts, everyElement(isA<RelayedUpdates>()));
      expect(hostsRelayed(), ['alpha-2.example.com', 'alpha-1.example.com']);
      expect(vpn.pingedLinks.single, [
        for (final host in servers.keys)
          if (host.startsWith('alpha-')) _linkOf(host),
      ]);
    });

    test(
      'goes through the best of every server across providers, the user\'s included',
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
          'beta-1.example.com',
          'alpha-1.example.com',
        ]);
        expect(vpn.pingedLinks.single, hasLength(servers.length));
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
        expect(vpn.pingedLinks, hasLength(2));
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
