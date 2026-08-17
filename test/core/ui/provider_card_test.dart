// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch/gradient_ring.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_progress_bar.dart';
import 'package:glitch_vpn/core/ui/provider_card.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

/// A plan with its whole allowance spent, so the limit line is drawn.
SubscriptionWithProvider _spent({DateTime? refillAt}) =>
    subscriptionWithProvider(
      trafficUp: 20 * gb,
      trafficDown: 0,
      trafficTotal: 20 * gb,
      refillAt: refillAt,
    );

/// A plan with a date of its own, with or without figures to show beside it.
SubscriptionWithProvider _dated({bool hideTraffic = false}) =>
    subscriptionWithProvider(
      hideTraffic: hideTraffic,
      trafficUp: hideTraffic ? null : gb,
      trafficTotal: hideTraffic ? null : 20 * gb,
      expiresAt: DateTime(2026, 8, 12),
    );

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

  Future<void> pump(
    WidgetTester tester, {
    bool expanded = true,
    bool editingTitle = false,
    ProviderCardKind kind = ProviderCardKind.manual,
    SubscriptionWithProvider? subscription,
    bool expired = false,
    VoidCallback? onRefresh,
    bool refreshing = false,
  }) => pumpScreen(
    tester,
    Align(
      alignment: Alignment.topCenter,
      child: ProviderCard(
        title: 'Glitch',
        servers: const [],
        expanded: expanded,
        layout: ServerListLayout.rows,
        kind: kind,
        subscription: subscription,
        expired: expired,
        onRefresh: onRefresh,
        refreshing: refreshing,
        onToggleExpanded: () => expandToggles++,
        onToggleLayout: () => layoutToggles++,
        editingTitle: editingTitle,
        onTitleRenamed: (_) {},
        onTitleRenameCancelled: () {},
        menuItems: [
          GlitchMenuItem(label: 'Rename', onSelected: () => renames++),
        ],
      ),
    ),
  );

  Color? cardColor(WidgetTester tester) =>
      decorationOf(tester, ProviderCard).color;

  Size cardFillSize(WidgetTester tester) => tester.getSize(
    find
        .descendant(
          of: find.byType(ProviderCard),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );

  BoxDecoration toggle(WidgetTester tester) =>
      decorationAroundIcon(tester, icons.layoutGrid);

  GradientRing ring(WidgetTester tester) => tester.widget<GradientRing>(
    find.ancestor(
      of: find.byIcon(icons.refresh),
      matching: find.byType(GradientRing),
    ),
  );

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

  testWidgets('the header climbs the card up the surface ladder', (
    tester,
  ) async {
    await pump(tester, expanded: false);
    expect(cardColor(tester), colors.surface);

    final pointer = await hoverOver(tester, find.text('Glitch'));
    expect(cardColor(tester), colors.surface2);

    final press = await tester.startGesture(
      tester.getCenter(find.text('Glitch')),
    );
    await tester.pumpAndSettle();
    expect(cardColor(tester), colors.surface3);

    await press.up();
    await tester.pumpAndSettle();
    expect(cardColor(tester), colors.surface2);

    await pointer.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(cardColor(tester), colors.surface);
  });

  testWidgets('the fill an expanded header drives covers the whole card', (
    tester,
  ) async {
    await pump(tester);

    await hoverOver(tester, find.text('Glitch'));

    expect(cardColor(tester), colors.surface2);
    expect(cardFillSize(tester), tester.getSize(find.byType(ProviderCard)));
  });

  testWidgets('the layout toggle leaves the card calm', (tester) async {
    await pump(tester);

    await hoverOver(tester, find.byIcon(icons.layoutGrid));

    expect(toggle(tester).color, colors.surface3);
    expect(cardColor(tester), colors.surface);
  });

  testWidgets('a header being renamed is neither a tap target nor a fill', (
    tester,
  ) async {
    await pump(tester, expanded: false, editingTitle: true);

    await tester.tap(find.byIcon(icons.expand));
    await tester.pumpAndSettle();
    expect(expandToggles, 0);

    await hoverOver(tester, find.byIcon(icons.expand));
    expect(cardColor(tester), colors.surface);
  });

  testWidgets('the options menu leaves the card calm', (tester) async {
    await pump(tester);

    await hoverOver(tester, find.byType(GlitchOptionsMenu));

    expect(cardColor(tester), colors.surface);
  });

  testWidgets('the refresh control wears the ring while a fetch is open', (
    tester,
  ) async {
    await pump(tester, kind: ProviderCardKind.subscription, onRefresh: () {});
    expect(ring(tester).active, isFalse);

    await pump(
      tester,
      kind: ProviderCardKind.subscription,
      onRefresh: () {},
      refreshing: true,
    );
    expect(ring(tester).active, isTrue);
  });

  testWidgets('the traffic block dates the refill only when one is known', (
    tester,
  ) async {
    await pump(
      tester,
      expanded: false,
      kind: ProviderCardKind.subscription,
      subscription: _spent(refillAt: refillDate),
    );
    expect(find.textContaining('Limit resets on: '), findsOneWidget);
    expect(find.textContaining('12.08.2026 22:30'), findsOneWidget);

    await pump(
      tester,
      expanded: false,
      kind: ProviderCardKind.subscription,
      subscription: _spent(),
    );
    expect(find.textContaining('Limit resets on: '), findsNothing);
  });

  testWidgets('a plan past its date says so instead of dating it', (
    tester,
  ) async {
    await pump(
      tester,
      expanded: false,
      kind: ProviderCardKind.subscription,
      subscription: _dated(),
      expired: true,
    );
    expect(find.text('Expired'), findsOneWidget);
    expect(find.textContaining('Expires: '), findsNothing);
    expect(
      tester.widget<Text>(find.text('Expired')).style?.color,
      colors.danger,
    );

    await pump(
      tester,
      expanded: false,
      kind: ProviderCardKind.subscription,
      subscription: _dated(),
    );
    expect(find.textContaining('Expires: 12.08.2026'), findsOneWidget);
    expect(find.text('Expired'), findsNothing);
  });

  testWidgets('a hidden allowance keeps the refill date and drops the bar', (
    tester,
  ) async {
    await pump(
      tester,
      expanded: false,
      kind: ProviderCardKind.subscription,
      subscription: subscriptionWithProvider(
        hideTraffic: true,
        refillAt: refillDate,
      ),
    );

    expect(find.textContaining('Limit resets on: '), findsOneWidget);
    expect(find.byType(GlitchProgressBar), findsNothing);
    expect(find.textContaining('Limit: '), findsNothing);
  });

  testWidgets('a hidden allowance still carries the plan out to its date', (
    tester,
  ) async {
    await pump(
      tester,
      expanded: false,
      kind: ProviderCardKind.subscription,
      subscription: _dated(hideTraffic: true),
    );

    expect(find.textContaining('Expires: 12.08.2026'), findsOneWidget);
    expect(find.byType(GlitchProgressBar), findsNothing);
    expect(find.textContaining('Limit'), findsNothing);
  });
}
