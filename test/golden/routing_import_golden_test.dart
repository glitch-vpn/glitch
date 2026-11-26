// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/sources/routing_link_import.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';
import 'package:glitch_vpn/features/settings/application/routing_import_flow.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_import_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/panel_host.dart';
import '../support/pump_screen.dart';

/// The profile of the design's frames AS9, AP8 and AM11: «Spellbox routing»,
/// its nine rules, both geo files at one host, one resolver of each kind and a domain
/// strategy.
final _link = RoutingLinkImport(
  profileName: 'Spellbox routing',
  rules: const [
    RuleSpec(
      kind: RuleKind.domain,
      value: 'spellbox.io',
      outcome: RuleOutcome.proxy,
    ),
    RuleSpec(
      kind: RuleKind.app,
      value: 'com.example.browser',
      outcome: RuleOutcome.direct,
    ),
    RuleSpec(
      kind: RuleKind.geosite,
      value: 'netflix',
      outcome: RuleOutcome.proxy,
    ),
    RuleSpec(
      kind: RuleKind.ip,
      value: '0.0.0.0/0',
      outcome: RuleOutcome.direct,
    ),
    RuleSpec(
      kind: RuleKind.geosite,
      value: 'category-ads',
      outcome: RuleOutcome.reject,
    ),
    RuleSpec(kind: RuleKind.geoip, value: 'nl', outcome: RuleOutcome.proxy),
    RuleSpec(
      kind: RuleKind.keyword,
      value: 'stream',
      outcome: RuleOutcome.proxy,
    ),
    RuleSpec(
      kind: RuleKind.process,
      value: 'steam.exe',
      outcome: RuleOutcome.direct,
    ),
    RuleSpec(
      kind: RuleKind.ip,
      value: '192.168.0.0/16',
      outcome: RuleOutcome.direct,
    ),
  ],
  geoipUrl: 'https://cdn.jsdelivr.net/gh/geo/geoip.dat',
  geositeUrl: 'https://cdn.jsdelivr.net/gh/geo/geosite.dat',
  dnsServers: const ['https://dns.google/dns-query'],
  dnsDirectServers: const ['77.88.8.8'],
  domainStrategy: 'ipifnonmatch',
);

enum _State { filled, nameTaken, emptyName }

Future<void> _pump(
  WidgetTester tester, {
  required ShellMode mode,
  required ThemeVariant variant,
  required _State state,
}) async {
  final flow = RoutingImportFlow(
    link: _link,
    create:
        (link, name) async =>
            const Err<int, RepositoryFailure>(RuleGroupNameTaken()),
  );
  await pumpPanelHost(tester, mode: mode, variant: variant);
  final host = tester.element(find.byKey(const Key('panel-host-body')));
  unawaited(showRoutingImportPanel(host, flow: flow));
  await tester.pumpAndSettle();

  switch (state) {
    case _State.filled:
      break;
    case _State.nameTaken:
      await tester.tap(find.text(AppLocale.en.translations.addConfig.submit));
      await tester.pumpAndSettle();
    case _State.emptyName:
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
  }
}

void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      for (final state in _State.values) {
        // The two input states are drawn on the phone and the simple window;
        // the advanced drawer is the simple one.
        if (state != _State.filled && shell.key == 'advanced') continue;

        // Design golden: AS9 goldens/routing_import_filled_simple
        // Design golden: AP8 goldens/routing_import_filled_advanced
        // Design golden: AM11 goldens/routing_import_filled_mobile
        testWidgets('routing import ${state.name} ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await _pump(
            tester,
            mode: shell.value,
            variant: variant.value,
            state: state,
          );

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/routing_import_${state.name}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
