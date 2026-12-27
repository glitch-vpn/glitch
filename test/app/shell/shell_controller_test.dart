// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';

import '../../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());

  tearDown(() => db.close());

  ProviderContainer subscribedContainer() {
    final container = makeContainer(db);
    // The app renders `themeVariantProvider`, and until something listens the
    // preferences stream underneath it is never subscribed and never leaves
    // its loading state.
    addTearDown(container.listen(themeVariantProvider, (_, _) {}).close);
    return container;
  }

  Future<void> toggleTheme(ProviderContainer container) =>
      container.read(shellControllerProvider.notifier).toggleTheme();

  Future<AppThemeMode> storedMode(ProviderContainer container) async =>
      (await container.read(settingsRepositoryProvider).watch().first)
          .themeMode;

  group('theme toggle', () {
    test('turns the light theme on before the preferences arrive', () async {
      final container = subscribedContainer();

      expect(
        container.read(preferencesProvider),
        isA<AsyncLoading<AppPreferences>>(),
      );
      expect(container.read(themeVariantProvider), ThemeVariant.dark);

      await toggleTheme(container);

      expect(await storedMode(container), AppThemeMode.light);
    });

    test('flips off the loaded value once they arrive', () async {
      final container = subscribedContainer();
      await pumpEventQueue();

      expect(
        container.read(preferencesProvider),
        isA<AsyncData<AppPreferences>>(),
      );
      expect(container.read(themeVariantProvider), ThemeVariant.dark);

      await toggleTheme(container);
      await pumpEventQueue();

      expect(container.read(themeVariantProvider), ThemeVariant.lightNeutral);

      await toggleTheme(container);
      await pumpEventQueue();

      expect(container.read(themeVariantProvider), ThemeVariant.dark);
    });

    test('leaves the light palette the user picked alone', () async {
      final container = subscribedContainer();
      await container
          .read(settingsRepositoryProvider)
          .setLightTheme(LightPalette.cyan);
      await container
          .read(settingsRepositoryProvider)
          .setThemeMode(AppThemeMode.dark);
      await pumpEventQueue();

      await toggleTheme(container);
      await pumpEventQueue();

      expect(container.read(themeVariantProvider), ThemeVariant.lightCyan);
    });
  });
}
