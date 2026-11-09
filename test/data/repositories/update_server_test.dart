// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/update_route_resetter.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../../support/results.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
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
    resetter = UpdateRouteResetter(db);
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
      valueOf(await settings.setUpdateServer(SelectedBalancer(providerId)));

      final preferences = await settings.read();
      expect(preferences.updateRoute, UpdateRouteChoice.server);
      expect(preferences.updateServer, SelectedBalancer(providerId));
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
      valueOf(await settings.setUpdateServer(SelectedBalancer(providerId)));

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
        await settings.setUpdateServer(const SelectedBalancer(999)),
      );

      expect(failure, isA<ProviderMissing>());
      expect((await settings.read()).updateServer, isNull);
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

  group('a choice whose server is gone', () {
    Future<List<UpdateRouteReset>> eventsOf(Future<void> Function() act) async {
      final events = <UpdateRouteReset>[];
      final listening = resetter.events.listen(events.add);
      addTearDown(listening.cancel);
      await act();
      await pumpEventQueue();
      return events;
    }

    test(
      'moves to that provider\'s Auto when its refresh drops the server',
      () async {
        valueOf(
          await settings.setUpdateServer(SelectedServer(providerServerId)),
        );
        await removeServer(providerServerId);

        final events = await eventsOf(resetter.reconcile);

        final preferences = await settings.read();
        expect(preferences.updateRoute, UpdateRouteChoice.server);
        expect(preferences.updateServer, SelectedBalancer(providerId));
        expect((await row()).updateServerProviderId, isNull);
        expect(events, [const UpdateRouteReset.providerAuto('Remote')]);
      },
    );

    test(
      'moves to downloading directly when a server of the user\'s own is deleted',
      () async {
        valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));
        await removeServer(ownServerId);

        final events = await eventsOf(resetter.reconcile);

        final preferences = await settings.read();
        expect(preferences.updateRoute, UpdateRouteChoice.directly);
        expect(preferences.updateServer, isNull);
        expect(events, [UpdateRouteReset.directly]);
      },
    );

    test(
      'moves to downloading directly when the provider of its Auto is deleted',
      () async {
        valueOf(await settings.setUpdateServer(SelectedBalancer(providerId)));
        await (db.delete(db.providers)
          ..where((p) => p.id.equals(providerId))).go();

        final events = await eventsOf(resetter.reconcile);

        expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
        expect(events, [UpdateRouteReset.directly]);
      },
    );

    test(
      'moves to downloading directly when the provider of its server is deleted',
      () async {
        valueOf(
          await settings.setUpdateServer(SelectedServer(providerServerId)),
        );
        await (db.delete(db.providers)
          ..where((p) => p.id.equals(providerId))).go();

        final events = await eventsOf(resetter.reconcile);

        expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
        expect(events, [UpdateRouteReset.directly]);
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
      await removeServer(ownServerId);

      await resetter.reconcile();

      expect((await settings.read()).updateProxy, 'socks5://127.0.0.1:1080');
    });

    test('is moved once, whoever asks first', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));
      await removeServer(providerServerId);

      final events = await eventsOf(
        () => Future.wait([resetter.reconcile(), resetter.reconcile()]),
      );

      expect(events, hasLength(1));
    });

    test('leaves a choice whose server is still there', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));
      await removeServer(ownServerId);

      final events = await eventsOf(resetter.reconcile);

      expect(
        (await settings.read()).updateServer,
        SelectedServer(providerServerId),
      );
      expect(events, isEmpty);
    });

    test('leaves Auto across every provider when no server is left', () async {
      valueOf(await settings.setUpdateServer(const SelectedAllProviders()));
      await removeServer(ownServerId);
      await removeServer(providerServerId);

      final events = await eventsOf(resetter.reconcile);

      expect(
        (await settings.read()).updateServer,
        const SelectedAllProviders(),
      );
      expect(events, isEmpty);
    });

    test('leaves a way that names no server alone', () async {
      valueOf(await settings.setUpdateRoute(UpdateRouteChoice.directly));

      final events = await eventsOf(resetter.reconcile);

      expect((await settings.read()).updateRoute, UpdateRouteChoice.directly);
      expect(events, isEmpty);
    });

    test('is answered as soon as the server goes, once started', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(providerServerId)));
      resetter.start();
      await pumpEventQueue();

      await removeServer(providerServerId);

      expect(
        await resetter.events.first.timeout(const Duration(seconds: 5)),
        const UpdateRouteReset.providerAuto('Remote'),
      );
    });

    test(
      'is answered at start when the server went while nothing ran',
      () async {
        valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));
        await removeServer(ownServerId);

        resetter.start();

        expect(
          await resetter.events.first.timeout(const Duration(seconds: 5)),
          UpdateRouteReset.directly,
        );
      },
    );

    test('is held for the first listener', () async {
      valueOf(await settings.setUpdateServer(SelectedServer(ownServerId)));
      await removeServer(ownServerId);
      await resetter.reconcile();
      await pumpEventQueue();

      expect(await resetter.events.first, UpdateRouteReset.directly);
    });
  });
}
