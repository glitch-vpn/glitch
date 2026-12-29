// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/data/db/tables.dart' show CatchAll;
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/advanced_routing_host.dart';
import '../support/pump_screen.dart';

/// K16 and K21 as the Routing page draws them: the groups and the selected
/// group's content, and the containers the page opens. Every frame runs live
/// tickers for a bounded run of frames, as the page reads async providers
/// Riverpod reschedules on a ticker.
void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;

  Future<void> pump(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant, {
    Size? size,
    ServerSelection? selection,
    CatchAll catchAll = CatchAll.proxyAll,
    bool fakeIp = true,
    RoutingState? state,
    GeoTransfer? geoipDownload,
  }) async {
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: mode,
      variant: variant,
      size: size ?? (mode == ShellMode.mobile ? const Size(390, 1300) : null),
      overrides: advancedRoutingOverrides(
        repository: recordingRuleRepository(),
        state: state,
        variant: variant,
        selection: selection,
        catchAll: catchAll,
        fakeIp: fakeIp,
        geoipDownload: geoipDownload,
      ),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester, frames: 12);
  }

  Future<void> expectPage(WidgetTester tester, String name) =>
      expectLater(find.byKey(frameKey), matchesGoldenFile('goldens/$name.png'));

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

      testWidgets('routing advanced group ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          state: sampleRoutingState(withDns: true),
        );
        await expectPage(tester, 'routing_advanced_group_$suffix');
      });

      // Design golden: NM106 goldens/routing_advanced_fake_ip_warning_mobile
      // Design golden: NP63 goldens/routing_advanced_fake_ip_warning_advanced
      testWidgets('routing FakeIp warning ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          selection: const SelectedServer(101),
          catchAll: CatchAll.directAll,
          fakeIp: false,
          state: sampleRoutingState(withDns: true),
        );
        expect(find.text(labels.fakeIp.dnsLeak), findsOneWidget);
        await expectPage(tester, 'routing_advanced_fake_ip_warning_$suffix');
      });

      // Design golden: NP3 goldens/routing_advanced_provider_advanced
      // Design golden: NM9 goldens/routing_advanced_provider_mobile
      testWidgets('routing advanced provider ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          state: sampleRoutingState(withDns: true),
        );
        await tapText(tester, 'Example VPN');
        await expectPage(tester, 'routing_advanced_provider_$suffix');
      });

      testWidgets('routing advanced text ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(tester, shell.value, variant.value);
        await tapText(tester, 'Example VPN');
        await tapText(tester, labels.viewMode.text);
        await expectPage(tester, 'routing_advanced_text_$suffix');
      });

      testWidgets('routing advanced text error ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(tester, shell.value, variant.value);
        await tapText(tester, 'Example VPN');
        await tapText(tester, labels.viewMode.text);
        await tester.enterText(
          find.byType(EditableText),
          'proxy domain:example.com\ndirect geosite:cn\nprxy domain:ok.ru',
        );
        await pumpFrames(tester, frames: 12);
        await expectPage(tester, 'routing_advanced_texterror_$suffix');
      });

      // Design golden: NP6 goldens/routing_advanced_dns_advanced
      // Design golden: NM10 goldens/routing_advanced_dns_mobile
      testWidgets('routing advanced dns ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          state: sampleRoutingState(withDns: true),
        );
        await tapText(tester, labels.dns.title);
        await expectScreen(tester, 'routing_advanced_dns_$suffix');
      });

      // Design golden: NP34 goldens/routing_advanced_dnsprovider_advanced
      // Design golden: NM42 goldens/routing_advanced_dnsprovider_mobile
      testWidgets('routing advanced dns provider ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          state: sampleRoutingState(withDns: true),
        );
        await tapText(tester, 'Example VPN');
        await tapText(tester, labels.dns.title);
        await expectScreen(tester, 'routing_advanced_dnsprovider_$suffix');
      });

      // Design golden: NP8 goldens/routing_advanced_geo_advanced
      // Design golden: NM43 goldens/routing_advanced_geo_mobile
      testWidgets('routing advanced geo ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          geoipDownload: const GeoTransfer(
            received: 12 * 1024 * 1024,
            total: 32 * 1024 * 1024,
          ),
        );
        await tapText(tester, labels.geo.title);
        await expectScreen(tester, 'routing_advanced_geo_$suffix');
      });

      testWidgets('routing advanced geo read-only ${shell.key} '
          '${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await tapText(tester, 'Work');
        await tapText(tester, labels.geo.title);
        await expectScreen(tester, 'routing_advanced_georeadonly_$suffix');
      });

      // Design golden: NP12 goldens/routing_advanced_whatapplies_advanced
      testWidgets('routing advanced what applies ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          selection: const SelectedAllProviders(),
        );
        await tapText(tester, labels.preview.action);
        await expectScreen(tester, 'routing_advanced_whatapplies_$suffix');
      });

      testWidgets('routing advanced what applies choice ${shell.key} '
          '${variant.key}', (tester) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          selection: const SelectedServer(101),
        );
        await tapText(tester, labels.preview.action);
        await tapText(
          tester,
          shell.value.isDesktopScope
              ? AppLocale.en.translations.serverSelection.change
              : 'Amsterdam',
        );
        await expectScreen(
          tester,
          'routing_advanced_whatapplies_choice_$suffix',
        );
      });

      // Design golden: NM13 goldens/routing_advanced_newgroup_mobile
      testWidgets('routing advanced new group ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(tester, shell.value, variant.value);
        await tapText(tester, labels.group.kNew);
        await expectScreen(tester, 'routing_advanced_newgroup_$suffix');
      });

      testWidgets('routing advanced new group copy ${shell.key} '
          '${variant.key}', (tester) async {
        await pump(tester, shell.value, variant.value);
        await tapText(tester, labels.group.kNew);
        await tapText(tester, labels.newGroup.fromGroup);
        await expectScreen(tester, 'routing_advanced_newgroupcopy_$suffix');
      });

      // Design golden: NP33 goldens/routing_advanced_appliesto_advanced
      // Design golden: NM41 goldens/routing_advanced_appliesto_mobile
      testWidgets('routing advanced applies to ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(tester, shell.value, variant.value);
        await tapText(tester, 'Work');
        await tapText(tester, labels.appliesTo);
        await expectScreen(tester, 'routing_advanced_appliesto_$suffix');
      });

      testWidgets('routing advanced applies to no servers ${shell.key} '
          '${variant.key}', (tester) async {
        await pump(
          tester,
          shell.value,
          variant.value,
          state: emptiedRoutingState(),
        );
        await tapText(tester, 'Streaming');
        await expectPage(tester, 'routing_advanced_appliesnone_$suffix');
      });

      // Design golden: NP10 goldens/routing_advanced_delete_advanced
      // Design golden: NM12 goldens/routing_advanced_delete_mobile
      testWidgets('routing advanced delete ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pump(tester, shell.value, variant.value);
        await tapText(tester, 'Work');
        await tester.tap(find.byType(GlitchOptionsMenu));
        await pumpFrames(tester, frames: 12);
        await tester.tap(find.text(labels.group.delete));
        await pumpFrames(tester, frames: 12);
        await expectScreen(tester, 'routing_advanced_delete_$suffix');
      });

      if (shell.value == ShellMode.mobile) {
        testWidgets('routing advanced rule form ${variant.key}', (
          tester,
        ) async {
          await pump(tester, shell.value, variant.value);
          await tapText(tester, '.ru');
          await expectScreen(tester, 'routing_advanced_ruleform_$suffix');
        });

        // Design golden: NM8 goldens/routing_advanced_selection_mobile
        testWidgets('routing advanced selection ${variant.key}', (
          tester,
        ) async {
          await pump(tester, shell.value, variant.value);
          await tester.longPress(find.text('.ru').first);
          await pumpFrames(tester, frames: 12);
          await expectPage(tester, 'routing_advanced_selection_$suffix');
        });
      }
    }
  }
}
