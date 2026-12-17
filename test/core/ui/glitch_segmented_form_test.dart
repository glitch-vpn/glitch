// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show CheckedState;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_segmented.dart';
import 'package:glitch/core/ui/glitch_segmented_form.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/connection_info/presentation/logs_view.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  group('chooseSegmentedForm', () {
    SegmentedForm form(List<double> widths, double room) =>
        chooseSegmentedForm(naturalWidths: widths, room: room);

    test('one row while the widths add up to the room, edge included', () {
      expect(form([50, 50, 50, 50], 200), SegmentedForm.row);
      expect(form([50, 50, 50, 50.5], 200), isNot(SegmentedForm.row));
    });

    test('two or three choices go from the row to the column', () {
      expect(form([150, 150], 200), SegmentedForm.column);
      expect(form([100, 100, 100], 200), SegmentedForm.column);
    });

    test('four choices make two rows while the widest fits its cell', () {
      // Two cells and one line between them: (room - 1) / 2.
      expect(form([99.5, 60, 60, 60], 200), SegmentedForm.rows);
      expect(form([100, 60, 60, 60], 200), SegmentedForm.column);
    });

    test('five choices make rows of three and two, by cells of a third', () {
      // Three cells and two lines: (room - 2) / 3.
      expect(form([66, 50, 50, 50, 50], 200), SegmentedForm.rows);
      expect(form([67, 50, 50, 50, 50], 200), SegmentedForm.column);
    });

    test('a room with no end leaves the row', () {
      expect(form([500, 500], double.infinity), SegmentedForm.row);
    });

    test('the first of two rows holds half the choices rounded up', () {
      expect([4, 5, 6].map(rowsFirstCount), [2, 3, 3]);
    });

    test('a row that fills is equal while every label fits', () {
      expect(sharedWidths([40, 60, 50], 300), [100, 100, 100]);
    });

    test('a longer label keeps its width and the others share the rest', () {
      expect(sharedWidths([40, 200, 50], 300), [50, 200, 50]);
    });
  });

  const scales = [1.4, 2.0];
  const locales = [AppLocale.en, AppLocale.ru, AppLocale.de];

  /// Pumps [switchOf] in a phone's column (390 less the page's 2 x 16).
  Future<void> pumpSwitch(
    WidgetTester tester,
    AppLocale locale,
    double scale,
    Widget Function(BuildContext context) switchOf,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Builder(builder: switchOf),
        ),
      ),
      locale: locale,
      tickersEnabled: true,
      raster: false,
    );
  }

  /// Every label is whole, every choice answers a tap and the keyboard reaches
  /// each one, in reading order.
  Future<void> expectEveryChoice(
    WidgetTester tester,
    List<String> labels,
    List<Object> values,
    List<Object> taps,
  ) async {
    for (final label in labels) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.didExceedMaxLines, isFalse, reason: '"$label" is cut');
      final painter = TextPainter(
        text: paragraph.text,
        textDirection: TextDirection.ltr,
        textScaler: paragraph.textScaler,
      )..layout();
      expect(
        paragraph.size.width,
        greaterThanOrEqualTo(painter.width - 0.5),
        reason: '"$label" is squeezed',
      );
      painter.dispose();
    }

    final box = tester.getRect(find.text(labels.first));
    expect(box.right, lessThanOrEqualTo(390 + 0.5));

    for (var i = 0; i < labels.length; i++) {
      await tester.ensureVisible(find.text(labels[i]));
      await tester.tap(find.text(labels[i]));
      await tester.pump();
      expect(taps.last, values[i]);
    }

    final seen = <FocusNode>[];
    for (var i = 0; i < labels.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      seen.add(FocusManager.instance.primaryFocus!);
    }
    expect(seen.toSet(), hasLength(labels.length));
    final tops = [for (final node in seen) node.rect.topLeft];
    final inReadingOrder = [...tops]..sort((a, b) {
      final byRow = a.dy.compareTo(b.dy);
      return byRow != 0 ? byRow : a.dx.compareTo(b.dx);
    });
    expect(tops, inReadingOrder);
  }

  for (final locale in locales) {
    for (final scale in scales) {
      final place = '${locale.languageCode} ×$scale';

      testWidgets('the rule\'s Action holds every choice at $place', (
        tester,
      ) async {
        final taps = <RuleChoice>[];
        late List<String> labels;
        await pumpSwitch(tester, locale, scale, (context) {
          final outcome = context.t.settings.routing.outcome;
          labels = [
            outcome.block,
            outcome.direct,
            outcome.proxy,
            context.t.settings.routing.ruleOutcome.route,
          ];
          return GlitchOutboundSegmented<RuleChoice>(
            height: 32,
            selected: RuleChoice.direct,
            onSelected: taps.add,
            options: [
              for (final (index, label) in labels.indexed)
                GlitchOutboundOption(
                  value: RuleChoice.values[index],
                  label: label,
                  tone: GlitchOutboundTone.values[index % 3],
                ),
            ],
          );
        });

        await expectEveryChoice(tester, labels, RuleChoice.values, taps);
      });

      testWidgets('the log level holds every choice at $place', (tester) async {
        final taps = <LogLevelChoice>[];
        late List<String> labels;
        await pumpSwitch(tester, locale, scale, (context) {
          final levels = context.t.logs.levels;
          labels = [levels.off, levels.errors, levels.info, levels.debug];
          return SizedBox(
            width: 358,
            child: LogLevelSegmented(
              selected: LogLevelChoice.info,
              onSelected: taps.add,
              fill: true,
            ),
          );
        });

        await expectEveryChoice(tester, labels, [
          LogLevelChoice.off,
          LogLevelChoice.errors,
          LogLevelChoice.info,
          LogLevelChoice.debug,
        ], taps);
      });

      testWidgets('the update interval holds every choice at $place', (
        tester,
      ) async {
        final taps = <int>[];
        late List<String> labels;
        await pumpSwitch(tester, locale, scale, (context) {
          final translations = context.t;
          labels = [
            translations.subscriptionDetails.intervalAuto,
            for (final hours in [1, 4, 12, 24])
              '$hours ${translations.duration.hours}',
          ];
          return SizedBox(
            width: 326,
            child: GlitchSegmented<int>(
              fill: true,
              plate: true,
              itemWidth: 0,
              selected: 4,
              onSelected: taps.add,
              options: [
                for (final (index, label) in labels.indexed)
                  GlitchSegment(value: index, label: label),
              ],
            ),
          );
        });

        await expectEveryChoice(tester, labels, [0, 1, 2, 3, 4], taps);
      });
    }
  }

  group('the form follows the size of the text', () {
    Future<Size> sizeOf(WidgetTester tester, double scale) async {
      await pumpSwitch(
        tester,
        AppLocale.ru,
        scale,
        (context) => SizedBox(
          width: 260,
          child: LogLevelSegmented(
            selected: LogLevelChoice.info,
            onSelected: (_) {},
            fill: true,
          ),
        ),
      );
      return tester.getSize(find.byType(LogLevelSegmented));
    }

    testWidgets('one row of 32 at the ordinary size', (tester) async {
      expect((await sizeOf(tester, 1)).height, 32);
    });

    testWidgets('two rows at 2.0 are more than one', (tester) async {
      final size = await sizeOf(tester, 2);
      expect(size.height, greaterThan(2 * 32));
      expect(size.width, 260);
    });
  });

  testWidgets('the choices are one group of exclusive choices in a column', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpSwitch(
      tester,
      AppLocale.ru,
      2,
      (context) => SizedBox(
        width: 260,
        child: GlitchSegmented<int>(
          selected: 1,
          onSelected: (_) {},
          options: [
            for (final (index, label)
                in ['Первый вариант', 'Второй', 'Третий'].indexed)
              GlitchSegment(value: index, label: label),
          ],
        ),
      ),
    );

    final parents = {
      for (final label in ['Первый вариант', 'Второй', 'Третий'])
        tester.getSemantics(find.text(label)).parent,
    };
    expect(parents, hasLength(1));
    expect(
      tester.getSemantics(find.text('Второй')).flagsCollection.isChecked,
      CheckedState.isTrue,
    );
    semantics.dispose();
  });

  testWidgets('a line of 1 px stands between the cells of a row and between '
      'the rows', (tester) async {
    await pumpSwitch(
      tester,
      AppLocale.ru,
      2,
      (context) => SizedBox(
        width: 260,
        child: LogLevelSegmented(
          selected: LogLevelChoice.info,
          onSelected: (_) {},
          fill: true,
        ),
      ),
    );

    final colors = GlitchColors.of(ThemeVariant.dark);
    final lines = tester.widgetList<ColoredBox>(
      find.descendant(
        of: find.byType(LogLevelSegmented),
        matching: find.byWidgetPredicate(
          (widget) => widget is ColoredBox && widget.color == colors.surface3,
        ),
      ),
    );
    expect(lines, hasLength(3), reason: 'one between the rows, one a row');
    final sizes = [
      for (final line in lines) tester.getSize(find.byWidget(line)),
    ];
    final tall = sizes.where((size) => size.width == 1 && size.height > 1);
    final wide = sizes.where((size) => size.height == 1 && size.width > 1);
    expect(tall, hasLength(2), reason: 'between the cells of each row');
    expect(wide, hasLength(1), reason: 'between the rows');
  });
}

enum RuleChoice { block, direct, proxy, route }
