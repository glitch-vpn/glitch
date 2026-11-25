// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button_loader.dart';
import 'package:glitch_vpn/core/ui/glitch_qr_code.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/core/ui/sending_listener_opener.dart';
import 'package:glitch_vpn/core/ui/tv_link_send.dart';
import 'package:glitch_vpn/core/utils/isolated_name.dart';
import 'package:glitch_vpn/data/net/device_link/link_envelope.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_sending_listener.dart';
import '../../support/pump_screen.dart';
import '../../support/semantics_expectations.dart';
import '../../support/tv_harness.dart';

// What the television's sending screen writes, counted at the writer itself:
// nothing before a proven peer asks, and one write for each peer that does.

final _t = AppLocale.en.translations;

const _select = LogicalKeyboardKey.select;

Future<FakeSendingListener> _open(
  WidgetTester tester, {
  required LinkBodyWriter write,
  bool offersHideAppNames = false,
  VoidCallback? onDelivered,
  LinkFailure? failToOpen,
}) async {
  final sender = FakeSendingListener()..failToOpen = failToOpen;
  await pumpScreen(
    tester,
    Builder(
      builder:
          (context) => Scaffold(
            body: TextButton(
              onPressed:
                  () => pushTvLinkSend(
                    context,
                    kind: LinkDocumentKind.logs,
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
      sender.latest.peerArrives(null);
      await pumpFrames(tester);
      expect(focusedSpot(), isNot(tvScreenBackLabel));
      await pressKeys(tester, [_select]);
      expect(
        tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value,
        isTrue,
      );
      await sender.peerAsks('Pixel 8');

      expect(seen, [false, true]);
    });
  });

  testWidgets(
    'Hide app names is dimmed, out of reach and unread while a peer is '
    'served, and live again once it leaves',
    (tester) async {
      await underAndroid(() async {
        final semantics = tester.ensureSemantics();
        final sender = await _open(
          tester,
          offersHideAppNames: true,
          write: ({required hideAppNames}) => Uint8List(0),
        );
        final toggle = find.byType(GlitchRowToggle);
        bool hidden() => tester.widget<GlitchRowToggle>(toggle).value;
        bool dimmed() =>
            find
                .ancestor(
                  of: toggle,
                  matching: find.byWidgetPredicate(
                    // 0.4 is what the screen dims a spent code to.
                    (widget) => widget is Opacity && widget.opacity == 0.4,
                  ),
                )
                .evaluate()
                .isNotEmpty;
        expect(dimmed(), isFalse);
        final ringBefore = focusedSpot();
        expect(ringBefore, isNot(tvScreenBackLabel));
        bool read() => semanticsRead(tester, _t.shareSheet.hideAppNames);
        expect(read(), isTrue);

        await sender.peerAsks('Pixel 8');
        await pumpFrames(tester);

        expect(dimmed(), isTrue);
        expect(focusedSpot(), tvScreenBackLabel);
        expect(read(), isFalse);
        await tester.tap(toggle, warnIfMissed: false);
        await pumpFrames(tester);
        expect(hidden(), isFalse, reason: 'this transfer is already written');

        sender.latest.peerArrives(null);
        await pumpFrames(tester);

        expect(dimmed(), isFalse);
        expect(focusedSpot(), ringBefore, reason: 'the ring comes back');
        await pressKeys(tester, [_select]);
        expect(hidden(), isTrue);
        expect(read(), isTrue);
        semantics.dispose();
      });
    },
  );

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

  testWidgets('a TV that cannot listen says it has no network', (tester) async {
    await underAndroid(() async {
      await _open(
        tester,
        write: ({required hideAppNames}) => Uint8List(0),
        failToOpen: const LinkCannotListen(),
      );

      expect(find.text(_t.deviceLink.noNetwork), findsOneWidget);
      expect(find.text(_t.deviceLink.noNetworkHint), findsOneWidget);
      expect(find.text(_t.deviceLink.closed), findsNothing);
      expect(find.byType(GlitchQrCode), findsNothing);
      expect(focusedSpot(), 'tv link new code');
    });
  });

  testWidgets('a proven peer is told on a card in the place of the QR', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _open(
        tester,
        write: ({required hideAppNames}) => Uint8List(0),
      );

      await sender.peerAsks('Pixel 8');
      await pumpFrames(tester);

      expect(
        find.text(_t.deviceLink.sendingTo(name: isolatedName('Pixel 8'))),
        findsOneWidget,
      );
      expect(find.byType(GlitchQrCode), findsNothing);
      expect(find.byType(GlitchButtonLoader), findsOneWidget);

      sender.latest.peerArrives(null);
      await pumpFrames(tester);
      expect(find.byType(GlitchQrCode), findsOneWidget);
    });
  });

  testWidgets('a peer that sent no name is told as another device', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _open(
        tester,
        write: ({required hideAppNames}) => Uint8List(0),
      );

      await sender.peerAsks('');
      await pumpFrames(tester);

      expect(find.text(_t.deviceLink.sendingToAnotherDevice), findsOneWidget);
      expect(find.byType(GlitchQrCode), findsNothing);
    });
  });
}
