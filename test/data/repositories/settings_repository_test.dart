import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    repository = SettingsRepository(db);
  });

  tearDown(() => db.close());

  test('starts on the dark variant', () async {
    final preferences = await repository.watch().first;

    expect(preferences.themeMode, AppThemeMode.dark);
    expect(preferences.lightPalette, LightPalette.neutral);
    expect(preferences.themeVariant, ThemeVariant.dark);
  });

  test('switching to light keeps the chosen palette', () async {
    await repository.setLightPalette(LightPalette.cyan);
    await repository.setThemeMode(AppThemeMode.light);

    final preferences = await repository.watch().first;

    expect(preferences.themeVariant, ThemeVariant.lightCyan);
  });

  test('a palette chosen while dark applies on the next switch', () async {
    await repository.setLightPalette(LightPalette.rose);

    expect((await repository.watch().first).themeVariant, ThemeVariant.dark);

    await repository.setThemeMode(AppThemeMode.light);

    expect(
      (await repository.watch().first).themeVariant,
      ThemeVariant.lightRose,
    );
  });

  test('interface scale is clamped to a usable range', () async {
    await repository.setInterfaceScale(9);
    expect(
      (await repository.watch().first).interfaceScale,
      SettingsRepository.maximumScale,
    );

    await repository.setInterfaceScale(0.1);
    expect(
      (await repository.watch().first).interfaceScale,
      SettingsRepository.minimumScale,
    );
  });

  test('changes reach an open watcher', () async {
    final seen = <ThemeVariant>[];
    final subscription = repository.watch().listen(
      (preferences) => seen.add(preferences.themeVariant),
    );
    addTearDown(subscription.cancel);

    await pumpEventQueue();
    await repository.setThemeMode(AppThemeMode.light);
    await pumpEventQueue();

    expect(seen, [ThemeVariant.dark, ThemeVariant.lightNeutral]);
  });

  group('selection', () {
    late int providerId;
    late int serverId;

    setUp(() async {
      providerId = (await db.select(db.providers).getSingle()).id;
      serverId = await db
          .into(db.servers)
          .insert(
            ServersCompanion.insert(
              providerId: providerId,
              rawLink: 'vless://uuid@a.example.com:443',
              protocol: ServerProtocol.vless,
              name: 'A',
              host: 'a.example.com',
              port: 443,
              addedAt: DateTime.utc(2026, 8, 2),
            ),
          );
    });

    test('starts empty', () async {
      expect(await repository.readSelection(), isNull);
      expect((await repository.watch().first).selection, isNull);
    });

    test('a server round-trips', () async {
      await repository.setSelection(SelectedServer(serverId));

      expect(await repository.readSelection(), SelectedServer(serverId));
      expect(
        (await repository.watch().first).selection,
        SelectedServer(serverId),
      );
    });

    test('a balancer round-trips', () async {
      await repository.setSelection(SelectedBalancer(providerId));

      expect(await repository.readSelection(), SelectedBalancer(providerId));
    });

    test('choosing one drops the other', () async {
      await repository.setSelection(SelectedServer(serverId));
      await repository.setSelection(SelectedBalancer(providerId));

      final row = await db.select(db.appSettings).getSingle();
      expect(row.selectedServerId, isNull);
      expect(row.selectedBalancerProviderId, providerId);

      await repository.setSelection(SelectedServer(serverId));

      final back = await db.select(db.appSettings).getSingle();
      expect(back.selectedServerId, serverId);
      expect(back.selectedBalancerProviderId, isNull);
    });

    test('clearing writes nothing selected', () async {
      await repository.setSelection(SelectedBalancer(providerId));
      await repository.setSelection(null);

      expect(await repository.readSelection(), isNull);
    });
  });

  group('a store that refuses a write', () {
    late DebugPrintCallback restore;

    setUp(() async {
      restore = debugPrint;
      debugPrint = (message, {wrapWidth}) {};
      await db.customStatement('DROP TABLE app_settings');
    });

    tearDown(() => debugPrint = restore);

    test('every setter comes back with a typed failure', () async {
      expect(
        await repository.setThemeMode(AppThemeMode.light),
        isA<Err<void, RepositoryFailure>>(),
      );
      expect(
        await repository.setLightPalette(LightPalette.rose),
        isA<Err<void, RepositoryFailure>>(),
      );
      expect(
        await repository.setInterfaceScale(1.2),
        isA<Err<void, RepositoryFailure>>(),
      );
      expect(
        await repository.setSelection(null),
        isA<Err<void, RepositoryFailure>>(),
      );
    });

    test('the failure names the store rather than the statement', () async {
      final result = await repository.setThemeMode(AppThemeMode.light);
      final failure = (result as Err<void, RepositoryFailure>).failure;

      expect(failure, isA<StoreUnavailable>());
      expect('$failure', isNot(contains('app_settings')));
    });
  });
}
