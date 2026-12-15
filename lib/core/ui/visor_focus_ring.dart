// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'svg_raster.dart';

/// F4's focus: the F1 ring in the visor's own shape, not a box round the dog.
/// It is the band between the visor's silhouette (frame and lens) grown by
/// [clear] and grown by [clear] + [thickness], so it stands [clear] off the
/// outside of the frame's hairline wherever the visor curves.
///
/// The ring stands in a halo of [haloColor], as Windows draws its focus: the
/// gap inside the ring and a band [halo] wide outside it are painted over
/// whatever lies under the visor, so the ring keeps both its edges on art that
/// is the ring's own colour. The halo stops at the visor's silhouette grown by
/// [hairline], which the frame's hairline keeps.
///
/// Like `BakedSvg`, the band is cut into an image once per size, since a
/// dilated vector would be tessellated again on every frame the mascot's
/// animation redraws; until the image exists nothing is drawn.
class VisorFocusRing extends StatefulWidget {
  const VisorFocusRing({
    required this.frameAsset,
    required this.lensAsset,
    required this.color,
    required this.clear,
    required this.thickness,
    required this.haloColor,
    required this.hairline,
    required this.halo,
    super.key,
  });

  /// F4's `halo`: logical pixels of the band outside the ring, before the
  /// stage's scale, which the caller applies as it does to every length here.
  static const defaultHalo = 2.0;

  final String frameAsset;
  final String lensAsset;
  final Color color;

  /// Logical pixels between the visor's silhouette and the ring.
  final double clear;

  /// Logical pixels of the ring's own width.
  final double thickness;

  /// The fill of the gap inside the ring and of the band outside it.
  final Color haloColor;

  /// Logical pixels the hairline stands outside the frame; the halo leaves it
  /// uncovered.
  final double hairline;

  /// Logical pixels of the band outside the ring.
  final double halo;

  @override
  State<VisorFocusRing> createState() => _VisorFocusRingState();
}

class _VisorFocusRingState extends State<VisorFocusRing> {
  ui.Image? _image;
  Object? _requested;
  Object? _imageFor;
  int _generation = 0;

  @override
  void dispose() {
    _generation++;
    _disposeNextFrame(_image);
    _image = null;
    super.dispose();
  }

  void _bakeFor(Size size, double devicePixelRatio) {
    final request = (
      widget.frameAsset,
      widget.lensAsset,
      widget.color,
      widget.clear,
      widget.thickness,
      widget.haloColor,
      widget.hairline,
      widget.halo,
      size,
      devicePixelRatio,
    );
    if (request == _requested) return;
    _requested = request;
    final generation = ++_generation;
    final load = _bake(
      frameAsset: widget.frameAsset,
      lensAsset: widget.lensAsset,
      color: widget.color,
      clear: widget.clear,
      thickness: widget.thickness,
      haloColor: widget.haloColor,
      hairline: widget.hairline,
      halo: widget.halo,
      size: size,
      devicePixelRatio: devicePixelRatio,
    ).then<void>(
      (image) {
        if (!mounted || generation != _generation) {
          image?.dispose();
          return;
        }
        final previous = _image;
        setState(() {
          _image = image;
          _imageFor = request;
        });
        _disposeNextFrame(previous);
      },
      onError: (Object error) {
        _requested = null;
        debugPrint('VisorFocusRing: failed to bake: $error');
      },
    );
    // The harness awaits the same registry the other rasters use, so a slow
    // bake cannot land on a later frame than a quick one.
    recordRasterLoad(load);
  }

  /// The raster thread may still be reading the image this frame.
  void _disposeNextFrame(ui.Image? image) {
    if (image == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => image.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        _bakeFor(size, devicePixelRatio);
        final image = _image;
        if (image == null || _imageFor != _requested) {
          return SizedBox.fromSize(size: size);
        }
        return SizedBox.fromSize(
          size: size,
          child: CustomPaint(
            painter: _RingPainter(
              image: image,
              devicePixelRatio: devicePixelRatio,
            ),
          ),
        );
      },
    );
  }
}

Future<ui.Image?> _bake({
  required String frameAsset,
  required String lensAsset,
  required Color color,
  required double clear,
  required double thickness,
  required Color haloColor,
  required double hairline,
  required double halo,
  required Size size,
  required double devicePixelRatio,
}) async {
  final width = (size.width * devicePixelRatio).round();
  final height = (size.height * devicePixelRatio).round();
  if (width <= 0 || height <= 0) return null;

  final padding = ((clear + thickness + halo) * devicePixelRatio).ceil();
  final imageWidth = width + padding * 2;
  final imageHeight = height + padding * 2;
  final bounds = Rect.fromLTWH(
    0,
    0,
    imageWidth.toDouble(),
    imageHeight.toDouble(),
  );
  final artwork = Rect.fromLTWH(
    padding.toDouble(),
    padding.toDouble(),
    width.toDouble(),
    height.toDouble(),
  );

  final frame = await vg.loadPicture(SvgAssetLoader(frameAsset), null);
  final lens = await vg.loadPicture(SvgAssetLoader(lensAsset), null);
  try {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, bounds);

    void drawVisor() {
      for (final picture in [frame, lens]) {
        canvas
          ..save()
          ..translate(artwork.left, artwork.top)
          ..scale(
            artwork.width / picture.size.width,
            artwork.height / picture.size.height,
          )
          ..drawPicture(picture.picture)
          ..restore();
      }
    }

    void grown(double radius, Paint layer) {
      final pixels = radius * devicePixelRatio;
      canvas
        ..saveLayer(bounds, layer)
        ..saveLayer(
          bounds,
          Paint()
            ..imageFilter = ui.ImageFilter.dilate(
              radiusX: pixels,
              radiusY: pixels,
            ),
        );
      drawVisor();
      canvas
        ..restore()
        ..restore();
    }

    canvas.saveLayer(bounds, Paint());
    grown(
      clear + thickness + halo,
      Paint()..colorFilter = ColorFilter.mode(haloColor, BlendMode.srcIn),
    );
    grown(hairline, Paint()..blendMode = BlendMode.dstOut);
    canvas.restore();

    canvas.saveLayer(bounds, Paint());
    grown(
      clear + thickness,
      Paint()..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
    );
    grown(clear, Paint()..blendMode = BlendMode.dstOut);
    canvas.restore();

    final recorded = recorder.endRecording();
    try {
      return await recorded.toImage(imageWidth, imageHeight);
    } finally {
      recorded.dispose();
    }
  } finally {
    frame.picture.dispose();
    lens.picture.dispose();
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.image, required this.devicePixelRatio});

  final ui.Image image;
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(
        -image.width / devicePixelRatio / 2 + size.width / 2,
        -image.height / devicePixelRatio / 2 + size.height / 2,
      )
      ..scale(1 / devicePixelRatio)
      ..drawImage(
        image,
        Offset.zero,
        Paint()..filterQuality = FilterQuality.none,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.image != image || old.devicePixelRatio != devicePixelRatio;
}
