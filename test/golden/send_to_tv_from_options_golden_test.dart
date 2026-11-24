// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/home/application/qr_scan_flow.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/features/home/application/send_to_tv_from_options.dart';
import 'package:glitch_vpn/features/home/presentation/send_to_tv_from_options.dart';
import 'package:glitch_vpn/features/home/presentation/send_to_tv_step.dart';
import 'package:glitch_vpn/features/home/presentation/server_selection_panel.dart';

import '../support/fake_link_opener.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_sending_link.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// Send to TV opened from a config's options. SM24 and SM26 the form
// with an own server and a subscription at the top, SM25 «To <TV>» with Send
// enabled, on the phone in its four themes; SS17 the form and SS18 «To <TV>»
// on the simple drawer, in two. The options menus that offer it are drawn by
// the server favourites' goldens (SM23, SS16, SP13).

enum _Frame { form, formWithCodeFocused, choose }

/// Which frame each shell draws, and which config it holds.
const _frames = {
  ShellMode.mobile: [
    (name: 'sm24', frame: _Frame.form, subscription: false),
    (name: 'sm25', frame: _Frame.choose, subscription: false),
    (name: 'sm26', frame: _Frame.form, subscription: true),
  ],
  ShellMode.desktopSimple: [
    (name: 'ss17', frame: _Frame.formWithCodeFocused, subscription: true),
    (name: 'ss18', frame: _Frame.choose, subscription: true),
  ],
};

void main() {
  setUpAll(loadAppFonts);

  _menuFrames();

  for (final shell in _frames.entries) {
    final variants =
        shell.key == ShellMode.mobile ? allThemeVariants : goldenVariants;
    for (final variant in variants.entries) {
      for (final frame in shell.value) {
        testWidgets('${frame.name} ${variant.key}', (tester) async {
          final db = inMemoryStore();
          await seedSubscription(
            db,
            id: 2,
            name: 'Glitch VPN',
            url: 'https://glitch.example/sub/FAKE',
          );
          final own = savedServer(5, 'Abred New York');
          final host = await pumpPanelHost(
            tester,
            mode: shell.key,
            variant: variant.value,
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              subscriptionRepositoryProvider.overrideWithValue(
                SubscriptionRepository(db),
              ),
              configGroupsProvider.overrideWith(
                (ref) => Stream.value([
                  ProviderWithServers(provider: manualProvider, servers: [own]),
                  ProviderWithServers(
                    provider: subscriptionProvider(2, 'Glitch VPN'),
                    servers: [
                      for (var i = 0; i < 30; i++)
                        savedServer(100 + i, 'g$i', providerId: 2),
                    ],
                  ),
                ]),
              ),
            ],
          );

          final options = SendToTvFromOptions(
            choice:
                frame.subscription
                    ? subscriptionSendChoice(
                      SubscriptionRepository(db),
                      2,
                      'Glitch VPN',
                    )
                    : serverSendChoice(own),
            open:
                FakeLinkOpener.sending(
                  Ok(FakeSendingLink(peerName: 'Mi TV Stick')),
                ).opener,
            scanner: FakeQrScanner([const ScannerReady()]),
            scanHost: QrScanHost(),
          );
          addTearDown(options.dispose);
          unawaited(
            showGlitchPanel<void>(
              host.context,
              mode: shell.key,
              rebuildOn: options,
              builder:
                  (panelContext) => sendToTvFromOptionsContent(
                    panelContext,
                    options,
                    onClose: () {},
                    onBack: () {},
                  ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));

          if (frame.frame == _Frame.choose) {
            options.flow.form.address.text = '192.168.1.24:41873';
            options.flow.form.code.text = 'K7Q-M2X';
            await options.flow.connect();
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          }
          if (frame.frame == _Frame.formWithCodeFocused) {
            await tester.tap(find.byType(TextField).at(1));
          }
          // The focused border animates in over the state duration.
          await tester.pump(const Duration(seconds: 1));

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/send_to_tv_from_options_'
              '${frame.name}_${_shellName(shell.key)}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}

// SM23: an own server's options by a long press, Send to TV after Share.
void _menuFrames() {
  for (final variant in allThemeVariants.entries) {
    testWidgets('sm23 ${variant.key}', (tester) async {
      await pumpPanelHost(
        tester,
        variant: variant.value,
        overrides: homeOverrides(
          vpn: FakeVpnService(),
          groups: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [
                savedServer(10, 'Home lab', countryCode: 'nl'),
                savedServer(11, 'Office', countryCode: 'de'),
              ],
            ),
          ],
        ),
      );
      await showPanelOverHost(
        tester,
        builder:
            (panelContext) => GlitchPanelContent(
              title: 'My own servers',
              onBack: () {},
              body: ServerChoiceBody(
                group: ProviderGroupKey(manualProvider.id),
                now: DateTime(2026, 8, 26, 13, 4),
                onShare: (_) {},
                onSendToTv: (_) {},
                onPicked: () {},
              ),
            ),
      );
      await precacheVisibleImages(tester, settle: false);
      await tester.longPress(find.text('Office'));
      await tester.pump(const Duration(milliseconds: 400));
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/send_to_tv_from_options_sm23_mobile_${variant.key}.png',
        ),
      );
    });
  }
}

String _shellName(ShellMode mode) =>
    goldenShells.entries.singleWhere((entry) => entry.value == mode).key;
