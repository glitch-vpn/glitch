// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/qr_camera.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_qr_scanner.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/scan_flow.dart';

final _labels = AppLocale.en.translations.addConfig;
final _accessibility = AppLocale.en.translations.accessibility;

Future<(AddConfigFlow, FakeQrScanner)> _open(
  WidgetTester tester,
  List<ScannerStart> starts,
) async {
  final scanner = FakeQrScanner(starts);
  final flow = stubFlow(scanner: scanner);
  await pumpPanelHost(tester);
  final host = tester.element(find.byKey(const Key('panel-host-body')));
  unawaited(showAddConfigPanel(host, flow: flow));
  await tester.pumpAndSettle();
  await flow.startScanning();
  await tester.pumpAndSettle();
  return (flow, scanner);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the camera replaces the field and offers Enter manually', (
    tester,
  ) async {
    await _open(tester, [const ScannerReady()]);

    expect(find.byType(GlitchField), findsNothing);
    expect(find.text(_labels.enterManually), findsOneWidget);
    expect(find.byTooltip(_accessibility.paste), findsNothing);
    expect(find.text(_labels.submit), findsNothing);
  });

  testWidgets('Enter manually brings the field back', (tester) async {
    await _open(tester, [const ScannerReady()]);

    await tester.tap(find.text(_labels.enterManually));
    await tester.pumpAndSettle();

    expect(find.byType(GlitchField), findsOneWidget);
    expect(find.text(_labels.submit), findsOneWidget);
  });

  testWidgets('a refused camera says so and Allow access asks again', (
    tester,
  ) async {
    final (flow, scanner) = await _open(tester, [
      const ScannerDenied(canAskAgain: true),
      const ScannerReady(),
    ]);
    expect(find.text(_labels.camera.off), findsOneWidget);

    await tester.tap(find.text(_labels.camera.allow));
    await tester.pumpAndSettle();

    expect(scanner.startCount, 2);
    expect(flow.camera?.state, QrCameraState.reading);
    expect(find.text(_labels.camera.off), findsNothing);
  });

  testWidgets('a camera refused for good sends Allow access to the settings', (
    tester,
  ) async {
    final (_, scanner) = await _open(tester, [
      const ScannerDenied(canAskAgain: false),
    ]);

    await tester.tap(find.text(_labels.camera.allow));
    await tester.pumpAndSettle();

    expect(scanner.settingsOpened, 1);
  });

  testWidgets(
    'no camera says so, with no Allow access and Enter manually kept',
    (tester) async {
      await _open(tester, [const ScannerUnavailable()]);

      expect(find.text(_labels.camera.unavailable), findsOneWidget);
      expect(find.text(_labels.camera.allow), findsNothing);
      expect(find.text(_labels.enterManually), findsOneWidget);
    },
  );

  testWidgets('a code read goes through the field and Add is offered', (
    tester,
  ) async {
    final (_, scanner) = await _open(tester, [const ScannerReady()]);

    scanner.scan('vless://uuid@a.example.com:443#A');
    await tester.pumpAndSettle();

    expect(find.byType(GlitchField), findsOneWidget);
    expect(find.text(_labels.submit), findsOneWidget);
  });
}
