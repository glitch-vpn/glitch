// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/db/tables.dart';
import '../../theme/glitch_tokens.dart';
import '../baked_svg.dart';
import '../connect_looks/mascot_look.dart';
import '../glyph_slot.dart';
import 'thumbnail_plate.dart';

/// A Connect look in miniature, idle (K43), on a 56 plate of `bg` in a
/// `border` ring as the Home thumbnails stand: the mascot at D 40 without its
/// word, or Power Comet's track round its sign at 16. Every look takes the
/// same plate, so a tile is the same size for any look the list grows to.
class ConnectLookThumbnail extends StatelessWidget {
  const ConnectLookThumbnail({required this.look, super.key});

  final ConnectLookChoice look;

  static const _plate = 56.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ThumbnailPlate(
      size: Size.square(_plate * tokens.metrics.scale),
      radius: BorderRadius.circular(tokens.metrics.roundControl),
      child: switch (look) {
        ConnectLookChoice.glitchDog => const _DogThumbnail(),
        ConnectLookChoice.powerComet => const _CometThumbnail(),
      },
    );
  }
}

/// A pixel-wide stripe of the dog vanishes at 40, so the dog takes
/// `mascotThumbnailDog` and the visor's frame `accentBlueFg`.
class _DogThumbnail extends StatelessWidget {
  const _DogThumbnail();

  static const _dogWidth = 40.0;

  /// The artwork's own proportions: the dog's box is 535.69 by 608.94. The
  /// headset's frame and lens are cut to their ink and K43 draws them at 1.2
  /// of the dog's own scale, so each is a rectangle as a fraction of the dog's
  /// width.
  static const _dogAspect = 535.69 / 608.94;
  static const _frame = _Placement(
    left: 0.0658,
    top: 0.3048,
    width: 0.8640,
    height: 0.4008,
  );
  static const _lens = _Placement(
    left: 0.0815,
    top: 0.3218,
    width: 0.8328,
    height: 0.3670,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final width = _dogWidth * tokens.metrics.scale;

    return Center(
      child: SizedBox(
        width: width,
        height: width / _dogAspect,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: BakedSvg(
                assetPath: MascotLook.mascotAsset,
                color: tokens.colors.mascotThumbnailDog,
              ),
            ),
            _lens.place(
              width,
              BakedSvg(
                assetPath: MascotLook.headsetCoverAsset,
                color: tokens.colors.accentBgBlue,
              ),
            ),
            _frame.place(
              width,
              BakedSvg(
                assetPath: MascotLook.headsetOutlineAsset,
                color: tokens.colors.accentBlueFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A rectangle as fractions of the dog's width.
class _Placement {
  const _Placement({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final double left;
  final double top;
  final double width;
  final double height;

  Widget place(double dogWidth, Widget child) => Positioned(
    left: left * dogWidth,
    top: top * dogWidth,
    width: width * dogWidth,
    height: height * dogWidth,
    child: child,
  );
}

class _CometThumbnail extends StatelessWidget {
  const _CometThumbnail();

  static const _inset = 8.0;
  static const _track = 2.0;
  static const _sign = 16.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: EdgeInsets.all(_inset * scale),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: tokens.colors.border,
                width: _track * scale,
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ),
        GlyphSlot(
          icon: tokens.icons.power,
          size: _sign,
          color: tokens.colors.accentBlueFg,
        ),
      ],
    );
  }
}
