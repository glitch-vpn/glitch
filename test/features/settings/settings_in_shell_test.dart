// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

/// Settings inside the simple desktop's shell, which narrows the page while a
/// drawer is open: the page and its tab must outlive the drawer.
void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  testWidgets(
    'the Advanced settings switch writes the mode and keeps the tab',
    (tester) async {
      await pumpScreen(
        tester,
        GlitchShell(
          selected: ShellDestination.settings,
          onSelected: (_) {},
          onToggleTheme: () {},
          onAdd: () {},
          onMinimize: () {},
          onClose: () {},
          body: const SettingsScreen(),
        ),
        mode: ShellMode.desktopSimple,
        overrides: [
          subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(preferences(desktopAdvanced: false)),
          ),
          appDatabaseProvider.overrideWithValue(db),
          settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await tester.tap(find.text(_labels.settings.routing.title));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.tab.general));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.advancedSettings.title));
      await pumpFrames(tester);

      // The page stays on the tab it was on.
      expect(
        find.text(_labels.settings.advancedSettings.title),
        findsOneWidget,
      );
      final thrown = tester.takeException();
      expect(thrown, isNull, reason: "$thrown");
      expect(
        (await db.select(db.appSettings).getSingle()).desktopAdvanced,
        isTrue,
      );
    },
  );
}
