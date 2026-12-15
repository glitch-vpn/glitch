// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/glitch_theme.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch/glitch_animator.dart';
import 'package:glitch/core/ui/glitch/glitch_effect_state.dart';
import 'package:glitch/core/ui/svg_raster.dart';

import '../../support/settle_raster.dart';

const _logoAsset = 'assets/images/logo_static.svg';
const _mascotAsset = 'assets/images/dog.svg';
const _logoAspect = 182 / 38;
const _mascotAspect = 535.69 / 608.94;

final _theme = glitchTheme(ThemeVariant.dark);

Future<void> _pumpAnimator(
  WidgetTester tester,
  GlitchAnimator animator, {
  ThemeData? theme,
  bool enabled = true,
}) => tester.pumpWidget(
  MaterialApp(
    theme: theme ?? _theme,
    themeAnimationDuration: Duration.zero,
    home: TickerMode(enabled: enabled, child: Center(child: animator)),
  ),
);

Future<Uint8List> _boundaryRgba(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.descendant(
      of: find.byType(GlitchAnimator),
      matching: find.byType(RepaintBoundary),
    ),
  );
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

Future<bool> _drawsFrame(WidgetTester tester, Duration elapsed) async {
  final scheduler = SchedulerBinding.instance;
  final lastFrame = scheduler.currentSystemFrameTimeStamp;
  await tester.pump(elapsed);
  return scheduler.currentSystemFrameTimeStamp != lastFrame;
}

Size _renderedSize(WidgetTester tester) {
  expect(
    find.byType(SvgPicture),
    findsNothing,
    reason: 'the raster never landed, so this measures the fallback',
  );
  return tester.getSize(find.byType(GlitchAnimator));
}

Finder _art() => find.descendant(
  of: find.byType(GlitchAnimator),
  matching: find.byType(CustomPaint),
);

// The layer reference keeps the fractional cut edges of the artwork. Its
// bounds and channel offsets are in image pixels for a 1x capture.
List<(Offset, Paint)> _referenceLayers(
  GlitchEffectState frame,
  GlitchTokens tokens,
) {
  final driftX = frame.danceX + frame.glitchOffsetX;
  final driftY = frame.danceY + frame.glitchOffsetY;
  Paint channel(Color color) =>
      Paint()
        ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
        ..blendMode =
            tokens.variant.isDark ? BlendMode.plus : BlendMode.multiply;
  return [
    (
      Offset(
        driftX + frame.aberrationY + frame.splitBlue,
        driftY - frame.aberrationX,
      ),
      channel(GlitchColors.brandBlue),
    ),
    (
      Offset(
        driftX - frame.aberrationX + frame.splitGreen,
        driftY - frame.aberrationY,
      ),
      channel(GlitchColors.brandGreen),
    ),
    (
      Offset(
        driftX + frame.aberrationX + frame.splitRed,
        driftY + frame.aberrationY,
      ),
      channel(GlitchColors.brandPink),
    ),
    (
      Offset.zero,
      Paint()
        ..colorFilter = ColorFilter.mode(tokens.colors.fg, BlendMode.srcIn),
    ),
  ];
}

void _paintLayerReference(
  Canvas canvas,
  ui.Image source,
  GlitchEffectState frame,
  List<(Offset, Paint)> layers,
) {
  final plain = Paint();
  final erase = Paint()..blendMode = BlendMode.dstOut;
  final margin = frame.config.maxSliceOffset + frame.config.maxExtraOffset * 2;
  final layerWidth = source.width + margin * 2;
  final layerBounds = Rect.fromLTWH(
    -margin,
    -margin,
    layerWidth,
    source.height + margin * 2,
  );

  for (final (offset, paint) in layers) {
    if (frame.activeSlices.isEmpty) {
      canvas.drawImage(source, offset, paint);
      continue;
    }
    canvas
      ..saveLayer(layerBounds, paint)
      ..translate(offset.dx, offset.dy)
      ..drawImage(source, Offset.zero, plain);
    Rect boundsOf(SliceData slice) => Rect.fromLTWH(
      -margin - offset.dx,
      slice.y * source.height,
      layerWidth,
      slice.height * source.height,
    );
    for (final slice in frame.activeSlices) {
      canvas.drawRect(boundsOf(slice), erase);
    }
    for (final slice in frame.activeSlices) {
      canvas
        ..save()
        ..clipRect(boundsOf(slice))
        ..translate(slice.offsetX, 0)
        ..drawImage(source, Offset.zero, plain)
        ..restore();
    }
    canvas.restore();
  }
}

Future<ByteData> _framePixels({
  required int width,
  required int height,
  required double padding,
  required Color background,
  required void Function(Canvas) paint,
}) async {
  final recorder = ui.PictureRecorder();
  paint(
    Canvas(recorder)
      ..drawColor(background, BlendMode.src)
      ..translate(padding, padding),
  );
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(width, height);
    try {
      return (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

void _expectMatchingArtwork(
  ByteData direct,
  ByteData layered,
  int width,
  Set<int> edgeRows,
  int step,
) {
  var interiorDifference = 0;
  var largestError = '';
  var edgeDifference = 0;
  var changedEdgeChannels = 0;
  for (var pixel = 0; pixel < direct.lengthInBytes; pixel += 4) {
    final isSliceEdge = edgeRows.contains(pixel ~/ (width * 4));
    for (var channel = 0; channel < 4; channel++) {
      final difference =
          (direct.getUint8(pixel + channel) - layered.getUint8(pixel + channel))
              .abs();
      if (isSliceEdge) {
        edgeDifference += difference;
        if (difference > 0) changedEdgeChannels++;
      } else if (difference > interiorDifference) {
        interiorDifference = difference;
        largestError =
            '(${pixel ~/ 4 % width}, ${pixel ~/ (width * 4)}), '
            'channel $channel: ${direct.getUint8(pixel + channel)} vs '
            '${layered.getUint8(pixel + channel)}';
      }
    }
  }
  expect(
    interiorDifference,
    lessThanOrEqualTo(3),
    reason:
        'only offscreen colour rounding away from cuts, step $step at $largestError',
  );
  expect(
    edgeDifference,
    lessThanOrEqualTo(30 * changedEdgeChannels),
    reason: 'antialiasing at cut edges',
  );
}

void main() {
  // A golden cannot see a raster that arrives only on a fast machine. The
  // load can finish in the pump's trailing microtasks, after that pump has
  // drawn the vector.
  testWidgets('the harness draws the raster the pump left scheduled', (
    tester,
  ) async {
    final finishedBefore = finishedRasterLoads;
    await _pumpAnimator(
      tester,
      const GlitchAnimator(
        assetPath: _logoAsset,
        width: 116,
        seed: 3,
        animate: false,
      ),
    );
    expect(
      pendingRasterLoads.isNotEmpty || finishedRasterLoads > finishedBefore,
      isTrue,
    );
    expect(find.byType(SvgPicture), findsOneWidget);

    await settleRaster(tester);

    expect(pendingRasterLoads, isEmpty);
    expect(find.byType(SvgPicture), findsNothing);
  });

  // A golden of the vector stand-in sets this; otherwise the harness draws
  // the raster.
  testWidgets('the vector stands in when no raster is loaded', (tester) async {
    GlitchAnimator.loadRasters = false;
    addTearDown(() => GlitchAnimator.loadRasters = true);
    await _pumpAnimator(
      tester,
      const GlitchAnimator(
        assetPath: _logoAsset,
        width: 116,
        seed: 3,
        animate: false,
      ),
    );

    expect(pendingRasterLoads, isEmpty);
    expect(find.byType(SvgPicture), findsOneWidget);
  });

  // A golden cannot see frames the wordmark schedules while Home is idle.
  testWidgets('schedules a frame only when the effect steps', (tester) async {
    await _pumpAnimator(
      tester,
      const GlitchAnimator(
        assetPath: _logoAsset,
        width: 116,
        config: GlitchEffectConfig.logo,
        seed: 3,
      ),
    );
    await settleRaster(tester);
    _renderedSize(tester);

    final drawnFrames = <int>[];
    for (var vsync = 1; vsync <= 60; vsync++) {
      if (await _drawsFrame(tester, const Duration(microseconds: 16667))) {
        drawnFrames.add(vsync);
      }
    }
    expect(drawnFrames, [for (var step = 1; step <= 20; step++) step * 3]);
  });

  // A golden cannot see the offscreen buffers used to produce a frame.
  testWidgets('draws moving slices directly from the source image', (
    tester,
  ) async {
    await _pumpAnimator(
      tester,
      const GlitchAnimator(
        assetPath: _logoAsset,
        width: 116,
        config: GlitchEffectConfig(maxSlices: 1, sliceTriggerChance: 1),
        seed: 3,
      ),
    );
    await settleRaster(tester);
    await tester.pump(GlitchEffectState.stepInterval);

    final art = _art();
    expect(art, paints..something((method, _) => method == #drawImageRect));
    expect(art, paintsExactlyCountTimes(#saveLayer, 0));
  });

  // The reference also covers pixels between slices, where a gap or a tint
  // applied twice would differ even away from the antialiased edges.
  for (final (name, asset, height, config, seed) in [
    ('wordmark', _logoAsset, 48.0, GlitchEffectConfig.logo, 3),
    ('mascot', _mascotAsset, 300.0, GlitchEffectConfig.mascot, 7),
  ]) {
    for (final variant in [ThemeVariant.dark, ThemeVariant.lightNeutral]) {
      testWidgets(
        'the $name keeps its channel colours and slices in ${variant.name}',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final frame = GlitchEffectState(config: config, seed: seed);
          final tokens = GlitchTokens.of(variant);
          late ui.Image source;
          await _pumpAnimator(
            tester,
            GlitchAnimator(
              assetPath: asset,
              height: height,
              heldFrame: frame,
              baseColor: tokens.colors.fg,
              onDarkSurface: variant.isDark,
              rasterize: (assetPath, plan) async {
                final image = await rasterizeSvg(assetPath, plan);
                source = image.clone();
                return image;
              },
            ),
            theme: glitchTheme(variant),
          );
          await settleRaster(tester);
          final size = _renderedSize(tester);
          addTearDown(source.dispose);
          final painter = tester.widget<CustomPaint>(_art()).painter!;

          const padding = 160.0;
          final width = source.width + padding.toInt() * 2;
          final renderedHeight = source.height + padding.toInt() * 2;
          Future<ByteData> pixels(void Function(Canvas) paint) async =>
              (await tester.runAsync(
                () => _framePixels(
                  width: width,
                  height: renderedHeight,
                  padding: padding,
                  background: tokens.colors.bg,
                  paint: paint,
                ),
              ))!;

          var samples = 0;
          var nextSliceSample = 0;
          for (var step = 0; step < 600 && samples < 3; step++) {
            frame.step();
            if (step != 0 &&
                (step < nextSliceSample || frame.activeSlices.isEmpty)) {
              continue;
            }
            expect(_art(), paintsExactlyCountTimes(#saveLayer, 0));
            final layers = _referenceLayers(frame, tokens);
            final direct = await pixels(
              (canvas) => painter.paint(canvas, size),
            );
            final layered = await pixels(
              (canvas) => _paintLayerReference(canvas, source, frame, layers),
            );
            final edgeRows = <int>{};
            for (final (offset, _) in layers) {
              for (final slice in frame.activeSlices) {
                for (final edge in [slice.y, slice.y + slice.height]) {
                  final row = padding + offset.dy + edge * source.height;
                  edgeRows.addAll([row.floor() - 1, row.floor(), row.ceil()]);
                }
              }
            }
            _expectMatchingArtwork(direct, layered, width, edgeRows, step);
            if (frame.activeSlices.isNotEmpty) nextSliceSample = step + 40;
            samples++;
          }
          expect(samples, 3);
        },
      );
    }
  }

  // A second raster of the same art produces the same pixels in a golden.
  testWidgets('only rasterises again when a source input changes', (
    tester,
  ) async {
    var rasterizations = 0;
    Future<void> pump({
      double width = 116,
      int seed = 3,
      String asset = _logoAsset,
      ThemeData? theme,
    }) => _pumpAnimator(
      tester,
      GlitchAnimator(
        assetPath: asset,
        width: width,
        seed: seed,
        rasterize: (assetPath, plan) {
          rasterizations++;
          return rasterizeSvg(assetPath, plan);
        },
      ),
      theme: theme,
    );

    addTearDown(tester.view.reset);
    await pump();
    await settleRaster(tester);
    _renderedSize(tester);
    await tester.pump(const Duration(seconds: 1));
    await pump(seed: 7);
    expect(rasterizations, 1);

    await pump(width: 120);
    expect(rasterizations, 2);

    final scaled = glitchTheme(ThemeVariant.dark, scale: 1.5);
    await pump(width: 120, theme: scaled);
    expect(rasterizations, 3);

    final light = glitchTheme(ThemeVariant.lightNeutral, scale: 1.5);
    await pump(width: 120, theme: light);
    expect(rasterizations, 4);

    tester.view.devicePixelRatio = 2;
    await tester.pump();
    expect(rasterizations, 5);

    await pump(width: 120, theme: light, asset: _mascotAsset);
    await settleRaster(tester);
    expect(rasterizations, 6);
  });

  testWidgets('lays out at the requested width above a ratio of one', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _pumpAnimator(
      tester,
      const GlitchAnimator(
        assetPath: _logoAsset,
        width: 116,
        seed: 3,
        animate: false,
      ),
    );
    await settleRaster(tester);

    final size = _renderedSize(tester);
    expect(size.width, closeTo(116, 0.5));
    expect(size.height, closeTo(116 / _logoAspect, 0.5));
  });

  testWidgets('lays out at the requested height above a ratio of one', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _pumpAnimator(
      tester,
      const GlitchAnimator(
        assetPath: _mascotAsset,
        height: 300,
        seed: 7,
        animate: false,
      ),
    );
    await settleRaster(tester);

    final size = _renderedSize(tester);
    expect(size.height, closeTo(300, 0.5));
    expect(size.width, closeTo(300 * _mascotAspect, 0.5));
  });

  testWidgets('keeps its size when the ratio arrives after the raster', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpAnimator(
      tester,
      const GlitchAnimator(
        assetPath: _logoAsset,
        width: 116,
        seed: 3,
        animate: false,
      ),
    );
    await settleRaster(tester);
    expect(_renderedSize(tester).width, closeTo(116, 0.5));

    tester.view.devicePixelRatio = 3;
    await tester.pump();
    await settleRaster(tester);

    final size = _renderedSize(tester);
    expect(size.width, closeTo(116, 0.5));
    expect(size.height, closeTo(116 / _logoAspect, 0.5));
  });

  // A golden cannot see whether a frame stays still after capture.
  group('animate flipping at runtime', () {
    Future<void> pumpWithAnimate(WidgetTester tester, {required bool on}) =>
        _pumpAnimator(
          tester,
          GlitchAnimator(
            assetPath: _logoAsset,
            width: 116,
            seed: 3,
            animate: on,
          ),
        );

    testWidgets('turning it on starts stepping the effect', (tester) async {
      await pumpWithAnimate(tester, on: false);
      await settleRaster(tester);
      expect(
        await _drawsFrame(tester, GlitchEffectState.stepInterval),
        isFalse,
      );

      await pumpWithAnimate(tester, on: true);

      expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isTrue);
    });

    testWidgets('turning it off stops stepping the effect', (tester) async {
      await pumpWithAnimate(tester, on: true);
      await settleRaster(tester);
      expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isTrue);

      await pumpWithAnimate(tester, on: false);

      expect(
        await _drawsFrame(tester, GlitchEffectState.stepInterval),
        isFalse,
      );
    });
  });

  group('a held frame handed over at runtime', () {
    Future<void> pumpWithHeld(WidgetTester tester, {required bool on}) =>
        _pumpAnimator(
          tester,
          GlitchAnimator(
            assetPath: _logoAsset,
            width: 116,
            seed: 3,
            heldFrame:
                on
                    ? GlitchEffectState(
                      config: GlitchEffectConfig.logo,
                      seed: 3,
                    )
                    : null,
          ),
        );

    testWidgets('stops stepping the effect when held', (tester) async {
      await pumpWithHeld(tester, on: false);
      await settleRaster(tester);
      expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isTrue);

      await pumpWithHeld(tester, on: true);

      expect(
        await _drawsFrame(tester, GlitchEffectState.stepInterval),
        isFalse,
      );
    });

    testWidgets('resumes stepping the effect when released', (tester) async {
      await pumpWithHeld(tester, on: true);
      await settleRaster(tester);
      expect(
        await _drawsFrame(tester, GlitchEffectState.stepInterval),
        isFalse,
      );

      await pumpWithHeld(tester, on: false);

      expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isTrue);
    });
  });

  testWidgets('a paused app stops the steps until it is resumed', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      const animator = GlitchAnimator(
        assetPath: _logoAsset,
        width: 116,
        seed: 3,
      );
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: _theme,
            themeAnimationDuration: Duration.zero,
            home: const WindowSeenTickers(child: Center(child: animator)),
          ),
        ),
      );
      await settleRaster(tester);
      expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(
        await _drawsFrame(tester, const Duration(milliseconds: 500)),
        isFalse,
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      final held = await _boundaryRgba(tester);
      expect(
        await _drawsFrame(tester, const Duration(milliseconds: 49)),
        isFalse,
      );
      expect(
        await _drawsFrame(tester, const Duration(milliseconds: 1)),
        isTrue,
      );

      await _pumpAnimator(
        tester,
        const GlitchAnimator(
          assetPath: _logoAsset,
          width: 116,
          seed: 3,
          animate: false,
        ),
      );
      await settleRaster(tester);
      expect(await _boundaryRgba(tester), held);
    } finally {
      tester.binding.resetInternalState();
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets(
    'a slow raster draws the same stepped frame',
    (tester) async {
      addTearDown(() => GlitchAnimator.rasterDelay = Duration.zero);

      Future<Uint8List> stepped(Duration delay) async {
        // The same animator configuration updates the state already on screen,
        // so the next capture would continue stepping the first one.
        await tester.pumpWidget(const SizedBox.shrink());
        GlitchAnimator.rasterDelay = delay;
        await _pumpAnimator(
          tester,
          const GlitchAnimator(assetPath: _logoAsset, width: 116, seed: 3),
        );
        await settleRaster(tester).timeout(const Duration(seconds: 5));
        await tester.pump(GlitchEffectState.stepInterval * 3);
        return _boundaryRgba(tester);
      }

      final quick = await stepped(Duration.zero);
      final slow = await stepped(const Duration(milliseconds: 700));
      expect(slow, quick);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );

  testWidgets('two animators schedule one frame per step', (tester) async {
    const half = Duration(milliseconds: 25);
    const first = GlitchAnimator(
      key: ValueKey('wordmark'),
      assetPath: _logoAsset,
      width: 116,
      seed: 3,
    );
    const second = GlitchAnimator(
      key: ValueKey('mascot'),
      assetPath: _mascotAsset,
      height: 80,
      seed: 9,
    );

    Widget column(List<Widget> children) => MaterialApp(
      theme: _theme,
      themeAnimationDuration: Duration.zero,
      home: Column(mainAxisSize: MainAxisSize.min, children: children),
    );

    await tester.pumpWidget(column(const [first]));
    await settleRaster(tester);
    expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isTrue);
    expect(await _drawsFrame(tester, half), isFalse);

    await tester.pumpWidget(column(const [first, second]));
    await settleRaster(tester);
    expect(
      find.descendant(
        of: find.byType(GlitchAnimator),
        matching: find.byType(CustomPaint),
      ),
      findsNWidgets(2),
    );

    var frames = 0;
    const slice = Duration(milliseconds: 5);
    var elapsed = Duration.zero;
    while (elapsed < const Duration(milliseconds: 100)) {
      if (await _drawsFrame(tester, slice)) frames += 1;
      elapsed += slice;
    }
    expect(frames, 2);
  });

  testWidgets('stops scheduling frames in a muted subtree', (tester) async {
    const animator = GlitchAnimator(assetPath: _logoAsset, width: 116, seed: 3);
    await _pumpAnimator(tester, animator);
    await settleRaster(tester);
    expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isTrue);

    await _pumpAnimator(tester, animator, enabled: false);
    expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isFalse);

    await _pumpAnimator(tester, animator);
    expect(await _drawsFrame(tester, GlitchEffectState.stepInterval), isTrue);
  });
}
