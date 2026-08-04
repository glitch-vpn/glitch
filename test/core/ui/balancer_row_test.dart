import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/balancer_row.dart';

import '../../support/pump_screen.dart';

Color _fill(WidgetTester tester) => decorationOf(tester, BalancerRow).color!;

Color _border(WidgetTester tester) =>
    decorationOf(tester, BalancerRow).border!.top.color;

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pump(WidgetTester tester, {bool selected = false}) => pumpScreen(
    tester,
    Center(
      child: BalancerRow(label: 'Balancer', selected: selected, onTap: () {}),
    ),
    size: const Size(393, 200),
  );

  testWidgets('the row climbs the surface ladder on hover and press', (
    tester,
  ) async {
    await pump(tester);
    expect(_fill(tester), colors.surface2);
    expect(_border(tester), colors.border);

    await hoverOver(tester, find.byType(BalancerRow));
    expect(_fill(tester), colors.surface3);
    expect(_border(tester), colors.border);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(BalancerRow)),
    );
    await tester.pumpAndSettle();
    expect(_fill(tester), colors.border);
    expect(_border(tester), colors.mutedFg);

    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a selected row keeps its accent border in every state', (
    tester,
  ) async {
    await pump(tester, selected: true);
    expect(_fill(tester), colors.accentBgYellow);
    expect(_border(tester), colors.accentYellow);

    await hoverOver(tester, find.byType(BalancerRow));
    expect(_fill(tester), colors.border);
    expect(_border(tester), colors.accentYellow);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(BalancerRow)),
    );
    await tester.pumpAndSettle();
    expect(_fill(tester), colors.border);
    expect(_border(tester), colors.accentYellow);

    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the fills are the whole of the feedback', (tester) async {
    await pump(tester);

    final ink = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(BalancerRow),
        matching: find.byType(InkWell),
      ),
    );
    expect(
      ink.overlayColor?.resolve(const {WidgetState.hovered}),
      Colors.transparent,
    );
  });

  testWidgets('the icon takes its design box and overflows the glyph', (
    tester,
  ) async {
    await pump(tester);
    final metrics = tester.element(find.byType(BalancerRow)).tokens.metrics;

    expect(
      tester.getSize(find.byType(OverflowBox)),
      const Size(BalancerRow.iconSize, BalancerRow.iconSize),
    );
    expect(
      tester.getSize(find.byIcon(icons.vpnLock)).width,
      metrics.icon(BalancerRow.iconSize),
    );
  });

  testWidgets('tapping the row reports it', (tester) async {
    var taps = 0;
    await pumpScreen(
      tester,
      Center(child: BalancerRow(label: 'Balancer', onTap: () => taps++)),
      size: const Size(393, 200),
    );

    await tester.tap(find.byType(BalancerRow));
    expect(taps, 1);
  });
}
