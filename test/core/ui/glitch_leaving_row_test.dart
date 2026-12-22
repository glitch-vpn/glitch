// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_leaving_row.dart';

import '../../support/pump_screen.dart';

void main() {
  Future<ValueNotifier<bool>> pumpRow(
    WidgetTester tester, {
    bool reduceMotion = false,
  }) async {
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await pumpScreen(
      tester,
      ValueListenableBuilder(
        valueListenable: shown,
        builder:
            (context, value, _) => GlitchLeavingRow(
              shown: value,
              still: reduceMotion,
              row: Semantics(
                button: true,
                onTap: () {},
                child: const SizedBox(height: 40, child: Text('leaving')),
              ),
              builder:
                  (context, row) => Column(
                    children: [if (row != null) row, const Text('next')],
                  ),
            ),
      ),
      tickersEnabled: true,
    );
    return shown;
  }

  double nextTop(WidgetTester tester) =>
      tester.getTopLeft(find.text('next')).dy;

  testWidgets('a row closes its height, then is gone', (tester) async {
    final shown = await pumpRow(tester);
    final below = nextTop(tester);
    shown.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('leaving'), findsOneWidget);
    expect(nextTop(tester), inExclusiveRange(below - 40, below));

    await tester.pump(const Duration(milliseconds: 110));
    await tester.pump();
    expect(find.text('leaving'), findsNothing);
    expect(nextTop(tester), below - 40);

    shown.value = true;
    await tester.pump();
    expect(nextTop(tester), below);
  });

  testWidgets('a screen reader cannot press a row on its way out', (
    tester,
  ) async {
    final shown = await pumpRow(tester);
    expect(find.semantics.byLabel('leaving'), findsOne);

    shown.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('leaving'), findsOneWidget);
    expect(find.semantics.byLabel('leaving'), findsNothing);

    shown.value = true;
    await tester.pump();
    expect(find.semantics.byLabel('leaving'), findsOne);
  });

  testWidgets('a row leaves at once with reduced motion', (tester) async {
    final shown = await pumpRow(tester, reduceMotion: true);
    shown.value = false;
    await tester.pump();
    expect(find.text('leaving'), findsNothing);
  });
}
