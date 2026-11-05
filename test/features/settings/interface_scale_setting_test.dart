// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/semantics_expectations.dart';

/// A screen reader's view of the scale tiles, which no golden shows.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('each interface scale tile is a button named by its value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: ShellMode.desktopAdvanced,
      overrides: [
        // A drift stream outlives the tree; the section it feeds is not under test.
        subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
      ],
      // The screen shows its loader until the preferences stream emits.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    for (final value in const ['0.75', '1', '1.25', '1.5']) {
      expectSelectableButton(tester, value, selected: value == '1');
    }
    handle.dispose();
  });
}
