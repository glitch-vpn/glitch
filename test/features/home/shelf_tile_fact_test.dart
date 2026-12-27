// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/features/home/presentation/shelf_tiles.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

/// The longest count of the six languages.
late final String _words;
const _first = 'Истекает через';
const _rest = '22\u00a0минуты';

Future<void> _pumpTile(
  WidgetTester tester, {
  required double width,
  int? ping = 187,
  bool wraps = true,
}) => pumpScreen(
  tester,
  Center(
    child: SizedBox(
      width: width,
      height: TvLayout.tileHeight,
      child: Material(
        child: ShelfTileContent(
          tile: ShelfTile(
            id: 1,
            name: 'Example VPN',
            factAt:
                (_) => (text: _words, tone: DeadlineTone.danger, wraps: wraps),
            pingMilliseconds: ping,
          ),
        ),
      ),
    ),
  ),
  locale: AppLocale.ru,
);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    final russian = await AppLocale.ru.build();
    _words = russian.subscription.expiresIn.minutes(n: 22);
  });

  testWidgets('a count wider than the room beside the ping breaks before its '
      'number, in the tile\'s own height', (tester) async {
    await _pumpTile(tester, width: 152);

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text(_rest)).dy,
      tester.getBottomLeft(find.text(_first)).dy,
    );
  });

  testWidgets('a count that fits stays on one line', (tester) async {
    await _pumpTile(tester, width: 200, ping: null);

    expect(find.text(_words), findsOneWidget);
    expect(find.text(_first), findsNothing);
  });

  testWidgets('any other fact keeps one line', (tester) async {
    await _pumpTile(tester, width: 152, wraps: false);

    expect(find.text(_words), findsOneWidget);
    expect(find.text(_first), findsNothing);
  });

  test('a tile grows with the text, its insets as they are', () {
    expect(TvLayout.tileSize(1), const Size(172, 72));
    expect(TvLayout.tileSize(1.5), const Size(246, 98));
    expect(TvLayout.tileSize(1.5, width: 152), const Size(216, 98));
  });
}
