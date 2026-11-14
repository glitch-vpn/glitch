// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/update_route_reset_listener.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/update_route_resetter.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/advanced_routing_host.dart';
import '../support/fake_system_kill_switch.dart';
import '../support/fixtures.dart';
import '../support/pump_screen.dart';
import '../support/geo_settings_host.dart';
import '../support/routing_fixtures.dart';

RoutingRuleView _rule(int id, String value) => RoutingRuleView(
  rule: RoutingRule(
    id: id,
    groupId: 1,
    kind: RuleKind.domain,
    value: value,
    outcome: RuleOutcome.proxy,
    sortIndex: id,
    fromAppList: false,
  ),
);

final _routing = RoutingState(
  groups: [
    RoutingGroupView(
      group: RuleGroup(
        id: 1,
        isDefault: true,
        enabled: true,
        droppedEntryCount: 0,
        scopedToServerGroups: false,
        position: 0,
      ),
      rules: [_rule(1, '.ru'), _rule(2, '.com'), _rule(3, '.org')],
    ),
  ],
);

/// The swatch the theme grid highlights follows the stored preference, so the
/// rendered theme and the marked swatch agree in every golden.
List<Override> _overrides(
  ThemeVariant variant, {
  bool advanced = false,
  UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
  ServerSelection? updateServer,
  Stream<UpdateRouteReset>? resets,
  bool? killSwitchOn = false,
  Set<VpnEngine> linkedEngines = const {VpnEngine.xray, VpnEngine.mihomo},
}) => [
  systemKillSwitchProvider.overrideWithValue(
    FakeSystemKillSwitch(killSwitchOn),
  ),
  // A drift stream outlives the tree; the section it feeds is not under test.
  subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
  configGroupsProvider.overrideWith((ref) => Stream.value(sampleProviders())),
  if (resets != null) updateRouteResetsProvider.overrideWith((ref) => resets),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
        shareHwid: true,
        desktopAdvanced: advanced,
        updateRoute: updateRoute,
        updateProxy: 'socks5://me:pw@10.0.0.2:1080',
        updateServer: updateServer,
      ),
    ),
  ),
  routingControllerProvider.overrideWith(
    () => StaticRoutingController(_routing),
  ),
  standardRoutingProvider.overrideWith(
    (ref) => Stream.value(
      StandardProjection.read(
        groups: [
          ruleGroupWithRules(
            rules: [
              routingRule(
                1,
                RuleKind.domain,
                'sberbank.ru',
                RuleOutcome.direct,
              ),
              routingRule(2, RuleKind.domain, 'ok.ru', RuleOutcome.direct),
            ],
          ),
        ],
        mode: CatchAll.proxyAll,
        appKind: RuleKind.app,
      ),
    ),
  ),
  geoSettingsControllerProvider(
    groupId: 1,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => StaticGeoSettingsController(emptyGeoSettingsState)),
  availableEnginesProvider.overrideWith((ref) async => linkedEngines),
];

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant, {
    bool advanced = false,
    UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
    ServerSelection? updateServer,
    Stream<UpdateRouteReset>? resets,
    bool? killSwitchOn = false,
    Set<VpnEngine> linkedEngines = const {VpnEngine.xray, VpnEngine.mihomo},
  }) async {
    // The screen reads an async preferences stream, and Riverpod reschedules
    // that rebuild on a ticker a muted `TickerMode` would freeze — so these
    // goldens run their tickers live and pump a fixed number of frames rather
    // than settling. The loaded screen holds no indefinite animation, so the
    // captured frame is stable.
    await pumpScreen(
      tester,
      framed(
        resets == null
            ? const SettingsScreen()
            : const UpdateRouteResetListener(child: SettingsScreen()),
      ),
      mode: mode,
      variant: variant,
      overrides: _overrides(
        variant,
        advanced: advanced || mode == ShellMode.desktopAdvanced,
        updateRoute: updateRoute,
        updateServer: updateServer,
        resets: resets,
        killSwitchOn: killSwitchOn,
        linkedEngines: linkedEngines,
      ),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await pumpFrames(tester);
  }

  Future<void> expectFrame(WidgetTester tester, String name) =>
      expectLater(find.byKey(frameKey), matchesGoldenFile('goldens/$name.png'));

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      testWidgets('settings ${shell.key} ${variant.key}', (tester) async {
        await pumpSettings(tester, shell.value, variant.value);

        await expectFrame(tester, 'settings_$suffix');
      });

      testWidgets('settings language ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpSettings(tester, shell.value, variant.value);

        await tap(tester, _labels.settings.language.title);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/settings_language_$suffix.png'),
        );
      });

      // NM34, NS9 and NP24: the Mode choice in its container.
      testWidgets('settings mode ${shell.key} ${variant.key}', (tester) async {
        await pumpSettings(tester, shell.value, variant.value);

        await tap(tester, _labels.settings.mode.title);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/settings_mode_$suffix.png'),
        );
      });

      if (shell.value == ShellMode.mobile) {
        // NM33: Advanced adds its rows to CONNECTION; the frame is cut at its end.
        testWidgets('settings advanced ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            advanced: true,
          );
          await tester.ensureVisible(find.text(_labels.settings.updates.title));
          await pumpFrames(tester);

          await expectFrame(tester, 'settings_advanced_$suffix');
        });

        // NM36, and the same sheet with Mihomo missing from the build.
        for (final (name, linked) in [
          ('', const {VpnEngine.xray, VpnEngine.mihomo}),
          ('_unlinked', const {VpnEngine.xray}),
        ]) {
          testWidgets('settings engine$name ${shell.key} ${variant.key}', (
            tester,
          ) async {
            await pumpSettings(
              tester,
              shell.value,
              variant.value,
              advanced: true,
              linkedEngines: linked,
            );
            await tester.ensureVisible(
              find.text(_labels.settings.engine.title),
            );
            await pumpFrames(tester);
            await tap(tester, _labels.settings.engine.title);

            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile('goldens/settings_engine${name}_$suffix.png'),
            );
          });
        }
      }

      // NM40 draws Mihomo's sheet and NP30 Xray's drawer: the strategies as
      // choice rows, the one in force marked.
      if (shell.value != ShellMode.desktopSimple) {
        testWidgets('settings balancer ${shell.key} ${variant.key}', (
          tester,
        ) async {
          final title =
              shell.value == ShellMode.mobile
                  ? _labels.balancer.mihomoTitle
                  : _labels.balancer.xrayTitle;
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            advanced: true,
          );
          await tester.ensureVisible(find.text(title));
          await pumpFrames(tester);
          await tap(tester, title);

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/settings_balancer_$suffix.png'),
          );
        });
      }

      if (shell.value == ShellMode.desktopAdvanced) {
        testWidgets('settings connection ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(tester, shell.value, variant.value);

          await tap(tester, _labels.settings.tab.connection);

          await expectFrame(tester, 'settings_connection_$suffix');
        });

        testWidgets('settings fingerprint ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(tester, shell.value, variant.value);

          await tap(tester, _labels.settings.tab.connection);
          await tap(tester, _labels.settings.tlsFingerprint.fromServer);

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/settings_fingerprint_$suffix.png'),
          );
        });
      }

      if (shell.value == ShellMode.desktopAdvanced) {
        testWidgets('settings updates drawer ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            advanced: true,
            updateRoute: UpdateRouteChoice.proxy,
          );
          await tap(tester, _labels.settings.tab.connection);
          await tap(tester, _labels.settings.updates.proxy);

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/settings_updates_$suffix.png'),
          );
        });

        // NP16, and NP17 once the server button has replaced its content.
        for (final picker in [false, true]) {
          testWidgets('settings updates drawer ${picker ? 'picker' : 'server'} '
              '${shell.key} ${variant.key}', (tester) async {
            await pumpSettings(
              tester,
              shell.value,
              variant.value,
              advanced: true,
              updateRoute: UpdateRouteChoice.server,
              updateServer: const SelectedServer(101),
            );
            await tap(tester, _labels.settings.tab.connection);
            await tap(tester, _labels.settings.updates.server);
            if (picker) await tap(tester, _labels.serverSelection.change);
            await precacheVisibleImages(tester, settle: false);

            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile(
                'goldens/settings_updates_'
                '${picker ? 'picker' : 'server'}_$suffix.png',
              ),
            );
          });
        }
      }

      if (shell.value == ShellMode.mobile) {
        // NM33's row with lockdown on, and the row where the system does not say.
        for (final (name, on) in [('on', true), ('unread', null)]) {
          testWidgets('settings kill switch $name ${variant.key}', (
            tester,
          ) async {
            await pumpSettings(
              tester,
              shell.value,
              variant.value,
              killSwitchOn: on,
            );
            await tester.scrollUntilVisible(
              find.text(_labels.settings.killSwitch.title),
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await pumpFrames(tester);

            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile(
                'goldens/settings_kill_switch_${name}_$suffix.png',
              ),
            );
          });
        }

        for (final route in UpdateRouteChoice.values) {
          testWidgets('settings updates sheet ${route.name} ${variant.key}', (
            tester,
          ) async {
            await pumpSettings(
              tester,
              shell.value,
              variant.value,
              advanced: true,
              updateRoute: route,
              updateServer:
                  route == UpdateRouteChoice.server
                      ? const SelectedServer(101)
                      : null,
            );

            final row = find.text(_labels.settings.updates.title);
            await tester.scrollUntilVisible(
              row,
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await pumpFrames(tester);
            await tester.tap(row);
            await pumpFrames(tester);
            await precacheVisibleImages(tester, settle: false);

            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile(
                'goldens/settings_updates_sheet_${route.name}_$suffix.png',
              ),
            );
          });
        }

        testWidgets('settings updates picker ${variant.key}', (tester) async {
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            advanced: true,
            updateRoute: UpdateRouteChoice.server,
            updateServer: const SelectedServer(101),
          );

          final row = find.text(_labels.settings.updates.title);
          await tester.scrollUntilVisible(
            row,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await pumpFrames(tester);
          await tester.tap(row);
          await pumpFrames(tester);
          await tap(tester, 'Amsterdam');

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/settings_updates_picker_$suffix.png'),
          );
        });

        // NM21 and NM22: the notice over Settings once the panel is closed.
        for (final (name, route, reset) in [
          (
            'provider',
            UpdateRouteChoice.server,
            UpdateRouteReset.providerAuto('Glitch VPN'),
          ),
          ('own', UpdateRouteChoice.directly, UpdateRouteReset.directly),
        ]) {
          testWidgets('settings updates toast $name ${variant.key}', (
            tester,
          ) async {
            final resets = StreamController<UpdateRouteReset>();
            addTearDown(resets.close);
            await pumpSettings(
              tester,
              shell.value,
              variant.value,
              advanced: true,
              updateRoute: route,
              updateServer:
                  route == UpdateRouteChoice.server
                      ? const SelectedBalancer(42)
                      : null,
              resets: resets.stream,
            );
            await tester.scrollUntilVisible(
              find.text(_labels.settings.updates.title),
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await pumpFrames(tester);

            resets.add(reset);
            await pumpFrames(tester);

            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile(
                'goldens/settings_updates_toast_${name}_$suffix.png',
              ),
            );
          });
        }

        testWidgets('settings fingerprint sheet ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            advanced: true,
          );

          final row = find.text(_labels.settings.tlsFingerprint.title);
          await tester.scrollUntilVisible(
            row,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await pumpFrames(tester);
          await tester.tap(row);
          await pumpFrames(tester);

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/settings_fingerprint_sheet_$suffix.png'),
          );
        });

        testWidgets('settings routing screen ${variant.key}', (tester) async {
          await pumpSettings(tester, shell.value, variant.value);

          await tap(tester, _labels.settings.routing.title);

          await expectFrame(tester, 'settings_routing_screen_$suffix');
        });
      }
    }
  }
}
