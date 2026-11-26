// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/receive_from_tv/receive_from_tv_panel.dart';
import 'package:glitch_vpn/app/receive_from_tv/receiving_link_opener.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/net/device_link/link_envelope.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/diagnostics_run.dart';
import '../support/fake_link_opener.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_receiving_link.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// K38's Receive from TV: DS6 to DS8 on the simple drawer, DP4 on the advanced
// one and DM6 to DM9 on the phone's sheet, in all four themes, since the sheet
// and the drawer read differently on each light one. DM6 is the phone's empty
// fields with the focus in Address and the «Scan QR code» link; the frames after
// it reach their step through the fields; DM11 is the wait for a TV that sent no
// name. DS6 holds the focus on Code, as it
// draws it.

enum _Frame { form, receiving, nameless, report, logs, connections }

const _frames = {
  ShellMode.desktopSimple: {
    // Design golden: DS6 goldens/receive_from_tv_ds6_simple
    'DS6': _Frame.form,
    // Design golden: DS7 goldens/receive_from_tv_ds7_simple
    'DS7': _Frame.report,
    // Design golden: DS8 goldens/receive_from_tv_ds8_simple
    'DS8': _Frame.connections,
  },
  // Design golden: DP4 goldens/receive_from_tv_dp4_advanced
  ShellMode.desktopAdvanced: {'DP4': _Frame.logs},
  ShellMode.mobile: {
    // Design golden: DM6 goldens/receive_from_tv_dm6_mobile
    'DM6': _Frame.form,
    // Design golden: DM7 goldens/receive_from_tv_dm7_mobile
    'DM7': _Frame.receiving,
    // Design golden: DM8 goldens/receive_from_tv_dm8_mobile
    'DM8': _Frame.report,
    // Design golden: DM9 goldens/receive_from_tv_dm9_mobile
    'DM9': _Frame.logs,
    // Design golden: DM11 goldens/receive_from_tv_dm11_mobile
    'DM11': _Frame.nameless,
  },
};

const _logs =
    '2026-11-13T09:30:05.000Z info core: started\n'
    '2026-11-13T09:30:06.000Z warn xray: dial timed out\n'
    '2026-11-13T09:30:07.000Z error xray: handshake failed';
const _connections =
    '2026-11-13T09:30:05.000Z opened mihomo tcp <host>:443 (tun) -> '
    '<server> [Proxy]\n'
    '2026-11-13T09:30:06.000Z opened mihomo udp <host>:53 (tun) -> direct '
    '[Direct]';

FakeReceivingLink _link(_Frame frame) => switch (frame) {
  _Frame.form || _Frame.receiving => FakeReceivingLink(),
  _Frame.nameless => FakeReceivingLink(peerName: ''),
  _Frame.report => FakeReceivingLink.of(
    LinkDocumentKind.report,
    sampleReport(sampleMixedRun()).bytes,
  ),
  _Frame.logs => FakeReceivingLink.text(LinkDocumentKind.logs, _logs),
  _Frame.connections => FakeReceivingLink.text(
    LinkDocumentKind.connections,
    _connections,
  ),
};

void main() {
  setUpAll(loadAppFonts);

  for (final variant in allThemeVariants.entries) {
    for (final shell in _frames.entries) {
      final shellName =
          goldenShells.entries
              .singleWhere((entry) => entry.value == shell.key)
              .key;
      for (final MapEntry(key: id, value: frame) in shell.value.entries) {
        testWidgets('$id ${frame.name} $shellName ${variant.key}', (
          tester,
        ) async {
          final name = '${id.toLowerCase()}_${shellName}_${variant.key}';
          final opener = FakeLinkOpener.receiving(Ok(_link(frame)));
          final scanner = FakeQrScanner([const ScannerReady()]);
          final host = await pumpPanelHost(
            tester,
            mode: shell.key,
            variant: variant.value,
            overrides: [
              receivingLinkOpenerProvider.overrideWithValue(opener.opener),
              reportFilesProvider.overrideWithValue(FakeReportFiles()),
              qrScannerProvider.overrideWithValue(scanner),
            ],
          );
          unawaited(showReceiveFromTv(host.context));
          await tester.pumpAndSettle();

          if (frame == _Frame.form && shell.key.hasCamera) {
            await tester.pump(const Duration(milliseconds: 500));
            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile('goldens/receive_from_tv_$name.png'),
            );
            return;
          }

          await tester.enterText(
            find.byType(TextField).at(0),
            '192.168.1.24:41873',
          );
          await tester.enterText(find.byType(TextField).at(1), 'K7Q-M2X');
          await tester.pump();
          if (frame == _Frame.form) {
            // Typing the code last leaves it focused, as DS6 draws it.
            final fields = tester.widgetList<TextField>(find.byType(TextField));
            expect(fields.map((field) => field.focusNode?.hasFocus), [
              false,
              true,
            ]);
          } else {
            await tester.tap(
              find.text(AppLocale.en.translations.deviceLink.connect),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
          }
          if (frame != _Frame.form &&
              frame != _Frame.receiving &&
              frame != _Frame.nameless) {
            // The payload is read on a worker isolate.
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 400)),
            );
            await tester.pumpAndSettle();
          }

          if (frame != _Frame.form) {
            FocusManager.instance.primaryFocus?.unfocus();
          }
          await tester.pump(const Duration(milliseconds: 500));
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/receive_from_tv_$name.png'),
          );
        });
      }
    }
  }
}
