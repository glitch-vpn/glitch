import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/provider_card.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  var expandToggles = 0;
  var layoutToggles = 0;
  var renames = 0;

  setUp(() {
    expandToggles = 0;
    layoutToggles = 0;
    renames = 0;
  });

  Future<void> pump(WidgetTester tester, {bool expanded = true}) => pumpScreen(
    tester,
    Align(
      alignment: Alignment.topCenter,
      child: ProviderCard(
        title: 'Glitch',
        servers: const [],
        expanded: expanded,
        layout: ServerListLayout.rows,
        onToggleExpanded: () => expandToggles++,
        onToggleLayout: () => layoutToggles++,
        menuItems: [
          GlitchMenuItem(label: 'Rename', onSelected: () => renames++),
        ],
      ),
    ),
  );

  Color? headerColor(WidgetTester tester) =>
      decorationOf(tester, ProviderCard).color;

  BoxDecoration toggle(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(
                find.ancestor(
                  of: find.byIcon(icons.layoutGrid),
                  matching: find.byType(AnimatedContainer),
                ),
              )
              .decoration!
          as BoxDecoration;

  testWidgets(
    'the layout toggle climbs the surface ladder on hover and press',
    (tester) async {
      await pump(tester);
      expect(toggle(tester).color, colors.surface2);
      expect(toggle(tester).border!.top.color, colors.border);

      await hoverOver(tester, find.byIcon(icons.layoutGrid));
      expect(toggle(tester).color, colors.surface3);
      expect(toggle(tester).border!.top.color, colors.border);

      final press = await tester.startGesture(
        tester.getCenter(find.byIcon(icons.layoutGrid)),
      );
      await tester.pumpAndSettle();
      expect(toggle(tester).color, colors.border);
      expect(toggle(tester).border!.top.color, colors.mutedFg);

      await press.up();
      await tester.pumpAndSettle();
      expect(layoutToggles, 1);
    },
  );

  testWidgets('the toggler carries the design box, not a Material button', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byType(IconButton), findsNothing);
    expect(
      tester.getSize(
        find
            .ancestor(
              of: find.byIcon(icons.chevronDown),
              matching: find.byType(SizedBox),
            )
            .first,
      ),
      const Size(ProviderCard.togglerBox, ProviderCard.togglerBox),
    );
  });

  testWidgets('the toggler points forward closed and down open', (
    tester,
  ) async {
    await pump(tester, expanded: false);
    expect(find.byIcon(icons.expand), findsOneWidget);
    expect(find.byIcon(icons.chevronDown), findsNothing);

    await pump(tester);
    expect(find.byIcon(icons.chevronDown), findsOneWidget);
    expect(find.byIcon(icons.expand), findsNothing);
  });

  testWidgets('the header is the tap target, title included', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Glitch'));
    await tester.pumpAndSettle();
    expect(expandToggles, 1);

    await tester.tap(find.byIcon(icons.chevronDown));
    await tester.pumpAndSettle();
    expect(expandToggles, 2);
  });

  testWidgets('the options menu is its own target and leaves the card open', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    expect(find.text('Rename'), findsOneWidget);
    expect(expandToggles, 0);
  });

  testWidgets('the header climbs the surface ladder on hover and press', (
    tester,
  ) async {
    await pump(tester, expanded: false);
    expect(headerColor(tester), colors.surface);

    final pointer = await hoverOver(tester, find.text('Glitch'));
    expect(headerColor(tester), colors.surface2);

    final press = await tester.startGesture(
      tester.getCenter(find.text('Glitch')),
    );
    await tester.pumpAndSettle();
    expect(headerColor(tester), colors.surface3);

    await press.up();
    await tester.pumpAndSettle();
    expect(headerColor(tester), colors.surface2);

    await pointer.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(headerColor(tester), colors.surface);
  });
}
