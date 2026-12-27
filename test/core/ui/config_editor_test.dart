// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/config_editor/budgeted_column.dart';
import 'package:glitch/core/ui/config_editor/config_editing_controller.dart';
import 'package:glitch/core/ui/config_editor/config_editor_body.dart';
import 'package:glitch/core/ui/config_editor/config_syntax.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/read_only_config_editor.dart';

const _lineHeight = 20.0;
const _verticalPadding = 12.0;

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  Future<ConfigEditingController> pumpEditor(
    WidgetTester tester,
    String text, {
    double width = 358,
    double? budget,
    double fixedHeight = 0,
    bool tickersEnabled = false,
  }) async {
    final controller = ConfigEditingController(text: text);
    addTearDown(controller.dispose);
    final field = GlitchField.configEditor(
      controller: controller,
      messageLine: false,
    );
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child:
              budget == null
                  ? field
                  : BudgetedColumn(
                    budget: budget,
                    minimumHeight: 3 * _lineHeight + _verticalPadding,
                    stretching: field,
                    fixed: SizedBox(height: fixedHeight),
                  ),
        ),
      ),
      size: const Size(600, 800),
      tickersEnabled: tickersEnabled,
    );
    return controller;
  }

  Finder gutterWith(String data) => find.text(data);

  double editorHeight(WidgetTester tester) =>
      tester.getSize(find.byType(EditableText)).height;

  group('the gutter', () {
    testWidgets('one line has none', (tester) async {
      await pumpEditor(tester, 'vless://uuid@a.example.com:443#A');
      expect(find.text('1'), findsNothing);
    });

    testWidgets('a link that wraps by width still has none', (tester) async {
      await pumpEditor(
        tester,
        'https://spellbox.io/sub/${'8f3ac91e2b7d' * 12}',
        width: 240,
      );
      expect(find.text('1'), findsNothing);
      expect(editorHeight(tester), greaterThan(_lineHeight));
    });

    testWidgets('numbers each line once there is more than one', (
      tester,
    ) async {
      await pumpEditor(tester, '[Interface]\nListenPort = 51820\nMTU = 1280');
      expect(gutterWith('1\n2\n3'), findsOneWidget);
    });

    testWidgets('a wrapped line takes no new number', (tester) async {
      final long = 'AllowedIPs = ${List.filled(12, '10.0.0.2/32').join(', ')}';
      await pumpEditor(tester, '[Peer]\n$long\nEndpoint = a.example.com:51820');

      final gutter = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.data ?? '').startsWith('1\n') &&
              (widget.data ?? '').contains('3'),
        ),
      );
      final rows = gutter.data!.split('\n');
      final numbered = rows.where((row) => row.isNotEmpty).toList();
      expect(numbered, ['1', '2', '3']);
      // The gutter's rows are the editor's visual lines, one for one.
      expect(rows.length, greaterThan(3));
      expect(editorHeight(tester), rows.length * _lineHeight);
    });

    testWidgets(
      'stand on each entry that wraps at a hyphen or inside a long token',
      (tester) async {
        final entries = [
          '2026-11-14T10:00:00.000Z ok mihomo tcp '
              'cdn-static-assets-eu-west.example-long-domain.com:443 (tun) '
              '-> proxy-group-main [DOMAIN-SUFFIX,example.com]',
          '2026-11-14T10:00:01.000Z ok mihomo tcp '
              '${'a1b2c3d4e5f6' * 10}.example.com:443 (tun) -> direct',
          '2026-11-14T10:00:02.000Z ok xray udp 192.0.2.4:53 (tun) -> proxy',
          '2026-11-14T10:00:03.000Z ok xray udp '
              '${List.filled(24, 'x-y-z').join('-')}:53 (tun) -> proxy',
          '2026-11-14T10:00:04.000Z ok xray udp video-cdn-eu.example.com:443 '
              '(tun) -> proxy-eu-1',
        ];

        // Widths where the text's last character falls within the caret's
        // margin of the edge.
        for (final width in [260.0, 265.0, 270.0, 375.0, 380.0, 385.0]) {
          await pumpScreen(
            tester,
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: ReadOnlyConfigEditor(text: entries.join('\n')),
              ),
            ),
            size: const Size(600, 1600),
          );
          final editable = tester.state<EditableTextState>(
            find.byType(EditableText),
          );
          var offset = 0;
          final firstRows = <int>[];
          for (final entry in entries) {
            final caret = editable.renderEditable.getLocalRectForCaret(
              TextPosition(offset: offset),
            );
            firstRows.add((caret.top / _lineHeight).floor());
            offset += entry.length + 1;
          }
          final gutter = tester
              .widgetList<Text>(find.byType(Text))
              .map((text) => text.data ?? '')
              .firstWhere((data) => data.startsWith('1'))
              .split('\n');
          final numberedRows = [
            for (var row = 0; row < gutter.length; row++)
              if (gutter[row].isNotEmpty) row,
          ];
          expect(numberedRows, firstRows, reason: 'at width $width');
        }
      },
    );

    testWidgets('is as wide as the largest number', (tester) async {
      Future<double> widthFor(int lines) async {
        await pumpEditor(tester, List.filled(lines, 'a').join('\n'));
        final gutter = find.ancestor(
          of: find.byWidgetPredicate(
            (widget) =>
                widget is Text && (widget.data ?? '').startsWith('1\n2'),
          ),
          matching: find.byType(SizedBox),
        );
        return tester.getSize(gutter.first).width;
      }

      final nine = await widthFor(9);
      final ten = await widthFor(10);
      final hundred = await widthFor(100);
      expect(ten, closeTo(nine * 2, 0.01));
      expect(hundred, closeTo(nine * 3, 0.01));
    });

    testWidgets('keeps 12 between the numbers and the text', (tester) async {
      await pumpEditor(tester, 'a\nb');
      final number = tester.getTopRight(
        find
            .ancestor(of: find.text('1\n2'), matching: find.byType(SizedBox))
            .first,
      );
      final text = tester.getTopLeft(find.byType(EditableText));
      expect(text.dx - number.dx, 12);
    });

    testWidgets('writes muted-fg in code-s', (tester) async {
      await pumpEditor(tester, 'a\nb');
      final gutter = tester.widget<Text>(find.text('1\n2'));
      expect(gutter.style!.color, colors.mutedFg);
      expect(gutter.style!.fontSize, 12);
      expect(gutter.textAlign, TextAlign.right);
    });
    testWidgets('pastes 1 MB without laying out a gutter', (tester) async {
      const line =
          'vless://00000000-0000-4000-8000-000000000000@node.example.invalid:443'
          '?security=tls#Node\n';
      final bigList = line * 12000;
      expect(bigList.length, greaterThan(1024 * 1024));

      final controller = await pumpEditor(tester, '');

      controller.text = bigList;
      await tester.pump();
      controller.text = '${bigList}a';
      await tester.pump();

      expect(
        find.byWidgetPredicate(
          (widget) => widget is Text && (widget.data ?? '').startsWith('1\n'),
        ),
        findsNothing,
      );
      expect(controller.text.length, bigList.length + 1);
    });

    testWidgets('stops the gutter above 64 KB even below 2000 lines', (
      tester,
    ) async {
      final overBytes = List.filled(100, 'a' * 700).join('\n');
      expect(overBytes.length, greaterThan(maximumHighlightedLength));

      await pumpEditor(tester, overBytes);

      expect(
        find.byWidgetPredicate(
          (widget) => widget is Text && (widget.data ?? '').startsWith('1\n'),
        ),
        findsNothing,
      );
    });
  });

  group('the colours', () {
    /// The colour each run of the editor's text is drawn in.
    List<String> colouredRuns(WidgetTester tester) {
      final state = tester.state<EditableTextState>(find.byType(EditableText));
      final runs = <String>[];
      state.renderEditable.text!.visitChildren((span) {
        if (span is TextSpan && span.text != null) {
          runs.add('${span.style?.color?.toARGB32()}:${span.text}');
        }
        return true;
      });
      return runs;
    }

    bool hasColouredRuns(WidgetTester tester) {
      final state = tester.state<EditableTextState>(find.byType(EditableText));
      return (state.renderEditable.text! as TextSpan).children?.isNotEmpty ??
          false;
    }

    testWidgets('draw an INI through the syntax tokens', (tester) async {
      await pumpEditor(tester, '[Interface]\nListenPort = 51820');
      final runs = colouredRuns(tester);
      String inColor(Color color) => runs
          .where((run) => run.startsWith('${color.toARGB32()}:'))
          .map((run) => run.substring(run.indexOf(':') + 1).trim())
          .join('|');
      expect(inColor(colors.syntaxSection), '[Interface]');
      expect(inColor(colors.syntaxPunctuation), '=');
      expect(inColor(colors.syntaxNumber), '51820');
      // A key reads in the text's own colour, so it is plain text.
      expect(colors.syntaxKey, colors.fg);
    });

    testWidgets('leave a link plain', (tester) async {
      await pumpEditor(tester, 'vless://uuid@a.example.com:443#A');
      expect(hasColouredRuns(tester), isFalse);
    });

    testWidgets('stop above 2000 lines, and the gutter stops with them', (
      tester,
    ) async {
      final text = '[Interface]\n${'A = 1\n' * 2000}A = 1';
      await pumpEditor(tester, text);
      expect(hasColouredRuns(tester), isFalse);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Text && (widget.data ?? '').startsWith('1\n'),
        ),
        findsNothing,
      );
    });

    testWidgets('are drawn in a light theme from the light tokens', (
      tester,
    ) async {
      final controller = ConfigEditingController(text: '[Peer]\nA = 1');
      addTearDown(controller.dispose);
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 358,
            child: GlitchField.configEditor(controller: controller),
          ),
        ),
        variant: ThemeVariant.lightNeutral,
      );
      final light = GlitchColors.of(ThemeVariant.lightNeutral);
      expect(light.syntaxSection, isNot(colors.syntaxSection));
      final state = tester.state<EditableTextState>(find.byType(EditableText));
      final colours = <int?>[];
      state.renderEditable.text!.visitChildren((span) {
        if (span is TextSpan) colours.add(span.style?.color?.toARGB32());
        return true;
      });
      expect(colours, contains(light.syntaxSection.toARGB32()));
    });
  });

  group('the scroll', () {
    final config = List.generate(40, (line) => 'line $line').join('\n');

    double offset(WidgetTester tester) =>
        tester
            .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
            .controller!
            .offset;

    void expectCaretInSight(WidgetTester tester) {
      final editable =
          tester
              .state<EditableTextState>(find.byType(EditableText))
              .renderEditable;
      final caret = editable.getLocalRectForCaret(editable.selection!.extent);
      final box = tester.getRect(find.byType(GlitchField));
      expect(editable.localToGlobal(caret.topLeft).dy, greaterThan(box.top));
      expect(editable.localToGlobal(caret.bottomLeft).dy, lessThan(box.bottom));
    }

    Future<void> paste(WidgetTester tester, String text) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': text} : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final editable = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      await editable.pasteText(SelectionChangedCause.toolbar);
      await tester.pumpAndSettle();
    }

    testWidgets('a config pasted into an empty field shows its first line', (
      tester,
    ) async {
      final controller = await pumpEditor(
        tester,
        '',
        budget: 200,
        tickersEnabled: true,
      );
      await tester.showKeyboard(find.byType(EditableText));
      await paste(tester, config);

      expect(controller.text, config);
      expect(offset(tester), 0);
      expect(tester.testTextInput.hasAnyClients, isTrue);
    });

    testWidgets('a config pasted over the whole text shows its first line', (
      tester,
    ) async {
      final controller = await pumpEditor(
        tester,
        '$config\nold',
        budget: 200,
        tickersEnabled: true,
      );
      await tester.showKeyboard(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(offset(tester), greaterThan(0));
      controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: controller.text.length,
      );
      await paste(tester, config);

      expect(controller.text, config);
      expect(offset(tester), 0);
    });

    testWidgets('a config the app puts in the field shows its first line', (
      tester,
    ) async {
      final controller = await pumpEditor(
        tester,
        '$config\nold',
        budget: 200,
        tickersEnabled: true,
      );
      await tester.showKeyboard(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(offset(tester), greaterThan(0));
      controller.text = config;
      await tester.pumpAndSettle();

      expect(offset(tester), 0);
    });

    testWidgets('typing after a pasted config brings the caret in sight', (
      tester,
    ) async {
      final controller = await pumpEditor(
        tester,
        '',
        budget: 200,
        tickersEnabled: true,
      );
      await tester.showKeyboard(find.byType(EditableText));
      await paste(tester, config);
      final typed = '$config\nx';
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: typed,
          selection: TextSelection.collapsed(offset: typed.length),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.text, typed);
      expectCaretInSight(tester);
      expect(tester.testTextInput.hasAnyClients, isTrue);
    });

    testWidgets('lines typed one by one keep the caret in sight', (
      tester,
    ) async {
      await pumpEditor(tester, '', budget: 200, tickersEnabled: true);
      await tester.showKeyboard(find.byType(EditableText));
      var typed = '';
      for (var line = 0; line < 20; line++) {
        typed += line == 0 ? 'a' : '\na';
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: typed,
            selection: TextSelection.collapsed(offset: typed.length),
          ),
        );
        await tester.pumpAndSettle();
        expectCaretInSight(tester);
      }
      expect(offset(tester), greaterThan(0));
      expect(tester.testTextInput.hasAnyClients, isTrue);
    });
  });

  group('the height', () {
    final nineteen = List.filled(19, 'a').join('\n');

    testWidgets('grows with the value while there is room', (tester) async {
      await pumpEditor(tester, 'a\nb\nc\nd', budget: 400);
      expect(editorHeight(tester), 4 * _lineHeight);
      final box = tester.getSize(find.byType(GlitchField));
      expect(box.height, 4 * _lineHeight + _verticalPadding);
    });

    testWidgets('stops at the budget less what stands under it, then scrolls', (
      tester,
    ) async {
      await pumpEditor(tester, nineteen, budget: 300, fixedHeight: 100);
      expect(tester.getSize(find.byType(GlitchField)).height, 200);
      final scrollable = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
      expect(scrollable.axisDirection, AxisDirection.down);
    });

    testWidgets('does not scroll sideways on a long token', (tester) async {
      await pumpEditor(tester, 'a\n${'x' * 200}', budget: 300);
      final scrollables = tester.stateList<ScrollableState>(
        find.descendant(
          of: find.byType(GlitchField),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        scrollables.every((state) => state.widget.axis == Axis.vertical),
        isTrue,
      );
    });

    testWidgets('never gives way below three lines', (tester) async {
      await pumpEditor(tester, nineteen, budget: 150, fixedHeight: 140);
      expect(
        tester.getSize(find.byType(GlitchField)).height,
        3 * _lineHeight + _verticalPadding,
      );
    });

    testWidgets('a shorter budget, as with the keyboard up, caps it sooner', (
      tester,
    ) async {
      await pumpEditor(tester, nineteen, budget: 400, fixedHeight: 100);
      final tall = tester.getSize(find.byType(GlitchField)).height;
      await pumpEditor(tester, nineteen, budget: 250, fixedHeight: 100);
      final short = tester.getSize(find.byType(GlitchField)).height;
      expect(tall, 300);
      expect(short, 150);
    });
  });

  group('read-only', () {
    testWidgets('selects but does not edit, and is not dimmed', (tester) async {
      await pumpScreen(
        tester,
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 358,
            child: ReadOnlyConfigEditor(text: '[Interface]\nMTU = 1280'),
          ),
        ),
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.readOnly, isTrue);
      expect(field.enabled, isTrue);
      expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, 1);
      expect(find.text('1\n2'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'changed');
      await tester.pump();
      expect(find.textContaining('MTU', findRichText: true), findsOneWidget);
    });
  });

  group('folding', () {
    const xray =
        '{\n'
        '  "outbounds": [\n'
        '    {\n'
        '      "tag": "proxy",\n'
        '      "port": 443\n'
        '    }\n'
        '  ]\n'
        '}';
    final open = find.byIcon(GlitchIcons.keyboardArrowDown);
    final closed = find.byIcon(GlitchIcons.arrowForwardIos);

    /// The text of the editor's or the fold view's lines.
    String shown(WidgetTester tester) {
      final folded = find.textContaining('…', findRichText: true);
      if (folded.evaluate().isNotEmpty) {
        return tester.widget<RichText>(folded).text.toPlainText();
      }
      return tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .text;
    }

    testWidgets('a line that opens a block has a chevron, the rest none', (
      tester,
    ) async {
      await pumpEditor(tester, xray);
      expect(open, findsNWidgets(3));
      expect(closed, findsNothing);
    });

    testWidgets('a chevron says Fold, then Unfold, to a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpEditor(tester, xray);
      final labels = AppLocale.en.translations.common;

      expect(find.bySemanticsLabel(labels.fold), findsNWidgets(3));
      expect(find.bySemanticsLabel(labels.unfold), findsNothing);

      await tester.tap(open.at(1));
      await tester.pump();

      expect(find.bySemanticsLabel(labels.fold), findsOneWidget);
      expect(find.bySemanticsLabel(labels.unfold), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^\d+$')), findsNothing);
      handle.dispose();
    });

    testWidgets('INI and a value past the limits do not fold', (tester) async {
      await pumpEditor(
        tester,
        '[Interface]\nMTU = 1280\n[Peer]\nDNS = 1.1.1.1',
      );
      expect(open, findsNothing);
      await pumpEditor(tester, '{\n${'  "a": 1,\n' * 2000}}');
      expect(open, findsNothing);
    });

    testWidgets('a folded JSON line ends in … and its closing bracket', (
      tester,
    ) async {
      final controller = await pumpEditor(tester, xray);
      await tester.tap(open.at(1));
      await tester.pump();

      expect(shown(tester), '{\n  "outbounds": [ … ]\n}');
      expect(closed, findsOneWidget);
      expect(gutterWith('1\n2\n8'), findsOneWidget);
      expect(controller.text, xray);
    });

    testWidgets('a folded YAML key ends in … alone', (tester) async {
      const yaml = 'proxies:\n  - name: a\n    type: vless\nport: 1';
      final controller = await pumpEditor(tester, yaml);
      await tester.tap(open.first);
      await tester.pump();

      expect(shown(tester), 'proxies: …\nport: 1');
      expect(gutterWith('1\n4'), findsOneWidget);
      expect(controller.text, yaml);
    });

    testWidgets('unfolding restores every line', (tester) async {
      final controller = await pumpEditor(tester, xray);
      await tester.tap(open.at(1));
      await tester.pump();
      await tester.tap(closed);
      await tester.pump();

      expect(find.textContaining('…', findRichText: true), findsNothing);
      expect(gutterWith('1\n2\n3\n4\n5\n6\n7\n8'), findsOneWidget);
      expect(controller.text, xray);
    });

    testWidgets('a tap on the folded value unfolds it to edit', (tester) async {
      final controller = await pumpEditor(tester, xray);
      await tester.tap(open.at(1));
      await tester.pump();

      await tester.tap(find.textContaining('…', findRichText: true));
      await tester.pump();

      expect(find.textContaining('…', findRichText: true), findsNothing);
      expect(gutterWith('1\n2\n3\n4\n5\n6\n7\n8'), findsOneWidget);
      expect(controller.text, xray);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      expect(controller.selection.baseOffset, 2);
    });

    testWidgets('editing drops the folds of the old lines', (tester) async {
      final controller = await pumpEditor(tester, xray);
      await tester.tap(open.at(1));
      await tester.pump();
      controller.text = '$xray\n';
      await tester.pump();

      expect(find.textContaining('…', findRichText: true), findsNothing);
    });

    testWidgets('the read-only editor folds too and keeps its text', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 358, child: ReadOnlyConfigEditor(text: xray)),
        ),
        size: const Size(600, 800),
      );
      await tester.tap(open.at(2));
      await tester.pump();

      expect(
        tester
            .widget<RichText>(find.textContaining('…', findRichText: true))
            .text
            .toPlainText(),
        '{\n  "outbounds": [\n    { … }\n  ]\n}',
      );
      expect(gutterWith('1\n2\n3\n7\n8'), findsOneWidget);
    });
  });

  test('the gutter counts a trailing newline as a line', () {
    expect(
      wrappedLineCounts(
        text: 'a\n',
        style: const TextStyle(fontSize: 14),
        width: 300,
        textScaler: TextScaler.noScaling,
      ),
      [1, 1],
    );
    expect(gutterText([1, 3, 1]), '1\n2\n\n\n3');
    expect(countLines('a\n'), 2);
  });
}
