// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'svg_raster.dart';

/// A white-silhouette SVG drawn in [color].
///
/// The raster thread redraws the whole frame for any animation on screen —
/// the wordmark's, the mascot's — and a vector path is tessellated again on
/// every one of those frames. The silhouette
/// only changes with its size, colour and pixel ratio, so it is cut into an
/// image once and drawn from that; the vector draw stands in for the frames
/// before the image exists.
class BakedSvg extends StatefulWidget {
  const BakedSvg({
    required this.assetPath,
    required this.color,
    this.fit = BoxFit.fill,
    super.key,
  });

  final String assetPath;
  final Color color;

  final BoxFit fit;

  @override
  State<BakedSvg> createState() => _BakeRequestdSvgState();
}

class _BakeRequestdSvgState extends State<BakedSvg> {
  ui.Image? _image;
  _BakeRequest? _requested;
  _BakeRequest? _imageFor;
  int _generation = 0;

  @override
  void dispose() {
    _generation++;
    _disposeNextFrame(_image);
    _image = null;
    super.dispose();
  }

  void _bakeFor(Size size, double devicePixelRatio) {
    final request = _BakeRequest(
      assetPath: widget.assetPath,
      color: widget.color,
      fit: widget.fit,
      size: size,
      devicePixelRatio: devicePixelRatio,
    );
    if (request == _requested) return;
    _requested = request;
    final generation = ++_generation;
    final load = request.render().then<void>(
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
        debugPrint('BakedSvg: failed to bake ${widget.assetPath}: $error');
      },
    );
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
          return SizedBox.fromSize(size: size, child: _vector(size));
        }
        return SizedBox.fromSize(
          size: size,
          child: CustomPaint(
            painter: _BakeRequestdPainter(
              image: image,
              devicePixelRatio: devicePixelRatio,
            ),
          ),
        );
      },
    );
  }

  Widget _vector(Size size) {
    return SvgPicture.asset(
      widget.assetPath,
      width: size.width,
      height: size.height,
      fit: widget.fit,
      colorFilter: ColorFilter.mode(widget.color, BlendMode.srcIn),
    );
  }
}

/// What one image is cut for; an unchanged request is not cut again.
@immutable
class _BakeRequest {
  const _BakeRequest({
    required this.assetPath,
    required this.color,
    required this.fit,
    required this.size,
    required this.devicePixelRatio,
  });

  final String assetPath;
  final Color color;
  final BoxFit fit;
  final Size size;
  final double devicePixelRatio;

  Future<ui.Image?> render() async {
    final pixelWidth = (size.width * devicePixelRatio).round();
    final pixelHeight = (size.height * devicePixelRatio).round();
    if (pixelWidth <= 0 || pixelHeight <= 0) return null;

    final box = Rect.fromLTWH(
      0,
      0,
      pixelWidth.toDouble(),
      pixelHeight.toDouble(),
    );
    return rasterizeSvg(assetPath, (artworkSize) {
      final destination = Alignment.center.inscribe(
        applyBoxFit(fit, artworkSize, box.size).destination,
        box,
      );
      return SvgRasterPlan(
        imageWidth: pixelWidth,
        imageHeight: pixelHeight,
        artwork: destination,
        layers: [
          Paint()..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
        ],
      );
    });
  }

  @override
  bool operator ==(Object other) =>
      other is _BakeRequest &&
      other.assetPath == assetPath &&
      other.color == color &&
      other.fit == fit &&
      other.size == size &&
      other.devicePixelRatio == devicePixelRatio;

  @override
  int get hashCode =>
      Object.hash(assetPath, color, fit, size, devicePixelRatio);
}

class _BakeRequestdPainter extends CustomPainter {
  const _BakeRequestdPainter({
    required this.image,
    required this.devicePixelRatio,
  });

  final ui.Image image;
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(1 / devicePixelRatio)
      ..drawImage(
        image,
        Offset.zero,
        Paint()..filterQuality = FilterQuality.none,
      );
  }

  @override
  bool shouldRepaint(_BakeRequestdPainter old) =>
      old.image != image || old.devicePixelRatio != devicePixelRatio;
}
