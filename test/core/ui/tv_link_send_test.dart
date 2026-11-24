// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/core/ui/sending_listener_opener.dart';
import 'package:glitch_vpn/core/ui/tv_link_screen.dart' show OutgoingItem;
import 'package:glitch_vpn/core/ui/tv_link_send.dart';
import 'package:glitch_vpn/core/utils/isolated_name.dart';
import 'package:glitch_vpn/data/net/device_link/link_envelope.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_sending_listener.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// What the television's sending screen writes, counted at the writer itself:
// nothing before a proven peer asks, and one write for each peer that does.

final _t = AppLocale.en.translations;

const _select = LogicalKeyboardKey.select;

Future<FakeSendingListener> _open(
  WidgetTester tester, {
  required LinkPayloadWriter write,
  bool offersHideAppNames = false,
  VoidCallback? onDelivered,
}) async {
  final sender = FakeSendingListener();
  await pumpScreen(
    tester,
    Builder(
      builder:
          (context) => Scaffold(
            body: TextButton(
              onPressed:
                  () => pushTvLinkSend(
                    context,
                    kind: LinkPayloadKind.logs,
                    backLabel: 'Logs',
                    item: OutgoingItem(
                      icon: Icons.notes,
                      name: _t.logs.title,
                      facts: '2 records',
                    ),
                    write: write,
                    offersHideAppNames: offersHideAppNames,
                    onDelivered: onDelivered,
                  ),
              child: const Text('open'),
            ),
          ),
    ),
    mode: ShellMode.television,
    overrides: [sendingListenerOpenerProvider.overrideWithValue(sender.opener)],
  );
  await tester.tap(find.text('open'));
  await pumpFrames(tester);
  return sender;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the writer runs for a peer that proved the code, once each', (
    tester,
  ) async {
    await underAndroid(() async {
      var written = 0;
      final sender = await _open(
        tester,
        write: ({required hideAppNames}) {
          written++;
          return Uint8List.fromList(utf8.encode('rows'));
        },
      );

      await pumpFrames(tester);
      expect(written, 0, reason: 'opening the screen writes nothing');

      await sender.peerAsks('Pixel 8');
      expect(written, 1);

      await sender.peerAsks('Pixel 8');
      expect(written, 2, reason: 'a peer that asks again is written for again');
    });
  });

  testWidgets('the writer is given the switch as it stands when asked', (
    tester,
  ) async {
    await underAndroid(() async {
      final seen = <bool>[];
      final sender = await _open(
        tester,
        offersHideAppNames: true,
        write: ({required hideAppNames}) {
          seen.add(hideAppNames);
          return Uint8List(0);
        },
      );

      await sender.peerAsks('Pixel 8');
      await pressKeys(tester, [_select]);
      expect(
        tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value,
        isTrue,
      );
      await sender.peerAsks('Pixel 8');

      expect(seen, [false, true]);
    });
  });

  testWidgets('a delivery is told to the caller', (tester) async {
    await underAndroid(() async {
      var delivered = 0;
      final sender = await _open(
        tester,
        write: ({required hideAppNames}) => Uint8List(0),
        onDelivered: () => delivered++,
      );
      expect(delivered, 0);

      sender.peerTook('Pixel 8');
      await pumpFrames(tester);

      expect(delivered, 1);
      expect(
        find.text(_t.deviceLink.sentTo(name: isolatedName('Pixel 8'))),
        findsOneWidget,
      );
    });
  });
}
