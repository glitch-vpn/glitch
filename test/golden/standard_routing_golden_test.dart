// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/l10n/country_names.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/fixtures.dart';
import '../support/fixed_app_picker.dart';
import '../support/pump_screen.dart';
import '../support/geo_settings_host.dart';

const _telegram = 'org.telegram.messenger';

final _projection = StandardProjection.read(
  mode: CatchAll.proxyAll,
  appKind: RuleKind.app,
  groups: [
    ruleGroupWithRules(
      dnsServers: '["https://dns.nextdns.io/3f9a1c"]',
      rules: [
        routingRule(1, RuleKind.domain, 'sberbank.ru', RuleOutcome.direct),
        routingRule(2, RuleKind.app, _telegram, RuleOutcome.direct),
        routingRule(3, RuleKind.geoip, 'ru', RuleOutcome.direct),
        routingRule(4, RuleKind.geosite, 'ru', RuleOutcome.direct),
        routingRule(5, RuleKind.domain, 'youtube.com', RuleOutcome.direct),
        routingRule(6, RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
        routingRule(7, RuleKind.domain, 'doubleclick.net', RuleOutcome.reject),
        routingRule(8, RuleKind.geosite, 'category-ru', RuleOutcome.direct),
        routingRule(9, RuleKind.keyword, 'ads', RuleOutcome.reject),
        routingRule(10, RuleKind.regexp, r'^x\d+\.example$', RuleOutcome.proxy),
      ],
    ),
    ruleGroupWithRules(
      id: 2,
      provider: true,
      providerId: 1,
      name: 'Glitch VPN',
      position: 1,
      rules: [
        routingRule(
          11,
          RuleKind.domain,
          'youtube.com',
          RuleOutcome.proxy,
          groupId: 2,
        ),
        routingRule(12, RuleKind.geoip, 'ru', RuleOutcome.direct, groupId: 2),
        routingRule(
          13,
          RuleKind.ip,
          '192.168.0.0/16',
          RuleOutcome.direct,
          groupId: 2,
        ),
      ],
    ),
    ruleGroupWithRules(
      id: 3,
      provider: true,
      providerId: 2,
      name: 'Mug VPN',
      position: 2,
      enabled: false,
    ),
  ],
);

final _emptyProjection = StandardProjection.read(
  mode: CatchAll.directAll,
  appKind: RuleKind.app,
  groups: [ruleGroupWithRules()],
);

const _pickerApps = [
  PickableApp(
    value: 'com.android.chrome',
    label: 'Google Chrome',
    subtitle: null,
    iconKey: 'chrome',
  ),
  PickableApp(
    value: _telegram,
    label: 'Telegram',
    subtitle: null,
    iconKey: 'telegram',
  ),
  PickableApp(
    value: 'com.weather.tracker',
    label: 'Weather Tracker',
    subtitle: null,
    iconKey: 'weather',
  ),
];

const _download = GeoDownload(
  received: 12 * 1024 * 1024,
  total: 32 * 1024 * 1024,
);

List<Override> _overrides(
  ThemeVariant variant,
  StandardProjection projection,
) => [
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.mode,
        lightPalette: LightPalette.neutral,
        catchAll: projection.mode,
        standardDns: StandardDns.custom,
      ),
    ),
  ),
  standardRoutingProvider.overrideWith((ref) => Stream.value(projection)),
  installedAppLabelProvider(_telegram).overrideWith((ref) async => 'Telegram'),
  appPickerControllerProvider.overrideWith(() => FixedAppPicker(_pickerApps)),
  geoSettingsControllerProvider(
    groupId: 1,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(
    () => StaticGeoSettingsController(
      (_, _) => const GeoSettingsState(
        geoip: GeoSourceView(
          url: 'https://example.com/geoip.dat',
          fetchedAt: null,
          bytes: null,
          refusedTooLarge: false,
          download: _download,
        ),
        geosite: GeoSourceView(
          url: 'https://example.com/geosite.dat',
          fetchedAt: null,
          bytes: null,
          refusedTooLarge: false,
          download: null,
        ),
      ),
    ),
  ),
  availableEnginesProvider.overrideWith(
    (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
  ),
];

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpRouting(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant, {
    StandardProjection? projection,
    Size? size,
  }) async {
    // The settings page reads async providers, whose rebuilds Riverpod
    // schedules on a ticker: live tickers and a fixed number of frames.
    await pumpScreen(
      tester,
      framed(const SettingsScreen()),
      mode: mode,
      variant: variant,
      size: size,
      overrides: _overrides(variant, projection ?? _projection),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    // The phone's home is longer than its frame: the link is scrolled to.
    await tester.ensureVisible(find.text(_labels.settings.routing.title));
    await tester.tap(find.text(_labels.settings.routing.title));
    await pumpFrames(tester);
    // The flags decode off the frame; give them the event loop once.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await pumpFrames(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await pumpFrames(tester);
    // Flags decode off the frame: give them the event loop before the capture.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await pumpFrames(tester);
  }

  Future<void> expectPage(WidgetTester tester, String name) =>
      expectLater(find.byKey(frameKey), matchesGoldenFile('goldens/$name.png'));

  Future<void> expectScreen(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  for (final shell in goldenShells.entries.where(
    (shell) => shell.value != ShellMode.desktopAdvanced,
  )) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';
      final mode = shell.value;

      // Drawn taller than the shell, to hold the whole column the frames draw.
      final tall = Size(mode.frame.width, 1700);

      testWidgets('standard routing ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRouting(tester, mode, variant.value, size: tall);

        await expectPage(tester, 'standard_routing_$suffix');
      });

      testWidgets('standard routing empty ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRouting(
          tester,
          mode,
          variant.value,
          projection: _emptyProjection,
          size: tall,
        );

        await expectPage(tester, 'standard_routing_empty_$suffix');
      });

      // Design golden: NS3 goldens/standard_routing_add_type_simple
      // Design golden: NM4 goldens/standard_routing_add_type_mobile
      testWidgets('add rule type ${shell.key} ${variant.key}', (tester) async {
        await pumpRouting(tester, mode, variant.value);

        await tap(tester, _labels.settings.routing.addRule);

        await expectScreen(tester, 'standard_routing_add_type_$suffix');
      });

      // Design golden: NS5 goldens/standard_routing_add_site_simple
      testWidgets('add rule site ${shell.key} ${variant.key}', (tester) async {
        await pumpRouting(tester, mode, variant.value);

        await tap(tester, _labels.settings.routing.addRule);
        await tap(tester, _labels.settings.routing.entryKind.site);
        await tester.enterText(find.byType(EditableText).last, 'sberbank.ru');
        await pumpFrames(tester);

        await expectScreen(tester, 'standard_routing_add_site_$suffix');
      });

      // Design golden: NS4 goldens/standard_routing_add_country_simple
      testWidgets('add rule country ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpRouting(tester, mode, variant.value);

        await tap(tester, _labels.settings.routing.addRule);
        await tap(tester, _labels.settings.routing.entryKind.country);
        await tap(
          tester,
          countryName('ru', _labels.$meta.locale.flutterLocale),
        );

        await expectScreen(tester, 'standard_routing_add_country_$suffix');
      });

      // Design golden: NM5 goldens/standard_routing_add_app_mobile
      testWidgets('add rule app ${shell.key} ${variant.key}', (tester) async {
        await pumpRouting(tester, mode, variant.value);

        await tap(tester, _labels.settings.routing.addRule);
        await tap(tester, _labels.settings.routing.entryKind.app);
        await tap(tester, 'Telegram');
        await tap(tester, 'Google Chrome');

        await expectScreen(tester, 'standard_routing_add_app_$suffix');
      });
    }
  }
}
