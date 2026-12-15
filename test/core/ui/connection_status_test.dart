// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/glitch_theme.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/connection_status.dart';

import '../../support/pump_screen.dart';

const _session = SessionFigures(
  duration: '23m 58s',
  downloaded: '4.2 MB',
  uploaded: '429.1 KB',
);

Future<void> _pump(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
  String status = 'Connected',
  bool isError = false,
  String? location,
  SessionFigures? session,
}) => pumpScreen(
  tester,
  Center(
    child: ConnectionStatus(
      mode: mode,
      status: status,
      isError: isError,
      location: location,
      session: session,
    ),
  ),
  mode: mode,
);

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

GlitchColors _colors(WidgetTester tester) =>
    tester.element(find.byType(ConnectionStatus)).tokens.colors;

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();

  // A golden cannot see the time the dots spend idle between changes.
  group('collecting dots', () {
    final theme = glitchTheme(ThemeVariant.dark);

    Future<void> pumpDots(
      WidgetTester tester, {
      bool still = false,
      bool systemStill = false,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: systemStill),
          child: CollectingDots(still: still),
        ),
      ),
    );

    int shown(WidgetTester tester) {
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byType(CollectingDots),
          matching: find.byType(Text),
        ),
      );
      return (text.textSpan! as TextSpan).children!
          .where((dot) => dot.style!.color != Colors.transparent)
          .length;
    }

    testWidgets('shows the next step every 300 milliseconds', (tester) async {
      await pumpDots(tester);
      expect(shown(tester), 3);
      for (final count in [0, 1, 2, 3]) {
        await tester.pump(const Duration(milliseconds: 299));
        expect(shown(tester), (count + 3) % 4);
        expect(tester.binding.hasScheduledFrame, isFalse);
        await tester.pump(const Duration(milliseconds: 1));
        expect(shown(tester), count);
      }
    });

    for (final system in [false, true]) {
      testWidgets('holds all three dots under ${system ? 'system' : 'app'} '
          'Reduce motion', (tester) async {
        await pumpDots(tester);
        await tester.pump(const Duration(milliseconds: 300));
        expect(shown(tester), 0);

        await pumpDots(tester, still: !system, systemStill: system);
        final lastFrame = tester.binding.currentSystemFrameTimeStamp;
        await tester.pump(const Duration(seconds: 1));
        expect(shown(tester), 3);
        expect(tester.binding.currentSystemFrameTimeStamp, lastFrame);

        await pumpDots(tester);
        await tester.pump(const Duration(milliseconds: 300));
        expect(shown(tester), 0);
      });
    }
  });

  group('K9 on the desktop', () {
    testWidgets('writes the status in muted-fg over the location in fg', (
      tester,
    ) async {
      await _pump(
        tester,
        mode: ShellMode.desktopSimple,
        status: 'Connecting',
        location: 'Amsterdam 1',
      );

      expect(_colorOf(tester, 'Connecting'), _colors(tester).mutedFg);
      expect(_colorOf(tester, 'Amsterdam 1'), _colors(tester).fg);
      expect(
        tester.getCenter(find.text('Connecting')).dy,
        lessThan(tester.getCenter(find.text('Amsterdam 1')).dy),
      );
    });

    testWidgets('writes an error in danger', (tester) async {
      await _pump(
        tester,
        mode: ShellMode.desktopSimple,
        status: 'Error',
        isError: true,
        location: 'Amsterdam 1',
      );

      expect(_colorOf(tester, 'Error'), _colors(tester).dangerFg);
    });

    testWidgets('keeps the location line empty while disconnected', (
      tester,
    ) async {
      await _pump(
        tester,
        mode: ShellMode.desktopSimple,
        status: 'Not connected',
      );
      final empty = tester.getSize(find.byType(ConnectionStatus));

      await _pump(
        tester,
        mode: ShellMode.desktopSimple,
        status: 'Not connected',
        location: 'Amsterdam 1',
      );

      expect(tester.getSize(find.byType(ConnectionStatus)), empty);
    });

    testWidgets('leaves the session to the status bar', (tester) async {
      await _pump(
        tester,
        mode: ShellMode.desktopSimple,
        location: 'Amsterdam 1',
        session: _session,
      );

      expect(find.text('23m 58s'), findsNothing);
      expect(find.text('4.2 MB'), findsNothing);
    });
  });

  group('K9 on the phone', () {
    testWidgets('adds the timer in accent-green and the traffic line', (
      tester,
    ) async {
      await _pump(tester, location: 'Amsterdam 1', session: _session);

      expect(_colorOf(tester, '23m 58s'), _colors(tester).accentGreen);
      expect(find.text('4.2 MB'), findsOneWidget);
      expect(find.text('429.1 KB'), findsOneWidget);
      expect(find.byIcon(icons.download), findsOneWidget);
      expect(find.byIcon(icons.upload), findsOneWidget);
    });

    testWidgets('keeps the traffic line empty and its height without a '
        'session, so connecting moves nothing', (tester) async {
      await _pump(tester, status: 'Not connected');
      final idle = tester.getSize(find.byType(ConnectionStatus));
      expect(find.byIcon(icons.download), findsNothing);

      await _pump(tester, location: 'Amsterdam 1', session: _session);

      expect(tester.getSize(find.byType(ConnectionStatus)), idle);
    });
  });
}
