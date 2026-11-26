// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/sources/incoming_link.dart';
import 'package:glitch_vpn/features/home/application/qr_scan_flow.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/features/home/application/send_to_tv_flow.dart';
import 'package:glitch_vpn/features/home/presentation/qr_scan_view.dart';

import '../support/fake_qr_scanner.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// F20's «Scan QR code» sheet, the phone's one scanner, in the phone's four
// themes: AM8 the camera reading, AM32 a code that is none of the app's, AM33
// a TV's code connecting, AM27 and AM28 the failures in the camera's place,
// AM9 and AM19 no access to the camera and no camera, AM34 the scanner a form
// opened, a step deeper with ← (its camera off, as the frame draws it).

// Design golden: AM8 goldens/qr_scanner_am8_mobile
// Design golden: AM9 goldens/qr_scanner_am9_mobile
// Design golden: AM19 goldens/qr_scanner_am19_mobile
// Design golden: AM27 goldens/qr_scanner_am27_mobile
// Design golden: AM28 goldens/qr_scanner_am28_mobile
// Design golden: AM32 goldens/qr_scanner_am32_mobile
// Design golden: AM33 goldens/qr_scanner_am33_mobile
// Design golden: AM34 goldens/qr_scanner_am34_mobile
enum _Frame { am8, am32, am33, am27, am28, am9, am19, am34 }

const _toListener = 'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X';

void main() {
  setUpAll(loadAppFonts);

  for (final variant in allThemeVariants.entries) {
    for (final frame in _Frame.values) {
      testWidgets('${frame.name} ${variant.key}', (tester) async {
        final host = await pumpPanelHost(
          tester,
          mode: ShellMode.mobile,
          variant: variant.value,
        );
        final scanner = FakeQrScanner([
          switch (frame) {
            _Frame.am9 || _Frame.am34 => const ScannerDenied(canAskAgain: true),
            _Frame.am19 => const ScannerUnavailable(),
            _ => const ScannerReady(),
          },
        ]);

        final opening = Completer<Result<SendingLink, LinkFailure>>();
        final scanHost = QrScanHost();
        scanHost.read =
            (text) async =>
                text.startsWith('glitchvpn://')
                    ? incomingLinkFrom(text)
                    : scannedImportFrom(text);
        scanHost.open = (link, {required connectNow}) async {
          if (link is IncomingDeviceLink) await connectNow(link.invitation);
        };
        scanHost.newStep =
            (direction) => SendToTvFlow(
              open:
                  ({
                    required address,
                    required port,
                    required code,
                  }) => switch (frame) {
                    _Frame.am27 => Future.value(
                      const Err<SendingLink, LinkFailure>(LinkCodeExpired()),
                    ),
                    _Frame.am28 => Future.value(
                      const Err<SendingLink, LinkFailure>(LinkPeerNotReached()),
                    ),
                    _ => opening.future,
                  },
            );
        scanHost.handOver = (step) async {};

        final flow = QrScanFlow(scanner: scanner, host: scanHost);
        addTearDown(flow.dispose);
        await flow.start();

        switch (frame) {
          case _Frame.am32:
            scanner.scan('hello');
          case _Frame.am33 || _Frame.am27 || _Frame.am28:
            scanner.scan(_toListener);
          case _Frame.am8 || _Frame.am9 || _Frame.am19 || _Frame.am34:
            break;
        }
        await tester.pump();
        await tester.pump();

        unawaited(
          showGlitchPanel<void>(
            host.context,
            mode: ShellMode.mobile,
            rebuildOn: flow,
            builder:
                (context) => qrScanContent(
                  context,
                  flow,
                  onBack: frame == _Frame.am34 ? () {} : null,
                ),
          ),
        );
        // The connecting loader never settles, so the frames are bounded.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/qr_scanner_${frame.name}_mobile_${variant.key}.png',
          ),
        );
        // A sheet being left must not leave the link hanging.
        opening.complete(const Err(LinkPeerNotReached()));
      });
    }
  }
}
