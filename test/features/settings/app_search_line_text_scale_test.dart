// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_checkbox.dart';
import 'package:glitch/features/settings/presentation/app_search_line.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';

/// «Hide system apps» under the picker's search, on a phone 360 dp wide: the
/// label goes on to the lines it needs and the checkbox stays at the first
/// line's centre.
void main() {
  setUpAll(loadAppFonts);

  for (final locale in [AppLocale.ru, AppLocale.de]) {
    for (final textScale in [1.0, 1.4, 2.0]) {
      testWidgets(
        'the label is whole at text ×$textScale in ${locale.languageCode}',
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final collector = OverflowCollector();
          await collector.collecting(() async {
            await pumpScreen(
              tester,
              Padding(
                padding: const EdgeInsets.all(16),
                child: AppSearchLine(placeholder: 'Search', onChanged: (_) {}),
              ),
              size: const Size(360, 640),
              locale: locale,
            );
          });

          expect(collector.overflows, isEmpty);
          final label =
              locale.translations.settings.routing.appPicker.hideSystemApps;
          final text = tester.getRect(find.text(label));
          final box = tester.getRect(find.byType(GlitchCheckbox));
          expect(text.right, lessThanOrEqualTo(360 - 16));
          final painted = tester.renderObject<RenderParagraph>(
            find.text(label),
          );
          expect(painted.didExceedMaxLines, isFalse);

          // The checkbox and the first line share a centre, however many lines
          // the label takes.
          final control = tester.element(find.byType(AppSearchLine)).tokens;
          final firstLine = painted.getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
          );
          expect(
            box.center.dy,
            moreOrLessEquals(
              text.top + firstLine.first.toRect().center.dy,
              epsilon: 1,
            ),
          );
          final row = tester.getRect(
            find
                .descendant(
                  of: find.byType(AppSearchLine),
                  matching: find.byType(ConstrainedBox),
                )
                .first,
          );
          expect(row.height, greaterThanOrEqualTo(control.metrics.control));
          if (textScale > 1) {
            expect(
              text.height,
              greaterThan(
                painted
                    .getBoxesForSelection(
                      const TextSelection(baseOffset: 0, extentOffset: 1),
                    )
                    .first
                    .toRect()
                    .height,
              ),
              reason: 'the label takes more than one line',
            );
          }
        },
      );
    }
  }
}
