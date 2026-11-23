// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';

// Flow T's Home as K32 and K33 draw it, at 960×540 in the four themes. The
// choice in force is Glitch VPN's Auto; connected, the tunnel runs through
// Amsterdam 1.

const _right = LogicalKeyboardKey.arrowRight;
const _left = LogicalKeyboardKey.arrowLeft;
const _down = LogicalKeyboardKey.arrowDown;

Future<void> _expectGolden(WidgetTester tester, String name, String theme) =>
    expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tv_home_${name}_$theme.png'),
    );

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) {
  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('$name $label, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pump(tester, variant.value);
        await _expectGolden(tester, name, variant.key);
      });
    });
  }
}

void main() {
  setUpAll(loadAppFonts);

  // TV1: the D-pad starts on the mascot, the one main action.
  _frames('tv1', 'Home, not connected', (tester, variant) async {
    await pumpTvHome(tester, variant: variant);
  });

  // TV4: connected, the focus where it was; Auto is the choice, Amsterdam 1
  // the live node.
  _frames('tv4', 'Home, connected', (tester, variant) async {
    await pumpTvHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
  });

  // TV8: the D-pad on the Glitch VPN tile, its servers already under the shelf.
  _frames('tv8', 'the D-pad on a tile', (tester, variant) async {
    await pumpTvHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right]);
    await settleTv(tester);
  });

  // TV9: down in the list on Amsterdam 2, the shelf folded into its strip and
  // the countries into their flags.
  _frames('tv9', 'down in the list', (tester, variant) async {
    await pumpTvHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _down, _down, _down]);
    await settleTv(tester);
  });

  // TV12: the D-pad in the countries column, on Germany: the column has
  // unfolded and the list followed it.
  _frames('tv12', 'on a country', (tester, variant) async {
    await pumpTvHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _down, _down, _left, _down]);
    await settleTv(tester);
  });

  // TV14: Favourites with the D-pad on its second server: its Auto pinned under
  // the head as a provider's is, then the starred servers, each with its
  // provider.
  _frames('tv14', 'Favourites, on its second server', (tester, variant) async {
    await pumpTvHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);
    for (var step = 0; step < 3; step++) {
      await pressKeys(tester, [_down]);
      await settleTv(tester);
    }
  });

  // TV35: ten subscriptions, the D-pad far right on the last tile: the row has
  // slid under the focus and stopped at its end, a cut tile fades at the left.
  _frames('tv35', 'ten subscriptions, the last tile', (tester, variant) async {
    await pumpTvHome(
      tester,
      variant: variant,
      groups: tvGroups(many: true),
      subscriptions: tvSubscriptions(many: true),
      connected: true,
      liveServerId: 11,
    );
    await pressKeys(tester, [
      _right,
      for (var tile = 0; tile < 9; tile++) _right,
    ]);
    await settleTv(tester);
  });

  // TV59: the D-pad on a long own server's row: its name has slid part of the
  // way to its end, the hidden sides faded. A run never settles, so the pump
  // stops at a fixed time inside it.
  _frames('tv59', 'a long name running', (tester, variant) async {
    final own = tvGroups().last;
    await pumpTvHome(
      tester,
      variant: variant,
      groups: [
        ...tvGroups().take(2),
        ProviderWithServers(
          provider: own.provider,
          servers: [
            savedServer(
              31,
              'Office in Frankfurt behind the second router',
              providerId: 1,
            ),
            ...own.servers.skip(1),
          ],
        ),
      ],
    );
    await pressKeys(tester, [_right, _right, _right, _down, _down]);
    await settleTv(tester);
    await tester.pump(const Duration(milliseconds: 1500));
  });
}
