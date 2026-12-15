// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/glitch_colors.dart';
import '../../theme/glitch_tokens.dart';
import '../../theme/theme_variant.dart';
import '../svg_raster.dart';
import 'glitch_effect_state.dart';

/// The wordmark and the mascot share one raster-backed glitch effect, and
/// every one that is stepping shares one clock.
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
    @visibleForTesting this.rasterize = rasterizeSvg,
  }) : assert(
         animate || heldFrame != null || seed != null,
         'a settled frame needs a seed to be reproducible',
       );

  static const defaultWidth = 250.0;

  final String assetPath;
  final Future<ui.Image> Function(String, SvgRasterPlan Function(Size))
  rasterize;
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

  /// False renders one settled frame. A disabled
  /// [TickerMode] does the same without the caller knowing, which is how an
  /// offscreen route and a golden both get a settled frame.
  final bool animate;

  /// A frame to hold: it is painted as it stands, whatever
  /// [animate] and the seed say. Handing it over or taking it back at runtime
  /// switches the animation off or on without rebuilding the raster.
  final GlitchEffectState? heldFrame;

  /// False leaves the vector standing in and starts no raster. A golden of
  /// that stand-in sets this for its pump.
  @visibleForTesting
  static bool loadRasters = true;

  /// How long a test holds a cut raster before installing it. The capture must
  /// not depend on that wait. The app leaves it at zero.
  @visibleForTesting
  static Duration rasterDelay = Duration.zero;

  @override
  State<GlitchAnimator> createState() => _GlitchAnimatorState();
}

typedef _RasterRequest =
    ({
      String assetPath,
      double? width,
      double? height,
      double scale,
      double devicePixelRatio,
      ThemeVariant variant,
    });

class _GlitchAnimatorState extends State<GlitchAnimator> {
  late final VoidCallback _onStep = _step;

  /// The zone that mounted this animator. The step clock is armed here, so a
  /// raster that finishes in some other zone cannot put the steps on wall time.
  final Zone _clockZone = Zone.current;

  bool _onClock = false;
  late GlitchEffectState _effectState;
  final _repaint = _RepaintNotifier();

  ui.Image? _baseImage;
  Size _imageSize = Size.zero;
  _RasterRequest? _rasterRequest;
  int _rasterGeneration = 0;
  bool _tickerModeEnabled = true;

  bool get _animating =>
      widget.animate && widget.heldFrame == null && _tickerModeEnabled;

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
  }

  void _resetEffectState() {
    final heldFrame = widget.heldFrame;
    if (heldFrame != null) {
      _effectState = heldFrame;
      return;
    }
    _effectState = GlitchEffectState(
      config: _effectiveConfig,
      seed: widget.seed,
    );
    if (!_animating) _effectState.settleForCapture();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled != _tickerModeEnabled) {
      _tickerModeEnabled = enabled;
      if (!_animating) _resetEffectState();
    }
    _syncMotion();
    _syncRaster();
  }

  void _step() {
    if (!_onClock || !_animating) return;
    _effectState.step();
    _repaint.notify();
  }

  void _syncMotion() {
    final stepping = _animating && _baseImage != null;
    if (stepping == _onClock) return;
    _onClock = stepping;
    if (stepping) {
      _glitchStepClock.add(_onStep, _clockZone);
    } else {
      _glitchStepClock.remove(_onStep);
    }
  }

  @override
  void didUpdateWidget(covariant GlitchAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    _syncMotion();
    _syncRaster();
  }

  void _syncRaster() {
    final tokens = context.tokens;
    final request = (
      assetPath: widget.assetPath,
      width: widget.width,
      height: widget.height,
      scale: tokens.metrics.scale,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      variant: tokens.variant,
    );
    if (request == _rasterRequest) return;
    _rasterRequest = request;
    if (!GlitchAnimator.loadRasters) return;
    final load = _loadImage(request);
    recordRasterLoad(load);
    unawaited(load);
  }

  /// The raster is cut for one device pixel ratio and laid out at the logical
  /// size that ratio implies. Dividing its pixel size by whatever ratio layout
  /// happens to read instead shrinks the artwork by the difference between the
  /// two, which is what a ratio arriving only after the first frame produces.
  Future<void> _loadImage(_RasterRequest request) async {
    final generation = ++_rasterGeneration;
    final devicePixelRatio = request.devicePixelRatio;

    try {
      late int pixelWidth;
      late int pixelHeight;
      final image = await widget.rasterize(request.assetPath, (artworkSize) {
        final aspect = artworkSize.width / artworkSize.height;
        if (request.height case final height?) {
          pixelHeight = (height * devicePixelRatio).round();
          pixelWidth = (pixelHeight * aspect).round();
        } else {
          final logicalWidth =
              request.width ?? GlitchAnimator.defaultWidth * request.scale;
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

      // A test holds the cut bitmap for [GlitchAnimator.rasterDelay] before
      // it is installed, and checks the capture does not depend on that wait.
      // The completer is created on the root zone: one created in the zone
      // that started this load queues its completion where the wait never
      // drains it. The step clock starts at install, on [_clockZone].
      final delay = GlitchAnimator.rasterDelay;
      if (delay > Duration.zero) {
        final gate = Zone.root.run(() => Completer<void>());
        Zone.root.run(() {
          Timer(delay, () {
            if (!gate.isCompleted) gate.complete();
          });
        });
        await gate.future;
        if (!mounted || generation != _rasterGeneration) {
          image.dispose();
          return;
        }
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

      _syncMotion();
    } catch (error) {
      if (!mounted || generation != _rasterGeneration) return;
      _rasterRequest = null;
      debugPrint('GlitchAnimator: failed to load ${request.assetPath}: $error');
    }
  }

  /// The raster thread may still be reading the image this frame.
  void _disposeNextFrame(ui.Image? image) {
    if (image == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => image.dispose());
  }

  @override
  void dispose() {
    if (_onClock) {
      _onClock = false;
      _glitchStepClock.remove(_onStep);
    }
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

    final slices =
        state.activeSlices.isEmpty
            ? state.activeSlices
            : (state.activeSlices.toList()..sort((a, b) => a.y.compareTo(b.y)));

    canvas
      ..save()
      ..translate(originX, originY)
      ..scale(scale, scale);

    if (enableChromaticAberration) {
      _drawLayer(
        canvas,
        driftX + aberrationY + splitBlue,
        driftY - aberrationX,
        _bluePaint,
        slices,
        effectMultiplier,
      );
      _drawLayer(
        canvas,
        driftX - aberrationX + splitGreen,
        driftY - aberrationY,
        _greenPaint,
        slices,
        effectMultiplier,
      );
      _drawLayer(
        canvas,
        driftX + aberrationX + splitRed,
        driftY + aberrationY,
        _pinkPaint,
        slices,
        effectMultiplier,
      );
    }

    _drawLayer(canvas, 0, 0, _basePaint, slices, effectMultiplier);
    canvas.restore();
  }

  void _drawLayer(
    Canvas canvas,
    double offsetX,
    double offsetY,
    Paint layerPaint,
    List<SliceData> slices,
    double effectMultiplier,
  ) {
    if (slices.isEmpty) {
      canvas.drawImage(baseImage, Offset(offsetX, offsetY), layerPaint);
      return;
    }
    final width = baseImage.width.toDouble();
    final height = baseImage.height.toDouble();
    void drawBand(double top, double bottom, double shift) {
      if (bottom <= top) return;
      final source = Rect.fromLTRB(0, top, width, bottom);
      canvas.drawImageRect(
        baseImage,
        source,
        source.shift(Offset(offsetX + shift, offsetY)),
        layerPaint,
      );
    }

    var top = 0.0;
    for (final slice in slices) {
      final sliceTop = slice.y * height;
      final sliceBottom = sliceTop + slice.height * height;
      drawBand(top, sliceTop, 0);
      top = sliceBottom;
    }
    drawBand(top, height, 0);
    for (final slice in slices) {
      final sliceTop = slice.y * height;
      drawBand(
        sliceTop,
        sliceTop + slice.height * height,
        slice.offsetX * effectMultiplier,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlitchPainter old) =>
      old.baseImage != baseImage ||
      old.effectState != effectState ||
      old.enableChromaticAberration != enableChromaticAberration ||
      old.onDarkSurface != onDarkSurface ||
      old.baseColor != baseColor ||
      old.tokenScale != tokenScale;
}

class _RepaintNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// One timer for every glitch that is on screen. It runs while at least one
/// is stepping and stops when the last one leaves, so they paint together.
class _GlitchStepClock {
  final List<VoidCallback> _listeners = [];
  Timer? _timer;

  void add(VoidCallback onStep, Zone clockZone) {
    if (_listeners.contains(onStep)) return;
    _listeners.add(onStep);
    // Armed in the zone that mounted the animator, not the zone that happens
    // to be current when its raster completes. See [_GlitchAnimatorState].
    _timer ??= clockZone.run(
      () => Timer.periodic(GlitchEffectState.stepInterval, (_) {
        for (final listener in List<VoidCallback>.of(_listeners)) {
          listener();
        }
      }),
    );
  }

  void remove(VoidCallback onStep) {
    _listeners.remove(onStep);
    if (_listeners.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }
}

final _glitchStepClock = _GlitchStepClock();
