// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// Where ↓ and OK lead from a tile, however fast the thumb is, and which tile
// Home opens on.

const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

String? _spot() => FocusManager.instance.primaryFocus?.debugLabel;

String _at(TvZone zone, [Object? key]) => TvSpot(zone, key).toString();

void main() {
  setUpAll(loadAppFonts);

  group('a fast hand', () {
    testWidgets('down 100 ms after reaching Favourites enters Favourites', (
      tester,
    ) async {
      await pumpTvHome(tester);
      await pressKeysQuickly(tester, [_right, _left, _down]);

      expect(_spot(), anyOf(_at(TvZone.server, 12), _at(TvZone.server, 15)));
    });

    testWidgets('OK 100 ms after reaching Favourites enters it too', (
      tester,
    ) async {
      await pumpTvHome(tester);
      await pressKeysQuickly(tester, [_right, _left, _select]);

      expect(_spot(), anyOf(_at(TvZone.server, 12), _at(TvZone.server, 15)));
    });

    testWidgets('down 100 ms after reaching Auto enters Auto', (tester) async {
      await pumpTvHome(tester, selection: const SelectedServer(15));
      await pressKeysQuickly(tester, [_right, _left, _left, _down]);

      expect(_spot(), _at(TvZone.auto));
    });
  });
}
