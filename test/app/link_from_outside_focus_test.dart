// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/glitch_icons.g.dart';
import 'package:glitch_vpn/features/home/presentation/send_to_tv_from_options.dart';
import 'package:glitch_vpn/features/home/presentation/send_to_tv_step.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fake_link_opener.dart';
import '../support/fake_sending_link.dart';
import '../support/fixtures.dart';
import '../support/os_link_app.dart';
import '../support/pump_screen.dart';

// Where the keyboard's focus goes when a body is swapped under a key still
// held, and when a link from outside has swapped one while input was held. A
// golden cannot see a key press, nor where the focus stands.

final _labels = AppLocale.en.translations;

/// The primary focus is a button's own node, which draws [label]; the node a
/// container keeps for itself holds the whole panel and is not one.
bool _focusIsOn(String label) {
  final node = FocusManager.instance.primaryFocus;
  final context = node?.context;
  if (node == null ||
      node is FocusScopeNode ||
      node.skipTraversal ||
      context == null) {
    return false;
  }
  return find
      .descendant(
        of: find.byElementPredicate((element) => element == context),
        matching: find.text(label),
      )
      .evaluate()
      .isNotEmpty;
}

void main() {
  setUpAll(loadAppFonts);

  final app = OsLinkApp();

  group('a held Enter on Connect in Send to TV opened from a config\'s '
      'options', () {
    for (final fromOutside in [false, true]) {
      testWidgets('opens the link and sends nothing, and Send takes a fresh '
          'press: address ${fromOutside ? 'from a link' : 'typed'}', (
        tester,
      ) async {
        final link = FakeSendingLink();
        await app.pump(
          tester,
          ShellMode.desktopAdvanced,
          sendWith: FakeLinkOpener.sending(Ok(link)),
        );
        unawaited(
          showSendToTv(
            tester.element(find.byType(HomeShell)),
            serverSendChoice(savedServer(1, 'A')),
          ),
        );
        await pumpFrames(tester);
        if (fromOutside) {
          app.source.controller.add(toListenerLink);
          await pumpFrames(tester, frames: 40);
        } else {
          final fields = find.byType(TextField);
          final count = fields.evaluate().length;
          await tester.enterText(fields.at(count - 2), '192.168.1.9:1111');
          await tester.enterText(fields.at(count - 1), 'K7QM2X');
          await pumpFrames(tester);
        }
        for (var hops = 0; hops < 15; hops++) {
          if (_focusIsOn(_labels.deviceLink.connect)) break;
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(_focusIsOn(_labels.deviceLink.connect), isTrue);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(app.sending.opened, hasLength(1));
        expect(_focusIsOn(_labels.deviceLink.send), isFalse);

        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
        await pumpFrames(tester);

        expect(link.received, isEmpty);

        for (var hops = 0; hops < 15; hops++) {
          if (_focusIsOn(_labels.deviceLink.send)) break;
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await pumpFrames(tester);

        expect(link.received, hasLength(1));
      });
    }
  });

  group('a body a link from outside swapped in while input was held', () {
    testWidgets('takes the focus when the hold ends, so Esc closes Receive '
        'from TV on the desktop', (tester) async {
      await app.pump(tester, ShellMode.desktopSimple);

      app.source.controller.add(fromListenerLink);
      await pumpFrames(tester, frames: 40);
      expect(find.text(_labels.deviceLink.receiveFromTv), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFrames(tester);

      expect(find.text(_labels.deviceLink.receiveFromTv), findsNothing);
    });

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      testWidgets('puts the focus in Address and not on the footer\'s Connect '
          'or the scanner link, so Enter connects nothing: ${mode.name}', (
        tester,
      ) async {
        await app.pump(tester, mode);
        await tester.tap(find.byIcon(GlitchIcons.add).first);
        await pumpFrames(tester);

        app.source.controller.add(toListenerLink);
        await pumpFrames(tester, frames: 40);

        final addressField = find.descendant(
          of:
              find
                  .ancestor(
                    of: find.text(_labels.deviceLink.address),
                    matching: find.byType(Column),
                  )
                  .first,
          matching: find.byType(EditableText),
        );
        expect(
          tester
              .state<EditableTextState>(addressField)
              .widget
              .focusNode
              .hasFocus,
          isTrue,
        );
        expect(_focusIsOn(_labels.deviceLink.connect), isFalse);
      });
    }
  });
}
