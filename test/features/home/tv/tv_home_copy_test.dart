// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// The words K33 draws where a list has nothing to say and where Auto counts
// its pool.

const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

final _labels = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('an empty Favourites is one line saying so', (tester) async {
    await pumpHomeOver(
      tester,
      groups: [
        ProviderWithServers(
          provider: homeGroups().first.provider,
          servers: [
            for (final server in glitchServers())
              server.copyWith(favourite: false),
          ],
        ),
      ],
      subscriptions: const {},
    );
    await pressKeys(tester, [_right, _left]);
    await settleTv(tester);

    // The tile's meta and the list's line.
    expect(find.text(_labels.serverSelection.noFavourites), findsNWidgets(2));
  });

  testWidgets(
    'an empty Favourites tile reads No favourites, not a zero count',
    (tester) async {
      await pumpHomeOver(
        tester,
        groups: [
          ProviderWithServers(
            provider: homeGroups().first.provider,
            servers: [
              for (final server in glitchServers())
                server.copyWith(favourite: false),
            ],
          ),
        ],
        subscriptions: const {},
      );

      expect(find.text(_labels.serverSelection.noFavourites), findsOneWidget);
      expect(
        find.text(_labels.serverSelection.serverCount(n: 0)),
        findsNothing,
      );
    },
  );

  for (final count in [1, 30]) {
    testWidgets('Auto names a pool of $count as the plural says', (
      tester,
    ) async {
      await pumpHomeOver(
        tester,
        selection: const SelectedAllProviders(),
        extraOverrides: [
          liveConnectionProvider.overrideWithValue(LiveBalancedPool(count)),
        ],
      );

      expect(
        find.text(_labels.connectionInfo.live.balancing(n: count)),
        findsOneWidget,
      );
    });
  }
}
