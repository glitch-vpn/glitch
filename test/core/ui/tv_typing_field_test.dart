// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/tv_focus.dart';
import 'package:glitch_vpn/core/ui/tv_typing_field.dart';

void main() {
  testWidgets('a typing field gives the arrows and select to the platform', (
    tester,
  ) async {
    final seenAbove = <LogicalKeyboardKey>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Focus(
          onKeyEvent: (_, event) {
            if (event is KeyDownEvent) seenAbove.add(event.logicalKey);
            return KeyEventResult.handled;
          },
          child: const Material(
            child: TvTypingField(child: TextField(autofocus: true)),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'abc');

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
}
