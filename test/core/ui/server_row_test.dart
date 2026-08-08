// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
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
      expect(_fill(tester), colors.accentBgYellow);
      expect(_border(tester), colors.accentYellow);

      await hoverOver(tester, find.byType(ServerRow));
      expect(_fill(tester), colors.border);
      expect(_border(tester), colors.accentYellow);

      final press = await tester.startGesture(
        tester.getCenter(find.byType(ServerRow)),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), colors.border);
      expect(_border(tester), colors.accentYellow);

      await press.up();
      await tester.pumpAndSettle();
    });
  });
}
