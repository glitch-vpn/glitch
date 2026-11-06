// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/launcher_identity.dart';
import 'package:glitch_vpn/core/ui/glitch_settings_group.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_mimic.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('K14 disguise row ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          GlitchSettingsGroup(
            children: [
              SettingsMimic(
                readIdentity: () async => LauncherIdentity.weather,
                selectIdentity: (identity) async => identity,
              ),
            ],
          ),
        ),
        // A component frame; callbacks make the Android-only row visible on the host.
        size: const Size(358, 180),
        variant: variant.value,
        tickersEnabled: true,
      );
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/settings_mimic_${variant.key}.png'),
      );
    });
  }
}
