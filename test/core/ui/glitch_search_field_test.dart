// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/glitch_search_field.dart';

import '../../support/pump_screen.dart';

/// Goldens cannot see that emptying the search leaves the same field
/// focused: a replaced field draws the same empty box and the caret is gone.
void main() {
  setUpAll(loadAppFonts);

  group('clearing the search', () {
    testWidgets('empties the text and leaves the same field focused', (
      tester,
    ) async {
      final controller = GlitchSearchController();
      final reported = <String>[];
      await pumpScreen(
        tester,
        StatefulBuilder(
          builder:
              (context, setState) => GlitchSearchField(
                placeholder: 'Search',
                controller: controller,
                onChanged: (value) {
                  reported.add(value);
                  setState(() {});
                },
              ),
        ),
        // The focused field's caret blinks for ever.
        settle: false,
      );

      final focus =
          tester.widget<EditableText>(find.byType(EditableText)).focusNode;
      focus.requestFocus();
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'curl');
      await tester.pump();
      tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .value = const TextEditingValue(
        text: 'curl',
        selection: TextSelection.collapsed(offset: 4),
        composing: TextRange(start: 0, end: 4),
      );
      await tester.pump();

      final search = tester.state(find.byType(GlitchSearchField));
      final field = tester.state(find.byType(GlitchField));
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isTrue);
      expect(
        editable.controller.value.composing,
        const TextRange(start: 0, end: 4),
      );

      controller.clear();
      await tester.pump();

      final cleared = tester.widget<EditableText>(find.byType(EditableText));
      expect(tester.state(find.byType(GlitchSearchField)), same(search));
      expect(tester.state(find.byType(GlitchField)), same(field));
      expect(cleared.focusNode, same(focus));
      expect(cleared.controller, same(editable.controller));
      expect(cleared.focusNode.hasFocus, isTrue);
      expect(cleared.controller.text, isEmpty);
      expect(cleared.controller.value.composing, TextRange.empty);
      expect(cleared.controller.selection.isValid, isTrue);
      expect(cleared.controller.selection.isCollapsed, isTrue);
      expect(reported, ['curl', '']);
    });

    testWidgets('a tap outside that clears puts the caret back', (
      tester,
    ) async {
      final controller = GlitchSearchController();
      await pumpScreen(
        tester,
        Column(
          children: [
            GlitchSearchField(
              placeholder: 'Search',
              controller: controller,
              onChanged: (_) {},
            ),
            TextButton(onPressed: controller.clear, child: const Text('Use')),
          ],
        ),
        // The focused field's caret blinks for ever.
        settle: false,
      );

      await tester.enterText(find.byType(EditableText), 'curl');
      await tester.pump();
      await tester.tap(find.text('Use'));
      await tester.pump();

      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.controller.text, isEmpty);
      expect(editable.focusNode.hasFocus, isTrue);
    });

    testWidgets('tells the listener when nothing is typed', (tester) async {
      final controller = GlitchSearchController();
      final reported = <String>[];
      await pumpScreen(
        tester,
        GlitchSearchField(
          placeholder: 'Search',
          controller: controller,
          onChanged: reported.add,
        ),
      );

      controller.clear();
      await tester.pump();

      expect(reported, ['']);
    });

    test('does nothing when no field is showing', () {
      GlitchSearchController().clear();
    });
  });
}
