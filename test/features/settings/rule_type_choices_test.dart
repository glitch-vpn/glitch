// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/selectable_button_semantics.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/presentation/rule_labels.dart';
import 'package:glitch/features/settings/presentation/rule_type_choices.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocale.values) {
    for (final mode in ShellMode.values) {
      for (final width in [288.0, 358.0]) {
        testWidgets('types wrap at $width in ${locale.name} ${mode.name}', (
          tester,
        ) async {
          final kinds = [
            for (final kind in RuleKind.values)
              if (kind !=
                  (mode == ShellMode.mobile ? RuleKind.process : RuleKind.app))
                kind,
          ];
          await pumpScreen(
            tester,
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: RuleTypeChoices(
                  kinds: kinds,
                  selected: RuleKind.domain,
                  onSelected: _ignoreSelection,
                ),
              ),
            ),
            mode: mode,
            locale: locale,
          );
          expect(tester.takeException(), isNull);
          final buttons = find.byType(GlitchButton);
          expect(buttons, findsNWidgets(kinds.length));
          final rows = <double>{};
          for (final button in buttons.evaluate()) {
            final finder = find.byWidget(button.widget);
            final bounds = tester.getRect(finder);
            expect(bounds.right, lessThanOrEqualTo(width));
            rows.add(bounds.top);
            final label = tester.widget<GlitchButton>(finder).label!;
            final text = tester.renderObject<RenderParagraph>(
              find.descendant(of: finder, matching: find.text(label)),
            );
            expect(text.didExceedMaxLines, isFalse);
          }
          expect(rows.length, inInclusiveRange(2, 3));
          expect(
            find.byType(SelectableButtonSemantics),
            findsNWidgets(kinds.length),
          );
        });
      }
    }
  }

  testWidgets('the chosen type is picked green, the others secondary', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: RuleTypeChoices(
          kinds: const [RuleKind.domain, RuleKind.full],
          selected: RuleKind.full,
          onSelected: _ignoreSelection,
        ),
      ),
      mode: ShellMode.desktopAdvanced,
    );
    final colors = tester.element(find.byType(RuleTypeChoices)).tokens.colors;
    final chosen = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(GlitchButton).at(1),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final chosenBox = chosen.decoration as BoxDecoration;
    expect(chosenBox.color, colors.accentBgGreen);
    expect(chosenBox.border!.top.color, colors.accentGreen);
    expect(chosenBox.boxShadow, anyOf(isNull, isEmpty));
    expect(
      tester.widget<GlitchButton>(find.byType(GlitchButton).at(0)).picked,
      isFalse,
    );
  });

  // Goldens cannot observe keyboard traversal or the selected semantics flag.
  testWidgets(
    'Tab reaches each type and Enter selects it with one selected semantic',
    (tester) async {
      var selected = RuleKind.domain;
      await pumpScreen(
        tester,
        StatefulBuilder(
          builder:
              (context, setState) => Align(
                alignment: Alignment.topLeft,
                child: RuleTypeChoices(
                  kinds: const [
                    RuleKind.domain,
                    RuleKind.full,
                    RuleKind.regexp,
                  ],
                  selected: selected,
                  onSelected: (kind) => setState(() => selected = kind),
                ),
              ),
        ),
        mode: ShellMode.desktopAdvanced,
        // Let the button ripple and state animations finish after activation.
        tickersEnabled: true,
      );
      final semantics = tester.ensureSemantics();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, RuleKind.full);
      final label = ruleKindLabel(AppLocale.en.translations, selected);
      expect(
        tester.getSemantics(find.byType(SelectableButtonSemantics).at(1)),
        matchesSemantics(
          label: label,
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(selected, RuleKind.regexp);
      semantics.dispose();
    },
  );
}

void _ignoreSelection(RuleKind kind) {}
