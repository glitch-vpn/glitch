// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_search_field.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_recording.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/recording_status.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';

/// The phone's Routing Inspector with the recording (IM10 to IM14): the line
/// above the tabs, the disabled idle screen, the list that follows its end and
/// Info's row. What a golden cannot see: the ticking, the switches the core
/// gets and what a disabled control does.
void main() {
  setUpAll(loadAppFonts);

  late FakeVpnService vpn;
  late DateTime now;
  final epoch = DateTime.utc(2026, 11, 26, 12);

  setUp(() {
    vpn = FakeVpnService();
    now = epoch;
  });

  List<Override> overrides() => [
    ...inspectorOverrides(vpn, clock: () => now),
    connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
      const ConnectionInfo(
        phase: ConnectionPhase.disconnected,
        node: null,
        stats: null,
        ipv4: AddressUnavailable(AddressPhrase.pending),
        ipv6: AddressUnavailable(AddressPhrase.pending),
      ),
    ),
  ];

  Future<void> pumpInspector(WidgetTester tester) async {
    await pumpScreen(
      tester,
      PhoneInspectorScreen(onBack: () {}, onSelect: (_) {}),
      overrides: overrides(),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Finder headerButton(String label) => find.byWidgetPredicate(
    (widget) => widget is GlitchButton && widget.semanticLabel == label,
  );

  bool enabledButton(WidgetTester tester, String label) =>
      tester.widget<GlitchButton>(headerButton(label)).onPressed != null;

  Future<void> emitRoutes(WidgetTester tester, int count) async {
    for (var index = 0; index < count; index++) {
      vpn.emitConnection(
        connectionEvent(millisecond: 0, host: 'host-$index.example'),
      );
    }
    await pumpFrames(tester);
  }

  group('before the first recording', () {
    testWidgets('Start stands alone and nothing else has anything to act on', (
      tester,
    ) async {
      await pumpInspector(tester);

      expect(find.text('Start recording'), findsOneWidget);
      expect(find.byType(RecordingStatus), findsOneWidget);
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
        tester
            .widget<GlitchSearchField>(find.byType(GlitchSearchField))
            .enabled,
        isFalse,
      );
      expect(enabledButton(tester, 'Clear'), isFalse);
      expect(enabledButton(tester, 'Share'), isFalse);
    });
  });

  group('a recording', () {
    testWidgets(
      'Start begins it and the line turns to the time left and Stop',
      (tester) async {
        await pumpInspector(tester);

        await tester.tap(find.text('Start recording'));
        await pumpFrames(tester);

        expect(vpn.inspectorSwitches, [true]);
        expect(find.text('5:00 left', findRichText: true), findsOneWidget);
        expect(find.text('Stop'), findsOneWidget);
        expect(find.text('Start recording'), findsNothing);
        // An empty buffer under a running recording is still the empty buffer,
        // but its controls are no longer dimmed.
        expect(find.text('Nothing recorded'), findsOneWidget);
        expect(enabledButton(tester, 'Share'), isTrue);
        expect(
          tester
              .widget<GlitchSegmented<InspectorFilter>>(
                find.byType(GlitchSegmented<InspectorFilter>),
              )
              .enabled,
          isTrue,
        );
      },
    );

    testWidgets('the time ticks once a second', (tester) async {
      await pumpInspector(tester);
      await tester.tap(find.text('Start recording'));
      await pumpFrames(tester);

      now = epoch.add(const Duration(seconds: 48));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('4:12 left', findRichText: true), findsOneWidget);
    });

    testWidgets('Stop ends it and leaves the count and Start recording', (
      tester,
    ) async {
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
      expect(enabledButton(tester, 'Share'), isTrue);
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

    testWidgets('Clear after Stop takes the screen back to idle', (
      tester,
    ) async {
      await pumpInspector(tester);
      await tester.tap(find.text('Start recording'));
      await pumpFrames(tester);
      await emitRoutes(tester, 2);
      await tester.tap(find.text('Stop'));
      await pumpFrames(tester);

      await tester.tap(headerButton('Clear'));
      await pumpFrames(tester);

      expect(find.text('Nothing recorded'), findsOneWidget);
      expect(find.byType(RecordingCount), findsNothing);
      expect(find.text('Start recording'), findsOneWidget);
      expect(enabledButton(tester, 'Clear'), isFalse);
      expect(enabledButton(tester, 'Share'), isFalse);
    });

    testWidgets('Clear while it runs leaves it running and the controls lit', (
      tester,
    ) async {
      await pumpInspector(tester);
      await tester.tap(find.text('Start recording'));
      await pumpFrames(tester);
      await emitRoutes(tester, 2);

      await tester.tap(headerButton('Clear'));
      await pumpFrames(tester);

      expect(find.text('Nothing recorded'), findsOneWidget);
      expect(find.text('Stop'), findsOneWidget);
      expect(enabledButton(tester, 'Share'), isTrue);
    });
  });

  group('the list', () {
    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable).last).position;

    Future<void> record(WidgetTester tester, int count) async {
      await pumpInspector(tester);
      await tester.tap(find.text('Start recording'));
      await pumpFrames(tester);
      await emitRoutes(tester, count);
      await pumpFrames(tester);
    }

    testWidgets('puts the oldest at the top and follows the newest', (
      tester,
    ) async {
      await record(tester, 40);

      expect(position(tester).pixels, position(tester).maxScrollExtent);
      expect(find.text('host-39.example:443'), findsOneWidget);
      expect(find.text('host-0.example:443'), findsNothing);

      await emitRoutes(tester, 1);
      expect(position(tester).pixels, position(tester).maxScrollExtent);
    });

    testWidgets('does not move under a view scrolled up', (tester) async {
      await record(tester, 40);
      position(tester).jumpTo(240);
      await pumpFrames(tester);

      await emitRoutes(tester, 3);

      expect(position(tester).pixels, 240);
    });
  });

  group('Info\'s Routing Inspector row', () {
    Future<void> pumpInfo(WidgetTester tester) async {
      await pumpScreen(
        tester,
        const ConnectionInfoPage(),
        overrides: overrides(),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
    }

    testWidgets('has a second line only while a recording runs', (
      tester,
    ) async {
      await pumpInfo(tester);
      expect(find.byType(RecordingClock), findsNothing);

      await startInspectorRecording(tester);
      await pumpFrames(tester);
      expect(find.byType(RecordingClock), findsOneWidget);
      expect(find.text('5:00 left', findRichText: true), findsOneWidget);

      now = epoch.add(const Duration(seconds: 149));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('2:31 left', findRichText: true), findsOneWidget);

      await tester.tap(find.text('Routing Inspector'));
      await pumpFrames(tester);
      await tester.tap(find.text('Stop'));
      await pumpFrames(tester);

      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      expect(find.text('Routing Inspector'), findsOneWidget);
      expect(find.byType(RecordingClock), findsNothing);
    });
  });
}
