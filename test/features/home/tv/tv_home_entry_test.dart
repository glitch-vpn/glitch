// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/features/home/presentation/pool_pane_head.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/fixtures.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// Where ↓ and OK lead from a tile, however fast the thumb is, and which tile
// Home opens on.

const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

final _labels = AppLocale.en.translations;

String _at(TvZone zone, [Object? key]) => TvSpot(zone, key).toString();

void main() {
  setUpAll(loadAppFonts);

  group('a fast hand', () {
    testWidgets('down 100 ms after reaching Favourites enters Favourites', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeysQuickly(tester, [_right, _left, _down]);

      // Favourites has its Auto, pinned under the head as a provider's is.
      expect(focusedSpot(), _at(TvZone.auto));
    });

    testWidgets('OK 100 ms after reaching Favourites enters it too', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeysQuickly(tester, [_right, _left, _select]);

      // Favourites has its Auto, pinned under the head as a provider's is.
      expect(focusedSpot(), _at(TvZone.auto));
    });

    testWidgets('down 100 ms after reaching Auto enters Auto', (tester) async {
      await pumpHomeOver(tester, selection: const SelectedServer(15));
      await pressKeysQuickly(tester, [_right, _left, _left, _down]);

      expect(focusedSpot(), _at(TvZone.auto));
    });
  });

  group('one server', () {
    testWidgets(
      'Home opens on Auto across every provider while it is in force',
      (tester) async {
        await pumpHomeOver(
          tester,
          groups: [
            manualGroupOf([savedServer(1, 'Only one')]),
          ],
          subscriptions: const {},
          selection: const SelectedAllProviders(),
        );

        expect(
          tester.widget<PoolPaneHead>(find.byType(PoolPaneHead)).name,
          _labels.serverSelection.auto.title,
        );
        await pressKeys(tester, [_down]);
        expect(focusedSpot(), _at(TvZone.auto));
      },
    );

    testWidgets(
      "Home opens on the provider's tile while its Auto is in force",
      (tester) async {
        await pumpHomeOver(
          tester,
          groups: [
            manualGroupOf([savedServer(1, 'Only one')]),
          ],
          subscriptions: const {},
          selection: SelectedBalancer.ofProvider(homeGroups().last.provider.id),
        );

        expect(
          tester.widget<PoolPaneHead>(find.byType(PoolPaneHead)).name,
          isNot(_labels.serverSelection.favourites),
        );
      },
    );
  });
}
