// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';

import '../support/fake_link_opener.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_sending_link.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';
import '../support/scan_flow.dart';

// K38's Send to TV on the phone's sheet, from the camera: AM24 the camera with
// «Enter address and code», AM27 a code that expired after the scan and AM28 a
// TV that did not answer, in all four themes since the sheet reads differently
// on each light one.

enum _Frame { am24, am27, am28 }

/// The camera is the phone's: the desktop shells keep the form alone.
final _cameraShells = Map.fromEntries(
  goldenShells.entries.where((shell) => !shell.value.isDesktop),
);

const _qr = 'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X';

void main() {
  setUpAll(loadAppFonts);

  for (final shell in _cameraShells.entries) {
    for (final variant in allThemeVariants.entries) {
      for (final frame in _Frame.values) {
        testWidgets('${frame.name} ${shell.key} ${variant.key}', (
          tester,
        ) async {
          final scanner = FakeQrScanner([const ScannerReady()]);
          final host = await pumpPanelHost(
            tester,
            mode: shell.value,
            variant: variant.value,
          );
          final answer = switch (frame) {
            _Frame.am24 => Ok<SendingLink, LinkFailure>(FakeSendingLink()),
            _Frame.am27 => const Err<SendingLink, LinkFailure>(
              LinkCodeExpired(),
            ),
            _Frame.am28 => const Err<SendingLink, LinkFailure>(
              LinkPeerNotReached(),
            ),
          };
          final flow = stubFlow(
            scanner: scanner,
            openSender: FakeLinkOpener.sending(answer).opener,
          );
          unawaited(showAddConfigPanel(host.context, flow: flow));
          await tester.pumpAndSettle();
          flow.openSendToTv();
          await tester.pumpAndSettle();

          if (frame != _Frame.am24) {
            scanner.scan(_qr);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 500));
          }
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/send_to_tv_camera_${frame.name}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
