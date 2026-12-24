// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_button_pair.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/tv_screen.dart';

import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

const _width = 240.0;

void main() {
  setUpAll(loadAppFonts);

  Future<List<String>> pumpPair(WidgetTester tester, String verb) async {
    final pressed = <String>[];
    await pumpScreen(
      tester,
      Material(
        child: Center(
          child: SizedBox(
            width: _width,
            child: GlitchButtonPair(
              leading: GlitchButton.secondary(
                label: 'Cancel',
                block: true,
                onPressed: () => pressed.add('Cancel'),
              ),
              trailing: GlitchButton.primary(
                label: verb,
                block: true,
                onPressed: () => pressed.add(verb),
              ),
            ),
          ),
        ),
      ),
    );
    return pressed;
  }

  Rect button(WidgetTester tester, String label) =>
      tester.getRect(find.widgetWithText(GlitchButton, label));

  testWidgets('two labels that fit stand in equal halves, spacing-sm apart', (
    tester,
  ) async {
    await pumpPair(tester, 'Switch');

    final cancel = button(tester, 'Cancel');
    final verb = button(tester, 'Switch');
    final gap =
        tester.element(find.byType(GlitchButtonPair)).tokens.metrics.spacingSm;
    expect(cancel.top, verb.top);
    expect(verb.left - cancel.right, gap);
    expect(cancel.width, (_width - gap) / 2);
    expect(verb.width, cancel.width);
  });

  testWidgets('one label too long for its half stacks them, the verb on top '
      'and first for Tab', (tester) async {
    const verb = 'Switch to Fast Weather';
    final pressed = await pumpPair(tester, verb);

    final top = button(tester, verb);
    final under = button(tester, 'Cancel');
    final metrics =
        tester.element(find.byType(GlitchButtonPair)).tokens.metrics;
    expect(under.top - top.bottom, metrics.spacingXs);
    expect(top.width, _width);
    expect(under.width, _width);

    for (var stop = 0; stop < 2; stop++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
    }
    expect(pressed, [verb, 'Cancel']);
  });

  bool holdsFocus(WidgetTester tester, String label) =>
      FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<GlitchButton>()
          ?.label ==
      label;

  for (final (verb, stacked) in [
    ('Switch', false),
    ('Switch to Fast Weather, which stands in for the app', true),
  ]) {
    for (final mode in [
      ShellMode.mobile,
      ShellMode.tablet,
      ShellMode.desktopSimple,
      ShellMode.television,
    ]) {
      testWidgets('a dialog opens on Cancel, '
          '${stacked ? 'stacked' : 'side by side'}, ${mode.name}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          const Scaffold(body: Text('home')),
          mode: mode,
        );
        unawaited(
          showGlitchDialog(
            tester.element(find.text('home')),
            mode: mode,
            title: 'Switch?',
            cancel: 'Cancel',
            verb: verb,
          ),
        );
        await tester.pumpAndSettle();

        final verbOnTop =
            button(tester, verb).top < button(tester, 'Cancel').top;
        expect(verbOnTop, stacked);
        expect(holdsFocus(tester, 'Cancel'), isTrue);
      });
    }
  }

  testWidgets('a remote walks a stacked pair down the screen', (tester) async {
    const verb = 'Switch to Fast Weather';
    await pumpScreen(
      tester,
      TvScreen(
        backLabel: 'Home',
        title: 'Switch',
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _width,
            child: GlitchButtonPair(
              leading: GlitchButton.secondary(
                label: 'Cancel',
                block: true,
                onPressed: () {},
              ),
              trailing: GlitchButton.secondary(
                label: verb,
                block: true,
                autofocus: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
      mode: ShellMode.television,
    );
    await pumpFrames(tester);
    expect(holdsFocus(tester, verb), isTrue);

    await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
    expect(holdsFocus(tester, 'Cancel'), isTrue);
    await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
    expect(holdsFocus(tester, verb), isTrue);
  });

  testWidgets('a hugging pair gives the answer what the other button leaves', (
    tester,
  ) async {
    Future<void> pump(String verb) => pumpScreen(
      tester,
      Material(
        child: Center(
          child: SizedBox(
            width: _width,
            child: GlitchButtonPair.hugging(
              leading: GlitchButton.secondary(
                label: 'Later',
                block: true,
                onPressed: () {},
              ),
              trailing: GlitchButton.secondary(
                label: verb,
                block: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    await pump('Try again');
    final gap =
        tester.element(find.byType(GlitchButtonPair)).tokens.metrics.spacingSm;
    final later = button(tester, 'Later');
    final verb = button(tester, 'Try again');
    expect(verb.top, later.top);
    expect(verb.left - later.right, gap);
    expect(verb.width, greaterThan(later.width));
    expect(later.width + gap + verb.width, _width);

    const long = 'Try the subscription again';
    await pump(long);
    expect(button(tester, 'Later').top - button(tester, long).bottom, gap);
  });
}
