// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';

/// K29's QR code of [data], dark on light in every theme. Draws nothing for a
/// payload too long for any code.
class GlitchQrCode extends StatefulWidget {
  const GlitchQrCode({required this.data, this.side = defaultSide, super.key});

  static const defaultSide = 240.0;

  /// The code's side on a television's screen (K34, K48).
  static const televisionSide = 200.0;
  static const quietZone = 20.0;

  /// Version 40 at error correction level L holds this many bytes in byte mode.
  static const largestPayloadBytes = 2953;

  final String data;

  /// The drawn side in design pixels, the quiet zone in the same proportion.
  final double side;

  /// Whether [data] is short enough for a code.
  static bool fits(String data) {
    if (data.length > largestPayloadBytes) return false;
    // A UTF-16 code unit is at most three UTF-8 bytes: only text that might
    // cross the limit in bytes is encoded to be counted.
    return data.length * 3 <= largestPayloadBytes ||
        utf8.encode(data).length <= largestPayloadBytes;
  }

  @override
  State<GlitchQrCode> createState() => _GlitchQrCodeState();
}

class _GlitchQrCodeState extends State<GlitchQrCode> {
  QrCode? _qr;
  Widget? _view;
  Color? _paper;
  Color? _ink;

  @override
  void initState() {
    super.initState();
    _encode(widget.data);
  }

  @override
  void didUpdateWidget(GlitchQrCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _encode(widget.data);
  }

  void _encode(String data) {
    _view = null;
    if (!GlitchQrCode.fits(data)) {
      _qr = null;
      return;
    }
    _qr = QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.L);
  }

  @override
  Widget build(BuildContext context) {
    final qr = _qr;
    if (qr == null) return const SizedBox.shrink();

    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundCard);

    if (_view == null || _paper != colors.qrPaper || _ink != colors.qrInk) {
      _paper = colors.qrPaper;
      _ink = colors.qrInk;
      _view = QrImageView.withQr(
        qr: qr,
        padding: EdgeInsets.zero,
        backgroundColor: colors.qrPaper,
        eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: colors.qrInk),
        dataModuleStyle: QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: colors.qrInk,
        ),
      );
    }

    return ExcludeSemantics(
      child: Container(
        width: widget.side * scale,
        height: widget.side * scale,
        padding: EdgeInsets.all(
          GlitchQrCode.quietZone *
              widget.side /
              GlitchQrCode.defaultSide *
              scale,
        ),
        decoration: BoxDecoration(color: colors.qrPaper, borderRadius: radius),
        foregroundDecoration: surfaceRing(colors.border, radius, scale),
        child: _view,
      ),
    );
  }
}
