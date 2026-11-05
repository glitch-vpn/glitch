// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

/// A setting's label is drawn in the row title face; only the screen's own
/// title keeps the display face.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('a setting label is a row title', (tester) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: ShellMode.desktopAdvanced,
      overrides: [
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
      ],
      // The screen shows its loader until the preferences stream emits.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    final context = tester.element(find.byType(SettingsScreen));
    final typography = context.tokens.typography;
    final labels = context.t.settings;

    for (final label in [
      labels.language.title,
      labels.theme.title,
      labels.scale.title,
      labels.routing.title,
      labels.dns.title,
    ]) {
      final style = tester.widget<Text>(find.text(label)).style!;
      expect(style.fontFamily, typography.rowTitle.fontFamily, reason: label);
      expect(style.fontSize, typography.rowTitle.fontSize, reason: label);
    }
    final title = tester.widget<Text>(find.text(labels.title)).style!;
    expect(title.fontFamily, typography.display.fontFamily);
  });
}
