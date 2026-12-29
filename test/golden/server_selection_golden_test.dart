// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// The provider choice (SS3, SM3) and the servers of Example VPN (SS4, SM4) as flow
// S draws them; the advanced shell opens the same drawer.
final _now = DateTime(2026, 8, 26, 13, 4);

final _example = subscriptionProvider(2, 'Example VPN');

SavedServer _server(
  int id,
  String name,
  String country,
  int? ping, {
  ServerProtocol protocol = ServerProtocol.vless,
  String? transport = 'xhttp',
  String? security = 'tls',
  int providerId = 2,
}) => savedServer(
  id,
  name,
  protocol: protocol,
  countryCode: country,
  providerId: providerId,
).copyWith(
  lastPingMs: Value(ping),
  transport: Value(transport),
  rawLink:
      '${protocol.label}://id@server.example.invalid:443'
      '?${Uri(queryParameters: {if (transport != null) 'type': transport, if (security != null) 'security': security}).query}',
);

final _groups = [
  ProviderWithServers(
    provider: manualProvider,
    servers: [
      for (var id = 10; id < 40; id++)
        _server(id, 'Own $id', 'nl', 87, providerId: 1),
    ],
  ),
  ProviderWithServers(
    provider: _example,
    servers: [
      _server(40, 'Amsterdam 1', 'nl', 87, security: 'reality'),
      _server(
        41,
        'Sindre Germany',
        'de',
        320,
        protocol: ServerProtocol.trojan,
        transport: 'httpupgrade',
      ),
      _server(
        42,
        'Ragadas Helsinki 4',
        'fi',
        720,
        transport: 'tcp',
        security: null,
      ),
      _server(
        43,
        'Abred New York',
        'us',
        null,
        protocol: ServerProtocol.amneziaWg,
        transport: null,
      ),
    ],
  ),
  ProviderWithServers(
    provider: subscriptionProvider(3, 'SecureNet VPN'),
    servers: [
      for (var id = 50; id < 100; id++)
        _server(id, 'Net $id', 'se', 87, providerId: 3),
    ],
  ),
  ProviderWithServers(
    provider: subscriptionProvider(4, 'SpeedyVPN'),
    servers: [
      for (var id = 100; id < 200; id++)
        _server(id, 'Speedy $id', 'pl', 87, providerId: 4),
    ],
  ),
];

/// The pages draw Example VPN twice: with 17 of 20 GB in the provider choice
/// and with the limit reached, a refill date and an ended plan in its summary.
Map<int, SubscriptionWithProvider> _subscriptionsFor({required bool summary}) =>
    {
      2:
          summary
              ? subscriptionWithProvider(
                providerId: 2,
                providerName: 'Example VPN',
                trafficUp: 20 * gb,
                trafficTotal: 20 * gb,
                expiresAt: DateTime(2026, 8),
                refillAt: DateTime(2026, 8, 12),
                lastSuccessAt: DateTime(2026, 8, 26, 13, 4),
                supportUrl: 'https://glitch.example/support',
                webPageUrl: 'https://glitch.example/account',
              )
              : subscriptionWithProvider(
                providerId: 2,
                providerName: 'Example VPN',
                trafficUp: 17 * gb,
                trafficTotal: 20 * gb,
              ),
      3: subscriptionWithProvider(
        providerId: 3,
        providerName: 'SecureNet VPN',
        trafficUp: (2.3 * gb).round(),
        trafficTotal: 30 * gb,
      ),
      4: subscriptionWithProvider(
        providerId: 4,
        providerName: 'SpeedyVPN',
        trafficUp: 20 * gb,
        trafficTotal: 20 * gb,
      ),
    };

final _providerGroups = [
  ProviderWithServers(
    provider: manualProvider,
    servers: [
      for (final server in _groups.first.servers)
        server.copyWith(
          favourite: server.id < 14,
          lastPingMs: Value(server.id == 10 ? 24 : 87),
        ),
    ],
  ),
  ProviderWithServers(
    provider: _example.copyWith(lastUsedAt: Value(DateTime(2026, 8, 25))),
    servers: _groups[1].servers,
  ),
  _groups[2],
  _groups[3],
];

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      for (final (subject, servers) in [
        // Design golden: SS3 goldens/server_selection_providers_simple
        // Design golden: SM3 goldens/server_selection_providers_mobile
        ('providers', false),
        // Design golden: SS4 goldens/server_selection_servers_simple
        // Design golden: SM4 goldens/server_selection_servers_mobile
        ('servers', true),
        ('refused', true),
        ('own', false),
      ]) {
        testWidgets('$subject ${shell.key} ${variant.key}', (tester) async {
          await pumpPanelHost(
            tester,
            mode: shell.value,
            variant: variant.value,
            overrides: [
              clockProvider.overrideWithValue(() => _now),
              ...homeOverrides(
                vpn: FakeVpnService(),
                groups: subject == 'providers' ? _providerGroups : _groups,
                subscriptions: _subscriptionsFor(summary: servers)..addAll({
                  if (subject == 'refused')
                    2: subscriptionWithProvider(
                      providerId: 2,
                      state: SubscriptionState.rejected,
                      lastSuccessAt: _now,
                      refusalText:
                          'Your subscription has expired. Renew at https://pay.example/plan',
                    ),
                }),
              ),
              homeControllerProvider.overrideWith(
                () => SelectedHomeController(
                  servers
                      ? SelectedBalancer.ofProvider(2)
                      : SelectedServer(_groups[1].servers.first.id),
                ),
              ),
            ],
          );

          await showPanelOverHost(
            tester,
            builder:
                (panelContext) =>
                    subject == 'own'
                        ? GlitchPanelContent.slivers(
                          title: manualProvider.name,
                          onBack: () {},
                          slivers: [
                            ServerChoiceBody(
                              group: ProviderGroupKey(manualProvider.id),
                              onShare: (_) {},
                              onSendToTv: (_) {},
                              onPicked: () {},
                            ),
                          ],
                        )
                        : servers
                        ? GlitchPanelContent.slivers(
                          title: _example.name,
                          onBack: () {},
                          slivers: [
                            ServerChoiceBody(
                              group: ProviderGroupKey(_example.id),
                              onShare: (_) {},
                              onSendToTv: (_) {},
                              onPicked: () {},
                            ),
                          ],
                        )
                        : GlitchPanelContent.slivers(
                          title: 'Choose a provider',
                          actions: providerChoiceActions(panelContext),
                          slivers: [
                            ProviderChoiceBody(
                              onOpen: (_) {},
                              onDetails: (_) {},
                              onShare: (_) {},
                              onSendToTv: (_) {},
                              onPicked: () {},
                            ),
                          ],
                        ),
          );
          // The flags load after the panel opens, and a frame is drawn at rest:
          // the container asks for focus a few frames after it opens, so it is
          // taken back only once that has happened.
          await precacheVisibleImages(tester, settle: false);
          await tester.pump(const Duration(milliseconds: 300));
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump(const Duration(milliseconds: 400));

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/server_selection_${subject}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
