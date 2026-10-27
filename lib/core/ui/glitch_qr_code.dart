// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';

/// K29's QR code: [data]'s modules in `qr-ink` on `qr-paper` — dark on light in
/// every theme — inside a quiet zone of 20, radius 12 and a `border` ring.
/// Draws nothing for a payload too long for any code.
class GlitchQrCode extends StatelessWidget {
  const GlitchQrCode({required this.data, super.key});

  static const side = 240.0;
  static const quietZone = 20.0;

  final String data;

  static bool fits(String data) =>
      QrValidator.validate(
        data: data,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.L,
      ).status ==
      QrValidationStatus.valid;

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
        padding: EdgeInsets.all(quietZone * scale),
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
