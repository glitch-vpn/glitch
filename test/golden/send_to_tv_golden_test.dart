// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/application/send_to_tv_flow.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';

import '../support/fixtures.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// K38's Send to TV in the add-config container: AS21-AS26 on the simple
// drawer, AP16 on the advanced one, AM25 and AM26 on the phone's sheet.

class _Tv implements SendLink {
  _Tv({this.hangs = false});

  final bool hangs;

  @override
  String get peerName => 'Mi TV Stick';

  @override
  Future<void> get listenerEnded => Completer<void>().future;

  @override
  Future<Result<void, LinkFailure>> send(Uint8List payload) =>
      hangs
          ? Completer<Result<void, LinkFailure>>().future
          : Future.value(const Ok(null));

  @override
  Future<void> close() async {}
}

enum _State { form, wrongCode, expired, unreached, choose, sending, sent }

const _states = {
  ShellMode.desktopSimple: [
    _State.form,
    _State.wrongCode,
    _State.expired,
    _State.unreached,
    _State.sending,
    _State.sent,
  ],
  ShellMode.desktopAdvanced: [_State.choose],
  ShellMode.mobile: [_State.form, _State.choose, _State.sent],
};

Future<void> _pumpSteps(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

SendChoice _glitch() => SendChoice(
  key: 'glitch',
  name: 'Glitch VPN',
  read: () async => 'https://glitch.example/sub/FAKE',
);

void main() {
  setUpAll(loadAppFonts);

  for (final variant in allThemeVariants.entries) {
    for (final shell in _states.entries) {
      final shellName =
          goldenShells.entries
              .singleWhere((entry) => entry.value == shell.key)
              .key;
      for (final state in shell.value) {
        testWidgets('${state.name} $shellName ${variant.key}', (tester) async {
          final db = AppDatabase.inMemory();
          addTearDown(db.close);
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
            _State.wrongCode => const Err<SendLink, LinkFailure>(
              LinkWrongCode(triesLeft: 2),
            ),
            _State.expired => const Err<SendLink, LinkFailure>(
              LinkCodeExpired(),
            ),
            _State.unreached => const Err<SendLink, LinkFailure>(
              LinkPeerNotReached(),
            ),
            _ => Ok<SendLink, LinkFailure>(_Tv(hangs: state == _State.sending)),
          };
          final flow = AddConfigFlow(
            addSubscription:
                (url, {onCreated, cancelled}) async =>
                    const Err(ProviderNameEmpty()),
            deleteSubscription: (_) async => const Ok(null),
            addConfigs:
                (_) async => const AddConfigOutcome(
                  added: 0,
                  duplicates: 0,
                  rejected: [],
                  unstored: [],
                ),
            readLink: (text) async => ImportedSubscription(text.trim()),
            openSendLink:
                ({required address, required port, required code}) async =>
                    outcome,
          );
          unawaited(showAddConfigPanel(host.context, flow: flow));
          await _pumpSteps(tester);
          flow.openSendToTv();
          await _pumpSteps(tester);

          final sending = flow.sendToTv!;
          sending.address.text = '192.168.1.24:41873';
          sending.code.text = 'K7Q-M2X';
          await _pumpSteps(tester);
          if (state != _State.form) {
            await sending.connect();
            await _pumpSteps(tester);
          }
          if (state == _State.sending || state == _State.sent) {
            sending.choose(_glitch());
            unawaited(sending.send());
            await _pumpSteps(tester);
          }
          if (state == _State.choose && shell.key == ShellMode.mobile) {
            sending.choose(_glitch());
            await _pumpSteps(tester);
          }

          FocusManager.instance.primaryFocus?.unfocus();
          await _pumpSteps(tester);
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
