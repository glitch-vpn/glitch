// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/inspector_text.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_qr_code.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/core/ui/sending_listener_opener.dart';
import 'package:glitch/core/utils/isolated_name.dart';
import 'package:glitch/data/net/device_link/link_envelope.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../../../support/fake_sending_listener.dart';
import '../../../support/inspector_host.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_info_harness.dart';

// Send on the Routing Inspector (TV36): the listening screen in the sending
// direction with «Hide app names», sent through the same writer the phone's
// Share uses.

final _t = AppLocale.en.translations;

const _select = LogicalKeyboardKey.select;
const _up = LogicalKeyboardKey.arrowUp;
const _right = LogicalKeyboardKey.arrowRight;

/// Connections whose rules name the apps behind them, as the mihomo engine
/// reports a process rule.
final _withApps = [
  ...tvConnections,
  connectionEvent(
    millisecond: 800,
    rule: 'ProcessName(chrome.exe)',
    host: 'news.example.org',
  ),
  connectionEvent(
    millisecond: 860,
    rule: 'ProcessName(telegram.exe)',
    host: 'chat.example.org',
  ),
];

Future<FakeSendingListener> _openTv36Send(
  WidgetTester tester, {
  List<VpnConnEvent>? connections,
}) async {
  final sender = FakeSendingListener();
  await pumpTvInspector(
    tester,
    connections: connections,
    extraOverrides: [
      sendingListenerOpenerProvider.overrideWithValue(sender.opener),
    ],
  );
  await pressKeys(tester, [_up, _right, _select]);
  await pumpFrames(tester);
  return sender;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Send opens the listening screen with «Hide app names»', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _openTv36Send(tester);

      expect(sender.opened, hasLength(1));
      expect(find.text(_t.deviceLink.sendToAnotherDevice), findsOneWidget);
      expect(find.text(_t.inspector.routes), findsOneWidget);
      expect(find.text(_t.routeCountText(10)), findsOneWidget);
      expect(find.text(_t.shareSheet.hideAppNames), findsOneWidget);
      expect(focusedSpot(), _t.shareSheet.hideAppNames);
      expect(
        tester.widget<GlitchQrCode>(find.byType(GlitchQrCode)).data,
        'glitch://link/from-listener/192.168.1.24:41873/K7QM2X',
      );
      expect(sender.asked, 0);
    });
  });

  testWidgets('Send is off while no connection is shown', (tester) async {
    await underAndroid(() async {
      final sender = FakeSendingListener();
      await pumpTvInspector(
        tester,
        connections: const [],
        extraOverrides: [
          sendingListenerOpenerProvider.overrideWithValue(sender.opener),
        ],
      );

      final send = find.widgetWithText(GlitchButton, _t.deviceLink.send);
      expect(tester.widget<GlitchButton>(send).onPressed, isNull);

      await pressKeys(tester, [_up, _right, _select]);
      await pumpFrames(tester);

      expect(sender.opened, isEmpty);
    });
  });

  testWidgets('the rows sent are the ones on screen when Send was pressed', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = FakeSendingListener();
      final vpn = await pumpTvInspector(
        tester,
        extraOverrides: [
          sendingListenerOpenerProvider.overrideWithValue(sender.opener),
        ],
      );
      await pressKeys(tester, [_up, _right, _select]);
      await pumpFrames(tester);

      vpn.emitConnection(
        connectionEvent(
          millisecond: 900,
          engine: 'xray',
          host: 'came-after-send.example',
          outbound: 'direct',
        ),
      );
      await pumpFrames(tester);
      final sent = utf8.decode(
        sentEnvelope(await sender.peerAsks('Pixel 8')).body,
      );

      expect(sent, isNot(contains('came-after-send')));
      expect(sent.split('\n'), hasLength(tvConnections.length));
      expect(
        find.text(_t.routeCountText(tvConnections.length)),
        findsOneWidget,
      );
    });
  });

  testWidgets('a proven peer is sent the connections, the switch as set', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _openTv36Send(tester);

      await pressKeys(tester, [_select]);
      final envelope = sentEnvelope(await sender.peerAsks('Pixel 8'));
      expect(envelope.kind, LinkDocumentKind.connections);
      final sent = utf8.decode(envelope.body);

      expect(sender.asked, 1);
      expect(sent, contains('api.telegram.org'));
    });
  });

  testWidgets('«Hide app names» hides the apps in what is sent, not the code', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _openTv36Send(tester, connections: _withApps);
      String qr() =>
          tester.widget<GlitchQrCode>(find.byType(GlitchQrCode)).data;
      final code = qr();

      final shown = utf8.decode(
        sentEnvelope(await sender.peerAsks('Pixel 8')).body,
      );
      expect(shown, contains('chrome.exe'));
      expect(shown, contains('telegram.exe'));

      sender.latest.peerArrives(null);
      await pumpFrames(tester);
      await pressKeys(tester, [_select]);
      expect(
        tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value,
        isTrue,
      );
      final hidden = utf8.decode(
        sentEnvelope(await sender.peerAsks('Pixel 8')).body,
      );

      expect(hidden, isNot(contains('chrome.exe')));
      expect(hidden, isNot(contains('telegram.exe')));
      expect(hidden, contains('<app>'));
      // The peers go without taking it, so the code returns as it was.
      sender.latest.peerArrives(null);
      await pumpFrames(tester);
      expect(qr(), code);
      expect(sender.opened, hasLength(1));
    });
  });

  testWidgets('TV30 names the device, and Back leaves the listener closed', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _openTv36Send(tester);

      sender.peerTook('Pixel 8');
      await pumpFrames(tester);

      expect(
        find.text(_t.deviceLink.sentTo(name: isolatedName('Pixel 8'))),
        findsOneWidget,
      );

      await pressBack(tester);

      expect(sender.latest.closed, isTrue);
      expect(find.byType(GlitchQrCode), findsNothing);
      expect(find.text(_t.inspector.title), findsWidgets);
    });
  });

  testWidgets('the app going to the background closes the listener', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _openTv36Send(tester);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);

      expect(sender.latest.closed, isTrue);
    });
  });
}
