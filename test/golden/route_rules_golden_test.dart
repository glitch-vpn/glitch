// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/route_target_line.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/settings/presentation/routing_settings_body.dart';
import 'package:glitch/i18n/translations.g.dart';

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

  /// Route to as the rule form's step: from an empty form set to Server, or from
  /// the chain rule's edit.
  Future<void> openRouteTo(
    WidgetTester tester,
    ShellMode mode, {
    bool chain = false,
  }) async {
    if (chain) {
      final tokens = tester.element(find.byType(RoutingSettingsBody)).tokens;
      await tester.tap(
        mode.isDesktopScope
            ? find.byIcon(tokens.icons.rename).at(2)
            : find.text('work.example.com'),
      );
    } else {
      await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
      await pumpFrames(tester, frames: 12);
      await tester.tap(find.text(labels.ruleOutcome.route).last);
    }
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.byType(RouteTargetField));
    await pumpFrames(tester, frames: 12);
  }

  Future<void> expectScreen(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  // Advanced routing is the advanced window's page: the simple window's Routing
  // tab is the Standard one, so no frame of it is drawn.
  for (final shell in goldenShells.entries.where(
    (shell) => shell.value != ShellMode.desktopSimple,
  )) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      // Design golden: NP20 goldens/route_rules_advanced
      // Design golden: NM29 goldens/route_rules_mobile
      testWidgets('route rules ${shell.key} ${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile('goldens/route_rules_$suffix.png'),
        );
      });

      testWidgets('route form ${shell.key} ${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
        await pumpFrames(tester, frames: 12);
        await tester.tap(find.text(labels.ruleOutcome.route).last);
        await pumpFrames(tester, frames: 12);
        await expectScreen(tester, 'route_form_$suffix');
      });

      // Design golden: NP21 goldens/route_to_advanced
      // Design golden: NM31 goldens/route_to_mobile
      testWidgets('route to ${shell.key} ${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await openRouteTo(tester, shell.value);
        await expectScreen(tester, 'route_to_$suffix');
      });

      // Design golden: NP22 goldens/route_to_server_advanced
      testWidgets('route to server ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(tester, shell.value, variant.value);
        await openRouteTo(tester, shell.value);
        await tester.tap(find.text('Example VPN').last);
        await pumpFrames(tester, frames: 12);
        await expectScreen(tester, 'route_to_server_$suffix');
      });

      // Design golden: NP23 goldens/route_to_chain_advanced
      // Design golden: NM32 goldens/route_to_chain_mobile
      testWidgets('route to chain ${shell.key} ${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await openRouteTo(tester, shell.value, chain: true);
        await expectScreen(tester, 'route_to_chain_$suffix');
      });

      testWidgets('discard chain $suffix', (tester) async {
        await pump(tester, shell.value, variant.value);
        await openRouteTo(tester, shell.value, chain: true);
        await tester.tap(
          shell.value.isDesktopScope
              ? find.widgetWithText(GlitchButton, 'Change').last
              : find.text('Frankfurt').last,
        );
        await pumpFrames(tester, frames: 12);
        await tester.tap(find.text('NotAVPN').last);
        await pumpFrames(tester, frames: 12);
        await tester.tap(find.text('Warsaw').last);
        await pumpFrames(tester, frames: 12);
        await tester.binding.handlePopRoute();
        await pumpFrames(tester, frames: 12);
        expect(find.text(labels.route.discardChain), findsOneWidget);
        await expectScreen(tester, 'discard_chain_$suffix');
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
