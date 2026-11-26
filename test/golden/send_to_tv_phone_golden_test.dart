// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/application/qr_scan_flow.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';

import '../support/fake_link_opener.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_sending_link.dart';
import '../support/fixtures.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';
import '../support/scan_flow.dart';

// K38's Send to TV on the phone, in its four themes: AM24 the empty Address and
// Code with the focus in Address and the «Scan QR code» link, and AM31 the
// choice «To TV» for a TV that sent no name, with its host once under it.

// Design golden: AM24 goldens/send_to_tv_am24_mobile
// Design golden: AM31 goldens/send_to_tv_am31_mobile
enum _Frame { am24, am31 }

void main() {
  setUpAll(loadAppFonts);

  for (final variant in allThemeVariants.entries) {
    for (final frame in _Frame.values) {
      testWidgets('${frame.name} ${variant.key}', (tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final host = await pumpPanelHost(
          tester,
          mode: ShellMode.mobile,
          variant: variant.value,
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            configGroupsProvider.overrideWith(
              (ref) => Stream.value([
                ProviderWithServers(
                  provider: manualProvider,
                  servers: [savedServer(5, 'Home router')],
                ),
              ]),
            ),
          ],
        );
        final flow = stubFlow(
          scanner: FakeQrScanner([const ScannerReady()]),
          scanHost: QrScanHost(),
          openSender:
              FakeLinkOpener.sending(Ok(FakeSendingLink(peerName: ''))).opener,
        );
        unawaited(showAddConfigPanel(host.context, flow: flow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        flow.openSendToTv();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        // The focused border animates in over GlitchMotion.stateDuration.
        await tester.pump(const Duration(seconds: 1));

        if (frame == _Frame.am31) {
          final sendToTv = flow.sendToTv!;
          sendToTv.form.address.text = '192.168.1.24:41873';
          sendToTv.form.code.text = 'K7Q-M2X';
          await sendToTv.connect();
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          await tester.tap(find.text('Home router'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pump(const Duration(milliseconds: 500));
        }

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/send_to_tv_${frame.name}_mobile_${variant.key}.png',
          ),
        );
      });
    }
  }
}
