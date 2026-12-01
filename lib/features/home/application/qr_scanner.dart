// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:camera/camera.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/layout/shell_mode.dart';
import 'camera_qr_scanner.dart';

part 'qr_scanner.g.dart';

/// What opening the camera came to.
sealed class ScannerStart {
  const ScannerStart();
}

/// The camera runs and [QrScanner.cameraController] draws it.
final class ScannerReady extends ScannerStart {
  const ScannerReady();
}

/// The user has not allowed the camera. With [canAskAgain] the system dialog
/// can still be shown; without it only the system's settings can lift the
/// refusal.
final class ScannerDenied extends ScannerStart {
  const ScannerDenied({required this.canAskAgain});

  final bool canAskAgain;
}

/// There is no camera, or another app holds it.
final class ScannerUnavailable extends ScannerStart {
  const ScannerUnavailable();
}

/// A camera that reads QR codes: the seam the add stepper holds, so that tests
/// stand in for the device.
abstract interface class QrScanner {
  /// Opens the camera and hands each decoded text to [onCode] until [stop].
  Future<ScannerStart> start(void Function(String text) onCode);

  /// What the live feed is drawn from, once [start] answered [ScannerReady];
  /// null where nothing is drawn.
  CameraController? get cameraController;

  Future<void> stop();

  Future<void> openSettings();
}

/// Where a QR camera exists: a touch shell, the phone's and the tablet's.
extension CameraShell on ShellMode {
  bool get hasCamera => !isDesktopScope;
}

@Riverpod(keepAlive: true)
QrScanner qrScanner(Ref ref) {
  final scanner = CameraQrScanner();
  ref.onDispose(scanner.stop);
  return scanner;
}
