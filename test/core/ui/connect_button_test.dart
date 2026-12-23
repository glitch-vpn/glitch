// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/connect_look.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/held_key_filter.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/recording_connect_look.dart';

// The control's behaviour, through a look that draws one box: whatever a look
// draws, these hold.
void main() {
  setUpAll(loadAppFonts);

  final words = AppLocale.en.translations.accessibility;
  final box = find.byKey(RecordingConnectLook.boxKey);

  Future<void> pump(
    WidgetTester tester,
    RecordingConnectLook look, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
    VoidCallback? onPressed,
    FocusNode? remoteFocus,
    bool dimmed = false,
    bool still = false,
  }) => pumpScreen(
    tester,
    Center(
      child: ConnectButton(
        phase: phase,
        look: look,
        slotWidth: 200,
        animate: false,
        seed: 3,
        still: still,
        dimmed: dimmed,
        remoteFocus: remoteFocus,
        onPressed: onPressed,
      ),
    ),
  );

  testWidgets('the look is given the phase, the layout, the motion and seed', (
    tester,
  ) async {
    final look = RecordingConnectLook();
    for (final phase in ConnectionPhase.values) {
      await pump(tester, look, phase: phase);
      expect(look.last.phase, phase);
    }
    expect(look.last.layout.art, const Size(200, 100));
    expect(tester.getSize(box), const Size(200, 100));
    expect(look.last.animate, isFalse);
    expect(look.last.seed, 3);
  });

  testWidgets('the look is told whether Reduce motion stills it', (
    tester,
  ) async {
    final look = RecordingConnectLook();
    await pump(tester, look);
    expect(look.last.still, isFalse);
    await pump(tester, look, still: true);
    expect(look.last.still, isTrue);
  });

  testWidgets('each phase is named for a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    final expected = {
      ConnectionPhase.disconnected: words.connect,
      ConnectionPhase.connecting: words.cancelConnection,
      ConnectionPhase.disconnecting: words.connect,
      ConnectionPhase.connected: words.disconnect,
      ConnectionPhase.switching: words.disconnect,
      ConnectionPhase.error: words.retry,
    };

    for (final entry in expected.entries) {
      await pump(
        tester,
        RecordingConnectLook(),
        phase: entry.key,
        onPressed: () {},
      );
      expect(find.bySemanticsLabel(entry.value), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('a held key is one press', (tester) async {
    var taps = 0;
    await pump(tester, RecordingConnectLook(), onPressed: () => taps++);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (final (index, key) in activationKeys.indexed) {
      await tester.sendKeyDownEvent(key);
      await tester.sendKeyRepeatEvent(key);
      await tester.sendKeyRepeatEvent(key);
      await tester.sendKeyUpEvent(key);
      expect(taps, index + 1, reason: key.keyLabel);
    }
  });

  testWidgets('a tap calls back, also while connecting and '
      'disconnecting', (tester) async {
    var taps = 0;
    final look = RecordingConnectLook();
    await pump(tester, look, onPressed: () => taps++);
    await tester.tap(box);
    expect(taps, 1);

    await pump(
      tester,
      look,
      phase: ConnectionPhase.connecting,
      onPressed: () => taps++,
    );
    await tester.tap(box);
    expect(taps, 2);

    await pump(
      tester,
      look,
      phase: ConnectionPhase.disconnecting,
      onPressed: () => taps++,
    );
    await tester.tap(box);
    expect(taps, 3);
  });

  testWidgets(
    'a reconnecting session is named Disconnect, and a tap calls back',
    (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpScreen(
        tester,
        Center(
          child: ConnectButton(
            phase: ConnectionPhase.connected,
            reconnecting: true,
            look: RecordingConnectLook(),
            slotWidth: 200,
            animate: false,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.bySemanticsLabel(words.disconnect), findsOneWidget);
      await tester.tap(box);
      expect(taps, 1);
      handle.dispose();
    },
  );

  testWidgets('a dimmed control is drawn at the dimmed opacity', (
    tester,
  ) async {
    await pump(tester, RecordingConnectLook(), dimmed: true);
    expect(
      tester.widget<Opacity>(find.byType(Opacity).first).opacity,
      ConnectButton.dimmedOpacity,
    );
  });

  group('the look is told of', () {
    Future<TestGesture> hoverAt(WidgetTester tester, Offset at) async {
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: Offset.zero);
      addTearDown(pointer.removePointer);
      await pointer.moveTo(at);
      await tester.pump();
      return pointer;
    }

    testWidgets('hover and press', (tester) async {
      final look = RecordingConnectLook();
      await pump(tester, look, onPressed: () {});
      final center = tester.getCenter(box);

      final pointer = await hoverAt(tester, center);
      expect(look.last.hovered, isTrue);
      expect(look.last.pressed, isFalse);

      await pointer.down(center);
      await tester.pump();
      expect(look.last.pressed, isTrue);

      await pointer.up();
      await pointer.moveTo(Offset.zero);
      await tester.pump();
      expect(look.last.hovered, isFalse);
      expect(look.last.pressed, isFalse);
    });

    testWidgets('hover and press while connecting', (tester) async {
      final look = RecordingConnectLook();
      await pump(
        tester,
        look,
        phase: ConnectionPhase.connecting,
        onPressed: () {},
      );
      final center = tester.getCenter(box);

      final pointer = await hoverAt(tester, center);
      expect(look.last.hovered, isTrue);
      await pointer.down(center);
      await tester.pump();
      expect(look.last.pressed, isTrue);
      await pointer.up();
    });

    testWidgets(
      'neither hover nor press while disconnecting, which stays as drawn',
      (tester) async {
        final look = RecordingConnectLook();
        await pump(
          tester,
          look,
          phase: ConnectionPhase.disconnecting,
          onPressed: () {},
        );
        final center = tester.getCenter(box);

        final pointer = await hoverAt(tester, center);
        await pointer.down(center);
        await tester.pump();
        expect(look.last.hovered, isFalse);
        expect(look.last.pressed, isFalse);
        await pointer.up();
      },
    );

    testWidgets('a keyboard\'s focus', (tester) async {
      final look = RecordingConnectLook();
      await pump(tester, look, onPressed: () {});
      expect(look.last.focus, ConnectFocus.none);
      expect(look.last.hasRemote, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(look.last.focus, ConnectFocus.keyboard);
    });

    testWidgets('a remote\'s focus', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final look = RecordingConnectLook();
      await pump(tester, look, remoteFocus: focus, onPressed: () {});
      expect(look.last.hasRemote, isTrue);
      expect(look.last.focus, ConnectFocus.none);

      // The node's change reaches the look on the frame after it.
      focus.requestFocus();
      await tester.pump();
      await tester.pump();
      expect(look.last.focus, ConnectFocus.remote);

      focus.unfocus();
      await tester.pump();
      await tester.pump();
      expect(look.last.focus, ConnectFocus.none);
    });
  });

  testWidgets('a remote keeps its focus and OK presses while connecting '
      'and disconnecting', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var presses = 0;
    for (final (phase, expected) in [
      (ConnectionPhase.connecting, 1),
      (ConnectionPhase.disconnecting, 2),
    ]) {
      await pump(
        tester,
        RecordingConnectLook(),
        phase: phase,
        remoteFocus: focus,
        onPressed: () => presses++,
      );
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasPrimaryFocus, isTrue);

      await tester.tap(box);
      await tester.pump();
      expect(presses, expected);
      expect(focus.hasPrimaryFocus, isTrue);
    }
  });

  testWidgets('F1\'s ring stands round a look that has no mark of its own', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pump(
      tester,
      RecordingConnectLook(focusRingRadius: 50),
      remoteFocus: focus,
      onPressed: () {},
    );
    expect(find.byType(GlitchFocusRing), findsNothing);

    focus.requestFocus();
    await tester.pump();
    await tester.pump();
    expect(find.byType(GlitchFocusRing), findsOneWidget);
  });
}
