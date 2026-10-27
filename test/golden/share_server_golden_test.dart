// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/presentation/share_server.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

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

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      testWidgets('share ${shell.key} ${variant.key}', (tester) async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              return null;
            });
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null),
        );

        await pumpPanelHost(
          tester,
          mode: shell.value,
          variant: variant.value,
          overrides: homeOverrides(
            vpn: FakeVpnService(),
            groups: [
              ProviderWithServers(provider: manualProvider, servers: [_server]),
            ],
          ),
        );
        await showPanelOverHost(
          tester,
          builder:
              (panelContext) => GlitchPanelContent(
                title: AppLocale.en.translations.serverSelection.share,
                focusesField: false,
                onBack: shell.key == 'advanced' ? null : () {},
                body: ShareServerBody(server: _server),
              ),
        );
        await precacheVisibleImages(tester, settle: false);
        await tester.pump(const Duration(milliseconds: 300));
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump(const Duration(milliseconds: 100));

        if (shell.key == 'mobile') {
          await tester.tap(
            find.byWidgetPredicate(
              (widget) =>
                  widget is GlitchButton &&
                  widget.semanticLabel ==
                      AppLocale.en.translations.accessibility.copy,
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
        } else {
          await tester.pump(const Duration(milliseconds: 400));
        }

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/share_server_${shell.key}_${variant.key}.png',
          ),
        );
        await tester.pump(GlitchButton.copiedDuration);
      });
    }
  }
}
