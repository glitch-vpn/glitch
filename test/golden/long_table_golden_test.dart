// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_motion.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/home/presentation/advanced_home.dart';
import 'package:glitch/features/home/presentation/servers_table.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

// The servers table scrolled into a provider's servers, whose row holds under
// the columns' names.

const _streamGuard = 2;

List<ProviderWithServers> _groups({bool folded = false}) => [
  for (final (id, name, servers) in [
    (_streamGuard, 'StreamGuard VPN', 50),
    (3, 'PrivacyLink', 9),
    (4, 'SpeedyVPN', 18),
  ])
    ProviderWithServers(
      provider: subscriptionProvider(
        id,
        name,
        folded: folded && id == _streamGuard,
      ),
      servers: [
        for (var index = 0; index < servers; index++)
          savedServer(
            id * 100 + index,
            '${const ['Frankfurt', 'Helsinki', 'London'][index % 3]} '
            '${index + 1}',
            providerId: id,
            protocol:
                index.isEven ? ServerProtocol.vless : ServerProtocol.trojan,
            countryCode: const ['de', 'fi', 'gb'][index % 3],
          ).copyWith(
            lastPingMs: Value(112 + index * 13),
            transport: Value(index.isEven ? 'xhttp' : 'ws'),
          ),
      ],
    ),
];

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final (name, scrolled, folds) in [
      // Design golden: SP50 goldens/long_table_held
      ('held', 30 * 32.0, false),
      // Design golden: SP52 goldens/long_table_pushed
      ('pushed', 50 * 32.0 + 16, false),
      // Design golden: SP53 goldens/long_table_folded
      ('folded', 300.0, true),
    ]) {
      testWidgets('a long table $name ${variant.key}', (tester) async {
        final groups = StreamController<List<ProviderWithServers>>();
        addTearDown(groups.close);
        groups.add(_groups());
        await pumpScreen(
          tester,
          GlitchShell(
            selected: ShellDestination.home,
            onSelected: (_) {},
            onToggleTheme: () {},
            onMinimize: () {},
            onClose: () {},
            body: const AdvancedHome(animate: false),
          ),
          mode: ShellMode.desktopAdvanced,
          variant: variant.value,
          settle: false,
          tickersEnabled: true,
          overrides: homeOverrides(
            vpn: FakeVpnService(),
            groups: const [],
            groupsStream: groups.stream,
          ),
        );
        await pumpFrames(tester);

        final scrollView = find.descendant(
          of: find.byType(ServersTable),
          matching: find.byType(CustomScrollView),
        );
        final head = find.text('StreamGuard VPN');
        final place =
            tester.getCenter(head).dy - 20 - tester.getTopLeft(scrollView).dy;
        tester
            .state<ScrollableState>(
              find.descendant(
                of: scrollView,
                matching: find.byType(Scrollable),
              ),
            )
            .position
            .jumpTo(place + scrolled);
        await pumpFrames(tester);
        await tester.pump(GlitchMotion.stateDuration);
        if (folds) {
          groups.add(_groups(folded: true));
          await pumpFrames(tester);
        }
        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);

        await expectLater(
          find.byType(GlitchShell),
          matchesGoldenFile('goldens/long_table_${name}_${variant.key}.png'),
        );
      });
    }
  }
}
