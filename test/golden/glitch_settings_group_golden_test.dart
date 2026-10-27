// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/core/ui/glitch_settings_group.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  // A test that taps, hovers or opens a menu runs with `tickersEnabled: true`:
  // under muted tickers the ripple and the fill transitions freeze wherever the
  // frame caught them, which no image can pin.

  const phoneFrame = Size(390, 640);
  const statesFrame = Size(390, 240);

  Widget screen(List<Widget> blocks) => framed(
    Builder(
      builder:
          (context) => Padding(
            padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: context.tokens.metrics.spacingLg,
              children: blocks,
            ),
          ),
    ),
  );

  Widget phoneBlock(BuildContext context, {GlitchRowDensity? density}) {
    final tokens = context.tokens;
    final icons = tokens.icons;
    final rowDensity = density ?? GlitchRowDensity.phone;

    return GlitchSettingsGroup(
      children: [
        GlitchSettingsRow(
          icon: icons.language,
          label: 'Language',
          value: 'English',
          trail: GlitchRowTrail.collapsed,
          density: rowDensity,
          onTap: () {},
        ),
        GlitchSettingsRow(
          icon: icons.shareHwid,
          label: 'Send HWID',
          description: 'Identifies this device to the provider',
          control: const GlitchToggle(value: true),
          density: rowDensity,
          onTap: () {},
        ),
        GlitchSettingsRow(
          icon: icons.disableUdp,
          label: 'Disable UDP',
          description: 'Slows down calls',
          descriptionColor: tokens.colors.danger,
          control: const GlitchToggle(value: false),
          density: rowDensity,
          onTap: () {},
        ),
        GlitchSettingsRow(
          icon: icons.routing,
          label: 'Routing',
          trail: GlitchRowTrail.link,
          density: rowDensity,
          onTap: () {},
        ),
        GlitchSettingsRow(
          icon: icons.support,
          label: 'Documentation',
          trail: GlitchRowTrail.external,
          density: rowDensity,
          onTap: () {},
        ),
        GlitchSettingsRow(
          icon: icons.dns,
          label: 'Disabled row',
          trail: GlitchRowTrail.link,
          enabled: false,
          density: rowDensity,
          onTap: () {},
        ),
        GlitchSettingsRow(
          icon: icons.close,
          label: 'Sign out',
          danger: true,
          density: rowDensity,
          onTap: () {},
        ),
      ],
    );
  }

  for (final variant in goldenVariants.entries) {
    testWidgets('settings group phone ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        screen([Builder(builder: phoneBlock)]),
        size: phoneFrame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/glitch_settings_group_phone_${variant.key}.png',
        ),
      );
    });

    testWidgets('settings group popup density and a tall row '
        '${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        screen([
          Builder(
            builder:
                (context) =>
                    phoneBlock(context, density: GlitchRowDensity.popup),
          ),
          Builder(
            builder:
                (context) => GlitchSettingsGroup(
                  children: [
                    GlitchSettingsRow(
                      icon: context.tokens.icons.interfaceScale,
                      label: 'Mode',
                      child: GlitchSegmented<int>(
                        fill: true,
                        selected: 0,
                        onSelected: (_) {},
                        options: const [
                          GlitchSegment(value: 0, label: 'Standard'),
                          GlitchSegment(value: 1, label: 'Advanced'),
                        ],
                      ),
                    ),
                  ],
                ),
          ),
        ]),
        size: phoneFrame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/glitch_settings_group_popup_${variant.key}.png',
        ),
      );
    });

    testWidgets('settings group row states ${variant.key}', (tester) async {
      // A mouse hovers the first row, a finger holds the second and the third
      // takes the keyboard's focus.
      await pumpScreen(
        tester,
        screen([
          Builder(
            builder:
                (context) => GlitchSettingsGroup(
                  children: [
                    GlitchSettingsRow(
                      icon: context.tokens.icons.routing,
                      label: 'Hovered',
                      trail: GlitchRowTrail.link,
                      onTap: () {},
                    ),
                    GlitchSettingsRow(
                      icon: context.tokens.icons.dns,
                      label: 'Pressed',
                      trail: GlitchRowTrail.link,
                      onTap: () {},
                    ),
                    GlitchSettingsRow(
                      icon: context.tokens.icons.language,
                      label: 'Focused',
                      trail: GlitchRowTrail.link,
                      onTap: () {},
                    ),
                  ],
                ),
          ),
        ]),
        size: statesFrame,
        variant: variant.value,
        tickersEnabled: true,
      );

      await hoverOver(tester, find.text('Hovered'));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Pressed')),
      );
      addTearDown(finger.cancel);
      // A pointer down hides the ring, so the keyboard comes last.
      for (var row = 0; row < 3; row++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pumpAndSettle();

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/glitch_settings_group_states_${variant.key}.png',
        ),
      );
    });
  }
}
