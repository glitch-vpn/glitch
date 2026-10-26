// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/connect_action_button.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/advanced_home.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

// SP1 and SP2 as flow S draws them: the servers table and the details column.
// The same data as K12's sample, with the counts the rows make.

SavedServer _server(
  int id,
  String name,
  int providerId,
  int ping,
  ServerProtocol protocol,
  String transport,
  DateTime added,
) => savedServer(
  id,
  name,
  protocol: protocol,
  countryCode: 'nl',
  providerId: providerId,
).copyWith(
  lastPingMs: Value(ping),
  transport: Value(transport),
  addedAt: added,
);

final _streamGuard = [
  _server(
    11,
    'BrightWave',
    2,
    1800,
    ServerProtocol.vmess,
    'ws',
    DateTime(2026, 3, 15),
  ),
  _server(
    12,
    'SecureWeb',
    2,
    1700,
    ServerProtocol.trojan,
    'h2',
    DateTime(2026, 6, 20),
  ),
  _server(
    13,
    'DataShield',
    2,
    2100,
    ServerProtocol.vless,
    'ws',
    DateTime(2027, 9, 10),
  ),
];
final _secureNet = [
  _server(
    21,
    'Drexel',
    3,
    1400,
    ServerProtocol.vless,
    'ws',
    DateTime(2026, 11),
  ),
  _server(
    22,
    'NordShield',
    3,
    1600,
    ServerProtocol.vmess,
    'h2',
    DateTime(2026, 12, 5),
  ),
  _server(
    23,
    'QuantumGuard',
    3,
    2000,
    ServerProtocol.trojan,
    'ws',
    DateTime(2027, 1, 12),
  ),
];
final _privacyLink = [
  _server(
    31,
    'CyberGuard',
    4,
    1500,
    ServerProtocol.vmess,
    'tcp',
    DateTime(2026, 4, 22),
  ),
];

List<ProviderWithServers> _groups({required bool streamGuardFirst}) {
  final stream = ProviderWithServers(
    provider: subscriptionProvider(2, 'StreamGuard VPN'),
    servers: _streamGuard,
  );
  final net = ProviderWithServers(
    provider: subscriptionProvider(3, 'SecureNet Pro'),
    servers: _secureNet,
  );
  final privacy = ProviderWithServers(
    provider: subscriptionProvider(4, 'PrivacyLink', folded: true),
    servers: _privacyLink,
  );
  return [
    ProviderWithServers(provider: manualProvider, servers: const []),
    if (streamGuardFirst) ...[
      stream,
      net,
      privacy,
    ] else ...[
      net,
      stream,
      privacy,
    ],
  ];
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final (name, connected) in [('idle', false), ('connected', true)]) {
      testWidgets('advanced home $name ${variant.key}', (tester) async {
        final vpn = FakeVpnService();
        await pumpScreen(
          tester,
          GlitchShell(
            selected: ShellDestination.home,
            onSelected: (_) {},
            onToggleTheme: () {},
            onMinimize: () {},
            onClose: () {},
            connectAction: ConnectAction.connect,
            body: const AdvancedHome(animateMascot: false, mascotSeed: 11),
          ),
          mode: ShellMode.desktopAdvanced,
          variant: variant.value,
          // The connect button's loader and the store's streams keep the tree
          // busy, and Riverpod only delivers them on live tickers.
          settle: false,
          tickersEnabled: true,
          overrides: [
            ...homeOverrides(
              vpn: vpn,
              groups: _groups(streamGuardFirst: connected),
              subscriptions: {
                for (final (id, fetched) in [
                  (2, DateTime(2026, 6, 20)),
                  (3, DateTime(2026, 11)),
                  (4, DateTime(2026, 4, 22)),
                ])
                  id: subscriptionWithProvider(
                    providerId: id,
                    lastSuccessAt: fetched,
                  ),
              },
            ),
            if (connected)
              homeControllerProvider.overrideWith(
                () => SelectedHomeController(
                  SelectedServer(_streamGuard.first.id),
                ),
              ),
          ],
        );
        await pumpFrames(tester);

        if (connected) {
          vpn.emit(VpnStatus.connected);
          await pumpFrames(tester);
          vpn.emitStats(VpnStats.now(4404019, 439398, 1438000));
          vpn.emitExternalIp(
            ipv4: '198.51.100.43',
            ipv6: '2001:db8:381:76cb::',
          );
          await pumpFrames(tester);
        }
        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);

        await expectLater(
          find.byType(GlitchShell),
          matchesGoldenFile('goldens/advanced_home_${name}_${variant.key}.png'),
        );
      });
    }
  }
}
