// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

import '../../support/field_ring.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  /// The ring a field draws: the one border painted over its box. Read off
  /// the animated box's target, so it does not wait on the transition.
  Color ring(WidgetTester tester) {
    final box = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(GlitchField),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final decoration = box.foregroundDecoration! as BoxDecoration;
    return (decoration.border! as Border).top.color;
  }

  Color? fill(WidgetTester tester) =>
      (tester
                  .widget<AnimatedContainer>(
                    find.descendant(
                      of: find.byType(GlitchField),
                      matching: find.byType(AnimatedContainer),
                    ),
                  )
                  .decoration!
              as BoxDecoration)
          .color;

  Size fieldSize(WidgetTester tester) => tester.getSize(
    find
        .descendant(
          of: find.byType(GlitchField),
          matching: find.byType(ConstrainedBox),
        )
        .first,
  );

  Future<TextEditingController> pump(
    WidgetTester tester, {
    GlitchFieldType type = GlitchFieldType.appInput,
    String text = '',
    GlitchFieldTone tone = GlitchFieldTone.none,
    String? message,
    bool enabled = true,
    bool compact = false,
    bool singleLine = false,
    bool messageLine = true,
    FocusNode? focusNode,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    VoidCallback? onCancelled,
    double width = 300,
  }) async {
    final controller = TextEditingController(text: text);
    addTearDown(controller.dispose);
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          child: GlitchField(
            type: type,
            controller: controller,
            focusNode: focusNode,
            placeholder: 'Placeholder',
            tone: tone,
            message: message,
            enabled: enabled,
            compact: compact,
            singleLine: singleLine,
            messageLine: messageLine,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            onCancelled: onCancelled,
          ),
        ),
      ),
      // The focused field's caret blinks for ever.
      settle: false,
    );
    return controller;
  }

  group('the ring', () {
    testWidgets('is strong-muted at rest and fg on hover', (tester) async {
      await pump(tester);
      expect(ring(tester), colors.strongMuted);

      await hoverOver(tester, find.byType(TextField));
      expect(ring(tester), colors.fg);
    });

    group('on focus', () {
      final signal = GlitchFocusVisibility.instance;
      setUp(signal.reset);

      testWidgets('draws the fg ring, no outline, while the program holds '
          'focus', (tester) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await pump(tester, focusNode: focus);

        focus.requestFocus();
        await tester.pump();
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        expect(ring(tester), colors.fg);
        expect(fieldRingOpacity(tester), 0);
      });

      testWidgets('draws the fg ring, no outline, after a tap', (tester) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await pump(tester, focusNode: focus);

        await tester.tap(find.byType(TextField));
        await tester.pump();
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        expect(ring(tester), colors.fg);
        expect(fieldRingOpacity(tester), 0);
      });

      testWidgets('adds the outline after Tab and drops it at the next pointer '
          'down', (tester) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await pump(tester, focusNode: focus);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        expect(ring(tester), colors.fg);
        expect(fieldRingOpacity(tester), 1);

        final gesture = await tester.startGesture(const Offset(5, 500));
        await gesture.up();
        await tester.pump();
        await tester.pump();
        expect(fieldRingOpacity(tester), 0);
      });
    });

    testWidgets('carries the warning and the error', (tester) async {
      for (final (tone, expected) in [
        (GlitchFieldTone.warning, colors.accentYellow),
        (GlitchFieldTone.error, colors.danger),
      ]) {
        await pump(tester, tone: tone);
        expect(ring(tester), expected);
      }
    });

    testWidgets('on a search is a fill alone: surface2, surface3 on hover, '
        'the fg ring only while focused', (tester) async {
      await pump(tester, type: GlitchFieldType.search);
      expect(ring(tester), Colors.transparent);
      expect(fill(tester), colors.surface2);

      await hoverOver(tester, find.byType(TextField));
      expect(ring(tester), Colors.transparent);
      expect(fill(tester), colors.surface3);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(ring(tester), colors.fg);
    });
  });

  group('the box', () {
    testWidgets('is 32 high, 40 for a search and 32 for a compact one', (
      tester,
    ) async {
      await pump(tester, messageLine: false);
      expect(fieldSize(tester).height, 32);

      await pump(tester, type: GlitchFieldType.search);
      expect(fieldSize(tester).height, 40);

      await pump(tester, type: GlitchFieldType.search, compact: true);
      expect(fieldSize(tester).height, 32);
    });

    testWidgets('holds a config at 32 for a line and grows 20 a line', (
      tester,
    ) async {
      await pump(tester, type: GlitchFieldType.config, messageLine: false);
      expect(fieldSize(tester).height, 32);

      await pump(
        tester,
        type: GlitchFieldType.config,
        messageLine: false,
        text: 'one\ntwo\nthree',
      );
      expect(fieldSize(tester).height, 72);
    });

    testWidgets('wraps an address longer than its width and cuts nothing', (
      tester,
    ) async {
      const address =
          'https://cdn.example.invalid/releases/download/v2026.11.04/'
          'geosite-with-a-very-long-file-name.dat';
      await pump(
        tester,
        type: GlitchFieldType.config,
        messageLine: false,
        text: address,
        width: 200,
      );

      expect(fieldSize(tester).height, greaterThan(52));
      expect(
        tester.getSize(find.byType(TextField)).width,
        lessThanOrEqualTo(200),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).maxLines, isNull);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        address,
      );
    });

    testWidgets('keeps the message line, so a message moves nothing', (
      tester,
    ) async {
      await pump(tester);
      final without = tester.getSize(find.byType(GlitchField)).height;
      expect(without, 32 + 4 + 16);

      await pump(
        tester,
        tone: GlitchFieldTone.error,
        message: 'Enter a valid domain',
      );
      expect(tester.getSize(find.byType(GlitchField)).height, without);
      expect(find.text('Enter a valid domain'), findsOneWidget);
    });

    testWidgets('has no message line on a search', (tester) async {
      await pump(tester, type: GlitchFieldType.search);
      expect(tester.getSize(find.byType(GlitchField)).height, 40);
    });
  });

  group('search', () {
    testWidgets('offers clear once there is text, and clears it', (
      tester,
    ) async {
      String? changed;
      final controller = await pump(
        tester,
        type: GlitchFieldType.search,
        onChanged: (value) => changed = value,
      );
      expect(find.byIcon(icons.close), findsNothing);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(find.byIcon(icons.close), findsNothing);

      await tester.enterText(find.byType(TextField), 'Amst');
      await tester.pump();
      expect(find.byIcon(icons.close), findsOneWidget);

      await tester.tap(find.byIcon(icons.close));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(changed, isEmpty);
    });
  });

  group('rename', () {
    testWidgets('saves with the check and cancels with the cross', (
      tester,
    ) async {
      String? saved;
      var cancelled = false;
      await pump(
        tester,
        type: GlitchFieldType.rename,
        text: 'Pixel 8',
        onSubmitted: (value) => saved = value,
        onCancelled: () => cancelled = true,
      );

      await tester.tap(find.byIcon(icons.check));
      expect(saved, 'Pixel 8');

      await tester.tap(find.byIcon(icons.close));
      expect(cancelled, isTrue);
    });

    testWidgets('cancels on Escape', (tester) async {
      var cancelled = false;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pump(
        tester,
        type: GlitchFieldType.rename,
        text: 'Pixel 8',
        focusNode: focus,
        onCancelled: () => cancelled = true,
      );
      focus.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(cancelled, isTrue);
    });

    testWidgets('keeps focus while its own buttons are pressed, so a rename '
        'that commits on blur is not committed by its cross', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pump(
        tester,
        type: GlitchFieldType.rename,
        text: 'Pixel 8',
        focusNode: focus,
        onCancelled: () {},
      );
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isTrue);

      await tester.tap(find.byIcon(icons.close));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
    });
  });

  group('config on one line', () {
    const url = 'https://cdn.example.com/geodata/releases/latest/geoip.dat';

    testWidgets('draws its text with an ellipsis at rest, which a TextField '
        'cannot do', (tester) async {
      await pump(
        tester,
        type: GlitchFieldType.config,
        singleLine: true,
        messageLine: false,
        text: url,
      );
      final text = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) => widget is Text && widget.data == url,
        ),
      );
      expect(text.overflow, TextOverflow.ellipsis);
      expect(text.maxLines, 1);
    });

    testWidgets('takes focus on a tap and shows the editor\'s own text', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pump(
        tester,
        type: GlitchFieldType.config,
        singleLine: true,
        messageLine: false,
        text: url,
        focusNode: focus,
      );

      await tester.tap(find.byType(GlitchField));
      await tester.pump();
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(ring(tester), colors.fg);
      expect(find.text(url), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).style.color,
        colors.fg,
      );
    });

    // `autofocus` is ignored while anything in the scope has focus, so a field
    // that waited for it would stay at rest under a second tap.
    testWidgets('takes focus on a tap while another one-line config has it', (
      tester,
    ) async {
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      final firstText = TextEditingController(text: url);
      final secondText = TextEditingController(text: url);
      addTearDown(firstText.dispose);
      addTearDown(secondText.dispose);
      const firstKey = ValueKey('first');
      const secondKey = ValueKey('second');
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              GlitchField(
                key: firstKey,
                type: GlitchFieldType.config,
                controller: firstText,
                focusNode: first,
                singleLine: true,
                messageLine: false,
              ),
              const SizedBox(height: 40),
              GlitchField(
                key: secondKey,
                type: GlitchFieldType.config,
                controller: secondText,
                focusNode: second,
                singleLine: true,
                messageLine: false,
              ),
            ],
          ),
        ),
        settle: false,
      );

      await tester.tap(find.byKey(firstKey));
      await tester.pump();
      expect(first.hasFocus, isTrue);

      await tester.tap(find.byKey(secondKey));
      await tester.pump();
      await tester.pump();
      expect(second.hasFocus, isTrue);
      expect(first.hasFocus, isFalse);
    });

    testWidgets('is reached by Tab from the field before it', (tester) async {
      final before = FocusNode();
      final target = FocusNode();
      addTearDown(before.dispose);
      addTearDown(target.dispose);
      final beforeText = TextEditingController(text: 'example.com');
      final targetText = TextEditingController(text: url);
      addTearDown(beforeText.dispose);
      addTearDown(targetText.dispose);
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              GlitchField(
                type: GlitchFieldType.appInput,
                controller: beforeText,
                focusNode: before,
                messageLine: false,
              ),
              const SizedBox(height: 40),
              GlitchField(
                type: GlitchFieldType.config,
                controller: targetText,
                focusNode: target,
                singleLine: true,
                messageLine: false,
              ),
            ],
          ),
        ),
        settle: false,
      );
      before.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();
      expect(target.hasFocus, isTrue);
    });

    testWidgets('shows the placeholder at rest when empty', (tester) async {
      await pump(
        tester,
        type: GlitchFieldType.config,
        singleLine: true,
        messageLine: false,
      );
      expect(find.text('Placeholder'), findsOneWidget);
    });

    testWidgets('stays 32 high however long the value', (tester) async {
      await pump(
        tester,
        type: GlitchFieldType.config,
        singleLine: true,
        messageLine: false,
        text: url * 3,
      );
      expect(fieldSize(tester).height, 32);
    });
  });

  group('in a row of one height', () {
    // The decorator's intrinsic height floors at 48 unless the editor is
    // dense, which a golden of the finished row would show only as a taller
    // row.
    testWidgets('holds 32 under an IntrinsicHeight', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: GlitchField(
                    type: GlitchFieldType.appInput,
                    controller: controller,
                    messageLine: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(GlitchField)).height, 32);
    });
  });

  group('a read-only field', () {
    testWidgets('shows the value dimmed and follows it when it changes', (
      tester,
    ) async {
      Future<void> pumpText(String text) => pumpScreen(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: GlitchReadOnlyField(text: text),
        ),
      );

      await pumpText('first');
      expect(find.text('first'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);

      await pumpText('second');
      expect(find.text('second'), findsOneWidget);
    });
  });

  group('disabled', () {
    testWidgets('keeps its ring under the pointer', (tester) async {
      await pump(tester, enabled: false);
      final calm = ring(tester);

      await hoverOver(tester, find.byType(TextField));
      expect(ring(tester), calm);
      expect(calm, colors.strongMuted);
    });

    testWidgets('takes no input and dims to 0.4', (tester) async {
      await pump(tester, enabled: false);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.4);
    });
  });

  group('a paste field', () {
    testWidgets('asks the keyboard to learn nothing from it', (tester) async {
      await pump(tester, type: GlitchFieldType.config);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enableIMEPersonalizedLearning, isFalse);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
    });
  });

  group('a message appearing', () {
    testWidgets('keeps the focus and the text typed one character at a time', (
      tester,
    ) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 300,
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final message =
                    controller.text.length == 1 ? 'Unreadable' : null;
                return GlitchField(
                  type: GlitchFieldType.config,
                  controller: controller,
                  focusNode: focus,
                  tone:
                      message == null
                          ? GlitchFieldTone.none
                          : GlitchFieldTone.error,
                  message: message,
                  messageLine: message != null,
                );
              },
            ),
          ),
        ),
        settle: false,
      );

      await tester.tap(find.byType(TextField));
      await tester.pump();
      final editable = tester.state(find.byType(EditableText));
      const typed = 'https://sub.example.invalid/abc';
      for (var length = 1; length <= typed.length; length++) {
        await tester.enterText(
          find.byType(TextField),
          typed.substring(0, length),
        );
        await tester.pump();
        expect(focus.hasFocus, isTrue, reason: 'after $length characters');
        expect(
          tester.state(find.byType(EditableText)),
          same(editable),
          reason: 'the editor is kept after $length characters',
        );
      }
      expect(controller.text, typed);
      expect(find.text('Unreadable'), findsNothing);
    });
  });
}
