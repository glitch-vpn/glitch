// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glyph_slot.dart';

/// An app's icon in a circle: the installed app's own artwork, clipped. Until
/// it arrives, and for an app with none, the disc is `surface3` with a `border`
/// ring and the App kind's grid glyph in `muted-fg` — 16 in the 32, 12 in the
/// 24, and none in the 16, where a glyph would not read (the design's `AppIcon`).
class AppIcon extends StatelessWidget {
  const AppIcon({required this.size, this.artwork, super.key});

  /// 32 in the picker, 24 in Standard's rows, 16 before an Advanced rule's value.
  final double size;
  final Uint8List? artwork;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final diameter = size * scale;
    final artwork = this.artwork;
    final glyph = switch (size) {
      32 => 16.0,
      24 => 12.0,
      _ => null,
    };

    return SizedBox.square(
      dimension: diameter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.surface3,
          shape: BoxShape.circle,
          border: Border.all(color: tokens.colors.border, width: scale),
        ),
        child:
            artwork != null
                ? ClipOval(
                  child: Image.memory(
                    artwork,
                    width: diameter,
                    height: diameter,
                    cacheWidth:
                        (diameter * MediaQuery.devicePixelRatioOf(context))
                            .round(),
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                  ),
                )
                : glyph == null
                ? null
                : GlyphSlot(
                  icon: tokens.icons.layoutGrid,
                  size: glyph,
                  box: size,
                  color: tokens.colors.mutedFg,
                ),
      ),
    );
  }
}
