// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_hit_area.dart';
import 'package:glitch/core/ui/inline_name_field.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

// F2's rename on the phone, SM11: the cross and the check are 32 icon-btns
// outside the field with 48 hit areas, 16 apart and 16 from the field; the
// desktop keeps them inside it.
void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();

  late List<String> submitted;
  late int cancelled;

  setUp(() {
    submitted = [];
    cancelled = 0;
  });

  Future<void> pumpRename(WidgetTester tester, {required ShellMode mode}) =>
      pumpScreen(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InlineNameField(
              initialValue: 'Own',
              onSubmitted: submitted.add,
              onCancelled: () => cancelled++,
            ),
          ),
        ),
        mode: mode,
        tickersEnabled: true,
      );

  /// The 32 of the cross, then the check: each is what carries the 48 area.
  Rect rectOf(WidgetTester tester, IconData icon) => tester.getRect(
    find
        .descendant(
          of: find.byType(RenameTouchActions),
          matching: find.byType(GlitchHitArea),
        )
        .at(icon == icons.close ? 0 : 1),
  );

  group('on the phone', () {
    testWidgets('the rename field has a name and the current value', (
      tester,
    ) async {
      await pumpRename(tester, mode: ShellMode.mobile);

      final field = tester.getSemantics(
        find.bySemanticsLabel(AppLocale.en.translations.home.rename),
      );
      expect(field.flagsCollection.isTextField, isTrue);
      expect(field.value, 'Own');
    });

    testWidgets('draws the cross and the check as 32 outside the field, 16 '
        'apart and 16 from it', (tester) async {
      await pumpRename(tester, mode: ShellMode.mobile);

      final field = tester.getRect(find.byType(GlitchField));
      final cross = rectOf(tester, icons.close);
      final check = rectOf(tester, icons.check);

      expect(cross.size, const Size(32, 32));
      expect(check.size, const Size(32, 32));
      expect(cross.left - field.right, 16);
      expect(check.left - cross.right, 16);
      expect(find.byType(RenameTouchActions), findsOneWidget);
    });

    testWidgets('saves with the check and with a tap in its hit area, off '
        'the glyph', (tester) async {
      await pumpRename(tester, mode: ShellMode.mobile);
      final check = rectOf(tester, icons.check);

      // 6 above the 32, inside the 48 area.
      await tester.tapAt(check.topCenter - const Offset(0, 6));
      await tester.pump();

      expect(submitted, ['Own']);
      expect(cancelled, 0);
    });

    testWidgets('cancels with a tap 6 beside the cross, in its hit area, '
        'without committing first', (tester) async {
      await pumpRename(tester, mode: ShellMode.mobile);
      final cross = rectOf(tester, icons.close);

      await tester.tapAt(cross.centerLeft - const Offset(6, 0));
      await tester.pump();

      expect(cancelled, 1);
      expect(submitted, isEmpty);
    });

    testWidgets('lets the hit areas of the two meet and the field keep a tap '
        'beyond them', (tester) async {
      await pumpRename(tester, mode: ShellMode.mobile);
      final cross = rectOf(tester, icons.close);
      final check = rectOf(tester, icons.check);

      // Halfway between the two glyph boxes is the cross's side of the meeting.
      await tester.tapAt(
        Offset((cross.right + check.left) / 2 - 2, cross.center.dy),
      );
      await tester.pump();

      expect(cancelled, 1);
    });
  });

  testWidgets('on the desktop the cross and the check stay in the field', (
    tester,
  ) async {
    await pumpRename(tester, mode: ShellMode.desktopSimple);

    expect(find.byType(RenameTouchActions), findsNothing);
    final field = tester.getRect(find.byType(GlitchField));
    expect(field.contains(tester.getCenter(find.byIcon(icons.check))), isTrue);
    expect(field.height, 32);
  });
}
