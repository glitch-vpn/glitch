// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/glitch_colors.dart';
import '../../theme/glitch_tokens.dart';
import '../svg_raster.dart';
import 'glitch_effect_state.dart';

/// Rasterises the SVG once, then composites chromatic aberration, dance,
/// slicing and channel split per frame in a [CustomPainter] driven by a
/// [Listenable] — the widget tree never rebuilds while it animates.
///
/// Slices are cut out of every layer with `dstOut` and redrawn displaced, which
/// is why each layer needs its own `saveLayer`: without it the erase would eat
/// the chromatic channels already painted underneath.
class GlitchAnimator extends StatefulWidget {
  const GlitchAnimator({
    required this.assetPath,
    super.key,
    this.width,
    this.height,
    this.config = const GlitchEffectConfig(),
    this.enableChromaticAberration = true,
    this.onDarkSurface = true,
    this.baseColor,
    this.maxSlices,
    this.minSliceHeight,
    this.maxSliceHeight,
    this.seed,
    this.animate = true,
    this.heldFrame,
  }) : assert(
         animate || heldFrame != null || seed != null,
         'a settled frame needs a seed to be reproducible',
       );

  static const defaultWidth = 250.0;

  final String assetPath;
  final double? width;
  final double? height;
  final GlitchEffectConfig config;

  /// Off for artwork that already carries its own colour layers, such as the
  /// logo.
  final bool enableChromaticAberration;

  /// The chromatic channels are additive, which turns them white on a light
  /// background and erases the artwork; on a light surface they have to darken
  /// instead.
  final bool onDarkSurface;

  final Color? baseColor;

  final int? maxSlices;
  final int? minSliceHeight;
  final int? maxSliceHeight;

  final int? seed;

  /// False renders one settled frame and runs no ticker. A disabled
  /// [TickerMode] does the same without the caller knowing, which is how an
  /// offscreen route and a golden both get a settled frame.
  final bool animate;

  /// A frame to hold: it is painted as it stands and no ticker runs, whatever
  /// [animate] and the seed say. Handing it over or taking it back at runtime
  /// switches the animation off or on without rebuilding the raster.
  final GlitchEffectState? heldFrame;

  @override
  State<GlitchAnimator> createState() => _GlitchAnimatorState();
}

class _GlitchAnimatorState extends State<GlitchAnimator>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late GlitchEffectState _effectState;
  final _repaint = _RepaintNotifier();

  ui.Image? _baseImage;
  Size _imageSize = Size.zero;
  double? _rasterRatio;
  int _rasterGeneration = 0;
  Duration _previousElapsed = Duration.zero;
  bool _tickerEnabled = true;

  bool get _animating =>
      widget.animate && widget.heldFrame == null && _tickerEnabled;

  GlitchEffectConfig get _effectiveConfig {
    if (widget.maxSlices == null &&
        widget.minSliceHeight == null &&
        widget.maxSliceHeight == null) {
      return widget.config;
    }
    return widget.config.copyWith(
      maxSlices: widget.maxSlices,
      minSliceHeight: widget.minSliceHeight,
      maxSliceHeight: widget.maxSliceHeight,
    );
  }

  @override
  void initState() {
    super.initState();
    _resetEffectState();
    _ticker = createTicker(_onTick);
  }

  void _resetEffectState() {
    final heldFrame = widget.heldFrame;
    if (heldFrame != null) {
      _effectState = heldFrame;
      _repaint.notify();
      return;
    }
    _effectState = GlitchEffectState(
      config: _effectiveConfig,
      seed: widget.seed,
    );
    if (!_animating) _effectState.settleForCapture();
    _repaint.notify();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled != _tickerEnabled) {
      _tickerEnabled = enabled;
      _syncTicker();
      if (!_animating) _resetEffectState();
    }

    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    if (_rasterRatio != devicePixelRatio) _loadImage(devicePixelRatio);
  }

  void _syncTicker() {
    if (_animating) {
      if (!_ticker.isActive && _baseImage != null) _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
      _previousElapsed = Duration.zero;
    }
  }

  @override
  void didUpdateWidget(covariant GlitchAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.width != widget.width ||
        oldWidget.height != widget.height ||
        oldWidget.assetPath != widget.assetPath) {
      _loadImage(MediaQuery.devicePixelRatioOf(context));
    }
    final motionChanged =
        oldWidget.animate != widget.animate ||
        oldWidget.heldFrame != widget.heldFrame;
    if (oldWidget.config != widget.config ||
        oldWidget.seed != widget.seed ||
        motionChanged ||
        oldWidget.maxSlices != widget.maxSlices ||
        oldWidget.minSliceHeight != widget.minSliceHeight ||
        oldWidget.maxSliceHeight != widget.maxSliceHeight) {
      _resetEffectState();
    }
    if (motionChanged) _syncTicker();
  }

  /// The raster is cut for one device pixel ratio and laid out at the logical
  /// size that ratio implies. Dividing its pixel size by whatever ratio layout
  /// happens to read instead shrinks the artwork by the difference between the
  /// two, which is what a ratio arriving only after the first frame produces.
  Future<void> _loadImage(double devicePixelRatio) async {
    final generation = ++_rasterGeneration;
    _rasterRatio = devicePixelRatio;

    try {
      final scale = context.tokens.metrics.scale;

      late int pixelWidth;
      late int pixelHeight;
      final image = await rasterizeSvg(widget.assetPath, (artworkSize) {
        final aspect = artworkSize.width / artworkSize.height;
        if (widget.height != null) {
          pixelHeight = (widget.height! * devicePixelRatio).round();
          pixelWidth = (pixelHeight * aspect).round();
        } else {
          final logicalWidth =
              widget.width ?? GlitchAnimator.defaultWidth * scale;
          pixelWidth = (logicalWidth * devicePixelRatio).round();
          pixelHeight = (pixelWidth / aspect).round();
        }
        return SvgRasterPlan(
          imageWidth: pixelWidth,
          imageHeight: pixelHeight,
          artwork: Rect.fromLTWH(
            0,
            0,
            pixelWidth.toDouble(),
            pixelHeight.toDouble(),
          ),
        );
      });

      if (!mounted || generation != _rasterGeneration) {
        image.dispose();
        return;
      }

      final previousBase = _baseImage;
      setState(() {
        _baseImage = image;
        _imageSize = Size(
          pixelWidth / devicePixelRatio,
          pixelHeight / devicePixelRatio,
        );
      });
      _disposeNextFrame(previousBase);

      _syncTicker();
    } catch (error) {
      _rasterRatio = null;
      debugPrint('GlitchAnimator: failed to load ${widget.assetPath}: $error');
    }
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _previousElapsed).inMicroseconds / 1000.0;
    _previousElapsed = elapsed;
    if (_baseImage != null) {
      _effectState.update(dt);
      _repaint.notify();
    }
  }

  /// The raster thread may still be reading the image this frame.
  void _disposeNextFrame(ui.Image? image) {
    if (image == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => image.dispose());
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    _disposeNextFrame(_baseImage);
    _baseImage = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _baseImage;
    if (image == null) {
      return SvgPicture.asset(
        widget.assetPath,
        width: widget.width,
        height: widget.height,
      );
    }

    return RepaintBoundary(
      child: SizedBox.fromSize(
        size: _imageSize,
        child: CustomPaint(
          isComplex: true,
          willChange: _animating,
          painter: _GlitchPainter(
            baseImage: image,
            effectState: _effectState,
            enableChromaticAberration: widget.enableChromaticAberration,
            onDarkSurface: widget.onDarkSurface,
            baseColor: widget.baseColor,
            tokenScale: context.tokens.metrics.scale,
            repaint: _repaint,
          ),
        ),
      ),
    );
  }
}

class _GlitchPainter extends CustomPainter {
  _GlitchPainter({
    required this.baseImage,
    required this.effectState,
    required this.enableChromaticAberration,
    required this.onDarkSurface,
    required this.baseColor,
    required this.tokenScale,
    required Listenable repaint,
  }) : _pinkPaint = _channel(GlitchColors.brandPink, onDarkSurface),
       _greenPaint = _channel(GlitchColors.brandGreen, onDarkSurface),
       _bluePaint = _channel(GlitchColors.brandBlue, onDarkSurface),
       _basePaint =
           baseColor == null
               ? Paint()
               : (Paint()
                 ..colorFilter = ColorFilter.mode(baseColor, BlendMode.srcIn)),
       super(repaint: repaint);

  final ui.Image baseImage;
  final GlitchEffectState effectState;
  final bool enableChromaticAberration;
  final bool onDarkSurface;
  final Color? baseColor;
  final double tokenScale;

  final Paint _pinkPaint;
  final Paint _greenPaint;
  final Paint _bluePaint;
  final Paint _basePaint;

  static Paint _channel(Color color, bool onDarkSurface) =>
      Paint()
        ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
        ..blendMode = onDarkSurface ? BlendMode.plus : BlendMode.multiply;

  static final _plainPaint = Paint();
  static final _cutPaint =
      Paint()
        ..blendMode = BlendMode.dstOut
        ..color = const Color(0xFF000000);

  @override
  void paint(Canvas canvas, Size size) {
    final state = effectState;

    final scale = math.min(
      size.width / baseImage.width,
      size.height / baseImage.height,
    );
    final originX = (size.width - baseImage.width * scale) / 2;
    final originY = (size.height - baseImage.height * scale) / 2;

    final effectMultiplier = tokenScale / scale;

    final driftX = (state.danceX + state.glitchOffsetX) * effectMultiplier;
    final driftY = (state.danceY + state.glitchOffsetY) * effectMultiplier;
    final aberrationX = state.aberrationX * effectMultiplier;
    final aberrationY = state.aberrationY * effectMultiplier;
    final splitRed = state.splitRed * effectMultiplier;
    final splitGreen = state.splitGreen * effectMultiplier;
    final splitBlue = state.splitBlue * effectMultiplier;

    final hasSlices = state.activeSlices.isNotEmpty;

    if (enableChromaticAberration) {
      _drawLayer(
        canvas,
        baseImage,
        scale,
        originX,
        originY,
        driftX + aberrationY + splitBlue,
        driftY - aberrationX,
        _bluePaint,
        hasSlices,
        effectMultiplier,
      );
      _drawLayer(
        canvas,
        baseImage,
        scale,
        originX,
        originY,
        driftX - aberrationX + splitGreen,
        driftY - aberrationY,
        _greenPaint,
        hasSlices,
        effectMultiplier,
      );
      _drawLayer(
        canvas,
        baseImage,
        scale,
        originX,
        originY,
        driftX + aberrationX + splitRed,
        driftY + aberrationY,
        _pinkPaint,
        hasSlices,
        effectMultiplier,
      );
    }

    _drawLayer(
      canvas,
      baseImage,
      scale,
      originX,
      originY,
      0,
      0,
      _basePaint,
      hasSlices,
      effectMultiplier,
    );
  }

  void _drawLayer(
    Canvas canvas,
    ui.Image image,
    double scale,
    double originX,
    double originY,
    double dx,
    double dy,
    Paint layerPaint,
    bool hasSlices,
    double effectMultiplier,
  ) {
    canvas
      ..save()
      ..translate(originX, originY)
      ..scale(scale, scale);

    if (!hasSlices) {
      canvas
        ..translate(dx, dy)
        ..drawImage(image, Offset.zero, layerPaint)
        ..restore();
      return;
    }

    final config = effectState.config;
    final margin =
        (config.maxSliceOffset + config.maxExtraOffset * 2) * effectMultiplier;
    final bounds = Rect.fromLTWH(
      -margin,
      -margin,
      image.width + margin * 2,
      image.height + margin * 2,
    );

    canvas
      ..saveLayer(bounds, layerPaint)
      ..translate(dx, dy)
      ..drawImage(image, Offset.zero, _plainPaint);

    for (final slice in effectState.activeSlices) {
      canvas.drawRect(
        Rect.fromLTWH(
          -margin - dx,
          slice.y * image.height,
          image.width + margin * 2,
          slice.height * image.height,
        ),
        _cutPaint,
      );
    }

    for (final slice in effectState.activeSlices) {
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTWH(
            -margin - dx,
            slice.y * image.height,
            image.width + margin * 2,
            slice.height * image.height,
          ),
        )
        ..translate(slice.offsetX * effectMultiplier, 0)
        ..drawImage(image, Offset.zero, _plainPaint)
        ..restore();
    }

    canvas
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _GlitchPainter old) =>
      old.baseImage != baseImage ||
      old.enableChromaticAberration != enableChromaticAberration ||
      old.onDarkSurface != onDarkSurface ||
      old.baseColor != baseColor ||
      old.tokenScale != tokenScale;
}

class _RepaintNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}
