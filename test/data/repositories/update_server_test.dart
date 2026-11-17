// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/update_route_resetter.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/results.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late ConfigRepository configs;
  late UpdateRouteResetter resetter;
  late int ownProviderId;
  late int providerId;
  late int ownServerId;
  late int providerServerId;

  Future<int> serverIn(int provider, String host) => db
      .into(db.servers)
      .insert(
        ServersCompanion.insert(
          providerId: provider,
          rawLink: 'vless://uuid@$host:443',
          protocol: ServerProtocol.vless,
          name: host,
          host: host,
          port: 443,
          addedAt: DateTime.utc(2026, 8, 2),
        ),
      );

  Future<void> removeServer(int id) =>
      (db.delete(db.servers)..where((s) => s.id.equals(id))).go();

  Future<Settings> row() => db.select(db.appSettings).getSingle();

  setUp(() async {
    db = AppDatabase.inMemory();
    settings = SettingsRepository(db);
    configs = ConfigRepository(
      db,
      ActiveConnection(FakeVpnService(), settings),
    );
    resetter = UpdateRouteResetter(db, announced: configs.updateRouteResets);
    ownProviderId =
        (await (db.select(db.providers)..where(
              (p) => p.kind.equalsValue(ProviderKind.manual),
            )).getSingle())
            .id;
    providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
    ownServerId = await serverIn(ownProviderId, 'own.example.com');
    providerServerId = await serverIn(providerId, 'remote.example.com');
  });

  tearDown(() async {
    await resetter.close();
    await db.close();
  });

  group('choosing a server for downloads', () {
    test('stores it with the choice and the provider it belongs to', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));

      final preferences = await settings.read();
      expect(preferences.updateRoute, UpdateRouteChoice.server);
      expect(preferences.updateServer, SelectedServer(providerServerId));
      expect((await row()).updateServerProviderId, providerId);
    });

    test('stores one provider\'s Auto', () async {
      valueOf(
        await settings.setUpdateServer(SelectedBalancer.ofProvider(providerId)),
      );

      final preferences = await settings.read();
      expect(preferences.updateRoute, UpdateRouteChoice.server);
      expect(preferences.updateServer, SelectedBalancer.ofProvider(providerId));
      expect((await row()).updateServerProviderId, isNull);
    });

    test('stores Auto across every provider', () async {
      valueOf(await settings.setUpdateServer(const SelectedAllProviders()));

      expect(
        (await settings.read()).updateServer,
        const SelectedAllProviders(),
      );
    });

    test('a later choice replaces the one before it', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));
      valueOf(
        await settings.setUpdateServer(SelectedBalancer.ofProvider(providerId)),
      );

      var stored = await row();
      expect(stored.updateServerId, isNull);
      expect(stored.updateBalancerProviderId, providerId);
      expect(stored.updateServerProviderId, isNull);

      valueOf(await settings.setUpdateServer(const SelectedAllProviders()));

      stored = await row();
      expect(stored.updateBalancerProviderId, isNull);
      expect(stored.updateAllProviders, isTrue);

      valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));

      stored = await row();
      expect(stored.updateAllProviders, isFalse);
      expect(stored.updateServerId, ownServerId);
    });

    test(
      'refuses a server the store does not hold and changes nothing',
      () async {
        final failure = failureOf(
          await settings.setUpdateServer(SelectedServer(999)),
        );

        expect(failure, isA<ServerMissing>());
        expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
      },
    );

    test('refuses a provider the store does not hold', () async {
      final failure = failureOf(
        await settings.setUpdateServer(SelectedBalancer.ofProvider(999)),
      );

      expect(failure, isA<ProviderMissing>());
      expect((await settings.read()).updateServer, isNull);
    });

    test('is not stored by the call that stores the other ways', () async {
      expect(
        () => settings.setUpdateRoute(UpdateRouteChoice.server),
        throwsArgumentError,
      );
      expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
    });

    test('choosing another way drops the server and keeps the proxy', () async {
      valueOf(
        await settings.setUpdateRoute(
          UpdateRouteChoice.proxy,
          proxy: 'socks5://127.0.0.1:1080',
        ),
      );
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));

      expect((await settings.read()).updateProxy, 'socks5://127.0.0.1:1080');

      valueOf(await settings.setUpdateRoute(UpdateRouteChoice.directly));

      final preferences = await settings.read();
      expect(preferences.updateRoute, UpdateRouteChoice.directly);
      expect(preferences.updateServer, isNull);
      final stored = await row();
      expect(stored.updateServerId, isNull);
      expect(stored.updateServerProviderId, isNull);
      expect(preferences.updateProxy, 'socks5://127.0.0.1:1080');
    });
  });

  group('a write that takes the chosen server away', () {
    Future<List<UpdateRouteReset>> eventsOf(Future<void> Function() act) async {
      resetter.start();
      final events = <UpdateRouteReset>[];
      final listening = resetter.events.listen(events.add);
      addTearDown(listening.cancel);
      await act();
      await pumpEventQueue();
      return events;
    }

    /// Every preferences a reader sees while [act] runs, the first read included.
    Future<List<AppPreferences>> readBy(Future<void> Function() act) async {
      final seen = <AppPreferences>[];
      final watching = settings.watch().listen(seen.add);
      addTearDown(watching.cancel);
      await pumpEventQueue();
      await act();
      await pumpEventQueue();
      return seen;
    }

    bool nothingToGoThrough(AppPreferences preferences) =>
        preferences.updateRoute == UpdateRouteChoice.server &&
        preferences.updateServer == null;

    Future<void> pendingRemoval(int id) => (db.update(db.servers)..where(
      (s) => s.id.equals(id),
    )).write(const ServersCompanion(pendingRemoval: Value(true)));

    test(
      'moves to that provider\'s Auto when its refresh drops the server',
      () async {
        valueOf(
          await settings.setUpdateServer(SelectedServer(providerServerId)),
        );

        final events = await eventsOf(
          () async => valueOf(
            await configs.refreshServers(
              providerId,
              const [],
              isConnected: (_) => false,
            ),
          ),
        );

        final preferences = await settings.read();
        expect(preferences.updateRoute, UpdateRouteChoice.server);
        expect(
          preferences.updateServer,
          SelectedBalancer.ofProvider(providerId),
        );
        expect((await row()).updateServerProviderId, isNull);
        expect(events, [_providerAuto('Remote')]);
      },
    );

    test(
      'moves to that provider\'s Auto when a refresh finds no server at all',
      () async {
        valueOf(
          await settings.setUpdateServer(SelectedServer(providerServerId)),
        );

        final events = await eventsOf(
          () async => valueOf(
            await configs.clearServers(providerId, isConnected: (_) => false),
          ),
        );

        expect(
          (await settings.read()).updateServer,
          SelectedBalancer.ofProvider(providerId),
        );
        expect(events, [_providerAuto('Remote')]);
      },
    );

    test(
      'moves to that provider\'s Auto when the sweep drops a server the tunnel carried',
      () async {
        valueOf(
          await settings.setUpdateServer(SelectedServer(providerServerId)),
        );
        await pendingRemoval(providerServerId);

        final events = await eventsOf(
          () async => valueOf(await configs.dropPendingRemovals()),
        );

        expect(
          (await settings.read()).updateServer,
          SelectedBalancer.ofProvider(providerId),
        );
        expect(events, [_providerAuto('Remote')]);
      },
    );

    test(
      'moves to downloading directly when a server of the user\'s own is deleted',
      () async {
        valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));

        final events = await eventsOf(
          () async => valueOf(await configs.deleteServer(ownServerId)),
        );

        final preferences = await settings.read();
        expect(preferences.updateRoute, UpdateRouteChoice.directly);
        expect(preferences.updateServer, isNull);
        expect(events, [_directly]);
      },
    );

    test(
      'moves to downloading directly when the provider of its Auto is deleted',
      () async {
        valueOf(
          await settings.setUpdateServer(
            SelectedBalancer.ofProvider(providerId),
          ),
        );

        final events = await eventsOf(
          () async => valueOf(await configs.deleteProvider(providerId)),
        );

        expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
        expect(events, [_directly]);
      },
    );

    test(
      'moves to downloading directly when the provider of its server is deleted',
      () async {
        valueOf(
          await settings.setUpdateServer(SelectedServer(providerServerId)),
        );

        final events = await eventsOf(
          () async => valueOf(await configs.deleteProvider(providerId)),
        );

        expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
        expect(events, [_directly]);
      },
    );

    test(
      'is never seen by a reader as a server with nothing to go through',
      () async {
        valueOf(
          await settings.setUpdateServer(SelectedServer(providerServerId)),
        );

        final seen = await readBy(() async {
          valueOf(
            await configs.refreshServers(
              providerId,
              const [],
              isConnected: (_) => false,
            ),
          );
          valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));
          valueOf(await configs.deleteServer(ownServerId));
          valueOf(
            await settings.setUpdateServer(
              SelectedBalancer.ofProvider(providerId),
            ),
          );
          valueOf(await configs.deleteProvider(providerId));
        });

        expect(seen.where(nothingToGoThrough), isEmpty);
        expect(seen.last.updateRoute, UpdateRouteChoice.directly);
      },
    );

    test('keeps a proxy address stored through the move', () async {
      valueOf(
        await settings.setUpdateRoute(
          UpdateRouteChoice.proxy,
          proxy: 'socks5://127.0.0.1:1080',
        ),
      );
      valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));

      valueOf(await configs.deleteServer(ownServerId));

      expect((await settings.read()).updateProxy, 'socks5://127.0.0.1:1080');
    });

    test('moves nothing for a write that is refused', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));

      final events = await eventsOf(() async {
        failureOf(await configs.deleteServer(9999));
        failureOf(await configs.deleteProvider(ownProviderId));
      });

      expect(
        (await settings.read()).updateServer,
        SelectedServer(providerServerId),
      );
      expect(events, isEmpty);
    });

    test('leaves a choice whose server is still there', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));

      final events = await eventsOf(
        () async => valueOf(await configs.deleteServer(ownServerId)),
      );

      expect(
        (await settings.read()).updateServer,
        SelectedServer(providerServerId),
      );
      expect(events, isEmpty);
    });

    test('leaves Auto across every provider when no server is left', () async {
      valueOf(await settings.setUpdateServer(const SelectedAllProviders()));

      final events = await eventsOf(() async {
        valueOf(await configs.deleteServer(ownServerId));
        valueOf(await configs.deleteProvider(providerId));
      });

      expect(
        (await settings.read()).updateServer,
        const SelectedAllProviders(),
      );
      expect(events, isEmpty);
    });

    test('is one event for each move, equal moves in a row included', () async {
      final events = await eventsOf(() async {
        for (final host in ['again-1.example.com', 'again-2.example.com']) {
          final id = await serverIn(ownProviderId, host);
          valueOf(await settings.setUpdateServer(SelectedServer(id)));
          valueOf(await configs.deleteServer(id));
        }
      });

      expect(events, [_directly, _directly]);
      expect(events.first, isNot(events.last));
      expect(identical(events.first, events.last), isFalse);
    });
  });

  group('a choice an earlier run left naming a server that is gone', () {
    Future<List<UpdateRouteReset>> eventsOf(Future<void> Function() act) async {
      final events = <UpdateRouteReset>[];
      final listening = resetter.events.listen(events.add);
      addTearDown(listening.cancel);
      await act();
      await pumpEventQueue();
      return events;
    }

    test('moves to that provider\'s Auto at launch', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));
      await removeServer(providerServerId);

      final events = await eventsOf(() async {
        resetter.start();
        await resetter.launched;
      });

      expect(
        (await settings.read()).updateServer,
        SelectedBalancer.ofProvider(providerId),
      );
      expect(events, [_providerAuto('Remote')]);
    });

    test(
      'moves to downloading directly at launch for a server of the user\'s own',
      () async {
        valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));
        await removeServer(ownServerId);

        final events = await eventsOf(() async {
          resetter.start();
          await resetter.launched;
        });

        expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
        expect(events, [_directly]);
      },
    );

    test('is moved once, whoever asks first', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));
      await removeServer(providerServerId);

      final events = await eventsOf(
        () => Future.wait([resetter.reconcile(), resetter.reconcile()]),
      );

      expect(events, hasLength(1));
    });

    test('leaves a way that names no server alone', () async {
      valueOf(await settings.setUpdateRoute(UpdateRouteChoice.directly));

      final events = await eventsOf(resetter.reconcile);

      expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
      expect(events, isEmpty);
    });

    test('is held for the first listener', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));
      await removeServer(ownServerId);
      await resetter.reconcile();
      await pumpEventQueue();

      expect(await resetter.events.first, _directly);
    });

    test('is complete before the resetter starts', () async {
      await resetter.launched;
    });
  });
}

final _directly = isA<ResetToDirectly>();

Matcher _providerAuto(String name) => isA<ResetToProviderAuto>().having(
  (reset) => reset.providerName,
  'providerName',
  name,
);
