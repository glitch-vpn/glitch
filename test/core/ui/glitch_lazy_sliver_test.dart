// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_lazy_sliver.dart';

void main() {
  testWidgets('an arrow key in one list moves only that list', (tester) async {
    final nodes = {
      for (final list in ['a', 'b'])
        for (var row = 0; row < 5; row++)
          '$list$row': FocusNode(debugLabel: '$list$row'),
    };
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    Widget list(String name) => GlitchLazySliver(
      itemCount: 5,
      gap: 0,
      itemBuilder:
          (_, row) => Focus(
            focusNode: nodes['$name$row'],
            child: const SizedBox(height: 40),
          ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: CustomScrollView(slivers: [list('a'), list('b')]),
        ),
      ),
    );

    nodes['a1']!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    expect(nodes['a2']!.hasPrimaryFocus, isTrue);
  });
}
