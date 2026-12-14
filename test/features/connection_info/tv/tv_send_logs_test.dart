// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_qr_code.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/core/ui/sending_listener_opener.dart';
import 'package:glitch/core/utils/isolated_name.dart';
import 'package:glitch/core/utils/untrusted_input.dart'
    show maximumDocumentLine;
import 'package:glitch/data/net/device_link/link_envelope.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/vpn/received_document.dart' show readReceivedText;
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../../support/fake_sending_listener.dart';
import '../../../support/fake_vpn_service.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_info_harness.dart';

// Send on Logs (TV32): TV33, the listening screen in the sending direction
// with «Hide app names», and TV30 once a phone or computer has the lines.

final _t = AppLocale.en.translations;

const _select = LogicalKeyboardKey.select;
const _right = LogicalKeyboardKey.arrowRight;
const _up = LogicalKeyboardKey.arrowUp;

Future<(FakeSendingListener, FakeVpnService)> _openTv33(
  WidgetTester tester, {
  String message = 'match ProcessName(chrome.exe) using proxy',
}) async {
  final sender = FakeSendingListener();
  final vpn = await pumpTvInfo(
    tester,
    extraOverrides: [
      sendingListenerOpenerProvider.overrideWithValue(sender.opener),
    ],
  );
  vpn.emitLog(_line(message));
  await pressKeys(tester, [_select]);
  // The level holds the D-pad; the way up, then → to Send.
  await pressKeys(tester, [_up, _right, _select]);
  await pumpFrames(tester);
  return (sender, vpn);
}

VpnLog _line(String message) => VpnLog(
  at: DateTime(2026, 11, 11, 12, 48),
  level: VpnLogLevel.info,
  component: 'proxy',
  message: message,
);

String _text(Uint8List sent) {
  final envelope = sentEnvelope(sent);
  expect(envelope.kind, LinkDocumentKind.logs);
  return utf8.decode(envelope.body);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Send opens the listening screen in the sending direction', (
    tester,
  ) async {
    await underAndroid(() async {
      final (sender, _) = await _openTv33(tester);

      expect(sender.opened, hasLength(1));
      expect(find.text(_t.deviceLink.sendToAnotherDevice), findsOneWidget);
      expect(find.text(_t.deviceLink.chooseReceiveFromTv), findsOneWidget);
      expect(find.text(_t.logs.title), findsWidgets);
      expect(find.text(_t.shareSheet.hideAppNames), findsOneWidget);
      expect(find.text('K7Q-M2X'), findsOneWidget);
      final code = tester.widget<GlitchQrCode>(find.byType(GlitchQrCode));
      expect(
        code.data,
        'glitch://link/from-listener/192.168.1.24:41873/K7QM2X',
      );
      expect(focusedSpot(), _t.shareSheet.hideAppNames);
      expect(sender.asked, 0);
    });
  });

  testWidgets('Send is off while no line is shown', (tester) async {
    await underAndroid(() async {
      final sender = FakeSendingListener();
      await pumpTvInfo(
        tester,
        lines: const [],
        extraOverrides: [
          sendingListenerOpenerProvider.overrideWithValue(sender.opener),
        ],
      );
      await pressKeys(tester, [_select]);

      final send = find.widgetWithText(GlitchButton, _t.deviceLink.send);
      expect(tester.widget<GlitchButton>(send).onPressed, isNull);

      await pressKeys(tester, [_up, _right, _select]);
      await pumpFrames(tester);

      expect(sender.opened, isEmpty);
      expect(find.text(_t.deviceLink.sendToAnotherDevice), findsNothing);
    });
  });

  testWidgets('the lines sent are the ones on screen when Send was pressed', (
    tester,
  ) async {
    await underAndroid(() async {
      final (sender, vpn) = await _openTv33(tester);
      final count = _text(await sender.peerAsks('Pixel 8')).split('\n').length;
      expect(
        find.text(_t.deviceLink.records(n: count)),
        findsOneWidget,
        reason: 'the card counts what was on screen',
      );

      vpn.emitLog(_line('a line that came after Send'));
      await pumpFrames(tester);
      final sent = _text(await sender.peerAsks('Pixel 8'));

      expect(sent, isNot(contains('came after Send')));
      expect(sent.split('\n'), hasLength(count));
    });
  });

  testWidgets('a line longer than the phone reads is clipped', (tester) async {
    await underAndroid(() async {
      final (sender, _) = await _openTv33(tester, message: '.' * 10000);

      final text = _text(await sender.peerAsks('Pixel 8'));

      final lengths = text.split('\n').map((line) => line.length);
      expect(lengths.reduce(max), maximumDocumentLine);
      expect(readReceivedText(LinkDocumentKind.logs, text), isNotNull);
    });
  });

  testWidgets('what is sent is a logs envelope around the shared text', (
    tester,
  ) async {
    await underAndroid(() async {
      final (sender, _) = await _openTv33(tester);

      final sent = await sender.peerAsks('Pixel 8');

      expect(sentEnvelope(sent).kind, LinkDocumentKind.logs);
    });
  });

  testWidgets('nothing is written before a proven peer asks', (tester) async {
    await underAndroid(() async {
      final (sender, _) = await _openTv33(tester);

      await pressKeys(tester, [_select, _select]);
      await pumpFrames(tester);

      expect(sender.asked, 0);

      final sent = await sender.peerAsks('Pixel 8');

      expect(sender.asked, 1);
      expect(_text(sent), contains('chrome.exe'));
    });
  });

  testWidgets('«Hide app names» changes what is sent and not the code', (
    tester,
  ) async {
    await underAndroid(() async {
      final (sender, _) = await _openTv33(tester);
      String qr() =>
          tester.widget<GlitchQrCode>(find.byType(GlitchQrCode)).data;
      bool toggled() =>
          tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value;
      final code = qr();

      expect(toggled(), isFalse);
      await pressKeys(tester, [_select]);

      expect(toggled(), isTrue);
      expect(qr(), code);
      expect(sender.opened, hasLength(1));
      final hidden = _text(await sender.peerAsks('Pixel 8'));
      expect(hidden, isNot(contains('chrome.exe')));
      expect(hidden, contains('<app>'));

      sender.latest.peerArrives(null);
      await pumpFrames(tester);
      await pressKeys(tester, [_select]);
      final shown = _text(await sender.peerAsks('Pixel 8'));

      expect(shown, contains('chrome.exe'));
    });
  });

  testWidgets('TV30 follows a send and names the device that took it', (
    tester,
  ) async {
    await underAndroid(() async {
      final (sender, _) = await _openTv33(tester);

      sender.latest.peerArrives('Pixel 8');
      await pumpFrames(tester);
      expect(
        find.text(_t.deviceLink.sendingTo(name: isolatedName('Pixel 8'))),
        findsOneWidget,
      );

      sender.peerTook('Pixel 8');
      await pumpFrames(tester);

      expect(
        find.text(_t.deviceLink.sentTo(name: isolatedName('Pixel 8'))),
        findsOneWidget,
      );
      expect(find.byType(GlitchQrCode), findsNothing);
      expect(sender.latest.closed, isTrue);
      expect(focusedSpot(), tvScreenBackLabel);

      await pressKeys(tester, [_select]);

      expect(find.textContaining('Sent to'), findsNothing);
      expect(find.text(_t.logs.level), findsOneWidget);
    });
  });

  testWidgets('a code that closed offers a new one, with the same switch', (
    tester,
  ) async {
    await underAndroid(() async {
      final (sender, _) = await _openTv33(tester);
      bool toggled() =>
          tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value;
      await pressKeys(tester, [_select]);
      expect(toggled(), isTrue);

      sender.failWith(const LinkCodeExpired());
      await pumpFrames(tester);

      expect(find.text(_t.deviceLink.codeExpired), findsOneWidget);
      await pressKeys(tester, [_select]);
      await pumpFrames(tester);

      expect(sender.opened, hasLength(2));
      expect(find.text('P3R-9TV'), findsOneWidget);
      expect(toggled(), isTrue, reason: 'the new code keeps the switch');
      final hidden = _text(await sender.peerAsks('Pixel 8'));
      expect(hidden, isNot(contains('chrome.exe')));
    });
  });

  group('the listener closes on every way out', () {
    testWidgets('Back', (tester) async {
      await underAndroid(() async {
        final (sender, _) = await _openTv33(tester);

        await pressBack(tester);

        expect(sender.latest.closed, isTrue);
        expect(find.text(_t.logs.level), findsOneWidget);
      });
    });

    testWidgets("the strip's way back", (tester) async {
      await underAndroid(() async {
        final (sender, _) = await _openTv33(tester);

        await pressKeys(tester, [_up, _select]);

        expect(sender.latest.closed, isTrue);
        expect(find.text(_t.logs.level), findsOneWidget);
      });
    });

    testWidgets('the app going to the background', (tester) async {
      await underAndroid(() async {
        final (sender, _) = await _openTv33(tester);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        expect(sender.latest.closed, isTrue);
        // The way back is the way in: an AppLifecycleListener, such as the
        // recording's, holds the transitions to the platform's.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await pumpFrames(tester);

        expect(find.text(_t.deviceLink.closed), findsOneWidget);
        expect(find.byType(GlitchQrCode), findsNothing);
      });
    });
  });
}
