// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Where an SVG lands in the image [rasterizeSvg] cuts, in pixels.
class SvgRasterPlan {
  const SvgRasterPlan({
    required this.imageWidth,
    required this.imageHeight,
    required this.artwork,
    this.layers = const [],
  });

  final int imageWidth;
  final int imageHeight;

  /// The rectangle the artwork's whole viewBox is stretched over.
  final Rect artwork;

  /// Paints the artwork is drawn through, outermost first, each one a
  /// `saveLayer` over the whole image.
  final List<Paint> layers;
}

/// The one way an SVG becomes a [ui.Image]: loaded as a picture, placed by
/// [plan] from the artwork's own size, and recorded once. The caller owns the
/// image and disposes it.
Future<ui.Image> rasterizeSvg(
  String assetPath,
  SvgRasterPlan Function(Size artworkSize) plan,
) async {
  final picture = await vg.loadPicture(SvgAssetLoader(assetPath), null);
  try {
    final layout = plan(picture.size);
    final bounds = Rect.fromLTWH(
      0,
      0,
      layout.imageWidth.toDouble(),
      layout.imageHeight.toDouble(),
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, bounds);
    for (final layer in layout.layers) {
      canvas.saveLayer(bounds, layer);
    }
    canvas
      ..translate(layout.artwork.left, layout.artwork.top)
      ..scale(
        layout.artwork.width / picture.size.width,
        layout.artwork.height / picture.size.height,
      )
      ..drawPicture(picture.picture);
    for (final _ in layout.layers) {
      canvas.restore();
    }
    final recorded = recorder.endRecording();
    try {
      return await recorded.toImage(layout.imageWidth, layout.imageHeight);
    } finally {
      recorded.dispose();
    }
  } finally {
    picture.picture.dispose();
  }
}
