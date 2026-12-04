// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';

/// K29's QR code of [data], dark on light in every theme. Draws nothing for a
/// payload too long for any code.
class GlitchQrCode extends StatelessWidget {
  const GlitchQrCode({required this.data, this.side = defaultSide, super.key});

  static const defaultSide = 240.0;

  /// The code's side on a television's screen (K34, K48).
  static const televisionSide = 200.0;
  static const quietZone = 20.0;

  final String data;

  /// The drawn side in design pixels, the quiet zone in the same proportion.
  final double side;

  /// Whether [data] is short enough for a code. `QrValidator` answers valid
  /// for any length: the package builds the bit buffer when the image is made,
  /// so the image is the only honest test.
  static bool fits(String data) {
    try {
      QrImage(
        QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.L),
      );
      return true;
    } on InputTooLongException {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundCard);
    if (!fits(data)) return const SizedBox.shrink();

    return ExcludeSemantics(
      child: Container(
        width: side * scale,
        height: side * scale,
        padding: EdgeInsets.all(quietZone * side / defaultSide * scale),
        decoration: BoxDecoration(color: colors.qrPaper, borderRadius: radius),
        foregroundDecoration: surfaceRing(colors.border, radius, scale),
        child: QrImageView(
          data: data,
          padding: EdgeInsets.zero,
          backgroundColor: colors.qrPaper,
          eyeStyle: QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: colors.qrInk,
          ),
          dataModuleStyle: QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: colors.qrInk,
          ),
        ),
      ),
    );
  }
}
