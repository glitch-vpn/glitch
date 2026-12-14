// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/advanced_home.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// SS6, SM8 and SP4 as flow S draws them: Auto across all providers is the
// selection, xray runs the pool and the line under the Auto row is opened on
// the links it cannot carry.
final _now = DateTime(2026, 8, 26, 13, 4);

SavedServer _carried(int id, String name, String country, int ping) =>
    savedServer(id, name, providerId: 2).copyWith(
      rawLink: xrayCarriedLink('vless', name.replaceAll(' ', '')),
      countryCode: Value(country),
      lastPingMs: Value(ping),
      transport: const Value('xhttp'),
    );

final _groups = [
  ProviderWithServers(provider: manualProvider, servers: const []),
  ProviderWithServers(
    provider: subscriptionProvider(2, 'Example VPN'),
    servers: [
      _carried(40, 'Amsterdam 1', 'nl', 87),
      _carried(41, 'Sindre Germany', 'de', 320),
      hysteriaServer(
        42,
        'Kaspar Frankfurt',
        providerId: 2,
        countryCode: 'de',
        ping: 150,
      ),
      hysteriaServer(
        43,
        'Mira Istanbul',
        providerId: 2,
        countryCode: 'tr',
        ping: 410,
      ),
      hysteriaServer(
        44,
        'Nordlys Chicago',
        providerId: 2,
        countryCode: 'us',
        ping: 560,
      ),
    ],
  ),
  ProviderWithServers(
    provider: subscriptionProvider(3, 'SecureNet VPN'),
    servers: [_carried(50, 'Net 50', 'se', 87).copyWith(providerId: 3)],
  ),
];

List<Override> _overrides() => [
  ...homeOverrides(vpn: FakeVpnService(), groups: _groups),
  homeControllerProvider.overrideWith(
    () => SelectedHomeController(const SelectedAllProviders()),
  ),
];

Future<void> _openLeftOut(WidgetTester tester) async {
  await tester.tap(
    find.text(AppLocale.en.translations.serverSelection.auto.leftOut(n: 3)),
  );
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      // Design golden: SS6 goldens/left_out_simple
      // Design golden: SP4 goldens/left_out_advanced
      // Design golden: SM8 goldens/left_out_mobile
      testWidgets('left out ${shell.key} ${variant.key}', (tester) async {
        if (shell.value == ShellMode.desktopAdvanced) {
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
            mode: shell.value,
            variant: variant.value,
            // The mascot animates forever, so no settle; Riverpod delivers the
            // store's streams only on live tickers.
            settle: false,
            tickersEnabled: true,
            overrides: _overrides(),
          );
          await pumpFrames(tester);
          await _openLeftOut(tester);
        } else {
          await pumpPanelHost(
            tester,
            mode: shell.value,
            variant: variant.value,
            overrides: _overrides(),
          );
          await showPanelOverHost(
            tester,
            builder:
                (panelContext) => GlitchPanelContent.slivers(
                  title: 'Choose a provider',
                  actions: providerChoiceActions(panelContext),
                  slivers: [
                    ProviderChoiceBody(
                      now: _now,
                      onOpen: (_) {},
                      onDetails: (_) {},
                      onShare: (_) {},
                      onSendToTv: (_) {},
                      onPicked: () {},
                    ),
                  ],
                ),
          );
          await precacheVisibleImages(tester, settle: false);
          await tester.pump(const Duration(milliseconds: 300));
          await _openLeftOut(tester);
        }
        await precacheVisibleImages(tester, settle: false);
        await tester.pump(const Duration(milliseconds: 400));

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/left_out_${shell.key}_${variant.key}.png'),
        );
      });
    }
  }
}
