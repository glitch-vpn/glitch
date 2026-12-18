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
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_segmented.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Color labelColor(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style!.color!;

  group('GlitchSegmented', () {
    Future<List<String>> pumpRow(
      WidgetTester tester, {
      bool fill = false,
      bool plate = false,
      bool enabled = true,
    }) async {
      final taps = <String>[];
      await pumpScreen(
        tester,
        // The fill transitions of the pointer states need live tickers.
        tickersEnabled: true,
        Align(
          alignment: Alignment.topLeft,
          child: GlitchSegmented<String>(
            fill: fill,
            plate: plate,
            enabled: enabled,
            selected: 'auto',
            onSelected: taps.add,
            options: const [
              GlitchSegment(value: 'auto', label: 'AUTO'),
              GlitchSegment(value: 'xray', label: 'XRAY-CORE'),
              GlitchSegment(value: 'mihomo', label: 'MIHOMO', disabled: true),
            ],
          ),
        ),
      );
      return taps;
    }

    testWidgets('only the selected segment says it is selected', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpRow(tester);

      bool isSelected(String label) =>
          tester.getSemantics(find.text(label)).flagsCollection.isSelected ==
          Tristate.isTrue;

      expect(isSelected('AUTO'), isTrue);
      expect(isSelected('XRAY-CORE'), isFalse);
      final segment = tester.getSemantics(find.bySemanticsLabel('XRAY-CORE'));
      expect(segment.flagsCollection.isButton, isTrue);
      expect(segment.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      semantics.dispose();
    });

    testWidgets('the selected segment is the picked green', (tester) async {
      await pumpRow(tester);

      expect(labelColor(tester, 'AUTO'), colors.accentGreen);
      expect(labelColor(tester, 'XRAY-CORE'), colors.strongMuted);
    });

    testWidgets('an unselected segment is surface2 under the pointer and '
        'surface3 pressed, and the selected one holds its green', (
      tester,
    ) async {
      await pumpRow(tester);
      Color? fillOf(String label) =>
          surfaceFillAround(tester, find.text(label));

      expect(fillOf('XRAY-CORE'), colors.surface2.withAlpha(0));

      final mouse = await hoverOver(tester, find.text('XRAY-CORE'));
      expect(fillOf('XRAY-CORE'), colors.surface2);
      await mouse.moveTo(tester.getCenter(find.text('AUTO')));
      await tester.pumpAndSettle();
      expect(fillOf('AUTO'), colors.accentBgGreen);

      final finger = await tester.startGesture(
        tester.getCenter(find.text('XRAY-CORE')),
      );
      await tester.pumpAndSettle();
      expect(fillOf('XRAY-CORE'), colors.surface3);
      await finger.up();
    });

    testWidgets('a segment the keyboard reached wears the ring inside it', (
      tester,
    ) async {
      await pumpRow(tester);
      Finder ring() => focusRing(within: find.byType(GlitchSegmented<String>));

      expect(ring(), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(ring(), findsOneWidget);
    });

    group('the frame of the row', () {
      Iterable<BoxDecoration> rowDecorations(WidgetTester tester) => tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(ClipRRect),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .where((decoration) => decoration.borderRadius != null);

      testWidgets('is a surface2 fill with no ring', (tester) async {
        await pumpRow(tester, plate: true);

        final row = rowDecorations(tester).single;
        expect(row.color, colors.surface2);
        expect(row.border, isNull);
      });

      testWidgets('a row off the plate keeps the ring and no fill', (
        tester,
      ) async {
        await pumpRow(tester, plate: false);

        final row = rowDecorations(tester).single;
        expect(row.color, isNull);
        expect(row.border, isNotNull);
      });

      testWidgets('an unselected segment is surface3 under the pointer and '
          'the border colour pressed, and the selected one holds its green', (
        tester,
      ) async {
        await pumpRow(tester, plate: true);
        Color? fillOf(String label) =>
            surfaceFillAround(tester, find.text(label));

        expect(fillOf('XRAY-CORE'), colors.surface3.withAlpha(0));
        expect(fillOf('AUTO'), colors.accentBgGreen);

        final mouse = await hoverOver(tester, find.text('XRAY-CORE'));
        expect(fillOf('XRAY-CORE'), colors.surface3);
        await mouse.moveTo(tester.getCenter(find.text('AUTO')));
        await tester.pumpAndSettle();
        expect(fillOf('AUTO'), colors.accentBgGreen);

        final finger = await tester.startGesture(
          tester.getCenter(find.text('XRAY-CORE')),
        );
        await tester.pumpAndSettle();
        expect(fillOf('XRAY-CORE'), colors.border);
        await finger.up();
      });

      testWidgets('a segment the keyboard reached wears the ring inside it', (
        tester,
      ) async {
        await pumpRow(tester, plate: true);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(
          focusRing(within: find.byType(GlitchSegmented<String>)),
          findsOneWidget,
        );
      });
    });

    testWidgets('a tap chooses the segment', (tester) async {
      final taps = await pumpRow(tester);

      await tester.tap(find.text('XRAY-CORE'));

      expect(taps, ['xray']);
    });

    testWidgets('a segment the build cannot offer is inert', (tester) async {
      final taps = await pumpRow(tester);

      await tester.tap(find.text('MIHOMO'));

      expect(taps, isEmpty);
    });

    testWidgets('a disabled row answers nothing', (tester) async {
      final taps = await pumpRow(tester, enabled: false);

      await tester.tap(find.text('XRAY-CORE'));

      expect(taps, isEmpty);
    });

    testWidgets('a segment is 32 tall and at least 88 wide', (tester) async {
      await pumpRow(tester);

      final size = tester.getSize(
        find.ancestor(of: find.text('AUTO'), matching: find.byType(InkWell)),
      );

      expect(size.height, const GlitchMetrics().segment);
      expect(size.width, GlitchSegmented.defaultItemWidth);
    });

    testWidgets('a segment is 28 tall on the desktop', (tester) async {
      await pumpScreen(
        tester,
        GlitchSegmented<String>(
          options: const [GlitchSegment(value: 'auto', label: 'AUTO')],
          selected: 'auto',
          onSelected: (_) {},
        ),
        mode: ShellMode.desktopSimple,
      );

      final size = tester.getSize(
        find.ancestor(of: find.text('AUTO'), matching: find.byType(InkWell)),
      );

      expect(
        size.height,
        const GlitchMetrics(density: GlitchDensity.desktop).segment,
      );
    });

    testWidgets('a filled row shares its width equally', (tester) async {
      await pumpRow(tester, fill: true);

      Size segment(String label) => tester.getSize(
        find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
      );

      expect(segment('AUTO').width, segment('XRAY-CORE').width);
    });
  });

  group('GlitchOutboundSegmented', () {
    testWidgets('the selected segment is its accent with bg text', (
      tester,
    ) async {
      final taps = <String>[];
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: GlitchOutboundSegmented<String>(
            selected: 'proxy',
            onSelected: taps.add,
            options: const [
              GlitchOutboundOption(
                value: 'reject',
                label: 'reject',
                tone: GlitchOutboundTone.reject,
              ),
              GlitchOutboundOption(
                value: 'proxy',
                label: 'proxy',
                tone: GlitchOutboundTone.proxy,
              ),
            ],
          ),
        ),
      );

      expect(labelColor(tester, 'proxy'), colors.bg);
      expect(labelColor(tester, 'reject'), colors.fg);

      await tester.tap(find.text('reject'));
      expect(taps, ['reject']);

      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('proxy'),
                matching: find.byType(InkWell),
              ),
            )
            .height,
        GlitchOutboundSegmented.defaultHeight,
      );
    });
  });
}
