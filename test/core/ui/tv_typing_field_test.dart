// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/keyboard_forcer.dart';
import 'package:glitch_vpn/core/ui/tv_focus.dart';
import 'package:glitch_vpn/core/ui/tv_typing_field.dart';

void main() {
  late List<LogicalKeyboardKey> seenAbove;
  late int forcedShows;
  late FocusNode field;

  Future<void> pumpField(WidgetTester tester, {bool enabled = true}) async {
    seenAbove = [];
    forcedShows = 0;
    field = FocusNode();
    addTearDown(field.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          keyboardForcerProvider.overrideWithValue(() async => forcedShows++),
        ],
        child: MaterialApp(
          home: Focus(
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent) seenAbove.add(event.logicalKey);
              return KeyEventResult.handled;
            },
            child: Material(
              child: TvTypingField(
                enabled: enabled,
                child: TextField(focusNode: field),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a typing field gives the arrows and select to the platform', (
    tester,
  ) async {
    await pumpField(tester);
    field.requestFocus();
    await tester.pump();

    final handled = <bool>[];
    for (final key in [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      ...tvSelectKeys,
    ]) {
      handled.add(await simulateKeyDownEvent(key));
      await simulateKeyUpEvent(key);
    }

    expect(handled, everyElement(isFalse));
    expect(seenAbove, isEmpty);
  });

  testWidgets('the keyboard is forced each time the field gains the focus', (
    tester,
  ) async {
    await pumpField(tester);

    field.requestFocus();
    await tester.pump();
    expect(forcedShows, 1);

    field.unfocus();
    await tester.pump();
    field.requestFocus();
    await tester.pump();
    expect(forcedShows, 2);
  });

  testWidgets('OK reaching the app while the field holds the focus forces it', (
    tester,
  ) async {
    await pumpField(tester);
    field.requestFocus();
    await tester.pump();
    expect(forcedShows, 1);

    expect(await simulateKeyDownEvent(LogicalKeyboardKey.select), isFalse);
    await simulateKeyUpEvent(LogicalKeyboardKey.select);

    expect(forcedShows, 2);
  });

  testWidgets('a field that is not typing is left alone', (tester) async {
    await pumpField(tester, enabled: false);
    field.requestFocus();
    await tester.pump();

    expect(await simulateKeyDownEvent(LogicalKeyboardKey.arrowDown), isTrue);
    await simulateKeyUpEvent(LogicalKeyboardKey.arrowDown);

    expect(forcedShows, 0);
    expect(seenAbove, [LogicalKeyboardKey.arrowDown]);
  });
}
