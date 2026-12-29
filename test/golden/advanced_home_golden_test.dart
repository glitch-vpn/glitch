// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/advanced_home.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/advanced_home_harness.dart'
    show advancedHomeContainer, rightClickOn, wideAdvancedWindow;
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
  // A link xray carries, so the Auto line names xray's strategy.
  rawLink: xrayCarriedLink(protocol.label, name),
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
    'httpupgrade',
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

/// SP34's server: the connected one, on a link that skips the certificate check.
final _unverified = _streamGuard.first.copyWith(
  rawLink: 'hysteria2://fake@203.0.113.60:8443?insecure=1',
  protocol: ServerProtocol.hysteria2,
  transport: const Value(null),
);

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
const _secureNetId = 3;
final _homeRouter = savedServer(
  10,
  'Home router',
  providerId: manualProvider.id,
  countryCode: 'nl',
).copyWith(lastPingMs: const Value(24));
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

List<ProviderWithServers> _groups({
  required bool streamGuardFirst,
  Set<int> favourites = const {},
  List<SavedServer> ownServers = const [],
  SavedServer? leading,
}) {
  List<SavedServer> marked(List<SavedServer> servers) => [
    for (final server in servers)
      server.copyWith(favourite: favourites.contains(server.id)),
  ];

  final stream = ProviderWithServers(
    provider: subscriptionProvider(2, 'StreamGuard VPN'),
    servers: marked([leading ?? _streamGuard.first, ..._streamGuard.skip(1)]),
  );
  final net = ProviderWithServers(
    provider: subscriptionProvider(3, 'SecureNet Pro'),
    servers: marked(_secureNet),
  );
  final privacy = ProviderWithServers(
    provider: subscriptionProvider(4, 'PrivacyLink', folded: true),
    servers: marked(_privacyLink),
  );
  return [
    ProviderWithServers(provider: manualProvider, servers: ownServers),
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

// The starred servers of flow S's favourites: SecureWeb, NordShield, CyberGuard.
const _favouriteIds = {12, 22, 31};

// K4's advanced footer sample: three rows and four more, none of the rest low.
final _moment = DateTime(2026, 8, 1, 12);

final _subscriptions = {
  for (final subscription in [
    meteredSubscription(
      2,
      'Example VPN',
      16,
      refillAt: DateTime(2026, 8, 12, 12),
      lastSuccessAt: DateTime(2026, 6, 20),
    ),
    meteredSubscription(
      3,
      'Eazy VPN',
      5,
      refillAt: DateTime(2026, 8, 30, 12),
      lastSuccessAt: DateTime(2026, 11),
    ),
    meteredSubscription(
      4,
      'Not A VPN',
      20,
      expiresAt: DateTime(2026, 8, 4, 12),
      refillAt: DateTime(2026, 8, 30, 12),
      lastSuccessAt: DateTime(2026, 4, 22),
    ),
    for (final (id, name) in [
      (5, 'StreamGuard VPN'),
      (6, 'SecureNet Pro'),
      (7, 'PrivacyLink'),
      (8, 'Amsterdam 1'),
    ])
      meteredSubscription(id, name, 3, refillAt: DateTime(2026, 8, 30, 12)),
  ])
    subscription.providerId: subscription,
};

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final (name, connected, size) in [
      ('refused', false, null),
      ('idle', false, null),
      // Design golden: SP2 goldens/advanced_home_connected
      ('connected', true, null),
      ('connected_wide', true, wideAdvancedWindow),
      // Design golden: SP34 goldens/advanced_home_unverified
      ('unverified', true, null),
    ]) {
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
            body: const AdvancedHome(animate: false),
          ),
          mode: ShellMode.desktopAdvanced,
          size: size,
          variant: variant.value,
          // The connect button's loader and the store's streams keep the tree
          // busy, and Riverpod only delivers them on live tickers.
          settle: false,
          tickersEnabled: true,
          overrides: [
            ...homeOverrides(
              vpn: vpn,
              groups: _groups(
                streamGuardFirst: connected,
                favourites: _favouriteIds,
                leading: name == 'unverified' ? _unverified : null,
              ),
              subscriptions: {
                ..._subscriptions,
                if (name == 'refused')
                  _secureNetId: subscriptionWithProvider(
                    providerId: _secureNetId,
                    providerName: 'SecureNet Pro',
                    state: SubscriptionState.rejected,
                    refusalText: 'Renew at https://pay.example/plan',
                  ),
              },
            ),
            clockProvider.overrideWithValue(() => _moment),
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

        if (name == 'refused') {
          expect(
            find.text('Renew at https://pay.example/plan'),
            findsOneWidget,
          );
        }
        final longest = find.text('trojan tls httpupgrade', findRichText: true);
        expect(
          tester.renderObject<RenderParagraph>(longest.first).didExceedMaxLines,
          isFalse,
        );
        await expectLater(
          find.byType(GlitchShell),
          matchesGoldenFile('goldens/advanced_home_${name}_${variant.key}.png'),
        );
      });
    }
  }

  // SP1, SP7 and SP8: the lit line, the server's options, one server's ping;
  // SP11 and SP12: Favourites' Automatic chip in use, a server picked in
  // Favourites and selected only there; SP13: an own server's options, with Send
  // to TV; AP9: a subscription group's options.
  for (final variant in goldenVariants.entries) {
    for (final name in [
      // Design golden: SP1 goldens/advanced_home_favourites
      'favourites',
      // Design golden: SP7 goldens/advanced_home_options
      'options',
      // Design golden: SP8 goldens/advanced_home_pinging
      'pinging',
      // Design golden: SP10 goldens/advanced_home_empty
      'empty',
      'favourites_auto',
      // Design golden: SP12 goldens/advanced_home_favourites_picked
      'favourites_picked',
      // Design golden: SP13 goldens/advanced_home_options_own
      'options_own',
      // Design golden: AP9 goldens/advanced_home_options_group
      'options_group',
    ]) {
      testWidgets('advanced home $name ${variant.key}', (tester) async {
        final vpn = FakeVpnService();
        final gate = vpn.pingGate = Completer<void>();
        addTearDown(() {
          if (!gate.isCompleted) gate.complete();
        });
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
          // The ping gate and the loader never settle, and the menu's reveal
          // and the hover fills run on tickers Riverpod needs live as well.
          settle: false,
          tickersEnabled: true,
          overrides: [
            ...homeOverrides(
              vpn: vpn,
              groups: _groups(
                streamGuardFirst: false,
                favourites:
                    name == 'empty' || name == 'options_group'
                        ? const {}
                        : _favouriteIds,
                ownServers: [if (name == 'options_own') _homeRouter],
              ),
              subscriptions: {
                ..._subscriptions,
                // Account and Support stand in a menu only where the
                // subscription gave a link.
                if (name == 'options_group')
                  _secureNetId: meteredSubscription(
                    _secureNetId,
                    'SecureNet Pro',
                    5,
                    refillAt: DateTime(2026, 8, 30, 12),
                    lastSuccessAt: DateTime(2026, 11),
                    supportUrl: 'https://securenet.example.com/support',
                    webPageUrl: 'https://securenet.example.com/account',
                  ),
              },
            ),
            clockProvider.overrideWithValue(() => _moment),
            ...switch (name) {
              'favourites_auto' => [
                homeControllerProvider.overrideWith(
                  () => SelectedHomeController(
                    const SelectedBalancer(GroupKey.favourites),
                  ),
                ),
              ],
              'favourites_picked' => [
                homeControllerProvider.overrideWith(
                  () => SelectedHomeController(
                    SelectedServer(
                      _secureNet[1].id,
                      pickedFrom: GroupKey.favourites,
                    ),
                  ),
                ),
              ],
              _ => const <Override>[],
            },
          ],
        );
        await pumpFrames(tester);

        switch (name) {
          case 'favourites':
            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
            );
            addTearDown(mouse.removePointer);
            await mouse.addPointer(location: Offset.zero);
            await mouse.moveTo(tester.getCenter(find.text('QuantumGuard')));
          case 'options':
            await rightClickOn(tester, find.text('QuantumGuard'));
          case 'options_own':
            await rightClickOn(tester, find.text('Home router'));
          case 'options_group':
            // With no favourites and no own servers the first menu of the table
            // is the first group's head.
            await tester.tap(find.byType(GlitchOptionsMenu).first);
          case 'pinging':
            unawaited(
              advancedHomeContainer(tester)
                  .read(homeControllerProvider.notifier)
                  .measureServerPing(_secureNet.last),
            );
          case 'empty' || 'favourites_auto' || 'favourites_picked':
            break;
        }
        await pumpFrames(tester);
        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);

        await expectLater(
          // The open menu stands in the overlay, above the shell.
          name.startsWith('options')
              ? find.byType(MaterialApp)
              : find.byType(GlitchShell),
          matchesGoldenFile('goldens/advanced_home_${name}_${variant.key}.png'),
        );
      });
    }
  }
}
