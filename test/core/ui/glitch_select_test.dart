// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_select.dart';

import '../../support/pump_screen.dart';

const _options = [
  (value: 1, label: 'AsIs'),
  (value: 2, label: 'IpIfNonMatch'),
  (value: 3, label: 'IpOnDemand'),
];

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();

  Future<void> pump(
    WidgetTester tester, {
    ValueChanged<int>? onChanged,
    bool compact = false,
    String? semanticLabel,
  }) => pumpScreen(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 300,
        child: GlitchSelect<int>(
          value: 1,
          options: _options,
          semanticLabel: semanticLabel,
          onChanged: onChanged,
          compact: compact,
        ),
      ),
    ),
    // The panel's reveal is an animation the open and choose tests wait on.
    tickersEnabled: true,
  );

  testWidgets('is 40 high in a setting row and 32 when compact', (
    tester,
  ) async {
    await pump(tester, onChanged: (_) {});
    expect(tester.getSize(find.byType(GlitchSelect<int>)).height, 40);

    await pump(tester, onChanged: (_) {}, compact: true);
    expect(tester.getSize(find.byType(GlitchSelect<int>)).height, 32);
  });

  testWidgets('rests strong-muted and takes the fg ring while open', (
    tester,
  ) async {
    final colors = GlitchColors.of(ThemeVariant.dark);
    Color ring() {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlitchSelect<int>),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return ((box.decoration as BoxDecoration).border! as Border).top.color;
    }

    await pump(tester, onChanged: (_) {});
    expect(ring(), colors.strongMuted);

    await tester.tap(find.byType(GlitchSelect<int>));
    await tester.pumpAndSettle();
    expect(ring(), colors.fg);
  });

  testWidgets('opens an F18 panel 4 under it at its width, the value checked', (
    tester,
  ) async {
    await pump(tester, onChanged: (_) {});
    await tester.tap(find.byType(GlitchSelect<int>));
    await tester.pumpAndSettle();

    final trigger = tester.getRect(find.byType(GlitchSelect<int>));
    final panel = tester.getRect(find.byType(GlitchMenuPanel));
    expect(panel.top, trigger.bottom + 4);
    expect(panel.left, trigger.left);
    expect(panel.width, trigger.width);
    expect(
      find.descendant(
        of: find.byType(GlitchMenuRow),
        matching: find.byIcon(icons.check),
      ),
      findsOneWidget,
    );
  });

  testWidgets('chooses an option and closes', (tester) async {
    int? chosen;
    await pump(tester, onChanged: (value) => chosen = value);
    await tester.tap(find.byType(GlitchSelect<int>));
    await tester.pumpAndSettle();

    await tester.tap(find.text('IpOnDemand'));
    await tester.pumpAndSettle();

    expect(chosen, 3);
    expect(find.byType(GlitchMenuPanel), findsNothing);
  });

  testWidgets('a named select exposes its value and checked choices', (
    tester,
  ) async {
    const name = 'DNS strategy';
    await pump(tester, semanticLabel: name, onChanged: (_) {});

    final trigger = tester.getSemantics(find.bySemanticsLabel(name));
    expect(trigger.value, 'AsIs');
    expect(trigger.flagsCollection.isExpanded, Tristate.isFalse);
    expect(trigger.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(find.bySemanticsLabel('AsIs'), findsNothing);

    tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
      trigger.id,
      SemanticsAction.tap,
    );
    await tester.pumpAndSettle();

    expect(trigger.flagsCollection.isExpanded, Tristate.isTrue);
    for (final (index, option) in _options.indexed) {
      final data =
          tester
              .getSemantics(find.bySemanticsLabel(option.label))
              .getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(
        data.flagsCollection.isChecked,
        index == 0 ? CheckedState.isTrue : CheckedState.isFalse,
      );
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    }
  });

  testWidgets('a value the user cannot change is dimmed and does not open', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(GlitchSelect<int>));
    await tester.pumpAndSettle();

    expect(find.byType(GlitchMenuPanel), findsNothing);
    final opacity = tester.widget<Opacity>(
      find.descendant(
        of: find.byType(GlitchSelect<int>),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacity.opacity, 0.4);
  });
}
