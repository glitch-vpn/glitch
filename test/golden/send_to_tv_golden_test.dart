// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';

import '../support/fake_link_opener.dart';
import '../support/fake_sending_link.dart';
import '../support/fixtures.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';
import '../support/scan_flow.dart';

// K38's Send to TV in the add-config container: AS21-AS26 on the simple
// drawer, AP16 on the advanced one, AM25 and AM26 on the phone's sheet.

enum _State { form, wrongCode, expired, unreached, choose, sending, sent }

const _states = {
  ShellMode.desktopSimple: [
    // Design golden: AS21 goldens/send_to_tv_form_simple
    _State.form,
    // Design golden: AS22 goldens/send_to_tv_wrongCode_simple
    _State.wrongCode,
    // Design golden: AS26 goldens/send_to_tv_expired_simple
    _State.expired,
    // Design golden: AS25 goldens/send_to_tv_unreached_simple
    _State.unreached,
    // Design golden: AS23 goldens/send_to_tv_sending_simple
    _State.sending,
    // Design golden: AS24 goldens/send_to_tv_sent_simple
    _State.sent,
  ],
  // Design golden: AP16 goldens/send_to_tv_choose_advanced
  ShellMode.desktopAdvanced: [_State.choose],
  // Design golden: AM25 goldens/send_to_tv_choose_mobile
  // Design golden: AM26 goldens/send_to_tv_sent_mobile
  ShellMode.mobile: [_State.choose, _State.sent],
};

Future<void> _pumpSteps(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// What the frame has chosen: AS23 and AS24 a subscription, AP16, AM25 and
/// AM26 a server of the user's own.
String? _chosen(_State state, ShellMode mode) => switch (state) {
  _State.sending => 'Glitch VPN',
  _State.sent when mode == ShellMode.desktopSimple => 'Glitch VPN',
  _State.sent || _State.choose => 'Home router',
  _ => null,
};

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in _states.entries) {
      final shellName =
          goldenShells.entries
              .singleWhere((entry) => entry.value == shell.key)
              .key;
      for (final state in shell.value) {
        testWidgets('${state.name} $shellName ${variant.key}', (tester) async {
          final db = AppDatabase.inMemory();
          addTearDown(db.close);
          await seedSubscription(
            db,
            id: 2,
            name: 'Glitch VPN',
            url: 'https://glitch.example/sub/FAKE',
          );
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
                  ProviderWithServers(
                    provider: manualProvider,
                    servers: [
                      savedServer(5, 'Home router'),
                      savedServer(8, 'Office Frankfurt'),
                    ],
                  ),
                  ProviderWithServers(
                    provider: subscriptionProvider(2, 'Glitch VPN'),
                    servers: [
                      for (var i = 0; i < 30; i++)
                        savedServer(100 + i, 'g$i', providerId: 2),
                    ],
                  ),
                  ProviderWithServers(
                    provider: subscriptionProvider(3, 'Mug VPN'),
                    servers: [
                      for (var i = 0; i < 12; i++)
                        savedServer(200 + i, 'm$i', providerId: 3),
                    ],
                  ),
                ]),
              ),
            ],
          );

          final outcome = switch (state) {
            _State.wrongCode => const Err<SendingLink, LinkFailure>(
              LinkWrongCode(triesLeft: 2),
            ),
            _State.expired => const Err<SendingLink, LinkFailure>(
              LinkCodeExpired(),
            ),
            _State.unreached => const Err<SendingLink, LinkFailure>(
              LinkPeerNotReached(),
            ),
            _ => Ok<SendingLink, LinkFailure>(
              FakeSendingLink(hangs: state == _State.sending),
            ),
          };
          final flow = stubFlow(
            openSender: FakeLinkOpener.sending(outcome).opener,
          );
          unawaited(showAddConfigPanel(host.context, flow: flow));
          await _pumpSteps(tester);
          flow.openSendToTv();
          await _pumpSteps(tester);

          final sendToTv = flow.sendToTv!;
          // The frames' own values: AS25 types an address that is not the TV's,
          // AS22 and AM29 a code that is not its code.
          sendToTv.form.address.text =
              state == _State.unreached
                  ? '192.168.0.24:41873'
                  : '192.168.1.24:41873';
          sendToTv.form.code.text =
              state == _State.wrongCode ? 'K7Q-M2B' : 'K7Q-M2X';
          await _pumpSteps(tester);
          if (state == _State.form) {
            // Typing the code last leaves it focused, as AS21 draws it.
            await tester.enterText(find.byType(TextField).at(1), 'K7Q-M2X');
            await _pumpSteps(tester);
          } else {
            await sendToTv.connect();
            await _pumpSteps(tester);
          }
          final chosen = _chosen(state, shell.key);
          if (chosen != null) {
            // The sheet is still growing to the list when the first pump ends.
            await tester.pump(const Duration(seconds: 1));
            await tester.tap(find.text(chosen));
            await _pumpSteps(tester);
          }
          if (state == _State.sending || state == _State.sent) {
            unawaited(sendToTv.send());
            await _pumpSteps(tester);
          }

          // AS21 alone draws a focus; the frames after Connect draw none.
          if (state != _State.form) {
            FocusManager.instance.primaryFocus?.unfocus();
            // The border animates out over GlitchMotion.stateDuration, from the
            // frame after the focus goes.
            await tester.pump();
            await _pumpSteps(tester);
          }
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/send_to_tv_${state.name}_${shellName}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
