// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/badges/ping_badge.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/server_row.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../../support/pump_screen.dart';

const _row = ServerRowData(
  name: 'Amsterdam 1',
  protocol: ServerProtocol.vless,
  transport: 'tcp',
  countryCode: 'nl',
  pingMs: 87,
);

Color _fill(WidgetTester tester) => decorationOf(tester, ServerRow).color!;

Color _border(WidgetTester tester) =>
    decorationOf(tester, ServerRow).border!.top.color;

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(WidgetTester tester, {bool selected = false}) => pumpScreen(
    tester,
    Center(child: ServerRow(data: _row, selected: selected, onTap: () {})),
    size: const Size(393, 200),
  );

  group('the surface ladder', () {
    testWidgets('moves one rung on hover and two on press', (tester) async {
      await pump(tester);
      expect(_fill(tester), colors.surface2);

      await hoverOver(tester, find.byType(ServerRow));
      expect(_fill(tester), colors.surface3);

      final press = await tester.startGesture(
        tester.getCenter(find.byType(ServerRow)),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), colors.border);

      await press.up();
      await tester.pumpAndSettle();
    });

    testWidgets('starts a selected row on its accent fill and keeps the '
        'accent border at every rung', (tester) async {
      await pump(tester, selected: true);
      expect(_fill(tester), colors.accentBgGreen);
      expect(_border(tester), colors.accentGreen);

      await hoverOver(tester, find.byType(ServerRow));
      expect(
        _fill(tester),
        Color.lerp(
          colors.accentBgGreen,
          colors.surface3,
          GlitchSurface.pickedTintMix,
        ),
      );
      expect(_border(tester), colors.accentGreen);

      final press = await tester.startGesture(
        tester.getCenter(find.byType(ServerRow)),
      );
      await tester.pumpAndSettle();
      expect(
        _fill(tester),
        Color.lerp(
          colors.accentBgGreen,
          colors.border,
          GlitchSurface.pickedTintMix,
        ),
      );
      expect(_border(tester), colors.accentGreen);

      await press.up();
      await tester.pumpAndSettle();
    });

    testWidgets('ends a selected row in a check in accent-green', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byIcon(const AppIcons().check), findsNothing);

      await pump(tester, selected: true);
      final check = tester.widget<Icon>(find.byIcon(const AppIcons().check));
      expect(check.color, colors.accentGreen);
    });
  });

  group('renaming', () {
    testWidgets("puts F2's rename in place of both lines and keeps the row "
        'height', (tester) async {
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: ServerRow(
            data: _row,
            menuItems: [GlitchMenuItem(label: 'Rename', onSelected: () {})],
          ),
        ),
        size: const Size(393, 200),
      );
      final resting = tester.getSize(find.byType(ServerRow)).height;

      await pumpScreen(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: ServerRow(data: _row, editing: true),
        ),
        size: const Size(393, 200),
        // The autofocused rename's caret blinks for ever.
        settle: false,
      );
      expect(find.byType(GlitchField), findsOneWidget);
      expect(find.byType(PingBadge), findsOneWidget);
      expect(tester.getSize(find.byType(ServerRow)).height, resting);
    });
  });
}
