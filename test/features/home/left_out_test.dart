// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

/// A pool an xray-only build cannot carry whole: hysteria2 links beside links
/// xray carries.
List<ProviderWithServers> _pool() => [
  ProviderWithServers(
    provider: manualProvider,
    servers: [savedServer(1, 'Alpha', providerId: 1)],
  ),
  ProviderWithServers(
    provider: subscriptionProvider(2, 'Remote'),
    servers: [
      savedServer(2, 'Beta', providerId: 2),
      hysteriaServer(3, 'Hy1', providerId: 2),
      hysteriaServer(4, 'Hy2', providerId: 2),
    ],
  ),
];

List<ProviderWithServers> _starred() => [
  for (final group in _pool())
    ProviderWithServers(
      provider: group.provider,
      servers: [
        for (final server in group.servers)
          server.copyWith(favourite: server.name != 'Alpha'),
      ],
    ),
];

Future<void> _pumpPicker(WidgetTester tester) => pumpHome(
  tester,
  root: CustomScrollView(
    slivers: [
      ProviderChoiceBody(
        now: DateTime(2026, 8, 26),
        onOpen: (_) {},
        onDetails: (_) {},
        onShare: (_) {},
        onSendToTv: (_) {},
        onPicked: () {},
      ),
    ],
  ),
  overrides: [
    ...homeOverrides(
      vpn: FakeVpnService(engines: const {VpnEngine.xray}),
      groups: _pool(),
    ),
    homeControllerProvider.overrideWith(
      () => SelectedHomeController(const SelectedAllProviders()),
    ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the picker says nothing under Auto about servers left out', (
    tester,
  ) async {
    await _pumpPicker(tester);

    expect(find.textContaining('left out'), findsNothing);
    expect(find.text('Auto'), findsAtLeastNWidgets(1));
  });

  testWidgets(
    'the advanced table says nothing under Auto about servers left out',
    (tester) async {
      await pumpAdvancedHome(
        tester,
        db: inMemoryStore(),
        vpn: FakeVpnService(engines: const {VpnEngine.xray}),
        groups: _pool(),
        extra: [
          homeControllerProvider.overrideWith(
            () => SelectedHomeController(const SelectedAllProviders()),
          ),
        ],
      );

      expect(find.textContaining('left out'), findsNothing);
      expect(find.text('Auto'), findsAtLeastNWidgets(1));
    },
  );

  testWidgets('Favourites says nothing under its Auto about servers left out', (
    tester,
  ) async {
    await pumpAdvancedHome(
      tester,
      db: inMemoryStore(),
      vpn: FakeVpnService(engines: const {VpnEngine.xray}),
      groups: _starred(),
      extra: [
        homeControllerProvider.overrideWith(
          () => SelectedHomeController(
            const SelectedBalancer(GroupKey.favourites),
          ),
        ),
      ],
    );

    expect(find.textContaining('left out'), findsNothing);
  });
}
