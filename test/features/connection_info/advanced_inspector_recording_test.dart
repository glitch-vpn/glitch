// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_search_field.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_recording.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/recording_status.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';

/// The advanced desktop's Routing Inspector with the recording (IP8 to IP11):
/// the control after the search, the disabled idle toolbar and the table that
/// follows its end. What a golden cannot see: the ticking, the switches the
/// core gets, and the scroll a view scrolled up holds.
void main() {
  setUpAll(loadAppFonts);

  late FakeVpnService vpn;
  late DateTime now;
  final epoch = DateTime.utc(2026, 11, 26, 12);

  setUp(() {
    vpn = FakeVpnService();
    now = epoch;
  });

  Future<void> pumpInspector(WidgetTester tester) async {
    await pumpScreen(
      tester,
      InspectorView(onSelect: (_) {}),
      mode: ShellMode.desktopAdvanced,
      overrides: inspectorOverrides(vpn, clock: () => now),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Future<void> emitRoutes(WidgetTester tester, int count) async {
    for (var index = 0; index < count; index++) {
      vpn.emitConnection(
        connectionEvent(millisecond: 0, host: 'host-$index.example'),
      );
    }
    await pumpFrames(tester);
  }

  Finder toolbarButton(String label) => find.byWidgetPredicate(
    (widget) =>
        widget is GlitchButton &&
        (widget.label == label || widget.semanticLabel == label),
  );

  bool enabled(WidgetTester tester, String label) =>
      tester.widget<GlitchButton>(toolbarButton(label)).onPressed != null;

  testWidgets('idle: Start recording stands alone, the rest is disabled', (
    tester,
  ) async {
    await pumpInspector(tester);

    expect(find.text('Start recording'), findsOneWidget);
    expect(find.byType(RecordingClock), findsNothing);
    expect(find.byType(RecordingCount), findsNothing);
    expect(find.text('Nothing recorded'), findsOneWidget);
    expect(
      tester
          .widget<GlitchSegmented<InspectorFilter>>(
            find.byType(GlitchSegmented<InspectorFilter>),
          )
          .enabled,
      isFalse,
    );
    expect(
      tester.widget<GlitchSearchField>(find.byType(GlitchSearchField)).enabled,
      isFalse,
    );
    expect(enabled(tester, 'Clear'), isFalse);
    expect(enabled(tester, 'Share'), isFalse);
  });

  testWidgets('the control follows the search and Clear and Share follow it', (
    tester,
  ) async {
    await pumpInspector(tester);
    await tester.tap(find.text('Start recording'));
    await pumpFrames(tester);

    final search = tester.getRect(find.byType(GlitchSearchField));
    final stop = tester.getRect(toolbarButton('Stop'));
    final clear = tester.getRect(toolbarButton('Clear'));
    expect(stop.left, greaterThanOrEqualTo(search.right));
    expect(clear.left, greaterThanOrEqualTo(stop.right));
  });

  testWidgets('Start begins a recording and the time ticks', (tester) async {
    await pumpInspector(tester);

    await tester.tap(find.text('Start recording'));
    await pumpFrames(tester);

    expect(vpn.inspectorSwitches, [true]);
    expect(find.text('5:00 left', findRichText: true), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
    expect(enabled(tester, 'Share'), isTrue);

    now = epoch.add(const Duration(seconds: 48));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('4:12 left', findRichText: true), findsOneWidget);
  });

  testWidgets('Stop leaves the count and Start recording', (tester) async {
    await pumpInspector(tester);
    await tester.tap(find.text('Start recording'));
    await pumpFrames(tester);
    await emitRoutes(tester, 3);

    await tester.tap(find.text('Stop'));
    await pumpFrames(tester);

    expect(vpn.inspectorSwitches, [true, false]);
    expect(find.text('3 routes'), findsOneWidget);
    expect(find.text('Start recording'), findsOneWidget);
    expect(find.byType(RecordingClock), findsNothing);
  });

  testWidgets('a recording that runs out stops by itself', (tester) async {
    await pumpInspector(tester);
    await tester.tap(find.text('Start recording'));
    await pumpFrames(tester);
    await emitRoutes(tester, 1);

    now = epoch.add(InspectorRecording.duration);
    await tester.pump(InspectorRecording.duration);
    await pumpFrames(tester);

    expect(find.text('1 route'), findsOneWidget);
    expect(find.text('Start recording'), findsOneWidget);
  });

  group('the table', () {
    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable).last).position;

    Future<void> record(WidgetTester tester, int count) async {
      await pumpInspector(tester);
      await tester.tap(find.text('Start recording'));
      await pumpFrames(tester);
      await emitRoutes(tester, count);
    }

    testWidgets('lists the oldest first and follows the newest', (
      tester,
    ) async {
      await record(tester, 40);

      expect(position(tester).pixels, position(tester).maxScrollExtent);
      expect(find.textContaining('host-39.example'), findsOneWidget);
      expect(find.textContaining('host-0.example'), findsNothing);

      await emitRoutes(tester, 1);
      expect(position(tester).pixels, position(tester).maxScrollExtent);
    });

    testWidgets('holds when scrolled up', (tester) async {
      await record(tester, 40);
      position(tester).jumpTo(240);
      await pumpFrames(tester);

      await emitRoutes(tester, 3);

      expect(position(tester).pixels, 240);
    });
  });
}
