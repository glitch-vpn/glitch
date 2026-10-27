// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/home/application/camera_qr_scanner.dart';
import 'package:zxing2/qrcode.dart';

const _link =
    'vless://3f2c9a52-7d1e-4b6a-9c10-0a1b2c3d4e5f@a.example.com:443'
    '?security=reality&type=tcp#Made-up';

/// The luminance plane of a camera frame holding [text]'s QR code: [module]
/// pixels a module, a four-module quiet zone, [padding] spare bytes per row.
QrFrame _frame(
  String text, {
  int module = 5,
  int padding = 16,
  bool inverted = false,
}) {
  final matrix = Encoder.encode(text, ErrorCorrectionLevel.m).matrix!;
  const quiet = 4;
  final modules = matrix.width + 2 * quiet;
  final side = modules * module;
  final stride = side + padding;
  final plane = Uint8List(stride * side);
  for (var y = 0; y < side; y++) {
    for (var x = 0; x < side; x++) {
      final mx = x ~/ module - quiet;
      final my = y ~/ module - quiet;
      final dark =
          mx >= 0 &&
          my >= 0 &&
          mx < matrix.width &&
          my < matrix.height &&
          matrix.get(mx, my) == 1;
      plane[y * stride + x] = dark != inverted ? 0 : 255;
    }
  }
  return QrFrame(plane, side, side, stride);
}

void main() {
  test('reads the link out of a frame, row stride and all', () {
    expect(decodeQrFrame(_frame(_link)), _link);
  });

  test('reads a code drawn light on dark', () {
    expect(decodeQrFrame(_frame(_link, inverted: true)), _link);
  });

  test('a frame without a code reads as nothing', () {
    final blank = QrFrame(
      Uint8List(64 * 64)..fillRange(0, 64 * 64, 128),
      64,
      64,
      64,
    );

    expect(decodeQrFrame(blank), isNull);
  });
}
