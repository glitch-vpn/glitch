// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/device_shell.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/shell_mode_provider.dart';
import 'package:glitch/app/update_route_reset_listener.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/launcher_identity.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_select.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/update_route_resetter.dart';
import 'package:glitch/features/settings/application/geo_settings_controller.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/settings/presentation/proxy_panel.dart';
import 'package:glitch/features/settings/presentation/settings_mimic.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnBatteryState, VpnEngine;

import '../support/advanced_routing_host.dart';
import '../support/copy_button.dart';
import '../support/fake_hotspot_service.dart';
import '../support/fake_system_consents.dart';
import '../support/fake_windows_kill_switch.dart';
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
        providerContentEdited: false,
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
  ThemeVariant variant,
  ShellMode shell, {
  bool shareHwid = true,
  bool advanced = false,
  UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
  ServerSelection? updateServer,
  Stream<UpdateRouteReset>? resets,
  bool? killSwitchOn = false,
  Set<VpnEngine> linkedEngines = const {VpnEngine.xray, VpnEngine.mihomo},
  bool? reduceMotionChoice,
  HomeStyle homeStyle = HomeStyle.button,
  ConnectLookChoice? connectLook,
  ConnectionMode connectionMode = ConnectionMode.vpn,
  ProxySettings proxy = const ProxySettings(),
}) => [
  // The Home in force follows the shell the frame stands for.
  shellModeProvider.overrideWithValue(shell),
  deviceShellProvider.overrideWithValue(shell),
  systemKillSwitchProvider.overrideWithValue(
    FakeSystemKillSwitch(killSwitchOn),
  ),
  if (shell == ShellMode.mobile) ...[
    systemConsentsProvider.overrideWithValue(FakeSystemConsents()),
    batteryStateProvider.overrideWith(
      (ref) async => VpnBatteryState.unrestricted,
    ),
    xiaomiAutostartProvider.overrideWith((ref) async => null),
  ],
  // A drift stream outlives the tree; the section it feeds is not under test.
  subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
  configGroupsProvider.overrideWith((ref) => Stream.value(sampleProviders())),
  if (resets != null) updateRouteResetsProvider.overrideWith((ref) => resets),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.mode,
        lightPalette: variant.palette,
        shareHwid: shareHwid,
        desktopAdvanced: advanced,
        updateRoute: updateRoute,
        updateProxy: 'socks5://me:pw@10.0.0.2:1080',
        updateServer: updateServer,
        reduceMotion: reduceMotionChoice,
        homeStyle: homeStyle,
        connectLook: connectLook,
        connectionMode: connectionMode,
        proxy: proxy,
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

Future<LauncherIdentity> _readIdentity() async => LauncherIdentity.glitch;

Future<LauncherIdentity> _selectIdentity(LauncherIdentity identity) async =>
    identity;

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant, {
    bool advanced = false,
    bool shareHwid = true,
    UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
    ServerSelection? updateServer,
    Stream<UpdateRouteReset>? resets,
    bool? killSwitchOn = false,
    Set<VpnEngine> linkedEngines = const {VpnEngine.xray, VpnEngine.mihomo},
    bool? reduceMotionChoice,
    HomeStyle? homeStyle,
    ConnectLookChoice? connectLook,
    bool mimic = false,
    ConnectionMode? runningMode,
    ConnectionMode connectionMode = ConnectionMode.vpn,
    ProxySettings proxy = const ProxySettings(),
    FakeHotspotService? hotspot,
    WindowsKillSwitchState? windowsKillSwitch,
    bool portTaken = false,
    Size? size,

    /// Under the phone's shell, whose floating bar covers the page's foot.
    bool inShell = false,
  }) async {
    // The screen reads an async preferences stream, and Riverpod reschedules
    // that rebuild on a ticker a muted `TickerMode` would freeze — so these
    // goldens run their tickers live and pump a fixed number of frames rather
    // than settling. The loaded screen holds no indefinite animation, so the
    // captured frame is stable.
    await pumpScreen(
      tester,
      framed(switch ((
        resets == null
            ? SettingsScreen(
              readLauncherIdentity: mimic ? _readIdentity : null,
              selectLauncherIdentity: mimic ? _selectIdentity : null,
            )
            : const UpdateRouteResetListener(child: SettingsScreen()),
        inShell && mode == ShellMode.mobile,
      )) {
        (final screen, false) => screen,
        (final screen, true) => GlitchShell(
          selected: ShellDestination.settings,
          onSelected: (_) {},
          onToggleTheme: () {},
          onAdd: () {},
          onScanQr: () {},
          onNotifications: () {},
          body: screen,
        ),
      }),
      mode: mode,
      size: size,
      variant: variant,
      hotspot: hotspot,
      overrides: [
        ..._overrides(
          variant,
          mode,
          advanced: advanced || mode == ShellMode.desktopAdvanced,
          shareHwid: shareHwid,
          updateRoute: updateRoute,
          updateServer: updateServer,
          resets: resets,
          killSwitchOn: killSwitchOn,
          linkedEngines: linkedEngines,
          reduceMotionChoice: reduceMotionChoice,
          // Home style picks the desktop's shell, so the advanced frame stands
          // for the Table home.
          homeStyle:
              homeStyle ??
              (mode == ShellMode.desktopAdvanced
                  ? HomeStyle.table
                  : HomeStyle.button),
          connectLook: connectLook,
          connectionMode: connectionMode,
          proxy: proxy,
        ),
        if (runningMode != null) ...[
          connectionPhaseProvider.overrideWithValue(ConnectionPhase.connected),
          runningSessionModeProvider.overrideWithValue(runningMode),
        ],
        if (windowsKillSwitch != null)
          windowsKillSwitchProvider.overrideWith(
            () => FakeWindowsKillSwitch(windowsKillSwitch),
          ),
        proxyPortProbeProvider.overrideWith(
          (ref) => (int port) async => portTaken,
        ),
      ],
      // The look follows the stored choice the overrides carry.
      reduceMotion: null,
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await pumpFrames(tester);
  }

  /// Pictures, such as the disguise's tiles, decode off the frame.
  Future<void> drawPictures(WidgetTester tester) async {
    await tester.runAsync(() async {
      for (final picture in find.byType(Image).evaluate()) {
        await precacheImage((picture.widget as Image).image, picture);
      }
    });
    await pumpFrames(tester);
  }

  Future<void> expectFrame(WidgetTester tester, String name) async {
    if (find.byType(SettingsMimic).evaluate().isNotEmpty) {
      await drawPictures(tester);
    }
    await expectLater(
      find.byKey(frameKey),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  /// A drawer, a sheet or a dialog is an overlay above the frame.
  Future<void> expectOverlay(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      final suffix = '${shell.key}_${variant.key}';

      if (shell.value == ShellMode.mobile) {
        // Design golden: NM1 goldens/settings_home_mobile
        testWidgets('settings home mobile ${variant.key}', (tester) async {
          await pumpSettings(tester, shell.value, variant.value);
          await expectFrame(tester, 'settings_home_$suffix');
        });
        // Design golden: NM69 goldens/settings_home_advanced_mobile
        testWidgets('settings advanced home mobile ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            advanced: true,
          );
          await expectFrame(tester, 'settings_home_advanced_$suffix');
        });
        // Design golden: NM2 goldens/settings_connection_mobile
        testWidgets('settings connection mobile ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(tester, shell.value, variant.value);
          await tap(tester, _labels.settings.tab.connection);
          await expectFrame(tester, 'settings_connection_$suffix');
        });
      }

      // K43's layout with its defaults: NM52 and NS17; the advanced window's
      // is NP37, Advanced settings on, Table chosen and Power Comet.
      // Design golden: NM52 goldens/settings_mobile
      // Design golden: NS17 goldens/settings_simple
      // Design golden: NP37 goldens/settings_advanced
      testWidgets('settings ${shell.key} ${variant.key}', (tester) async {
        final advanced = shell.value == ShellMode.desktopAdvanced;
        await pumpSettings(
          tester,
          shell.value,
          variant.value,
          homeStyle: advanced ? HomeStyle.table : HomeStyle.button,
          connectLook: advanced ? ConnectLookChoice.powerComet : null,
          mimic: shell.value == ShellMode.mobile,
          inShell: true,
        );

        if (shell.value == ShellMode.mobile) {
          await tap(tester, _labels.settings.interfaceSection);
        }
        await expectFrame(tester, 'settings_$suffix');
      });

      // NM53 and NS18: List chosen, so Connect button's row is not shown. The
      // advanced window draws Table's frame, NP37, instead.
      // Design golden: NM53 goldens/settings_list_mobile
      // Design golden: NS18 goldens/settings_list_simple
      if (shell.value != ShellMode.desktopAdvanced) {
        testWidgets('settings list ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            homeStyle: HomeStyle.list,
            mimic: shell.value == ShellMode.mobile,
            inShell: true,
          );

          if (shell.value == ShellMode.mobile) {
            await tap(tester, _labels.settings.interfaceSection);
          }
          await expectFrame(tester, 'settings_list_$suffix');
        });
      }

      // NS16 and NM51: Settings › Interface with Reduce motion on, its toggler
      // lit. The desktop's frame is the simple shell's.
      // Design golden: NS16 goldens/settings_reduce_motion_simple
      // Design golden: NM51 goldens/settings_reduce_motion_mobile
      if (shell.value != ShellMode.desktopAdvanced) {
        testWidgets('settings reduce motion ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            reduceMotionChoice: true,
            mimic: shell.value == ShellMode.mobile,
            inShell: true,
          );
          if (shell.value == ShellMode.mobile) {
            await tap(tester, _labels.settings.interfaceSection);
          }
          await tester.ensureVisible(
            find.text(_labels.settings.reduceMotion.title),
          );
          await pumpFrames(tester);

          await expectFrame(tester, 'settings_reduce_motion_$suffix');
        });
      }

      // Design golden: NS8 goldens/settings_language_simple
      // Design golden: NP18 goldens/settings_language_advanced
      // Design golden: NM27 goldens/settings_language_mobile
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

      if (shell.value != ShellMode.mobile) {
        // Design golden: NS22 goldens/settings_windows_tray_simple
        testWidgets(
          'NS22 Windows tray $suffix',
          variant: TargetPlatformVariant.only(TargetPlatform.windows),
          (tester) async {
            tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
              windowsTrayChannel,
              (call) async => <String, bool>{},
            );
            addTearDown(() {
              tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
                windowsTrayChannel,
                null,
              );
            });
            await pumpSettings(tester, shell.value, variant.value);
            final launch = find.text(_labels.settings.launchAtSignIn);
            await tester.ensureVisible(launch);
            final scrollable = tester.state<ScrollableState>(
              find
                  .ancestor(of: launch, matching: find.byType(Scrollable))
                  .first,
            );
            scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
            );
            await mouse.addPointer(location: tester.getCenter(launch));
            await pumpFrames(tester);

            await expectFrame(tester, 'settings_windows_tray_$suffix');
            await mouse.removePointer();
          },
        );
      }

      // The phone's page without a sheet, where NM52 alone does not show what a
      // pick or a press does to it. NM54: a finger on List. NM55: Power Comet
      // picked. NM56: Light Rose picked, the page repainted where it stands.
      // NM99–NM102: the disguise row and its question for each session.
      // Design golden: NM54 goldens/settings_home_style_mobile
      // Design golden: NM55 goldens/settings_connect_button_mobile
      // Design golden: NM56 goldens/settings_theme_mobile
      // Design golden: NM57 goldens/settings_scale_mobile
      // Design golden: NM99 goldens/settings_interface_end_mobile
      // Design golden: NM100 goldens/settings_mimic_confirm_mobile
      // Design golden: NM101 goldens/settings_mimic_vpn_mobile
      // Design golden: NM102 goldens/settings_mimic_proxy_mobile
      if (shell.value == ShellMode.mobile) {
        Future<void> openInterface(
          WidgetTester tester, {
          ConnectionMode? runningMode,
          ThemeVariant? theme,
          ConnectLookChoice? connectLook,
        }) async {
          await pumpSettings(
            tester,
            shell.value,
            theme ?? variant.value,
            connectLook: connectLook,
            runningMode: runningMode,
            mimic: true,
            inShell: true,
          );
          await tap(tester, _labels.settings.interfaceSection);
        }

        Future<void> scrollToEnd(WidgetTester tester) async {
          final position =
              tester
                  .state<ScrollableState>(
                    find
                        .ancestor(
                          of: find.text(_labels.settings.mimic.weather),
                          matching: find.byType(Scrollable),
                        )
                        .first,
                  )
                  .position;
          position.jumpTo(position.maxScrollExtent);
          await pumpFrames(tester);
        }

        Future<void> expectPage(WidgetTester tester, String name) async {
          await drawPictures(tester);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/settings_${name}_$suffix.png'),
          );
        }

        testWidgets('settings home_style ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await openInterface(tester);

          final finger = await tester.startGesture(
            tester.getCenter(find.text(_labels.settings.homeStyle.list)),
          );
          await pumpFrames(tester);
          await expectPage(tester, 'home_style');
          await finger.cancel();
        });

        testWidgets('settings connect_button ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await openInterface(
            tester,
            connectLook: ConnectLookChoice.powerComet,
          );
          await expectPage(tester, 'connect_button');
        });

        testWidgets('settings theme ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await openInterface(tester, theme: ThemeVariant.lightRose);
          await expectPage(tester, 'theme');
        });

        testWidgets('settings scale ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await openInterface(tester);
          await tap(tester, _labels.settings.scale.title);
          await expectPage(tester, 'scale');
        });

        for (final (name, tile, runningMode) in [
          ('interface_end', null, null),
          ('mimic_confirm', _labels.settings.mimic.weather, null),
          ('mimic_vpn', _labels.settings.mimic.weather, ConnectionMode.vpn),
          ('mimic_proxy', _labels.settings.mimic.weather, ConnectionMode.proxy),
        ]) {
          testWidgets('settings $name ${shell.key} ${variant.key}', (
            tester,
          ) async {
            await openInterface(tester, runningMode: runningMode);
            await scrollToEnd(tester);
            if (tile != null) await tap(tester, tile);
            await expectPage(tester, name);
          });
        }

        // The page on the smaller phones: NM83, and NM84 with NM85 its end.
        // Design golden: NM83 goldens/settings_interface_360_mobile
        // Design golden: NM84 goldens/settings_interface_small_mobile
        // Design golden: NM85 goldens/settings_interface_small_end_mobile
        for (final (name, size, atEnd) in [
          ('interface_360', const Size(360, 780), false),
          ('interface_small', const Size(360, 640), false),
          ('interface_small_end', const Size(360, 640), true),
        ]) {
          testWidgets('settings $name ${shell.key} ${variant.key}', (
            tester,
          ) async {
            await pumpSettings(
              tester,
              shell.value,
              variant.value,
              mimic: true,
              size: size,
              inShell: true,
            );
            await tap(tester, _labels.settings.interfaceSection);
            if (atEnd) await scrollToEnd(tester);
            await expectPage(tester, name);
          });
        }
      }

      // NS21: Interface scale's select open, the four scales and 1 checked.
      // Design golden: NS21 goldens/settings_scale_select_simple
      if (shell.value == ShellMode.desktopSimple) {
        testWidgets('settings scale select ${shell.key} ${variant.key}', (
          tester,
        ) async {
          await pumpSettings(tester, shell.value, variant.value);

          await tester.tap(find.byType(GlitchSelect<double>));
          await pumpFrames(tester);

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/settings_scale_select_$suffix.png'),
          );
        });
      }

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
          await tap(tester, _labels.settings.tab.connection);
          await tester.ensureVisible(find.text(_labels.settings.updates.title));
          await pumpFrames(tester);

          await expectFrame(tester, 'settings_advanced_$suffix');
        });

        // NM36, and the same sheet with Mihomo missing from the build.
        for (final (name, linked) in [
          // Design golden: NM36 goldens/settings_engine_mobile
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
            await tap(tester, _labels.settings.tab.connection);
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
        // Design golden: NM40 goldens/settings_balancer_mobile
        // Design golden: NP30 goldens/settings_balancer_advanced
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
          if (shell.value == ShellMode.mobile) {
            await tap(tester, _labels.settings.tab.connection);
          }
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
        // Design golden: NP2 goldens/settings_connection_advanced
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
        // Design golden: NP15 goldens/settings_updates_advanced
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
        // Design golden: NP16 goldens/settings_updates_server_advanced
        // Design golden: NP17 goldens/settings_updates_picker_advanced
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
        // Design golden: NM33 goldens/settings_kill_switch_on_mobile
        // Design golden: NM62 goldens/settings_kill_switch_unread_mobile
        for (final (name, on) in [('on', true), ('unread', null)]) {
          testWidgets('settings kill switch $name ${variant.key}', (
            tester,
          ) async {
            await pumpSettings(
              tester,
              shell.value,
              variant.value,
              advanced: on == true,
              killSwitchOn: on,
            );
            await tap(tester, _labels.settings.tab.connection);
            expect(
              find.text(_labels.settings.killSwitch.title).hitTestable(),
              findsOneWidget,
            );

            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile(
                'goldens/settings_kill_switch_${name}_$suffix.png',
              ),
            );
          });
        }

        // Design golden: NM17 goldens/settings_updates_sheet_directly_mobile
        // Design golden: NM18 goldens/settings_updates_sheet_proxy_mobile
        // Design golden: NM19 goldens/settings_updates_sheet_server_mobile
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

            await tap(tester, _labels.settings.tab.connection);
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

        // Design golden: NM20 goldens/settings_updates_picker_mobile
        testWidgets('settings updates picker ${variant.key}', (tester) async {
          await pumpSettings(
            tester,
            shell.value,
            variant.value,
            advanced: true,
            updateRoute: UpdateRouteChoice.server,
            updateServer: const SelectedServer(101),
          );

          await tap(tester, _labels.settings.tab.connection);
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
            UpdateRouteReset.providerAuto('Example VPN'),
          ),
          ('own', UpdateRouteChoice.directly, UpdateRouteReset.directly),
        ]) {
          // Design golden: NM21 goldens/settings_updates_toast_provider_mobile
          // Design golden: NM22 goldens/settings_updates_toast_own_mobile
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
                      ? SelectedBalancer.ofProvider(42)
                      : null,
              resets: resets.stream,
            );
            await tap(tester, _labels.settings.tab.connection);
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

          await tap(tester, _labels.settings.tab.connection);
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

        // Design golden: NM3 goldens/settings_routing_screen_mobile
        testWidgets('settings routing screen ${variant.key}', (tester) async {
          await pumpSettings(tester, shell.value, variant.value);

          await tap(tester, _labels.settings.routing.title);

          await expectFrame(tester, 'settings_routing_screen_$suffix');
        });
      }
    }
  }

  const sampleProxy = ProxySettings(
    port: 10808,
    login: 'u5k2m9qd',
    password: 'Xr7pQ2vLm9KdT4wz',
  );

  Future<void> openConnection(WidgetTester tester) =>
      tap(tester, _labels.settings.tab.connection);

  /// The kill switch's service is installed, so its row can stand.
  WindowsKillSwitchState killSwitch({required bool on}) =>
      WindowsKillSwitchState(
        service: WindowsServicePresence.running,
        on: on,
        reported: true,
      );

  Future<void> openProxy(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('proxy-row')));
    await pumpFrames(tester);
  }

  for (final variant in goldenVariants.entries) {
    for (final (name, shell, connectionMode, killSwitchOn) in const [
      // Design golden: NS12 goldens/settings_mode_proxy_simple
      (
        'settings_mode_proxy_simple',
        ShellMode.desktopSimple,
        ConnectionMode.proxy,
        false,
      ),
      // Design golden: NS35 goldens/settings_mode_system_proxy_simple
      (
        'settings_mode_system_proxy_simple',
        ShellMode.desktopSimple,
        ConnectionMode.systemProxy,
        false,
      ),
      // Design golden: NP44 goldens/settings_mode_system_proxy_advanced
      (
        'settings_mode_system_proxy_advanced',
        ShellMode.desktopAdvanced,
        ConnectionMode.systemProxy,
        false,
      ),
      // Design golden: NS30 goldens/settings_proxy_kill_switch_simple
      (
        'settings_proxy_kill_switch_simple',
        ShellMode.desktopSimple,
        ConnectionMode.proxy,
        true,
      ),
      // Design golden: NP43 goldens/settings_proxy_kill_switch_advanced
      (
        'settings_proxy_kill_switch_advanced',
        ShellMode.desktopAdvanced,
        ConnectionMode.systemProxy,
        true,
      ),
    ]) {
      testWidgets('$name ${variant.key}', (tester) async {
        await pumpSettings(
          tester,
          shell,
          variant.value,
          connectionMode: connectionMode,
          proxy: sampleProxy,
          hotspot: FakeHotspotService.supported(),
          windowsKillSwitch: killSwitch(on: killSwitchOn),
        );
        await openConnection(tester);
        await expectFrame(tester, '${name}_${variant.key}');
      });
    }

    // Design golden: NS13 goldens/settings_proxy_drawer_simple
    testWidgets('proxy drawer simple ${variant.key}', (tester) async {
      captureSecretClipboard((_) {});
      await pumpSettings(
        tester,
        ShellMode.desktopSimple,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
        hotspot: FakeHotspotService.supported(),
      );
      await openConnection(tester);
      await openProxy(tester);
      await tester.tap(findIconButton(_labels.accessibility.copy).first);
      await pumpFrames(tester);
      await expectOverlay(
        tester,
        'settings_proxy_drawer_simple_${variant.key}',
      );
    });

    // Design golden: NS31 goldens/settings_proxy_port_taken_simple
    testWidgets('proxy port taken simple ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.desktopSimple,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
        hotspot: FakeHotspotService.supported(),
        portTaken: true,
      );
      await openConnection(tester);
      await openProxy(tester);
      await expectOverlay(
        tester,
        'settings_proxy_port_taken_simple_${variant.key}',
      );
    });

    // Design golden: NS36 goldens/settings_proxy_characters_simple
    testWidgets('proxy characters simple ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.desktopSimple,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
        hotspot: FakeHotspotService.supported(),
      );
      await openConnection(tester);
      await openProxy(tester);
      await tester.enterText(
        find.byKey(const Key('proxy-password-field')),
        'P@ssw0rd!',
      );
      // Without the ring and the caret, whose blink a frame would catch.
      FocusManager.instance.primaryFocus?.unfocus();
      await pumpFrames(tester);
      await expectOverlay(
        tester,
        'settings_proxy_characters_simple_${variant.key}',
      );
    });

    // Design golden: NP35 goldens/settings_system_proxy_advanced
    testWidgets('system proxy advanced ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.desktopAdvanced,
        variant.value,
        connectionMode: ConnectionMode.systemProxy,
        proxy: sampleProxy,
        hotspot: FakeHotspotService.supported(),
      );
      await openConnection(tester);
      await openProxy(tester);
      await expectOverlay(
        tester,
        'settings_system_proxy_advanced_${variant.key}',
      );
    });

    // Design golden: NM64 goldens/settings_mode_proxy_mobile
    testWidgets('connection mode proxy mobile ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.mobile,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
      );
      await openConnection(tester);
      await expectFrame(tester, 'settings_mode_proxy_mobile_${variant.key}');
    });

    // Design golden: NM49 goldens/settings_proxy_sheet_mobile
    testWidgets('proxy sheet mobile ${variant.key}', (tester) async {
      captureSecretClipboard((_) {});
      await pumpSettings(
        tester,
        ShellMode.mobile,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
      );
      await openConnection(tester);
      await openProxy(tester);
      await tester.tap(findIconButton(_labels.accessibility.copy).last);
      await pumpFrames(tester);
      await expectOverlay(tester, 'settings_proxy_sheet_mobile_${variant.key}');
    });

    // Design golden: NM48 goldens/settings_proxy_auth_dialog_mobile
    testWidgets('proxy auth dialog mobile ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.mobile,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
      );
      await openConnection(tester);
      await openProxy(tester);
      await tester.tap(find.byKey(const Key('proxy-auth')));
      await pumpFrames(tester);
      await expectOverlay(
        tester,
        'settings_proxy_auth_dialog_mobile_${variant.key}',
      );
    });

    // Design golden: NM63 goldens/settings_proxy_port_taken_mobile
    testWidgets('proxy port taken mobile ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.mobile,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
        portTaken: true,
      );
      await openConnection(tester);
      await openProxy(tester);
      await expectOverlay(
        tester,
        'settings_proxy_port_taken_mobile_${variant.key}',
      );
    });

    // Design golden: NM65 goldens/settings_proxy_characters_mobile
    testWidgets('proxy characters mobile ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.mobile,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
      );
      await openConnection(tester);
      await openProxy(tester);
      await tester.enterText(
        find.byKey(const Key('proxy-password-field')),
        'P@ssw0rd!',
      );
      // Without the ring and the caret, whose blink a frame would catch.
      FocusManager.instance.primaryFocus?.unfocus();
      await pumpFrames(tester);
      await expectOverlay(
        tester,
        'settings_proxy_characters_mobile_${variant.key}',
      );
    });

    // Design golden: NM50 goldens/settings_proxy_lockdown_mobile
    testWidgets('proxy lockdown mobile ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.mobile,
        variant.value,
        connectionMode: ConnectionMode.proxy,
        proxy: sampleProxy,
        killSwitchOn: true,
      );
      await openConnection(tester);
      await expectFrame(
        tester,
        'settings_proxy_lockdown_mobile_${variant.key}',
      );
    });

    // The HWID (K15), Advanced's row under the kill switch.
    // Design golden: NM75 goldens/settings_hwid_mobile
    testWidgets('hwid mobile ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.mobile,
        variant.value,
        advanced: true,
      );
      await openConnection(tester);
      await expectFrame(tester, 'settings_hwid_mobile_${variant.key}');
    });

    // Design golden: NM76 goldens/settings_hwid_change_mobile
    testWidgets('hwid change mobile ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.mobile,
        variant.value,
        advanced: true,
      );
      await openConnection(tester);
      await tester.tap(findIconButton(_labels.settings.hwid.change.title));
      await pumpFrames(tester);
      await expectOverlay(tester, 'settings_hwid_change_mobile_${variant.key}');
    });

    // Design golden: NP51 goldens/settings_hwid_turn_off_advanced
    testWidgets('hwid turn off advanced ${variant.key}', (tester) async {
      await pumpSettings(tester, ShellMode.desktopAdvanced, variant.value);
      await openConnection(tester);
      await tap(tester, _labels.settings.hwid.title);
      await expectOverlay(
        tester,
        'settings_hwid_turn_off_advanced_${variant.key}',
      );
    });

    // Design golden: NP52 goldens/settings_hwid_not_shared_advanced
    testWidgets('hwid not shared advanced ${variant.key}', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.desktopAdvanced,
        variant.value,
        shareHwid: false,
      );
      await openConnection(tester);
      await expectFrame(
        tester,
        'settings_hwid_not_shared_advanced_${variant.key}',
      );
    });
  }
}
