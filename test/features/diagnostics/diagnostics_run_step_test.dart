// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_run_step.dart';

import '../../support/diagnostics_run.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  group('the progress line', () {
    Future<void> pump(
      WidgetTester tester, {
      Duration? timeLeft,
      double? width,
    }) => pumpScreen(
      tester,
      Material(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: DiagnosticsProgressLine(
              finished: 12,
              total: 30,
              timeLeft: timeLeft,
            ),
          ),
        ),
      ),
    );

    testWidgets('is the count alone before the first estimate', (tester) async {
      await pump(tester);

      expect(find.text('12 of 30 servers'), findsOneWidget);
      expect(find.textContaining('left', findRichText: true), findsNothing);
    });

    testWidgets('ends in the time left, beside the count', (tester) async {
      await pump(tester, timeLeft: const Duration(seconds: 80));

      final count = tester.getRect(find.text('12 of 30 servers'));
      final left = tester.getRect(find.text('1:20 left', findRichText: true));
      expect(left.center.dy, closeTo(count.center.dy, 2));
      expect(left.left, greaterThan(count.right));
      expect(
        left.right,
        closeTo(tester.getRect(find.byType(DiagnosticsProgressLine)).right, 1),
      );
    });

    testWidgets('goes under the count where they do not fit', (tester) async {
      await pump(tester, timeLeft: const Duration(seconds: 80), width: 130);

      final count = tester.getRect(find.text('12 of 30 servers'));
      final left = tester.getRect(find.text('1:20 left', findRichText: true));
      expect(left.top, greaterThanOrEqualTo(count.bottom));
      expect(left.left, closeTo(count.left, 1));
    });
  });

  testWidgets('a step of the run builds only the row that changed', (
    tester,
  ) async {
    final before = sampleRun(count: 6, checked: 2, checking: true);
    var servers = before.servers;
    late StateSetter update;
    await pumpScreen(
      tester,
      Material(
        child: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return DiagnosticsServerList(servers: servers);
          },
        ),
      ),
    );
    final rows = {
      for (final check in before.servers)
        check.server.id: tester.widget<DiagnosticServerRow>(
          find.byWidgetPredicate(
            (widget) =>
                widget is DiagnosticServerRow &&
                widget.check.server.id == check.server.id,
          ),
        ),
    };

    final answered = sampleRun(count: 6, checked: 3, checking: true).servers;
    update(() => servers = [...before.servers]..[2] = answered[2]);
    await tester.pump();

    for (final id in [0, 1, 3, 4, 5]) {
      final row = tester.widget<DiagnosticServerRow>(
        find.byWidgetPredicate(
          (widget) =>
              widget is DiagnosticServerRow && widget.check.server.id == id,
        ),
      );
      expect(identical(row, rows[id]), isTrue, reason: 'row $id');
    }
    final changed = tester.widget<DiagnosticServerRow>(
      find.byWidgetPredicate(
        (widget) =>
            widget is DiagnosticServerRow && widget.check.server.id == 2,
      ),
    );
    expect(changed.check, isA<ServerAnswered>());
  });
}
