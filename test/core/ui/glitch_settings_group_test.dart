// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

bool _hasRing(Widget widget) =>
    widget is DecoratedBox &&
    widget.decoration is BoxDecoration &&
    (widget.decoration as BoxDecoration).border != null;

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<void> pumpRow(
    WidgetTester tester,
    GlitchSettingsRow row, {
    ShellMode mode = ShellMode.mobile,
  }) => pumpScreen(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 358, child: GlitchSettingsGroup(children: [row])),
    ),
    mode: mode,
  );

  double rowHeight(WidgetTester tester) =>
      tester.getSize(find.byType(GlitchSettingsRow)).height;

  testWidgets('a phone row is 48, or 56 with a description', (tester) async {
    await pumpRow(tester, const GlitchSettingsRow(label: 'Routing'));
    expect(rowHeight(tester), 48);

    await pumpRow(
      tester,
      const GlitchSettingsRow(label: 'Routing', description: 'Rules'),
    );
    expect(rowHeight(tester), 56);
  });

  testWidgets('a desktop row is 40, or 48 with a description', (tester) async {
    await pumpRow(
      tester,
      const GlitchSettingsRow(label: 'Routing'),
      mode: ShellMode.desktopSimple,
    );
    expect(rowHeight(tester), 40);

    await pumpRow(
      tester,
      const GlitchSettingsRow(label: 'Routing', description: 'Rules'),
      mode: ShellMode.desktopSimple,
    );
    expect(rowHeight(tester), 48);
  });

  testWidgets('a value stands under the label as a second line', (
    tester,
  ) async {
    await pumpRow(
      tester,
      const GlitchSettingsRow(label: 'Language', value: 'English'),
    );
    expect(rowHeight(tester), 56);
    expect(
      tester.getTopLeft(find.text('English')).dy,
      greaterThan(tester.getBottomLeft(find.text('Language')).dy - 1),
    );
  });

  testWidgets('a long label, value and description wrap and are not cut', (
    tester,
  ) async {
    await pumpRow(
      tester,
      GlitchSettingsRow(
        label: 'Stratégie de répartition de charge très longue pour Xray ' * 2,
        value: 'Valeur choisie très longue qui ne tient pas sur une ligne ' * 2,
        description:
            'Description très longue qui ne tient pas sur une ligne ' * 2,
        control: const SizedBox(width: 36, height: 20),
      ),
    );
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(text.maxLines, isNull);
      expect(text.overflow, isNot(TextOverflow.ellipsis));
    }
    expect(tester.takeException(), isNull);
    expect(rowHeight(tester), greaterThan(56 + 20));
  });

  testWidgets('a block is a fill and no ring unless it carries a tone', (
    tester,
  ) async {
    await pumpRow(tester, const GlitchSettingsRow(label: 'Routing'));
    expect(find.byWidgetPredicate(_hasRing), findsNothing);

    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 358,
          child: GlitchSettingsGroup(
            ring: colors.accentYellow,
            children: const [GlitchSettingsRow(label: 'Routing')],
          ),
        ),
      ),
    );
    expect(find.byWidgetPredicate(_hasRing), findsOneWidget);
  });

  testWidgets('a tall row is its label line and its control, padded 12', (
    tester,
  ) async {
    await pumpRow(
      tester,
      const GlitchSettingsRow(label: 'Theme', child: SizedBox(height: 48)),
    );

    // Padding, the label line, a gap, the control and padding, on the `spacing-sm`
    // step.
    expect(
      rowHeight(tester),
      12 + GlitchSettingsRow.tallLabelHeight + 12 + 48 + 12,
    );
  });

  testWidgets(
    'a row with an onTap answers a tap, and a disabled one does not',
    (tester) async {
      var taps = 0;
      await pumpRow(
        tester,
        GlitchSettingsRow(label: 'Routing', onTap: () => taps++),
      );
      await tester.tap(find.text('Routing'));
      expect(taps, 1);

      await pumpRow(
        tester,
        GlitchSettingsRow(
          label: 'Routing',
          enabled: false,
          onTap: () => taps++,
        ),
      );
      await tester.tap(find.text('Routing'));
      expect(taps, 1);
    },
  );

  testWidgets('a row climbs the surface ladder on hover and press', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 358,
          child: GlitchSettingsGroup(
            children: [GlitchSettingsRow(label: 'Routing', onTap: () {})],
          ),
        ),
      ),
      // The fills fade in over a frame budget that muted tickers never spend.
      tickersEnabled: true,
    );
    final label = find.text('Routing');

    expect(surfaceFillAround(tester, label), colors.surface);

    final mouse = await hoverOver(tester, label);
    expect(surfaceFillAround(tester, label), colors.surface2);
    await mouse.moveTo(Offset.zero);

    final finger = await tester.startGesture(tester.getCenter(label));
    await tester.pumpAndSettle();
    expect(surfaceFillAround(tester, label), colors.surface3);
    await finger.up();
  });

  testWidgets('a danger row paints its icon and label danger', (tester) async {
    await pumpRow(
      tester,
      const GlitchSettingsRow(label: 'Sign out', danger: true),
    );

    expect(
      tester.widget<Text>(find.text('Sign out')).style!.color,
      colors.dangerFg,
    );
  });

  testWidgets('the trail is the glyph its kind names', (tester) async {
    for (final (trail, glyph) in [
      (GlitchRowTrail.link, const AppIcons().expand),
      (GlitchRowTrail.collapsed, const AppIcons().chevronDown),
      (GlitchRowTrail.expanded, const AppIcons().chevronUp),
      (GlitchRowTrail.external, const AppIcons().externalLink),
    ]) {
      await pumpRow(tester, GlitchSettingsRow(label: 'Row', trail: trail));

      expect(find.byIcon(glyph), findsOneWidget, reason: '$trail');
    }
  });

  testWidgets('a toggle row exposes one switch with its state and action', (
    tester,
  ) async {
    const name = 'Reduce motion';
    var toggled = false;
    await pumpRow(
      tester,
      GlitchSettingsRow(
        label: name,
        control: const GlitchRowToggle(value: false),
        onTap: () => toggled = true,
      ),
    );
    final row = find.bySemanticsLabel(name);
    final control = tester.getSemantics(row);
    expect(control.flagsCollection.isToggled, Tristate.isFalse);
    expect(control.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
      control.id,
      SemanticsAction.tap,
    );
    expect(toggled, isTrue);

    await pumpRow(
      tester,
      const GlitchSettingsRow(
        label: name,
        enabled: false,
        control: GlitchToggle(value: true, enabled: false),
      ),
    );
    final disabled = tester.getSemantics(row).getSemanticsData();
    expect(disabled.flagsCollection.isToggled, Tristate.isTrue);
    expect(disabled.flagsCollection.isEnabled, Tristate.isFalse);
    expect(disabled.hasAction(SemanticsAction.tap), isFalse);
  });

  testWidgets('a divider stands between rows only', (tester) async {
    await pumpScreen(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 358,
          child: GlitchSettingsGroup(
            children: [
              GlitchSettingsRow(label: 'One'),
              GlitchSettingsRow(label: 'Two'),
              GlitchSettingsRow(label: 'Three'),
            ],
          ),
        ),
      ),
    );

    final dividers = find.descendant(
      of: find.byType(GlitchSettingsGroup),
      matching: find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == colors.border,
      ),
    );

    expect(dividers, findsNWidgets(2));
    // Dividers take no height of their own: three 48 rows.
    expect(tester.getSize(find.byType(GlitchSettingsGroup)).height, 3 * 48);
  });

  testWidgets('a focused toggle row draws the row ring only', (tester) async {
    GlitchFocusVisibility.instance.reset();
    addTearDown(GlitchFocusVisibility.instance.reset);
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 358,
          child: GlitchSettingsGroup(
            children: [
              GlitchSettingsRow(
                label: 'Launch at sign-in',
                control: const GlitchRowToggle(value: false),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
      // The toggle keeps animation controllers, so the binding's tickers stay on.
      tickersEnabled: true,
    );

    expect(focusRing(within: find.byType(GlitchSettingsRow)), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(focusRing(within: find.byType(GlitchSettingsRow)), findsOneWidget);
  });
}
