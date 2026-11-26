// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button_look.dart';
import 'package:glitch_vpn/core/time/clock.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_recording.dart';
import 'package:glitch_vpn/features/connection_info/presentation/recording_status.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final start = DateTime.utc(2026, 11, 26, 12);
  late DateTime now;
  setUp(() => now = start);

  // Ticking needs the tickers on, and the dot's breathing never settles.
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    AppLocale locale = AppLocale.en,
  }) => pumpScreen(
    tester,
    Material(child: Center(child: child)),
    locale: locale,
    overrides: [clockProvider.overrideWithValue(() => now)],
    settle: false,
    tickersEnabled: true,
  );

  double dotOpacity(WidgetTester tester) =>
      tester
          .widget<FadeTransition>(
            find.descendant(
              of: find.byType(RecordingDot),
              matching: find.byType(FadeTransition),
            ),
          )
          .opacity
          .value;

  testWidgets('the clock writes the time left and counts down by the second', (
    tester,
  ) async {
    await pump(
      tester,
      RecordingClock(
        endsAt: start.add(const Duration(minutes: 4, seconds: 12)),
      ),
    );
    expect(find.text('4:12 left', findRichText: true), findsOneWidget);

    now = start.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('4:11 left', findRichText: true), findsOneWidget);

    now = start.add(const Duration(minutes: 4, seconds: 12));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:00 left', findRichText: true), findsOneWidget);
  });

  testWidgets('a clock taken off the screen leaves no timer behind', (
    tester,
  ) async {
    await pump(
      tester,
      RecordingClock(endsAt: start.add(const Duration(minutes: 1))),
    );
    await tester.pumpWidget(const SizedBox());

    // A periodic timer left running would fail the test as it ends.
    expect(find.byType(RecordingClock), findsNothing);
  });

  group('the status', () {
    Future<void> pumpStatus(
      WidgetTester tester,
      InspectorRecordingState recording,
    ) => pump(tester, RecordingStatus(recording: recording));

    testWidgets('is the time left while a recording runs', (tester) async {
      await pumpStatus(
        tester,
        InspectorRecordingState(
          phase: RecordingPhase.recording,
          endsAt: start.add(const Duration(minutes: 5)),
        ),
      );
      expect(find.byType(RecordingClock), findsOneWidget);
      expect(find.byType(RecordingDot), findsOneWidget);
    });

    testWidgets('is the count once it has stopped', (tester) async {
      await pumpStatus(
        tester,
        InspectorRecordingState(
          phase: RecordingPhase.stopped,
          records: List.filled(
            2,
            InspectorRecord(
              event: connectionEvent(millisecond: 0),
              outcome: const DirectOutcome(),
            ),
          ),
        ),
      );
      expect(find.text('2 routes'), findsOneWidget);
      expect(find.byType(RecordingDot), findsNothing);
    });

    testWidgets('is nothing before the first recording or after Clear', (
      tester,
    ) async {
      await pumpStatus(tester, const InspectorRecordingState());
      expect(find.byType(RecordingClock), findsNothing);
      expect(find.byType(RecordingCount), findsNothing);

      await pumpStatus(
        tester,
        const InspectorRecordingState(phase: RecordingPhase.stopped),
      );
      expect(find.byType(RecordingCount), findsNothing);
    });
  });

  testWidgets('the dot breathes from 1 to 0.35 and back over 1.6 s', (
    tester,
  ) async {
    await pump(tester, const RecordingDot());
    final first = dotOpacity(tester);
    final samples = <double>[];
    for (var step = 0; step < 16; step++) {
      await tester.pump(const Duration(milliseconds: 100));
      samples.add(dotOpacity(tester));
    }

    expect(samples.reduce((a, b) => a < b ? a : b), closeTo(0.35, 0.02));
    expect(samples.reduce((a, b) => a > b ? a : b), closeTo(1, 0.02));
    expect(samples.last, closeTo(first, 0.001));
  });

  testWidgets('the dot stands still under reduced motion', (tester) async {
    reduceMotion(tester);
    await pump(tester, const RecordingDot());
    await tester.pump(const Duration(milliseconds: 800));

    expect(dotOpacity(tester), 1);
  });

  testWidgets('a count groups its digits as the locale writes them', (
    tester,
  ) async {
    await pump(tester, const RecordingCount(count: 1284));
    expect(find.text('1,284 routes'), findsOneWidget);
  });

  testWidgets('a count groups its digits with the German separator', (
    tester,
  ) async {
    await pump(tester, const RecordingCount(count: 1284), locale: AppLocale.de);
    expect(find.text('1.284 Routen'), findsOneWidget);
  });

  testWidgets('the button reads Stop while it runs, Start recording after', (
    tester,
  ) async {
    var pressed = 0;
    await pump(
      tester,
      RecordingButton(
        recording: true,
        size: GlitchButtonSize.compact,
        onPressed: () => pressed++,
      ),
    );
    expect(find.text('Stop'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    expect(pressed, 1);

    await pump(
      tester,
      RecordingButton(recording: false, onPressed: () => pressed++),
    );
    expect(find.text('Start recording'), findsOneWidget);
  });
}
