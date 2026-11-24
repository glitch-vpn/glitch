// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import 'qr_scanner.dart';

/// What a QR camera in front of a field shows: it is starting, it reads, the
/// user has not allowed it, or there is none to use.
enum QrCameraState { starting, reading, denied, unavailable }

/// F20's camera as a flow holds it: one opening at a time, closed when the
/// field comes back, and listening only while it reads.
class QrCamera extends ChangeNotifier {
  QrCamera(this._scanner);

  final QrScanner _scanner;

  QrCameraState? _state;
  void Function(String text)? _onCode;
  Future<void>? _opening;
  bool _canAskAgain = true;
  bool _disposed = false;

  /// Null while the camera is closed.
  QrCameraState? get state => _state;

  /// What the live feed under [QrCameraState.reading] is drawn from.
  CameraController? get cameraController => _scanner.cameraController;

  /// Opens the camera and hands each text it reads to [onCode]; a denied one
  /// keeps its state while access is asked again. A call while the camera is
  /// still opening joins that opening.
  Future<void> start(void Function(String text) onCode) =>
      _opening ??= _open(onCode).whenComplete(() => _opening = null);

  Future<void> _open(void Function(String text) onCode) async {
    if (_disposed) return;
    _onCode = onCode;
    if (_state != QrCameraState.denied) {
      _state = QrCameraState.starting;
      notifyListeners();
    }

    final started = await _scanner.start(_onText);
    if (_disposed || _state == null) {
      await _scanner.stop();
      return;
    }
    switch (started) {
      case ScannerReady():
        _state = QrCameraState.reading;
      case ScannerDenied(:final canAskAgain):
        _canAskAgain = canAskAgain;
        _state = QrCameraState.denied;
      case ScannerUnavailable():
        _state = QrCameraState.unavailable;
    }
    notifyListeners();
  }

  /// «Allow access»: asks again, or opens the system's settings once the
  /// system has stopped asking.
  Future<void> allow() async {
    final onCode = _onCode;
    if (_state != QrCameraState.denied || onCode == null) return;
    if (_canAskAgain) return start(onCode);
    await _scanner.openSettings();
  }

  /// Coming back from the system's settings, where access may have been
  /// given: a denied camera tries again.
  Future<void> retryDenied() async {
    final onCode = _onCode;
    if (_state != QrCameraState.denied || onCode == null) return;
    await start(onCode);
  }

  void close() {
    if (_state == null) return;
    _state = null;
    unawaited(_scanner.stop());
    notifyListeners();
  }

  void _onText(String text) {
    if (_disposed || _state != QrCameraState.reading) return;
    _onCode?.call(text);
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_scanner.stop());
    super.dispose();
  }
}
