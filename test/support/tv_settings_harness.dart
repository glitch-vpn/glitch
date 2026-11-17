// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/features/settings/presentation/tv/tv_settings_sections.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show CoreVersions;

import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'home_harness.dart';
import 'licence_registry.dart';
import 'tv_harness.dart';

/// The projection Routing draws: the default group with a few rules, one
/// provider's group, Automatic DNS.
final tvRoutingProjection = StandardProjection.read(
  mode: CatchAll.proxyAll,
  appKind: RuleKind.app,
  groups: [
    ruleGroupWithRules(
      rules: [
        routingRule(1, RuleKind.domain, 'sberbank.ru', RuleOutcome.direct),
        routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.direct),
        routingRule(3, RuleKind.app, 'org.example.mail', RuleOutcome.direct),
        routingRule(4, RuleKind.app, 'org.example.maps', RuleOutcome.proxy),
      ],
    ),
    ruleGroupWithRules(
      id: 2,
      provider: true,
      providerId: 2,
      name: 'Glitch VPN',
      position: 1,
    ),
  ],
);

/// The core's report as K20 draws it.
const tvVersions = CoreVersions(
  core: 'v0.2.18',
  xrayCore: 'v1.260327.1-0.20261021115930-1b1647cd9ddf',
  mihomo: 'v1.19.34-0.20261105120044-7e1c4f9a2b3d',
);

/// The television's Settings at 960x540: the shell on Settings with the sections
/// in its lead and the page's rows in main. Every provider and subscription of
/// the television's Home is there, so Announcements has its rows.
///
/// [chosen] is told each destination the navigation is asked for.
Future<void> pumpTvSettings(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  StandardDns standardDns = StandardDns.automatic,
  ValueChanged<ShellDestination>? chosen,
}) async {
  final licences = await licenceCatalogueOverrides(tester, windows: false);
  final preferencesInForce = preferences(
    themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
    lightPalette: switch (variant) {
      ThemeVariant.lightRose => LightPalette.rose,
      ThemeVariant.lightCyan => LightPalette.cyan,
      _ => LightPalette.neutral,
    },
    standardDns: standardDns,
  );

  await pumpHome(
    tester,
    root: tvShell(
      selected: ShellDestination.settings,
      onSelected: chosen,
      lead: const TvSettingsSections(),
      body: SettingsScreen(onCollectDiagnostics: () {}),
    ),
    mode: ShellMode.television,
    variant: variant,
    overrides: [
      ...homeOverrides(
        db: inMemoryStore(),
        vpn: FakeVpnService(),
        groups: tvGroups(),
        subscriptions: tvSubscriptions(),
        preferences: preferencesInForce,
      ),
      standardRoutingProvider.overrideWith(
        (ref) => Stream.value(tvRoutingProjection),
      ),
      coreVersionsProvider.overrideWith((ref) async => tvVersions),
      ...licences,
    ],
  );
}
