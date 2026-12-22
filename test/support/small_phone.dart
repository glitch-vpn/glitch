// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'pump_screen.dart';

/// A stress size, in dp, under any phone the design draws: the system bars and
/// the largest text a person picks.
const smallPhoneSize = Size(320, 480);
const _bars = FakeViewPadding(top: 24, bottom: 48);
const _keyboardHeight = 216.0;
const _textScale = 2.0;

/// The two with the longest words.
const smallPhoneLocales = [AppLocale.ru, AppLocale.de];

/// Gives the view the system's bars.
void useSystemBars(WidgetTester tester, FakeViewPadding bars) {
  tester.view
    ..padding = bars
    ..viewPadding = bars;
}

/// Gives the view a small phone's bars and text; the caller pumps its screen at
/// [smallPhoneSize].
void useSmallPhone(WidgetTester tester) {
  useSystemBars(tester, _bars);
  tester.platformDispatcher.textScaleFactorTestValue = _textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Raises the keyboard over the lower bar, as Android reports it, and waits out
/// the guard that holds touches while it moves.
Future<void> raiseKeyboard(WidgetTester tester) async {
  tester.view
    ..viewInsets = const FakeViewPadding(bottom: _keyboardHeight)
    ..padding = FakeViewPadding(top: _bars.top);
  await pumpFrames(tester);
  await tester.pump(const Duration(milliseconds: 500));
}

/// Each widget [actions] finds scrolls into view inside what the bars and the
/// keyboard leave, where a tap would land on it; a button says all of its label.
Future<void> expectInReach(WidgetTester tester, Finder actions) async {
  final count = actions.evaluate().length;
  expect(count, greaterThan(0), reason: '$actions');
  final view = tester.view;
  final uncovered = Rect.fromLTRB(
    0,
    view.padding.top,
    smallPhoneSize.width,
    smallPhoneSize.height -
        (view.viewInsets.bottom > 0
            ? view.viewInsets.bottom
            : view.padding.bottom),
  );
  for (var index = 0; index < count; index++) {
    final action = actions.at(index);
    await tester.ensureVisible(action);
    await pumpFrames(tester);
    final rect = tester.getRect(action);
    expect(uncovered.expandToInclude(rect), uncovered, reason: '$action $rect');
    expect(action.hitTestable(), findsOneWidget, reason: '$action');
    if (action.evaluate().single.widget is! GlitchButton) continue;
    expectNothingCut(tester, action);
  }
}

/// No text at or under [within] is cut short.
void expectNothingCut(WidgetTester tester, Finder within) {
  for (final text in tester.renderObjectList<RenderParagraph>(
    find.descendant(
      of: within,
      matching: find.byType(RichText),
      matchRoot: true,
    ),
  )) {
    expect(text.didExceedMaxLines, isFalse, reason: text.text.toPlainText());
  }
}
