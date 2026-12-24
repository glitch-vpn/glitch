// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/tablet_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/reconnect_notice.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/features/settings/application/app_picker_controller.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/features/settings/presentation/tablet_settings.dart';
import 'package:glitch/features/settings/presentation/tv/tv_settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/advanced_routing_host.dart';
import '../support/fixtures.dart';
import '../support/geo_downloads.dart';
import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';

/// Where the geosite file two rules wait for stands.
enum _File { coming, there, failed }

const _telegram = 'org.telegram.messenger';
const _megabyte = 1024 * 1024;
const _transfer = GeoTransfer(received: _megabyte, total: 2 * _megabyte);

final _labels = AppLocale.en.buildSync();

// K16's rule that waits for its geo file, in every shell: Ads and trackers and
// a country wait for one file in Standard, two geosite rules in Advanced, the
// preset alone on the television. Coming, there with the tunnel up, and not come.
void main() {
  setUpAll(loadAppFonts);

  GeoDownloads downloads(_File file) => switch (file) {
    _File.coming => GeoDownloads()..progress(typedGeositeUrl, _transfer),
    _File.there => GeoDownloads(),
    _File.failed =>
      GeoDownloads()
        ..finish(typedGeositeUrl, failure: const GeoRefreshUnreachable()),
  };

  /// Standard's rows and what they say of the file.
  List<Override> standard(_File file) {
    final held = file == _File.there;
    final groups = [
      ruleGroupWithRules(
        geositeUrl: typedGeositeUrl,
        rules: [
          routingRule(1, RuleKind.domain, 'sberbank.ru', RuleOutcome.direct),
          routingRule(2, RuleKind.app, _telegram, RuleOutcome.direct),
          routingRule(3, RuleKind.geoip, 'ru', RuleOutcome.direct),
          routingRule(
            4,
            RuleKind.geosite,
            'ru',
            RuleOutcome.direct,
            geoFileHeld: held,
          ),
          routingRule(5, RuleKind.domain, 'youtube.com', RuleOutcome.direct),
          routingRule(6, RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
          routingRule(
            7,
            RuleKind.geosite,
            adsGeositeTag,
            RuleOutcome.reject,
            geoFileHeld: held,
          ),
          routingRule(
            8,
            RuleKind.domain,
            'doubleclick.net',
            RuleOutcome.reject,
          ),
        ],
      ),
      ruleGroupWithRules(
        id: 2,
        provider: true,
        providerId: 1,
        name: 'Example VPN',
        position: 1,
        rules: [
          routingRule(
            11,
            RuleKind.domain,
            'youtube.com',
            RuleOutcome.proxy,
            groupId: 2,
          ),
        ],
      ),
    ];
    return [
      standardRoutingProvider.overrideWith(
        (ref) => Stream.value(
          StandardProjection.read(
            mode: CatchAll.proxyAll,
            appKind: RuleKind.app,
            groups: groups,
          ),
        ),
      ),
      geoFileWaitsOverride(groups, downloads(file)),
      installedAppLabelProvider(
        _telegram,
      ).overrideWith((ref) async => 'Telegram'),
    ];
  }

  /// K16's toast over the page, as it comes with the file.
  Future<void> raiseNotice(WidgetTester tester, Type page) async {
    showReconnectNotice(
      GlitchToastMessenger.maybeOf(tester.element(find.byType(page).first)),
      _labels,
      onReconnect: () {},
    );
    await pumpFrames(tester);
  }

  /// The flags decode off the frame: gives them the event loop once.
  Future<void> decodeFlags(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await pumpFrames(tester);
  }

  Future<void> expectFrame(WidgetTester tester, String frame, String variant) =>
      expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/geo_file_wait_${frame}_$variant.png'),
      );

  for (final MapEntry(key: name, value: variant) in goldenVariants.entries) {
    // Design golden: NS37 goldens/geo_file_wait_ns37
    // Design golden: NS38 goldens/geo_file_wait_ns38
    // Design golden: NS39 goldens/geo_file_wait_ns39
    // Design golden: NM70 goldens/geo_file_wait_nm70
    // Design golden: NM71 goldens/geo_file_wait_nm71
    // Design golden: NM72 goldens/geo_file_wait_nm72
    for (final (frame, mode, file) in [
      ('ns37', ShellMode.desktopSimple, _File.coming),
      ('ns38', ShellMode.desktopSimple, _File.there),
      ('ns39', ShellMode.desktopSimple, _File.failed),
      ('nm70', ShellMode.mobile, _File.coming),
      ('nm71', ShellMode.mobile, _File.there),
      ('nm72', ShellMode.mobile, _File.failed),
    ]) {
      testWidgets('$frame Standard, the file is ${file.name}, $name', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          framed(const SettingsScreen()),
          mode: mode,
          variant: variant,
          overrides: [
            preferencesProvider.overrideWith(
              (ref) => Stream.value(
                preferences(
                  themeMode: variant.mode,
                  lightPalette: LightPalette.neutral,
                ),
              ),
            ),
            ...standard(file),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        final routing = find.text(_labels.settings.routing.title);
        await tester.ensureVisible(routing);
        await tester.tap(routing);
        await pumpFrames(tester);
        await decodeFlags(tester);
        if (file == _File.there) await raiseNotice(tester, SettingsScreen);

        await expectFrame(tester, frame, name);
      });
    }

    // Design golden: TB44 goldens/geo_file_wait_tb44
    // Design golden: TB45 goldens/geo_file_wait_tb45
    // Design golden: TB46 goldens/geo_file_wait_tb46
    for (final (frame, file) in [
      ('tb44', _File.coming),
      ('tb45', _File.there),
      ('tb46', _File.failed),
    ]) {
      testWidgets('$frame the tablet, the file is ${file.name}, $name', (
        tester,
      ) async {
        await underAndroid(() async {
          await pumpTabletPage(
            tester,
            variant,
            ShellDestination.settings,
            const TabletPage(
              lead: TabletSettingsSections(),
              main: TabletSettingsDetail(),
            ),
            extraOverrides: standard(file),
          );
          await tester.tap(find.text(_labels.settings.routing.title));
          await pumpFrames(tester);
          await decodeFlags(tester);
          if (file == _File.there) await raiseNotice(tester, TabletPage);

          await expectFrame(tester, frame, name);
        });
      });
    }

    // Design golden: TV181 goldens/geo_file_wait_tv181
    // Design golden: TV182 goldens/geo_file_wait_tv182
    // Design golden: TV183 goldens/geo_file_wait_tv183
    for (final (frame, file) in [
      ('tv181', _File.coming),
      ('tv182', _File.there),
      ('tv183', _File.failed),
    ]) {
      testWidgets('$frame the television, the file is ${file.name}, $name', (
        tester,
      ) async {
        await underAndroid(() async {
          final groups = [
            ruleGroupWithRules(
              geositeUrl: typedGeositeUrl,
              rules: [
                for (final (index, app) in ['mail', 'maps', 'bank'].indexed)
                  routingRule(
                    index + 1,
                    RuleKind.app,
                    'org.example.$app',
                    RuleOutcome.direct,
                  ),
                routingRule(
                  4,
                  RuleKind.geosite,
                  adsGeositeTag,
                  RuleOutcome.reject,
                  geoFileHeld: file == _File.there,
                ),
              ],
            ),
          ];
          await pumpTvSettings(
            tester,
            variant: variant,
            sessionUp: true,
            routingProjection:
                () => Stream.value(
                  StandardProjection.read(
                    mode: CatchAll.proxyAll,
                    appKind: RuleKind.app,
                    groups: groups,
                  ),
                ),
            geoFileWaits: geoFileWaitsOverride(groups, downloads(file)),
          );
          await downTo(tester, 'tv section SettingsSection.routing');
          await pressKeys(tester, const [
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowDown,
          ]);
          // As the television's Home does: its focus is always drawn.
          GlitchFocusVisibility.instance.showAlways();
          addTearDown(GlitchFocusVisibility.instance.reset);
          if (file == _File.there) await raiseNotice(tester, TvSettingsScreen);

          await settleTv(tester);
          await expectFrame(tester, frame, name);
        });
      });
    }

    // Design golden: NP45 goldens/geo_file_wait_np45
    // Design golden: NP46 goldens/geo_file_wait_np46
    // Design golden: NM73 goldens/geo_file_wait_nm73
    // Design golden: NM74 goldens/geo_file_wait_nm74
    for (final (frame, mode, file) in [
      ('np45', ShellMode.desktopAdvanced, _File.coming),
      ('np46', ShellMode.desktopAdvanced, _File.failed),
      ('nm73', ShellMode.mobile, _File.coming),
      ('nm74', ShellMode.mobile, _File.failed),
    ]) {
      testWidgets('$frame Advanced, the file is ${file.name}, $name', (
        tester,
      ) async {
        final rules = [
          ruleView(
            1,
            RuleKind.geosite,
            adsGeositeTag,
            RuleOutcome.reject,
            geoFileHeld: false,
          ),
          ruleView(
            2,
            RuleKind.geosite,
            'category-ru',
            RuleOutcome.direct,
            geoFileHeld: false,
          ),
          ruleView(3, RuleKind.domain, 'youtube.com', RuleOutcome.proxy),
          ruleView(4, RuleKind.ip, '192.168.0.0/16', RuleOutcome.direct),
        ];
        final state = RoutingState(
          groups: [
            routingGroup(id: 1, position: 0, isDefault: true, rules: rules),
            ...sampleRoutingState().groups.skip(1),
          ],
        );
        await pumpScreen(
          tester,
          framed(advancedRoutingPage()),
          mode: mode,
          // The phone's page is drawn taller, to hold the rules.
          size: mode == ShellMode.mobile ? const Size(390, 1300) : null,
          variant: variant,
          overrides: [
            ...advancedRoutingOverrides(
              repository: recordingRuleRepository(),
              state: state,
              variant: variant,
              geoipDownload:
                  file == _File.coming
                      ? const GeoTransfer(received: _megabyte)
                      : null,
            ),
            geoFileWaitsOverride([
              ruleGroupWithRules(
                geositeUrl: typedGeositeUrl,
                rules: [for (final view in rules) view.rule],
              ),
            ], downloads(file)),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester, frames: 12);

        await expectFrame(tester, frame, name);
      });
    }
  }
}
