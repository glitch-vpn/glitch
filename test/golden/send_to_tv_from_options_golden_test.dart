// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/home/application/qr_scan_flow.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/features/home/application/send_to_tv_from_options.dart';
import 'package:glitch_vpn/features/home/presentation/send_to_tv_from_options.dart';
import 'package:glitch_vpn/features/home/presentation/send_to_tv_step.dart';

import '../support/fake_link_opener.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_sending_link.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// Send to TV opened from a config's options. SM24 and SM26 the form
// with an own server and a subscription at the top, SM25 «To <TV>» with Send
// enabled, on the phone in its four themes; SS17 the form and SS18 «To <TV>»
// on the simple drawer, in two. The options menus that offer it are drawn by
// the server favourites' goldens (SM23, SS16, AM13, AS11) and the advanced
// home's (SP13, AP9).

enum _Frame { form, formWithCodeFocused, choose }

/// Which frames each shell draws, and which config each holds, by the shell's
/// name in `goldenShells`. The advanced table opens the same step in a drawer
/// of its own that the design draws no frame of, so it has none here.
const _frames = {
  'mobile': [
    // Design golden: SM24 goldens/send_to_tv_from_options_sm24_mobile
    (name: 'sm24', frame: _Frame.form, subscription: false),
    // Design golden: SM25 goldens/send_to_tv_from_options_sm25_mobile
    (name: 'sm25', frame: _Frame.choose, subscription: false),
    // Design golden: SM26 goldens/send_to_tv_from_options_sm26_mobile
    (name: 'sm26', frame: _Frame.form, subscription: true),
  ],
  'simple': [
    // Design golden: SS17 goldens/send_to_tv_from_options_ss17_simple
    (name: 'ss17', frame: _Frame.formWithCodeFocused, subscription: true),
    // Design golden: SS18 goldens/send_to_tv_from_options_ss18_simple
    (name: 'ss18', frame: _Frame.choose, subscription: true),
  ],
};

void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries.where(
    (entry) => _frames.containsKey(entry.key),
  )) {
    // The phone's frames are drawn in every theme, as the design does.
    final variants =
        shell.value.isDesktopScope ? goldenVariants : allThemeVariants;
    for (final variant in variants.entries) {
      for (final frame in _frames[shell.key]!) {
        testWidgets('${frame.name} ${variant.key}', (tester) async {
          final db = inMemoryStore();
          await seedSubscription(
            db,
            id: 2,
            name: 'Glitch VPN',
            url: 'https://glitch.example/sub/FAKE',
          );
          // The design's CHOSEN_OWN is an AmneziaWG server.
          final own = savedServer(
            5,
            'Abred New York',
            protocol: ServerProtocol.amneziaWg,
          );
          final host = await pumpPanelHost(
            tester,
            mode: shell.value,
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
              mode: shell.value,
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
              '${frame.name}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
