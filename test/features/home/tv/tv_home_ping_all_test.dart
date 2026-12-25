// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// K33: Ping all of a tile measures what the tile lists, and Favourites lists
// the favourites alone.

const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

/// A store that answers with the groups the screen shows, which the harness
/// hands the screen as a stream rather than writing them.
class _ServesGroups extends ConfigRepository {
  _ServesGroups(super.db, super.active, this.groups);

  final List<ProviderWithServers> groups;

  @override
  Future<List<ProviderWithServers>> loadProviders() async => groups;
}

void main() {
  setUpAll(loadAppFonts);

  for (final useRemoteShortcut in [false, true]) {
    testWidgets(
      'Favourites pings only its pool (shortcut: $useRemoteShortcut)',
      (tester) async {
        final vpn = FakeVpnService();
        await pumpHomeOver(
          tester,
          vpn: vpn,
          extraOverrides: [
            configRepositoryProvider.overrideWith(
              (ref) => _ServesGroups(
                ref.watch(appDatabaseProvider),
                ref.watch(activeConnectionProvider),
                homeGroups(),
              ),
            ),
          ],
        );
        await pressKeys(tester, [_right, _left]);
        await settleTv(tester);

        if (useRemoteShortcut) {
          await pressKeys(tester, [LogicalKeyboardKey.mediaPlayPause]);
        } else {
          await pressKeys(tester, [LogicalKeyboardKey.arrowDown, _right]);
          expect(focusedSpot(), const TvSpot(TvZone.ping).toString());
          await pressKeys(tester, [LogicalKeyboardKey.select]);
          expect(focusedSpot(), const TvSpot(TvZone.ping).toString());
        }
        await settleTv(tester);

        expect(
          [for (final links in vpn.pingedLinks) ...links],
          unorderedEquals([
            for (final server in exampleServers())
              if (server.favourite) server.rawLink,
          ]),
        );
        expect(vpn.pingedForCut, [true]);
      },
    );
  }
}
