// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/painting.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_rules_section.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/advanced_routing_host.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing.entryLeftOut;

  Future<void> pumpRow(
    WidgetTester tester, {
    required ShellMode mode,
    required RuleSupportState support,
    VpnEngine? engine,
  }) => pumpScreen(
    tester,
    RuleRow(
      view: ruleView(1, RuleKind.domain, 'example.com', RuleOutcome.reject),
      displayValue: 'example.com',
      support: support,
      engine: engine,
      checked: false,
      showCheckbox: mode.isDesktop,
      onToggle: () {},
      onLongPress: () {},
      onTap: () {},
      onDelete: () {},
      onEdit: () {},
    ),
    mode: mode,
    size: const Size(600, 120),
  );

  for (final (engine, name) in [
    (VpnEngine.xray, 'Xray-Core'),
    (VpnEngine.mihomo, 'Mihomo'),
  ]) {
    for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
      testWidgets(
        'a rule $name ignores says so on $mode',
        (tester) async {
          await pumpRow(
            tester,
            mode: mode,
            support: RuleSupportState.notCarried,
            engine: engine,
          );

          expect(find.text(labels.engine(engine: name)), findsOneWidget);
          expect(find.text(labels.android), findsNothing);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.windows),
      );
    }
  }

  testWidgets(
    'a rule the engine carries has no note',
    (tester) async {
      await pumpRow(
        tester,
        mode: ShellMode.desktopAdvanced,
        support: RuleSupportState.supported,
        engine: VpnEngine.xray,
      );

      expect(find.textContaining('Not supported'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'Android keeps its own note',
    (tester) async {
      await pumpRow(
        tester,
        mode: ShellMode.mobile,
        support: RuleSupportState.notCarried,
        engine: VpnEngine.xray,
      );

      expect(find.text(labels.android), findsOneWidget);
      expect(find.text(labels.engine(engine: 'Xray-Core')), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
