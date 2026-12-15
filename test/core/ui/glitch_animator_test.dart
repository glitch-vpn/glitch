// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_theme.dart';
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

void main() {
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

    final art = find.descendant(
      of: find.byType(GlitchAnimator),
      matching: find.byType(CustomPaint),
    );
    expect(art, paints..something((method, _) => method == #drawImageRect));
    expect(art, paintsExactlyCountTimes(#saveLayer, 0));
  });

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
