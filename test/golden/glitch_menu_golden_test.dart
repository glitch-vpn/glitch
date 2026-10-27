// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  // A test that taps, hovers or opens a menu runs with `tickersEnabled: true`:
  // under muted tickers the ripple and the fill transitions freeze wherever the
  // frame caught them, which no image can pin.

  const panelsFrame = Size(700, 240);
  const statesFrame = Size(560, 200);
  const anchoredFrame = Size(390, 300);

  Widget panelsRow(List<Widget> panels) => framed(
    Builder(
      builder:
          (context) => Padding(
            padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
            child: Wrap(
              spacing: context.tokens.metrics.spacingMd,
              runSpacing: context.tokens.metrics.spacingMd,
              children: panels,
            ),
          ),
    ),
  );

  Widget providerPanel(
    BuildContext context, {
    bool focusMiddle = false,
    String rename = 'Rename',
  }) {
    final icons = context.tokens.icons;
    return GlitchMenuPanel(
      children: [
        GlitchMenuRow(
          label: rename,
          icon: icons.rename,
          reserveIconSlot: true,
          onTap: () {},
        ),
        GlitchMenuRow(
          label: 'Account',
          icon: icons.account,
          reserveIconSlot: true,
          autofocus: focusMiddle,
          onTap: () {},
        ),
        GlitchMenuRow(
          label: 'Delete',
          icon: icons.delete,
          reserveIconSlot: true,
          danger: true,
          onTap: () {},
        ),
      ],
    );
  }

  for (final variant in goldenVariants.entries) {
    testWidgets('menu panels ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        panelsRow([
          Builder(builder: (context) => providerPanel(context)),
          GlitchMenuPanel(
            children: [
              for (final (index, label)
                  in const [
                    'Default',
                    'Least ping',
                    'Random',
                    'Round robin',
                  ].indexed)
                GlitchMenuRow(label: label, checked: index == 1, onTap: () {}),
            ],
          ),
          Builder(
            builder:
                (context) => providerPanel(
                  context,
                  rename:
                      'A very long name that cannot fit in two hundred '
                      'and eighty pixels',
                ),
          ),
        ]),
        size: panelsFrame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_menu_panels_${variant.key}.png'),
      );
    });

    testWidgets('menu item states ${variant.key}', (tester) async {
      // Hover, press and keyboard focus are three controls' worth of state, so
      // a mouse hovers the first panel, a finger holds the second and the third
      // takes the keyboard's focus.
      await pumpScreen(
        tester,
        panelsRow([
          Builder(builder: (context) => providerPanel(context)),
          Builder(builder: (context) => providerPanel(context)),
          Builder(
            builder: (context) => providerPanel(context, focusMiddle: true),
          ),
        ]),
        size: statesFrame,
        variant: variant.value,
        tickersEnabled: true,
      );

      final renames = find.text('Rename');
      await hoverOver(tester, renames.at(0));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Account').at(1)),
      );
      addTearDown(finger.cancel);
      // A pointer down hides the ring, so the keyboard comes last: down and
      // back up leaves the focus on the third panel's middle row.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_menu_states_${variant.key}.png'),
      );
    });

    testWidgets('menu opened below its anchor ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Builder(
            builder:
                (context) => Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
                    child: GlitchOptionsMenu(
                      items: [
                        GlitchMenuItem(
                          label: 'Rename',
                          icon: context.tokens.icons.rename,
                          onSelected: () {},
                        ),
                        GlitchMenuItem(
                          label: 'Delete',
                          icon: context.tokens.icons.delete,
                          danger: true,
                          onSelected: () {},
                        ),
                      ],
                    ),
                  ),
                ),
          ),
        ),
        size: anchoredFrame,
        variant: variant.value,
        tickersEnabled: true,
      );

      await tester.tap(find.byType(GlitchOptionsMenu));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/glitch_menu_down_${variant.key}.png'),
      );
    });

    testWidgets('menu opened upward and to the left ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(
          Builder(
            builder:
                (context) => Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
                    child: GlitchOptionsMenu(
                      items: [
                        for (final label in const [
                          'Default',
                          'Least ping',
                          'Random',
                          'Round robin',
                        ])
                          GlitchMenuItem(
                            label: label,
                            checked: label == 'Random',
                            onSelected: () {},
                          ),
                      ],
                    ),
                  ),
                ),
          ),
        ),
        size: anchoredFrame,
        variant: variant.value,
        tickersEnabled: true,
      );

      await tester.tap(find.byType(GlitchOptionsMenu));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/glitch_menu_up_end_${variant.key}.png'),
      );
    });
  }
}
