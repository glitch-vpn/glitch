// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// In-flight SVG rasters. A test awaits them inside `runAsync`, which is the
/// only place a widget test runs real async work; a release build never
/// records one, so this stays empty.
@visibleForTesting
final Set<Future<void>> pendingRasterLoads = <Future<void>>{};

/// How many registered rasters have finished. A release build leaves this at
/// zero. A load can finish in a pump's trailing microtasks, after that pump
/// has already drawn the vector, so the harness compares this with the value
/// it saw before the pump and paints one more frame.
@visibleForTesting
int finishedRasterLoads = 0;

void recordRasterLoad(Future<void> load) {
  if (!kDebugMode) return;
  pendingRasterLoads.add(load);
  unawaited(
    load.whenComplete(() {
      pendingRasterLoads.remove(load);
      finishedRasterLoads++;
    }),
  );
}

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
