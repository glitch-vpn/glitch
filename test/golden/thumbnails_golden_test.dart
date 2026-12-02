// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/thumbnails/connect_look_thumbnail.dart';
import 'package:glitch_vpn/core/ui/thumbnails/home_style_thumbnail.dart';
import 'package:glitch_vpn/core/ui/thumbnails/thumbnail_tile.dart';
import 'package:glitch_vpn/data/db/tables.dart';

import '../support/pump_screen.dart';

void _ignore() {}

Widget _picker(BuildContext context) {
  final tokens = context.tokens;
  return ColoredBox(
    color: tokens.colors.surface,
    child: Padding(
      padding: EdgeInsets.all(tokens.metrics.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.metrics.spacingMd,
        children: [
          ThumbnailTiles(
            children: [
              for (final style in [HomeStyle.button, HomeStyle.list])
                ThumbnailTile(
                  label: style.name,
                  selected: style == HomeStyle.button,
                  onTap: _ignore,
                  thumbnail: HomeStyleThumbnail(style: style, desktop: false),
                ),
            ],
          ),
          ThumbnailTiles(
            children: [
              for (final style in HomeStyle.values)
                ThumbnailTile(
                  label: style.name,
                  selected: style == HomeStyle.table,
                  onTap: _ignore,
                  thumbnail: HomeStyleThumbnail(style: style, desktop: true),
                ),
            ],
          ),
          ThumbnailTiles(
            children: [
              for (final look in ConnectLookChoice.values)
                ThumbnailTile(
                  label: look.name,
                  selected: look == ConnectLookChoice.powerComet,
                  onTap: _ignore,
                  thumbnail: ConnectLookThumbnail(look: look),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('K43 thumbnails ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(Builder(builder: _picker)),
        // A component frame holding one picker of each kind.
        size: const Size(390, 440),
        variant: variant.value,
        // The dog and the visor are baked off the frame; bounded frames let
        // them land.
        settle: false,
        tickersEnabled: true,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/thumbnails_${variant.key}.png'),
      );
    });
  }
}
