// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/home/application/auto_left_out.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';

import '../../../support/fixtures.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// K33: Auto across all providers opens one row Auto and under it the row «N
// servers left out», which OK expands.

const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

String? _spot() => FocusManager.instance.primaryFocus?.debugLabel;

String _at(TvZone zone, [Object? key]) => TvSpot(zone, key).toString();

void main() {
  setUpAll(loadAppFonts);

  testWidgets('down from Auto reaches the line, OK expands it, up leaves it', (
    tester,
  ) async {
    await pumpTvHome(
      tester,
      extraOverrides: [
        autoLeftOutProvider.overrideWithValue(
          LeftOutServers([savedServer(90, 'Legacy node', countryCode: 'nl')]),
        ),
      ],
    );
    await pressKeys(tester, [_right, _left, _left]);
    await settleTv(tester);
    await pressKeys(tester, [_down, _down]);

    expect(_spot(), _at(TvZone.leftOut));
    expect(find.text('Legacy node'), findsNothing);

    await pressKeys(tester, [_select]);

    expect(find.text('Legacy node'), findsOneWidget);
    expect(_spot(), _at(TvZone.leftOut));

    await pressKeys(tester, [_up]);
    expect(_spot(), _at(TvZone.auto));
  });
}
