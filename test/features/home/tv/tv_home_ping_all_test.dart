// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// K33: Ping all of a tile measures what the tile lists, and Favourites lists
// the favourites alone.

const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('on Favourites measures the favourites and nothing else', (
    tester,
  ) async {
    final vpn = FakeVpnService();
    await pumpTvHome(tester, vpn: vpn);
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);

    await pressKeys(tester, [LogicalKeyboardKey.mediaPlayPause]);
    await settleTv(tester);

    expect(
      [for (final links in vpn.pingedLinks) ...links],
      unorderedEquals([
        for (final server in glitchServers())
          if (server.favourite) server.rawLink,
      ]),
    );
  });
}
