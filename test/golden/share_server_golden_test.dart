// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/home/presentation/share_server.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/copy_button.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// K29 in the three containers flow S draws it in: SS5 (the simple drawer, with
// ←), SP3 (the advanced drawer, without) and SM5 (the phone's sheet, the link
// just copied). The link is made up.
final _server = savedServer(7, 'Amsterdam 1').copyWith(
  rawLink:
      'vless://5f2c1e9a-7b3d-4c8e-9a61-2d4f8b0c3e75@ams1.example.net:443'
      '?security=reality&type=xhttp&sni=www.microsoft.com&fp=chrome'
      '#Amsterdam%201',
  transport: const Value('xhttp'),
);

// A server added from an AmneziaWG config, as the page's SHARED_CONFIG_SERVER
// draws it: the row that holds the text is «Config». The keys are made up.
final _configServer = savedServer(
  8,
  'Home router',
  protocol: ServerProtocol.amneziaWg,
).copyWith(
  rawLink:
      '[Interface]\nPrivateKey = yJ3kQm7vR2pX9wLc4tB8nF1hZ6sD0aGe5uKqWiYoTlE=\n'
      'Address = 10.8.0.2/32\nJc = 4\nJmin = 40\nJmax = 70\n[Peer]\n'
      'PublicKey = Hq8mN2rT5vX0bC7kL1pZ9wD4sF6gJ3yAeUiOoRtYuIc=\n'
      'Endpoint = 203.0.113.24:51820\nAllowedIPs = 0.0.0.0/0, ::/0',
);

void main() {
  setUpAll(loadAppFonts);

  for (final (:subject, :server, :shells) in [
    // Design golden: SS5 goldens/share_server_simple
    // Design golden: SP3 goldens/share_server_advanced
    // Design golden: SM5 goldens/share_server_mobile
    (subject: 'share', server: _server, shells: goldenShells),
    (
      subject: 'share_config',
      server: _configServer,
      shells: {'mobile': ShellMode.mobile},
    ),
  ]) {
    for (final variant in goldenVariants.entries) {
      for (final shell in shells.entries) {
        testWidgets('$subject ${shell.key} ${variant.key}', (tester) async {
          captureClipboard((_) {});

          await pumpPanelHost(
            tester,
            mode: shell.value,
            variant: variant.value,
            overrides: homeOverrides(
              vpn: FakeVpnService(),
              groups: [
                ProviderWithServers(
                  provider: manualProvider,
                  servers: [server],
                ),
              ],
            ),
          );
          await showPanelOverHost(
            tester,
            builder:
                (panelContext) => GlitchPanelContent(
                  title: AppLocale.en.translations.serverSelection.share,
                  focusesField: false,
                  onBack:
                      shell.value == ShellMode.desktopAdvanced ? null : () {},
                  body: ShareServerBody(server: server),
                ),
          );
          await precacheVisibleImages(tester, settle: false);
          await tester.pump(const Duration(milliseconds: 300));
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pump(const Duration(milliseconds: 100));

          if (shell.value == ShellMode.mobile) {
            await tester.tap(
              findIconButton(AppLocale.en.translations.accessibility.copy),
            );
            await tester.pump(const Duration(milliseconds: 300));
          } else {
            await tester.pump(const Duration(milliseconds: 400));
          }

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/${subject}_server_${shell.key}_${variant.key}.png',
            ),
          );
          await tester.pump(GlitchButton.copiedDuration);
        });
      }
    }
  }
}
