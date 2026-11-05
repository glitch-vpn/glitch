// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/data/repositories/route_target.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/settings/presentation/route_target_panel.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_settings_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/advanced_routing_host.dart';
import '../support/pump_screen.dart';

/// K16's named outcome as the Routing page draws it: the rules that route to a
/// server, a group, a chain and a server that is gone (NP20, NM29), the Route to
/// choice (NP21, NP22, NM31) and its chain (NP23, NM32), and What applies with
/// its ROUTE TO section.
void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;

  Future<void> pump(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant, {
    ServerSelection? selection,
  }) async {
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: mode,
      variant: variant,
      size: mode == ShellMode.mobile ? const Size(390, 1300) : null,
      overrides: advancedRoutingOverrides(
        repository: recordingRuleRepository(),
        variant: variant,
        selection: selection,
        state: routeRoutingState(),
        providers: routeProviders(),
      ),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester, frames: 12);
  }

  Future<void> openRouteTo(WidgetTester tester, {RouteTarget? initial}) async {
    showRouteTo(
      tester.element(find.byType(RoutingSettingsBody)),
      initial: initial,
      onChosen: (_) {},
    );
    await pumpFrames(tester, frames: 12);
  }

  Future<void> expectScreen(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      testWidgets('route rules ${shell.key} ${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/route_rules_$suffix.png'),
        );
      });

      if (shell.value == ShellMode.mobile) {
        testWidgets('route form ${shell.key} ${variant.key}', (tester) async {
          await pump(tester, shell.value, variant.value);
          await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text(labels.ruleOutcome.route).last);
          await pumpFrames(tester, frames: 12);
          await expectScreen(tester, 'route_form_$suffix');
        });
      }

      testWidgets('route to ${shell.key} ${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await openRouteTo(tester);
        await expectScreen(tester, 'route_to_$suffix');
      });

      testWidgets('route to server ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(tester, shell.value, variant.value);
        await openRouteTo(tester);
        await tester.tap(find.text('Glitch VPN').last);
        await pumpFrames(tester, frames: 12);
        await expectScreen(tester, 'route_to_server_$suffix');
      });

      testWidgets('route to chain ${shell.key} ${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await openRouteTo(
          tester,
          initial: const RouteTarget.chain([
            RouteHop(serverId: 101, label: 'Amsterdam'),
            RouteHop(serverId: 102, label: 'Frankfurt'),
          ]),
        );
        await expectScreen(tester, 'route_to_chain_$suffix');
      });

      testWidgets('what applies routes ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          selection: const SelectedAllProviders(),
        );
        await tester.tap(find.text(labels.preview.action).first);
        await pumpFrames(tester, frames: 12);
        await expectScreen(tester, 'route_whatapplies_$suffix');
      });
    }
  }
}
