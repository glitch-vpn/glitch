// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/qr_camera.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';

import '../../support/fake_qr_scanner.dart';
import '../../support/scan_flow.dart';

const _serverLink = 'vless://uuid@a.example.com:443#A';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a camera that starts is reading', () async {
    final flow = stubFlow(scanner: FakeQrScanner([const ScannerReady()]));
    addTearDown(flow.dispose);

    final starting = flow.startScanning();
    expect(flow.camera?.state, QrCameraState.starting);
    await starting;

    expect(flow.camera?.state, QrCameraState.reading);
  });

  test(
    'a decoded link reaches the field as a paste, and the field returns',
    () async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final flow = stubFlow(scanner: scanner);
      addTearDown(flow.dispose);
      await flow.startScanning();

      scanner.scan('  $_serverLink \n');
      await Future<void>.delayed(Duration.zero);

      expect(flow.camera?.state, isNull);
      expect(flow.input.text, _serverLink);
      expect(flow.step, AddConfigStep.rawConfig);
      expect(scanner.stopCount, greaterThan(0));
    },
  );

  test(
    'a code arriving after the user went back to the field is dropped',
    () async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final flow = stubFlow(scanner: scanner);
      addTearDown(flow.dispose);
      await flow.startScanning();
      flow.enterManually();

      scanner.scan(_serverLink);

      expect(flow.input.text, isEmpty);
    },
  );

  test('a subscription address read from a code is the pasted step', () async {
    final scanner = FakeQrScanner([const ScannerReady()]);
    final flow = stubFlow(scanner: scanner);
    addTearDown(flow.dispose);
    await flow.startScanning();

    scanner.scan('https://spellbox.io/sub/8f3ac91e2b7d');
    await Future<void>.delayed(Duration.zero);

    expect(flow.step, AddConfigStep.subscription);
  });

  test('a refused camera that can be asked again asks again', () async {
    final scanner = FakeQrScanner([
      const ScannerDenied(canAskAgain: true),
      const ScannerReady(),
    ]);
    final flow = stubFlow(scanner: scanner);
    addTearDown(flow.dispose);
    await flow.startScanning();
    expect(flow.camera?.state, QrCameraState.denied);

    await flow.camera!.allow();

    expect(scanner.startCount, 2);
    expect(scanner.settingsOpened, 0);
    expect(flow.camera?.state, QrCameraState.reading);
  });

  test(
    'a camera refused for good opens the settings, not the dialog',
    () async {
      final scanner = FakeQrScanner([const ScannerDenied(canAskAgain: false)]);
      final flow = stubFlow(scanner: scanner);
      addTearDown(flow.dispose);
      await flow.startScanning();

      await flow.camera!.allow();

      expect(scanner.startCount, 1);
      expect(scanner.settingsOpened, 1);
      expect(flow.camera?.state, QrCameraState.denied);
    },
  );

  test(
    'no camera, or one another app holds, is unavailable and cannot be asked',
    () async {
      final scanner = FakeQrScanner([const ScannerUnavailable()]);
      final flow = stubFlow(scanner: scanner);
      addTearDown(flow.dispose);

      await flow.startScanning();
      await flow.camera!.allow();

      expect(flow.camera?.state, QrCameraState.unavailable);
      expect(scanner.startCount, 1);
      expect(scanner.settingsOpened, 0);
    },
  );

  test('Enter manually stops the camera and shows the field', () async {
    final scanner = FakeQrScanner([const ScannerReady()]);
    final flow = stubFlow(scanner: scanner);
    addTearDown(flow.dispose);
    await flow.startScanning();

    flow.enterManually();

    expect(flow.camera?.state, isNull);
    expect(scanner.stopCount, 1);
  });

  test(
    'Paste while scanning takes the clipboard and shows the field',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') {
          return <String, Object?>{'text': _serverLink};
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final flow = stubFlow(scanner: FakeQrScanner([const ScannerReady()]));
      addTearDown(flow.dispose);
      await flow.startScanning();

      await flow.paste();

      expect(flow.camera?.state, isNull);
      expect(flow.input.text, _serverLink);
    },
  );

  test('a flow without a scanner never scans', () async {
    final flow = stubFlow();
    addTearDown(flow.dispose);

    await flow.startScanning();

    expect(flow.camera?.state, isNull);
  });

  test('closing the flow releases the camera', () async {
    final scanner = FakeQrScanner([const ScannerReady()]);
    final flow = stubFlow(scanner: scanner);
    await flow.startScanning();

    flow.dispose();

    expect(scanner.stopCount, 1);
  });
}
