// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_theme.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch/glitch_animator.dart';
import 'package:glitch_vpn/core/ui/glitch/glitch_effect_state.dart';

import '../../support/settle_raster.dart';

const _logoAsset = 'assets/images/logo_static.svg';
const _mascotAsset = 'assets/images/dog.svg';
const _logoAspect = 182 / 38;
const _mascotAspect = 535.69 / 608.94;

/// Built once: `MaterialApp` animates between two unequal [ThemeData], and a
/// theme rebuilt per pump leaves that animation running under every assertion
/// about the animator's own ticker.
final _theme = glitchTheme(ThemeVariant.dark);

Future<void> _pumpAnimator(WidgetTester tester, GlitchAnimator animator) async {
  await tester.pumpWidget(
    MaterialApp(theme: _theme, home: Center(child: animator)),
  );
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

  /// A running ticker is invisible to a picture: a still frame and an animating
  /// one differ only in whether a frame callback is registered, which is what
  /// `hasRunningAnimations` reads. It covers the whole tree, so the animator has
  /// to be the only thing in it that animates — see `_theme`.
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

    testWidgets('turning it on starts the ticker', (tester) async {
      await pumpWithAnimate(tester, on: false);
      await settleRaster(tester);
      expect(tester.hasRunningAnimations, isFalse);

      await pumpWithAnimate(tester, on: true);

      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('turning it off stops the ticker', (tester) async {
      await pumpWithAnimate(tester, on: true);
      await settleRaster(tester);
      expect(tester.hasRunningAnimations, isTrue);

      await pumpWithAnimate(tester, on: false);

      expect(tester.hasRunningAnimations, isFalse);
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

    testWidgets('turning it on stops the ticker', (tester) async {
      await pumpWithHeld(tester, on: false);
      await settleRaster(tester);
      expect(tester.hasRunningAnimations, isTrue);

      await pumpWithHeld(tester, on: true);

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('turning it off starts the ticker', (tester) async {
      await pumpWithHeld(tester, on: true);
      await settleRaster(tester);
      expect(tester.hasRunningAnimations, isFalse);

      await pumpWithHeld(tester, on: false);

      expect(tester.hasRunningAnimations, isTrue);
    });
  });
}
