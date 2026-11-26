// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/external_input_hold.dart';
import 'package:glitch_vpn/core/ui/glitch_container_motion.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';

import '../../support/pump_screen.dart';

/// A messenger whose answer to the hold's round trip is given by the test.
class _HeldBackMessenger implements BinaryMessenger {
  final channels = <String>[];
  final replies = <Completer<ByteData?>>[];

  void answer() => replies.removeAt(0).complete(null);

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    channels.add(channel);
    final reply = Completer<ByteData?>();
    replies.add(reply);
    return reply.future;
  }

  @override
  Future<void> handlePlatformMessage(
    String channel,
    ByteData? data,
    ui.PlatformMessageResponseCallback? callback,
  ) async {}

  @override
  void setMessageHandler(String channel, MessageHandler? handler) {}
}

/// A golden cannot see when a panel starts taking input.
void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'the hold ends a guard after the sheet has stopped moving, however late '
    'the sheet came in',
    (tester) async {
      final changes = ChangeNotifier();
      addTearDown(changes.dispose);
      final messenger = _HeldBackMessenger();
      final hold = ExternalInputHold(
        changes.notifyListeners,
        messenger: messenger,
      );
      addTearDown(hold.dispose);
      var taps = 0;
      await pumpScreen(
        tester,
        const Scaffold(body: Center(child: Text('home'))),
        mode: ShellMode.mobile,
      );

      // The link has arrived, and the sheet comes in a second later.
      hold.start();
      await tester.pump(const Duration(seconds: 1));
      unawaited(
        showGlitchPanel<void>(
          tester.element(find.text('home')),
          mode: ShellMode.mobile,
          rebuildOn: changes,
          builder:
              (context) => GlitchPanelContent(
                title: 'Title',
                body: GestureDetector(
                  onTap: () => taps++,
                  child: const SizedBox(
                    width: 200,
                    height: 100,
                    child: Text('body'),
                  ),
                ),
              ).withInputHeld(
                hold.held,
                onTransitionEnded: hold.transitionEnded,
              ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('body'), warnIfMissed: false);
      expect(taps, 0, reason: 'the sheet is still moving');

      await tester.pump(GlitchContainerMotion.sheetIn);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('body'), warnIfMissed: false);
      expect(taps, 0, reason: 'the guard has not run out');

      await tester.pump(GlitchContainerMotion.externalInputGuard);
      messenger.answer();
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('body'), warnIfMissed: false);
      expect(taps, 1);
    },
  );

  group('after the guard has run out', () {
    late FocusNode focusNode;
    late _HeldBackMessenger messenger;
    late ChangeNotifier changes;
    late ExternalInputHold hold;
    var presses = 0;
    var taps = 0;

    setUp(() {
      presses = 0;
      taps = 0;
      focusNode = FocusNode();
      messenger = _HeldBackMessenger();
      changes = ChangeNotifier();
      hold = ExternalInputHold(changes.notifyListeners, messenger: messenger);
    });
    tearDown(() {
      hold.dispose();
      changes.dispose();
      focusNode.dispose();
    });

    Future<void> pumpHeldBody(WidgetTester tester) => pumpScreen(
      tester,
      ListenableBuilder(
        listenable: changes,
        builder:
            (context, _) => IgnorePointer(
              ignoring: hold.held,
              child: ExcludeFocus(
                excluding: hold.held,
                child: Focus(
                  focusNode: focusNode,
                  onKeyEvent: (_, event) {
                    if (event is KeyDownEvent) presses++;
                    return KeyEventResult.handled;
                  },
                  child: GestureDetector(
                    onTap: () => taps++,
                    child: const SizedBox(
                      width: 200,
                      height: 100,
                      child: Text('body'),
                    ),
                  ),
                ),
              ),
            ),
      ),
      mode: ShellMode.mobile,
    );

    Future<void> selectAndTap(WidgetTester tester) async {
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.tap(find.text('body'), warnIfMissed: false);
    }

    Future<void> startPastGuard(WidgetTester tester) async {
      await pumpHeldBody(tester);
      hold
        ..start()
        ..transitionEnded();
      await tester.pump(GlitchContainerMotion.externalInputGuard);
    }

    testWidgets(
      'a select key and a tap before the reply do nothing, and act after it',
      (tester) async {
        await startPastGuard(tester);
        expect(messenger.channels, [ExternalInputHold.barrierChannel]);
        expect(hold.held, isTrue, reason: 'the guard firing does not release');

        await selectAndTap(tester);
        expect((presses, taps), (0, 0));

        messenger.answer();
        await tester.pump();
        await tester.pump();
        expect(hold.held, isFalse);
        await selectAndTap(tester);
        expect((presses, taps), (1, 1));
      },
    );

    testWidgets('ends without a reply once the bound has passed', (
      tester,
    ) async {
      await startPastGuard(tester);
      await tester.pump(
        GlitchContainerMotion.externalInputBarrierTimeout -
            const Duration(milliseconds: 1),
      );
      expect(hold.held, isTrue);

      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(hold.held, isFalse);
      await selectAndTap(tester);
      expect((presses, taps), (1, 1));

      messenger.answer();
      await tester.pump();
      expect(hold.held, isFalse, reason: 'a late reply changes nothing');
    });

    testWidgets('a reply to an earlier hold does not end a new one', (
      tester,
    ) async {
      await startPastGuard(tester);
      hold.start();
      messenger.answer();
      await tester.pump();
      expect(hold.held, isTrue);
    });
  });
}
