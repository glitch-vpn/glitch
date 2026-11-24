// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/home/application/qr_camera.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';

import '../../support/fake_qr_scanner.dart';

/// A scanner whose opening waits for the test, as the system's permission
/// dialog does.
class _PendingQrScanner extends FakeQrScanner {
  _PendingQrScanner() : super([const ScannerReady()]);

  final answers = <Completer<ScannerStart>>[];

  @override
  Future<ScannerStart> start(void Function(String text) onCode) {
    startCount++;
    final answer = Completer<ScannerStart>();
    answers.add(answer);
    return answer.future;
  }
}

void main() {
  test('a start while the camera is opening joins that opening', () async {
    final scanner = _PendingQrScanner();
    final camera = QrCamera(scanner);
    addTearDown(camera.dispose);

    final first = camera.start((_) {});
    final second = camera.start((_) {});
    expect(scanner.startCount, 1);

    scanner.answers.single.complete(const ScannerReady());
    await Future.wait([first, second]);

    expect(camera.state, QrCameraState.reading);
    expect(scanner.startCount, 1);
    expect(scanner.stopCount, 0);
  });

  test('a camera opens again once the last opening has answered', () async {
    final scanner = FakeQrScanner([const ScannerReady()]);
    final camera = QrCamera(scanner);
    addTearDown(camera.dispose);

    await camera.start((_) {});
    await camera.start((_) {});

    expect(scanner.startCount, 2);
  });

  test(
    'a denied camera that is allowed during the resume opens once',
    () async {
      final scanner = FakeQrScanner([
        const ScannerDenied(canAskAgain: true),
        const ScannerReady(),
      ]);
      final camera = QrCamera(scanner);
      addTearDown(camera.dispose);
      await camera.start((_) {});

      final allowing = camera.allow();
      final resuming = camera.retryDenied();
      await Future.wait([allowing, resuming]);

      expect(scanner.startCount, 2);
      expect(camera.state, QrCameraState.reading);
    },
  );

  test('a text is handed on only while the camera reads', () async {
    final scanner = FakeQrScanner([const ScannerReady()]);
    final camera = QrCamera(scanner);
    addTearDown(camera.dispose);
    final texts = <String>[];
    await camera.start(texts.add);

    scanner.scan('one');
    camera.close();
    scanner.scan('two');

    expect(texts, ['one']);
  });

  test('closing during the opening stops the camera that answers', () async {
    final scanner = _PendingQrScanner();
    final camera = QrCamera(scanner);
    addTearDown(camera.dispose);

    final opening = camera.start((_) {});
    camera.close();
    scanner.answers.single.complete(const ScannerReady());
    await opening;

    expect(camera.state, isNull);
    expect(scanner.stopCount, greaterThan(0));
  });

  test('disposing stops the camera', () {
    final scanner = FakeQrScanner([const ScannerReady()]);
    QrCamera(scanner).dispose();

    expect(scanner.stopCount, 1);
  });
}
