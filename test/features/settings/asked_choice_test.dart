// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_mode_provider.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/settings_host.dart';

// A picker's selection follows its write only once the store's stream has been
// read again; a press in between is held against what was written.

final _labels = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late SettingsRepository settings;
  late StreamController<AppPreferences> drawn;

  setUp(() {
    db = AppDatabase.inMemory();
    settings = SettingsRepository(db);
    drawn = StreamController<AppPreferences>();
  });
  tearDown(() async {
    // Not awaited: the listener is in the test's own clock, which has stopped.
    unawaited(drawn.close());
    await db.close();
  });

  Future<void> draw(WidgetTester tester) async {
    drawn.add(await settings.read());
    await pumpFrames(tester);
  }

  Future<void> pumpInterface(WidgetTester tester) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      overrides: [
        shellModeProvider.overrideWithValue(ShellMode.mobile),
        configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
        preferencesProvider.overrideWith((ref) => drawn.stream),
        ...settingsStoreOverrides(db),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await draw(tester);
    await tester.tap(find.text(_labels.settings.interfaceSection));
    await pumpFrames(tester);
  }

  /// Presses [other] and, once it is written but not yet drawn, [first].
  Future<void> pressAndGoBack(
    WidgetTester tester,
    Finder other,
    Finder first,
  ) async {
    await tester.tap(other);
    await pumpFrames(tester);
    await tester.tap(first);
    await pumpFrames(tester);
    await draw(tester);
  }

  testWidgets('a theme pressed back before the last pick is drawn is stored', (
    tester,
  ) async {
    await settings.setThemeMode(AppThemeMode.dark);
    await pumpInterface(tester);
    final names = _labels.settings.theme;

    await pressAndGoBack(
      tester,
      find.byTooltip(names.lightRose),
      find.byTooltip(names.dark),
    );

    expect((await settings.read()).themeMode, AppThemeMode.dark);
    expect(find.text(names.dark), findsOneWidget);
  });

  testWidgets('a Home style pressed back before it is drawn is stored', (
    tester,
  ) async {
    await pumpInterface(tester);
    final names = _labels.settings.homeStyle;

    await pressAndGoBack(
      tester,
      find.text(names.list),
      find.text(names.button),
    );

    expect((await settings.read()).homeStyle, HomeStyle.button);
  });

  testWidgets('a Connect button pressed back before it is drawn is stored', (
    tester,
  ) async {
    await pumpInterface(tester);
    final names = _labels.settings.connectButton;

    await pressAndGoBack(
      tester,
      find.text(names.powerComet),
      find.text(names.glitchDog),
    );

    expect((await settings.read()).connectLook, ConnectLookChoice.glitchDog);
  });
}
