// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_strip.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_summary_card.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _server = LiveNode(
  name: 'Amsterdam 1',
  countryCode: 'nl',
  protocol: ServerProtocol.vless,
  rawLink: 'vless://uuid@fasgot.example.com:443',
  transport: 'xhttp',
  provider: subscriptionProvider(2, 'Glitch VPN'),
);

final _stats = VpnStats.now(4404019, 439398, 23 * 60000 + 58000);

const _reported = AddressReported('198.51.100.43');
const _reportedIpv6 = AddressReported('2001:db8:381:76cb::');

final _states = <String, ConnectionInfo>{
  'connected': ConnectionInfo(
    phase: ConnectionPhase.connected,
    node: _server,
    stats: _stats,
    ipv4: _reported,
    ipv6: _reportedIpv6,
  ),
  'connecting': ConnectionInfo(
    phase: ConnectionPhase.connecting,
    node: _server,
    stats: null,
    ipv4: const AddressUnavailable(AddressPhrase.pending),
    ipv6: const AddressUnavailable(AddressPhrase.pending),
  ),
  'disconnected': ConnectionInfo(
    phase: ConnectionPhase.disconnected,
    node: _server,
    stats: null,
    ipv4: const AddressUnavailable(AddressPhrase.pending),
    ipv6: const AddressUnavailable(AddressPhrase.pending),
  ),
  'unsupported': ConnectionInfo(
    phase: ConnectionPhase.connected,
    node: _server,
    stats: _stats,
    ipv4: const AddressUnavailable(AddressPhrase.unsupported),
    ipv6: const AddressUnavailable(AddressPhrase.unsupported),
  ),
  'not-selected': const ConnectionInfo(
    phase: ConnectionPhase.disconnected,
    node: null,
    stats: null,
    ipv4: AddressUnavailable(AddressPhrase.pending),
    ipv6: AddressUnavailable(AddressPhrase.pending),
  ),
};

void main() {
  setUpAll(loadAppFonts);

  // The strip is the advanced page's body width, 1180 less the rail; the card
  // the phone's 358 column inside its 16 screen edges.
  const stripFrame = Size(1124, 40);
  const cardFrame = Size(390, 400);

  for (final state in _states.entries) {
    for (final variant in goldenVariants.entries) {
      testWidgets('connection strip ${state.key} ${variant.key}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          framed(const ConnectionStrip()),
          mode: ShellMode.desktopAdvanced,
          size: stripFrame,
          variant: variant.value,
          overrides: [
            connectionInfoProvider(
              ConnectionSelection.none,
            ).overrideWithValue(state.value),
          ],
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/connection_strip_advanced_${state.key}_${variant.key}.png',
          ),
        );
      });

      testWidgets('connection card ${state.key} ${variant.key}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          framed(
            const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: ConnectionSummaryCard(),
              ),
            ),
          ),
          size: cardFrame,
          variant: variant.value,
          overrides: [
            connectionInfoProvider(
              ConnectionSelection.none,
            ).overrideWithValue(state.value),
          ],
        );

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/connection_card_mobile_${state.key}_${variant.key}.png',
          ),
        );
      });
    }
  }
}
