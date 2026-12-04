// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/background_update_routes.dart';
import 'package:glitch_vpn/data/net/update_route.dart';
import 'package:glitch_vpn/data/net/update_routes.dart';
import 'package:glitch_vpn/data/repositories/carried_servers.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';

import '../../support/results.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;

  setUp(() {
    db = AppDatabase.inMemory();
    settings = SettingsRepository(db);
  });

  tearDown(() => db.close());

  Future<List<UpdateRoute>> routes() =>
      BackgroundUpdateRoutes(settings)
          .attempts(
            const UserOwner(),
            Uri.parse('https://panel.example.com/sub'),
          )
          .toList();

  group('the routes of a download with no core', () {
    test('go directly, and only directly, when the user chose that', () async {
      expect(await routes(), [const DirectUpdates()]);
    });

    test('go through the user\'s proxy, which needs no core', () async {
      valueOf(
        await settings.setUpdateRoute(
          UpdateRouteChoice.proxy,
          proxy: 'socks5://127.0.0.1:1080',
        ),
      );

      expect(await routes(), [isA<ProxiedUpdates>()]);
    });

    test('have none through a server, and never fall back to direct', () async {
      valueOf(await settings.setUpdateServer(const SelectedAllProviders()));

      expect(await routes(), [const UnusableUpdateRoute()]);
    });
  });

  group('the stored record of carried servers', () {
    test('is read again at every ask', () async {
      final carried = StoredCarriedServers(settings);
      await carried.restored;
      expect(carried.isLive, isFalse);

      valueOf(await settings.setConnectedServerIds([7]));
      await carried.restored;

      expect(carried.isLive, isTrue);
    });
  });
}
