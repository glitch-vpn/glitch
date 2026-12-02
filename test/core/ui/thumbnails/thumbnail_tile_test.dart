// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/selectable_button_semantics.dart';
import 'package:glitch_vpn/core/ui/thumbnails/home_style_thumbnail.dart';
import 'package:glitch_vpn/core/ui/thumbnails/thumbnail_tile.dart';
import 'package:glitch_vpn/data/db/tables.dart';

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
              thumbnail: HomeStyleThumbnail(style: style, desktop: false),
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
}
