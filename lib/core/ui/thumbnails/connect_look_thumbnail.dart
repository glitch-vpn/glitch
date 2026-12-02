// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/db/tables.dart';
import '../../theme/glitch_tokens.dart';
import '../baked_svg.dart';
import '../connect_looks/mascot_look.dart';
import '../glitch_surface.dart';
import '../glyph_slot.dart';

/// A Connect look in miniature, idle (K43), on a 56 plate of `bg` in a
/// `border` ring as the Home thumbnails stand: the mascot at D 40 without its
/// word, or Power Comet's track round its sign at 16. Every look takes the
/// same plate, so a tile is the same size for any look the list grows to.
///
/// A pixel-wide stripe of the dog vanishes at 40, so the dog takes
/// `mascotThumbnailDog` and the visor's frame `accentBlueFg`.
class ConnectLookThumbnail extends StatelessWidget {
  const ConnectLookThumbnail({required this.look, super.key});

  final ConnectLookChoice look;

  static const _plate = 56.0;
  static const _dogWidth = 40.0;
  static const _cometInset = 8.0;
  static const _cometTrack = 2.0;
  static const _cometSign = 16.0;

  /// The artwork's own proportions: the dog's box is 535.69 by 608.94, and the
  /// visor, drawn on a 168 by 84 sheet over a dog of that width, sits
  /// [_visorTop] of the dog's width below its top.
  static const _dogAspect = 535.69 / 608.94;
  static const _visorWidthRatio = 1.2;
  static const _visorHeightRatio = 0.6;
  static const _visorTop = 0.2946;
  static const _lensHeightRatio = 0.9;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundControl);
    final size = _plate * scale;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.colors.bg,
            borderRadius: radius,
          ),
          position: DecorationPosition.background,
          child: DecoratedBox(
            decoration: surfaceRing(tokens.colors.border, radius, scale),
            position: DecorationPosition.foreground,
            child: ClipRRect(
              borderRadius: radius,
              child: switch (look) {
                ConnectLookChoice.glitchDog => _dog(tokens, scale),
                ConnectLookChoice.powerComet => _comet(tokens, scale),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _dog(GlitchTokens tokens, double scale) {
    final width = _dogWidth * scale;
    final height = width / _dogAspect;
    final visor = Size(width * _visorWidthRatio, width * _visorHeightRatio);

    return Center(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: BakedSvg(
                assetPath: MascotLook.mascotAsset,
                color: tokens.colors.mascotThumbnailDog,
              ),
            ),
            Positioned(
              left: (width - visor.width) / 2,
              top: _visorTop * width,
              width: visor.width,
              height: visor.height,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    right: 0,
                    height: visor.height * _lensHeightRatio,
                    child: BakedSvg(
                      assetPath: MascotLook.headsetCoverAsset,
                      color: tokens.colors.accentBgBlue,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: BakedSvg(
                      assetPath: MascotLook.headsetOutlineAsset,
                      color: tokens.colors.accentBlueFg,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _comet(GlitchTokens tokens, double scale) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: EdgeInsets.all(_cometInset * scale),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: tokens.colors.border,
                width: _cometTrack * scale,
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ),
        GlyphSlot(
          icon: tokens.icons.power,
          size: _cometSign,
          color: tokens.colors.accentBlueFg,
        ),
      ],
    );
  }
}
