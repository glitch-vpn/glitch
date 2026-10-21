// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/glitch_sheet.dart';
import 'package:glitch_vpn/core/ui/provider_card.dart';
import 'package:glitch_vpn/core/ui/server_row.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_sheet.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/pump_screen.dart';

const _servers = <ProviderCardServer>[
  ProviderCardServer(
    id: 1,
    selected: true,
    data: ServerRowData(
      name: 'Amsterdam 1',
      protocol: ServerProtocol.vless,
      transport: 'tcp',
      countryCode: 'nl',
      pingMs: 87,
    ),
  ),
  ProviderCardServer(
    id: 2,
    data: ServerRowData(
      name: 'Amsterdam 1',
      protocol: ServerProtocol.vless,
      transport: 'xhttp',
      countryCode: 'de',
      pingMs: 320,
    ),
  ),
  ProviderCardServer(
    id: 3,
    data: ServerRowData(
      name: 'Amsterdam 1',
      protocol: ServerProtocol.amneziaWg,
      countryCode: 'fi',
    ),
  ),
];

void _noop() {}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('provider card ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ProviderCard(
                title: 'My configs',
                servers: _servers,
                expanded: true,
                layout: ServerListLayout.rows,
                updatedLabel: 'Updated: 06.07.2026',
                balancerLabel: 'Balancer',
                onToggleExpanded: () {},
                onToggleLayout: () {},
                onRefresh: () {},
                onMeasurePings: () {},
                onServerTap: (_) {},
              ),
            ),
          ),
        ),
        size: const Size(393, 620),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/provider_card_${variant.key}.png'),
      );
    });
  }

  testWidgets('provider card grid layout', (tester) async {
    await pumpScreen(
      tester,
      framed(
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ProviderCard(
              title: 'My configs',
              servers: _servers,
              expanded: true,
              layout: ServerListLayout.grid,
              onToggleExpanded: () {},
              onToggleLayout: () {},
              onServerTap: (_) {},
            ),
          ),
        ),
      ),
      size: const Size(393, 520),
    );

    await expectLater(
      find.byKey(frameKey),
      matchesGoldenFile('goldens/provider_card_grid.png'),
    );
  });

  for (final phase in ConnectionPhase.values) {
    testWidgets('connect button ${phase.name}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Center(
            child: ConnectButton(
              phase: phase,
              label:
                  phase == ConnectionPhase.connected ? 'DISCONNECT' : 'CONNECT',
              mascotSeed: 11,
              animate: false,
            ),
          ),
        ),
        size: const Size(393, 400),
        settle:
            phase != ConnectionPhase.connecting &&
            phase != ConnectionPhase.disconnecting,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/connect_${phase.name}.png'),
      );
    });
  }

  testWidgets('provider card grid layout with per-server menus', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      framed(
        ProviderCard(
          title: 'My configs',
          servers: _servers,
          expanded: true,
          layout: ServerListLayout.grid,
          onToggleExpanded: () {},
          onToggleLayout: () {},
          onMeasurePings: () {},
          onServerTap: (_) {},
          serverMenuItems:
              (_) => [
                GlitchMenuItem(label: 'Rename', onSelected: () {}),
                GlitchMenuItem(
                  label: 'Delete',
                  danger: true,
                  onSelected: () {},
                ),
              ],
        ),
      ),
    );

    await expectLater(
      find.byKey(frameKey),
      matchesGoldenFile('goldens/provider_card_grid_menu.png'),
    );
  });

  testWidgets('provider card with its options menu open', (tester) async {
    await pumpScreen(
      tester,
      framed(
        ProviderCard(
          title: 'My configs',
          servers: _servers,
          expanded: true,
          layout: ServerListLayout.rows,
          onToggleExpanded: () {},
          onToggleLayout: () {},
          onMeasurePings: () {},
          onServerTap: (_) {},
          menuItems: [
            GlitchMenuItem(
              icon: const AppIcons().rename,
              label: 'Rename',
              onSelected: () {},
            ),
            GlitchMenuItem(
              icon: const AppIcons().delete,
              label: 'Delete',
              danger: true,
              onSelected: () {},
            ),
          ],
        ),
      ),
      // The tap starts an ink ripple; with tickers muted it freezes at whatever
      // phase the frame caught, which is not reproducible.
      tickersEnabled: true,
    );

    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    expect(find.text('Rename'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    // The popover is a descendant of the trigger widget, so its item glyphs
    // match too; the trigger is the first.
    final trigger = tester.widget<Icon>(
      find
          .descendant(
            of: find.byType(GlitchOptionsMenu),
            matching: find.byType(Icon),
          )
          .first,
    );
    expect(trigger.color, GlitchColors.of(ThemeVariant.dark).mutedFg);

    // The popover lives in the app's overlay, above the framed subtree the
    // other goldens capture.
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/provider_card_menu_open.png'),
    );
  });

  testWidgets('balancer strategy menu marks its choice with a check', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      framed(
        Align(
          alignment: Alignment.topRight,
          child: GlitchOptionsMenu(
            size: 32,
            items: [
              GlitchMenuItem(label: 'Default', onSelected: () {}),
              GlitchMenuItem(
                label: 'Leastping',
                checked: true,
                onSelected: () {},
              ),
              GlitchMenuItem(label: 'Random', onSelected: () {}),
              GlitchMenuItem(label: 'Round robin', onSelected: () {}),
            ],
          ),
        ),
      ),
      // The tap starts an ink ripple; with tickers muted it freezes at whatever
      // phase the frame caught, which is not reproducible.
      tickersEnabled: true,
    );

    await tester.tap(find.byType(GlitchOptionsMenu));
    await tester.pumpAndSettle();

    // The trigger's glyph and the current choice's check.
    expect(find.byType(Icon), findsNWidgets(2));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/balancer_menu_open.png'),
    );
  });

  testWidgets('provider card renaming a server in place', (tester) async {
    await pumpScreen(
      tester,
      framed(
        ProviderCard(
          title: 'My configs',
          servers: _servers,
          expanded: true,
          layout: ServerListLayout.rows,
          onToggleExpanded: () {},
          onToggleLayout: () {},
          onMeasurePings: () {},
          onServerTap: (_) {},
          editingServerId: _servers.first.id,
          onServerRenamed: (_, _) {},
          onServerRenameCancelled: () {},
          serverMenuItems:
              (_) => [GlitchMenuItem(label: 'Rename', onSelected: () {})],
        ),
      ),
    );

    expect(find.byType(TextField), findsOneWidget);

    await expectLater(
      find.byKey(frameKey),
      matchesGoldenFile('goldens/provider_card_renaming.png'),
    );
  });

  for (final variant in goldenVariants.entries) {
    testWidgets('toast ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                GlitchToast(
                  type: GlitchToastType.info,
                  title: 'Configuration added',
                  message: 'Amsterdam 1 added',
                ),
                SizedBox(height: 16),
                GlitchToast(
                  type: GlitchToastType.warning,
                  title: 'Server not selected',
                  progress: 0.6,
                ),
                SizedBox(height: 16),
                GlitchToast(
                  type: GlitchToastType.danger,
                  message:
                      'Servers in "Glitch VPN" are rewritten on every '
                      'update',
                  progress: 0.2,
                ),
                SizedBox(height: 16),
                GlitchToast(
                  type: GlitchToastType.warning,
                  title: 'Deleting server',
                  message: 'Server Amsterdam 1 will be deleted in 3 seconds',
                  progress: 0.8,
                  actionLabel: 'Undo',
                  onAction: _noop,
                ),
              ],
            ),
          ),
        ),
        size: const Size(393, 520),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/toast_${variant.key}.png'),
      );
    });
  }

  testWidgets('add config sheet', (tester) async {
    await pumpScreen(
      tester,
      framed(
        Builder(
          builder:
              (context) => Align(
                alignment: Alignment.bottomCenter,
                child: GlitchSheet(
                  title: context.t.addConfig.title,
                  icon: context.tokens.icons.vpnLock,
                  body: AddConfigSheet(onSubmit: (_) async {}, onScanQr: () {}),
                ),
              ),
        ),
      ),
      size: const Size(393, 700),
    );

    await expectLater(
      find.byKey(frameKey),
      matchesGoldenFile('goldens/add_config_sheet.png'),
    );
  });
}
