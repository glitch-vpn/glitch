// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() => db.close());

  Future<int> insertServer(int providerId, {String name = 'Node'}) {
    return db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            providerId: providerId,
            rawLink: 'vless://uuid@example.com:443',
            protocol: ServerProtocol.vless,
            name: name,
            host: 'example.com',
            port: 443,
            addedAt: DateTime.utc(2026, 8, 2),
          ),
        );
  }

  group('seed', () {
    test('creates a single undeletable manual provider', () async {
      final rows = await db.select(db.providers).get();

      expect(rows, hasLength(1));
      expect(rows.single.name, manualProviderDefaultName);
      expect(rows.single.kind, ProviderKind.manual);
      expect(rows.single.deletable, isFalse);
    });

    test('creates the settings row with the documented defaults', () async {
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.id, settingsRowId);
      expect(settings.themeMode, AppThemeMode.dark);
      expect(settings.lightPalette, LightPalette.neutral);
      expect(settings.engineMode, EngineMode.auto);
      expect(settings.interfaceScale, 1.0);
      expect(settings.selectedServerId, isNull);
      expect(settings.selectedBalancerProviderId, isNull);
    });
  });

  group('referential integrity', () {
    test(
      'rejects a server pointing at a provider that does not exist',
      () async {
        await expectLater(insertServer(999), throwsA(isA<SqliteException>()));
      },
    );

    test('deleting a provider deletes its servers', () async {
      final providerId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Temporary',
              kind: ProviderKind.subscription,
            ),
          );
      await insertServer(providerId);
      expect(await db.select(db.servers).get(), hasLength(1));

      await (db.delete(db.providers)
        ..where((p) => p.id.equals(providerId))).go();

      expect(await db.select(db.servers).get(), isEmpty);
    });

    test('deleting the selected server clears the selection', () async {
      final provider = await db.select(db.providers).getSingle();
      final serverId = await insertServer(provider.id);

      await (db.update(db.appSettings)..where(
        (s) => s.id.equals(settingsRowId),
      )).write(AppSettingsCompanion(selectedServerId: Value(serverId)));
      expect(
        (await db.select(db.appSettings).getSingle()).selectedServerId,
        serverId,
      );

      await (db.delete(db.servers)..where((s) => s.id.equals(serverId))).go();

      expect(
        (await db.select(db.appSettings).getSingle()).selectedServerId,
        isNull,
      );
    });

    test('deleting the selected provider clears the balancer', () async {
      final providerId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Temporary',
              kind: ProviderKind.subscription,
            ),
          );

      await (db.update(db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).write(
        AppSettingsCompanion(selectedBalancerProviderId: Value(providerId)),
      );

      await (db.delete(db.providers)
        ..where((p) => p.id.equals(providerId))).go();

      expect(
        (await db.select(db.appSettings).getSingle())
            .selectedBalancerProviderId,
        isNull,
      );
    });

    test('refuses a server and a balancer chosen at the same time', () async {
      final provider = await db.select(db.providers).getSingle();
      final serverId = await insertServer(provider.id);

      await expectLater(
        (db.update(db.appSettings)
          ..where((s) => s.id.equals(settingsRowId))).write(
          AppSettingsCompanion(
            selectedServerId: Value(serverId),
            selectedBalancerProviderId: Value(provider.id),
          ),
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  test('round-trips enum columns as their names', () async {
    final provider = await db.select(db.providers).getSingle();
    await insertServer(provider.id);

    final stored =
        await db.customSelect('SELECT protocol FROM servers').getSingle();
    expect(stored.data['protocol'], 'vless');
  });
}
