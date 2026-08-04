import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import 'schema/schema.dart';
import 'schema/schema_v1.dart';
import 'schema/schema_v2.dart';
import 'schema/schema_v3.dart';

const _link = 'vless://uuid@a.example.com:443#One';
const _otherLink = 'vless://uuid@b.example.com:443#Two';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  for (var version = 1; version < AppDatabase.latestSchemaVersion; version++) {
    test('schema migrates from v$version to the current snapshot', () async {
      final connection = await verifier.startAt(version);
      final db = AppDatabase(connection);
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, AppDatabase.latestSchemaVersion);
    });
  }

  test('a v1 group keeps its rows and gains no balancer strategy', () async {
    final schema = await verifier.schemaAt(1);
    final old = DatabaseAtV1(schema.newConnection());
    await old.customStatement(
      "INSERT INTO providers (name, kind) VALUES ('My configs', ?)",
      [ProviderKind.manual.name],
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final providers = await db.select(db.providers).get();
    expect(providers, hasLength(1));
    expect(providers.single.name, 'My configs');
    expect(providers.single.balancerStrategy, isNull);
  });

  group('v2 settings survive the rebuild that adds the balancer selection', () {
    late AppDatabase db;

    setUp(() async {
      final schema = await verifier.schemaAt(2);
      final old = DatabaseAtV2(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?)',
        ['My configs', ProviderKind.manual.name],
      );
      await old.customStatement(
        'INSERT INTO servers (id, provider_id, raw_link, protocol, name, host, '
        'port, added_at) VALUES (7, 1, ?, ?, ?, ?, 443, 0)',
        [
          'vless://uuid@a.example.com:443',
          ServerProtocol.vless.name,
          'A',
          'a.example.com',
        ],
      );
      await old.customStatement(
        'INSERT INTO app_settings (id, theme_mode, light_palette, '
        'interface_scale, locale_code, engine_mode, selected_server_id, '
        'balancer_enabled) VALUES (0, ?, ?, 1.25, ?, ?, 7, 0)',
        [
          AppThemeMode.light.name,
          LightPalette.cyan.name,
          'ru',
          EngineMode.mihomo.name,
        ],
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('every kept column arrives with its value', () async {
      final settings = await db.select(db.appSettings).getSingle();

      expect(settings.themeMode, AppThemeMode.light);
      expect(settings.lightPalette, LightPalette.cyan);
      expect(settings.interfaceScale, 1.25);
      expect(settings.localeCode, 'ru');
      expect(settings.selectedServerId, 7);
      expect(settings.selectedBalancerProviderId, isNull);
    });

    test('the rebuilt table refuses a server and a balancer at once', () async {
      await expectLater(
        db.customStatement(
          'UPDATE app_settings SET selected_balancer_provider_id = 1',
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('the selected server still clears itself when deleted', () async {
      await db.customStatement('DELETE FROM servers WHERE id = 7');

      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.selectedServerId, isNull);
    });
  });

  group('v3 rows holding the same link fold into one', () {
    late AppDatabase db;

    setUp(() async {
      final schema = await verifier.schemaAt(3);
      final old = DatabaseAtV3(schema.newConnection());
      await old.customStatement(
        'INSERT INTO providers (id, name, kind) VALUES (1, ?, ?), (2, ?, ?)',
        [
          'My configs',
          ProviderKind.manual.name,
          'Remote',
          ProviderKind.subscription.name,
        ],
      );
      for (final row in [
        [1, 1, _link, 'One'],
        [2, 1, _link, 'One again'],
        [3, 2, _link, 'Elsewhere'],
        [4, 1, _otherLink, 'Two'],
      ]) {
        await old.customStatement(
          'INSERT INTO servers (id, provider_id, raw_link, protocol, name, '
          'host, port, added_at) VALUES (?, ?, ?, ?, ?, ?, 443, 0)',
          [...row.sublist(0, 3), ServerProtocol.vless.name, row[3], 'a.test'],
        );
      }
      await old.customStatement(
        'INSERT INTO app_settings (id, selected_server_id) VALUES (0, 2)',
      );
      await old.close();

      db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
    });

    test('the oldest row survives and the copy is dropped', () async {
      final servers = await db.select(db.servers).get();

      expect(servers.map((s) => s.id), [1, 3, 4]);
    });

    test('the same link under another group is left alone', () async {
      final elsewhere =
          await (db.select(db.servers)
            ..where((s) => s.providerId.equals(2))).getSingle();

      expect(elsewhere.rawLink, _link);
    });

    test(
      'a selection resting on the dropped copy moves to the survivor',
      () async {
        final settings = await db.select(db.appSettings).getSingle();

        expect(settings.selectedServerId, 1);
      },
    );

    test('a duplicate is refused from here on', () async {
      await expectLater(
        db.customStatement(
          'INSERT INTO servers (provider_id, raw_link, protocol, name, host, '
          'port, added_at) VALUES (1, ?, ?, ?, ?, 443, 0)',
          [_link, ServerProtocol.vless.name, 'One more', 'a.test'],
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
