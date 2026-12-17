// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/advanced_routing_host.dart';
import '../support/pump_screen.dart';
import '../support/settings_host.dart';

/// K16's Routing with the advanced depth in the simple window: the rules' pane
/// is narrow, so the search takes a line under the title and the view switch.
void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('routing advanced in the simple window ${variant.key}', (
      tester,
    ) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await pumpScreen(
        tester,
        framed(const SettingsScreen()),
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        overrides: [
          ...advancedRoutingOverrides(
            repository: recordingRuleRepository(),
            variant: variant.value,
          ),
          ...settingsStoreOverrides(db),
        ],
        reduceMotion: null,
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester, frames: 12);
      await tester.tap(
        find.text(AppLocale.en.translations.settings.routing.title),
      );
      await pumpFrames(tester, frames: 40);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/routing_advanced_simple_window_${variant.key}.png',
        ),
      );
    });
  }
}
