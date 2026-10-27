// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zxing2/qrcode.dart';

import 'qr_scanner.dart';

/// The phone's camera read by ZXing's pure-Dart port: `camera` hands over the
/// luminance of each frame and nothing leaves the device.
class CameraQrScanner implements QrScanner {
  /// A frame is decoded at most this often; the decoder runs off the UI isolate
  /// and a frame that arrives meanwhile is dropped.
  static const frameInterval = Duration(milliseconds: 150);

  // The same name is `CAMERA_CHANNEL` in `MainActivity.kt`.
  static const _settings = MethodChannel('app.glitch.vpn/camera');

  CameraController? _controller;
  bool _decoding = false;
  DateTime _lastFrame = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  Future<ScannerStart> start(void Function(String text) onCode) async {
    await stop();

    final List<CameraDescription> cameras;
    try {
      cameras = await availableCameras();
    } on Object {
      return const ScannerUnavailable();
    }
    if (cameras.isEmpty) return const ScannerUnavailable();

    final camera = cameras.firstWhere(
      (candidate) => candidate.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    final controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    try {
      await controller.initialize();
    } on CameraException catch (error) {
      await controller.dispose();
      return switch (error.code) {
        'CameraAccessDenied' => ScannerDenied(
          canAskAgain: await _canAskAgain(),
        ),
        'CameraAccessDeniedWithoutPrompt' ||
        'CameraAccessRestricted' => const ScannerDenied(canAskAgain: false),
        _ => const ScannerUnavailable(),
      };
    } on Object {
      await controller.dispose();
      return const ScannerUnavailable();
    }

    _controller = controller;
    try {
      await controller.startImageStream((image) => _onFrame(image, onCode));
    } on Object {
      await stop();
      return const ScannerUnavailable();
    }
    return const ScannerReady();
  }

  @override
  Widget get preview {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: AspectRatio(
        aspectRatio: 1 / controller.value.aspectRatio,
        child: CameraPreview(controller),
      ),
    );
  }

  @override
  Future<void> stop() async {
    final controller = _controller;
    _controller = null;
    if (controller == null) return;
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } on Object {
      // The camera is being released either way.
    }
    await controller.dispose();
  }

  @override
  Future<void> openSettings() => _settings.invokeMethod<void>('openSettings');

  /// Whether the system would still show its dialog: after a refusal it stops
  /// doing so, and only the settings page can lift it.
  Future<bool> _canAskAgain() async {
    try {
      return await _settings.invokeMethod<bool>('canAskAgain') ?? false;
    } on Object {
      return false;
    }
  }

  void _onFrame(CameraImage image, void Function(String text) onCode) {
    final now = DateTime.now();
    if (_decoding || now.difference(_lastFrame) < frameInterval) return;
    _lastFrame = now;
    _decoding = true;

    final plane = image.planes.first;
    final frame = QrFrame(
      plane.bytes,
      image.width,
      image.height,
      plane.bytesPerRow,
    );
    unawaited(
      _decodeOffThread(frame)
          .then((text) {
            if (text != null && _controller != null) onCode(text);
          })
          .whenComplete(() => _decoding = false),
    );
  }
}

/// Decodes on a worker isolate; a top-level function, so that the isolate's
/// closure holds the frame and not the scanner's camera and futures.
Future<String?> _decodeOffThread(QrFrame frame) =>
    Isolate.run(() => decodeQrFrame(frame));

/// One camera frame's luminance plane.
class QrFrame {
  const QrFrame(this.luminance, this.width, this.height, this.rowStride);

  final Uint8List luminance;
  final int width;
  final int height;
  final int rowStride;
}

String? decodeQrFrame(QrFrame frame) {
  final source = _LuminancePlane(
    frame.luminance,
    frame.width,
    frame.height,
    frame.rowStride,
  );
  final reader = QRCodeReader();
  final hints = DecodeHints()..put(DecodeHintType.tryHarder);
  for (final candidate in [source, InvertedLuminanceSource(source)]) {
    try {
      final bitmap = BinaryBitmap(HybridBinarizer(candidate));
      return reader.decode(bitmap, hints: hints).text;
    } on ReaderException {
      continue;
    }
  }
  return null;
}

/// Reads a luminance plane of 8-bit samples laid out with a row stride.
class _LuminancePlane extends LuminanceSource {
  _LuminancePlane(this._samples, int width, int height, this._rowStride)
    : super(width, height);

  final Uint8List _samples;
  final int _rowStride;

  @override
  Int8List getRow(int y, Int8List? row) {
    final out = (row == null || row.length < width) ? Int8List(width) : row;
    final start = y * _rowStride;
    out.setRange(
      0,
      width,
      Int8List.sublistView(_samples, start, start + width),
    );
    return out;
  }

  @override
  Int8List getMatrix() {
    final out = Int8List(width * height);
    for (var y = 0; y < height; y++) {
      out.setRange(
        y * width,
        (y + 1) * width,
        Int8List.sublistView(_samples, y * _rowStride, y * _rowStride + width),
      );
    }
    return out;
  }
}
