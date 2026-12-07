// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_record_preview.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final text = [
    for (var line = 1; line <= 2000; line++) 'record $line',
  ].join('\n');

  Future<void> pumpPreview(WidgetTester tester, String text) => pumpScreen(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 358,
        height: 300,
        child: GlitchRecordPreview(lines: text.split('\n')),
      ),
    ),
  );

  testWidgets('builds only the lines in view', (tester) async {
    await pumpPreview(tester, text);

    expect(find.text('record 1'), findsOneWidget);
    expect(find.text('record 2000'), findsNothing);
    expect(
      find.textContaining('record ', findRichText: true).evaluate().length,
      lessThan(40),
    );
  });

  testWidgets('builds only the lines in view under a loose maximum height', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 358, maxHeight: 300),
          child: GlitchRecordPreview(lines: text.split('\n')),
        ),
      ),
    );

    expect(find.text('record 1'), findsOneWidget);
    expect(find.text('record 2000'), findsNothing);
    expect(
      find.textContaining('record ', findRichText: true).evaluate().length,
      lessThan(40),
    );
  });

  testWidgets('numbers each line and reaches the last by scrolling', (
    tester,
  ) async {
    await pumpPreview(tester, text);
    expect(find.text('1'), findsOneWidget);

    final position =
        tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              ),
            )
            .position;
    // The extent of the lines not yet built is estimated, and settles as they
    // are built.
    for (var step = 0; step < 20; step++) {
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
    }

    expect(find.text('record 2000'), findsOneWidget);
    expect(find.text('2000'), findsOneWidget);
    expect(find.text('record 1'), findsNothing);
  });

  testWidgets('a single line has no number', (tester) async {
    await pumpPreview(tester, 'only line');

    expect(find.text('only line'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });
}
