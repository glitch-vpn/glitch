// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/selectable_button_semantics.dart';
import 'package:glitch/core/ui/thumbnails/home_style_thumbnail.dart';
import 'package:glitch/core/ui/thumbnails/thumbnail_tile.dart';
import 'package:glitch/data/db/tables.dart';

import '../../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  Widget tiles({
    required HomeStyle selected,
    required void Function(HomeStyle) onPick,
  }) {
    return Material(
      child: ThumbnailTiles(
        children: [
          for (final style in [HomeStyle.button, HomeStyle.list])
            ThumbnailTile(
              label: style.name,
              selected: style == selected,
              onTap: () => onPick(style),
              thumbnail: HomeStyleThumbnail.phone(style: style),
            ),
        ],
      ),
    );
  }

  testWidgets('a tile is 96 wide and a tap reports its own choice', (
    tester,
  ) async {
    final picked = <HomeStyle>[];
    await pumpScreen(
      tester,
      tiles(selected: HomeStyle.button, onPick: picked.add),
    );

    expect(tester.getSize(find.byType(ThumbnailTile).first).width, 96);

    await tester.tap(find.text('list'));
    await tester.pump();
    expect(picked, [HomeStyle.list]);
  });

  testWidgets('only the chosen tile says it is selected', (tester) async {
    await pumpScreen(tester, tiles(selected: HomeStyle.list, onPick: (_) {}));

    final selected = {
      for (final semantics in tester.widgetList<SelectableButtonSemantics>(
        find.byType(SelectableButtonSemantics),
      ))
        semantics.label: semantics.selected,
    };
    expect(selected, {'button': false, 'list': true});
  });

  testWidgets('one name too long for its tile turns the whole set into rows, '
      'the name beside its picture', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final picked = <String>[];
    await pumpScreen(
      tester,
      Material(
        child: ThumbnailTiles(
          children: [
            for (final name in ['Glitch', 'Fast Weather'])
              ThumbnailTile(
                label: name,
                selected: false,
                onTap: () => picked.add(name),
                thumbnail: const SizedBox.square(dimension: 32),
              ),
          ],
        ),
      ),
    );

    final short = tester.getRect(find.byType(ThumbnailTile).first);
    final long = tester.getRect(find.byType(ThumbnailTile).last);
    final metrics = tester.element(find.byType(ThumbnailTiles)).tokens.metrics;
    expect(long.top - short.bottom, metrics.spacingXs);
    expect(long.width, short.width);
    expect(
      tester.getRect(find.text('Glitch')).left - short.left,
      ThumbnailTile.insetIn(metrics) + 32 + metrics.spacingSm,
    );
    final name = tester.renderObject<RenderParagraph>(
      find.text('Fast Weather'),
    );
    expect(name.didExceedMaxLines, isFalse);

    await tester.tap(find.text('Fast Weather'));
    expect(picked, ['Fast Weather']);
  });

  testWidgets('tiles that share the width stand as rows by the same rule, the '
      'caption under its name', (tester) async {
    Future<void> pumpWidth(double width) => pumpScreen(
      tester,
      Material(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: ThumbnailTiles.filling(
              children: [
                for (final name in ['Glitch', 'Fast Weather'])
                  ThumbnailTile.captioned(
                    label: name,
                    caption: '$name caption',
                    selected: false,
                    onTap: () {},
                    thumbnail: const SizedBox.square(dimension: 32),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final tiles = find.byType(ThumbnailTile);

    await pumpWidth(300);
    final gap = tester.element(tiles.first).tokens.metrics.spacingSm;
    expect(tester.getRect(tiles.first).width, (300 - gap) / 2);
    expect(tester.getRect(tiles.last).top, tester.getRect(tiles.first).top);

    await pumpWidth(180);
    expect(tester.getRect(tiles.first).width, 180);
    expect(
      tester.getRect(find.text('Glitch caption')).left,
      tester.getRect(find.text('Glitch')).left,
    );
  });
}
