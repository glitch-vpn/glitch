// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_update_window.dart';
import 'package:glitch/app/self_update_flow.dart';
import 'package:glitch/app/shell/device_shell.dart';
import 'package:glitch/app/shell/shell_mode_provider.dart';
import 'package:glitch/app/system_start_readiness.dart';
import 'package:glitch/app/tv_app_update.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/updates/release_manifest.dart';
import 'package:glitch/data/updates/self_update_platform.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/features/settings/application/autostart_row_found.dart';
import 'package:glitch/features/settings/application/geo_settings_controller.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/settings_section.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/tablet_shell.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/features/settings/presentation/tablet_settings.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnBatteryState, VpnEngine;

import '../features/settings/autostart_block_test.dart' show HeldAutostartFound;
import '../support/advanced_routing_host.dart';
import '../support/fake_system_consents.dart';
import '../support/fake_system_kill_switch.dart';
import '../support/fixtures.dart';
import '../support/geo_settings_host.dart';
import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';
import '../support/routing_fixtures.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';

// K51's frames: the connection block off and on (GM1–GM3, GB1), the switch
// found after the update window's link (GM6), the install line (GM4, GM5,
// GM7, TV160, TV161) and the television's rows (TV158, TV159).

const _notes = {
  'en':
      'Connecting is faster after a network change.\n'
      'Fixes a rare disconnect on Wi-Fi.',
};

ReleaseManifest _release() => ReleaseManifest(
  version: '1.4.0',
  security: false,
  play: true,
  notes: _notes,
);

const _ready = SystemStartReadiness(connectsOnSystemStart: true);
const _notReady = SystemStartReadiness(connectsOnSystemStart: false);

class _NoopSelfUpdatePlatform implements SelfUpdatePlatform {
  @override
  Future<List<String>> supportedAbis() async => const ['arm64-v8a'];

  @override
  Future<bool> canRequestPackageInstalls() async => true;

  @override
  Future<bool> openInstallSettings() async => true;

  @override
  Future<ApkInstallOutcome> installApk(String filePath) async =>
      ApkInstallOutcome.installed;
}

class _ConnectionAsked extends RequestedSettingsSection {
  @override
  SettingsSection build() => SettingsSection.connection;
}

List<Override> _settingsOverrides(
  ThemeVariant variant,
  ShellMode shell, {
  bool start = false,
  bool launch = false,
  bool? vpn = true,
  VpnBatteryState? battery = VpnBatteryState.unrestricted,
  bool? notifications = true,
  XiaomiAutostart? xiaomi,
  bool found = false,

  /// The connection head: VPN status, battery usage and, on Xiaomi, Autostart.
  bool statusRows = false,

  /// The tablet page already overrides the kill switch, the subscription list,
  /// the preferences and the group list. Naming them again is refused.
  bool tabletPage = false,
}) => [
  shellModeProvider.overrideWithValue(shell),
  deviceShellProvider.overrideWithValue(shell),
  if (!tabletPage)
    systemKillSwitchProvider.overrideWithValue(FakeSystemKillSwitch(false)),
  systemConsentsProvider.overrideWithValue(
    FakeSystemConsents(offersStatusNotification: statusRows),
  ),
  if (!tabletPage)
    subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
  if (!tabletPage)
    configGroupsProvider.overrideWith((ref) => Stream.value(sampleProviders())),
  if (!tabletPage)
    preferencesProvider.overrideWith(
      (ref) => Stream.value(
        preferences(
          themeMode: variant.mode,
          lightPalette: LightPalette.neutral,
          startWithSystem: start,
          connectOnLaunch: launch,
        ),
      ),
    ),
  routingControllerProvider.overrideWith(
    () => StaticRoutingController(
      RoutingState(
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
            rules: const [],
          ),
        ],
      ),
    ),
  ),
  standardRoutingProvider.overrideWith(
    (ref) => Stream.value(
      StandardProjection.read(
        groups: [ruleGroupWithRules()],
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
  availableEnginesProvider.overrideWith(
    (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
  ),
  vpnConsentProvider.overrideWith((ref) async => vpn),
  batteryStateProvider.overrideWith((ref) async => battery),
  notificationPermissionProvider.overrideWith((ref) async => notifications),
  xiaomiAutostartProvider.overrideWith((ref) async => xiaomi),
  if (shell == ShellMode.tablet)
    requestedSettingsSectionProvider.overrideWith(_ConnectionAsked.new),
  if (found) autostartRowFoundProvider.overrideWith(HeldAutostartFound.new),
];

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpSettings(
    WidgetTester tester,
    ThemeVariant variant,
    ShellMode mode, {
    bool start = false,
    bool launch = false,
    bool? vpn = true,
    VpnBatteryState? battery = VpnBatteryState.unrestricted,
    bool? notifications = true,
    XiaomiAutostart? xiaomi,
    bool found = false,
    bool statusRows = false,
    String anchor = 'CONNECTION',
  }) async {
    if (mode == ShellMode.tablet) {
      await pumpTabletPage(
        tester,
        variant,
        ShellDestination.settings,
        const TabletPage(
          lead: TabletSettingsSections(),
          main: TabletSettingsDetail(),
        ),
        storedPreferences: preferences(
          themeMode: variant.mode,
          lightPalette: LightPalette.neutral,
          startWithSystem: start,
          connectOnLaunch: launch,
        ),
        overPage: _settingsOverrides(
          variant,
          mode,
          start: start,
          launch: launch,
          vpn: vpn,
          battery: battery,
          notifications: notifications,
          xiaomi: xiaomi,
          found: found,
          statusRows: statusRows,
          tabletPage: true,
        ),
      );
      await tester.ensureVisible(find.text(anchor));
      await pumpFrames(tester);
      return;
    }
    await pumpScreen(
      tester,
      framed(const SettingsScreen()),
      mode: mode,
      variant: variant,
      settle: false,
      tickersEnabled: true,
      reduceMotion: null,
      overrides: _settingsOverrides(
        variant,
        mode,
        start: start,
        launch: launch,
        vpn: vpn,
        battery: battery,
        notifications: notifications,
        xiaomi: xiaomi,
        found: found,
        statusRows: statusRows,
      ),
    );
    await pumpFrames(tester);
    await tester.ensureVisible(find.text(anchor));
    await pumpFrames(tester);
  }

  void settingsFrame(
    String name,
    String label, {
    bool start = false,
    bool launch = false,
    bool? vpn = true,
    VpnBatteryState? battery = VpnBatteryState.unrestricted,
    bool? notifications = true,
    XiaomiAutostart? xiaomi,
    bool found = false,
    bool statusRows = false,
    String anchor = 'CONNECTION',
    ShellMode mode = ShellMode.mobile,
  }) {
    goldenFrames(
      file: 'autostart',
      name: name,
      label: label,
      variants: goldenVariants,
      pump:
          (tester, variant) => pumpSettings(
            tester,
            variant,
            mode,
            start: start,
            launch: launch,
            vpn: vpn,
            battery: battery,
            notifications: notifications,
            xiaomi: xiaomi,
            found: found,
            statusRows: statusRows,
            anchor: anchor,
          ),
    );
  }

  // Design golden: GM1 goldens/autostart_gm1
  settingsFrame('gm1', 'both switches off');

  // Design golden: GM2 goldens/autostart_gm2
  settingsFrame(
    'gm2',
    'both on, everything granted, the head muted',
    start: true,
    launch: true,
    statusRows: true,
  );

  // Design golden: GM3 goldens/autostart_gm3
  settingsFrame(
    'gm3',
    'on, a Xiaomi, battery and Autostart warning',
    start: true,
    statusRows: true,
    battery: VpnBatteryState.optimized,
    xiaomi: XiaomiAutostart.unknown,
  );

  // Design golden: GM6 goldens/autostart_gm6
  settingsFrame(
    'gm6',
    'the switch found',
    found: true,
    anchor: 'Start automatically',
  );

  // Design golden: GB1 goldens/autostart_gb1
  settingsFrame(
    'gb1',
    'the tablet, on, a Xiaomi, battery and Autostart warning',
    mode: ShellMode.tablet,
    start: true,
    statusRows: true,
    anchor: 'Connect on launch',
    battery: VpnBatteryState.optimized,
    xiaomi: XiaomiAutostart.unknown,
  );

  // Design golden: OM18 goldens/autostart_om18
  settingsFrame(
    'om18',
    'stock, VPN status on and battery optimized',
    statusRows: true,
    battery: VpnBatteryState.optimized,
  );

  // Design golden: OM19 goldens/autostart_om19
  settingsFrame(
    'om19',
    'a Xiaomi, Start automatically on, battery and Autostart warning',
    statusRows: true,
    start: true,
    battery: VpnBatteryState.optimized,
    xiaomi: XiaomiAutostart.unknown,
  );

  // Design golden: OB5 goldens/autostart_ob5
  settingsFrame(
    'ob5',
    'the tablet, stock, VPN status on and battery optimized',
    mode: ShellMode.tablet,
    statusRows: true,
    battery: VpnBatteryState.optimized,
    anchor: 'VPN status',
  );

  Future<void> pumpInstall(
    WidgetTester tester,
    ThemeVariant variant,
    ShellMode mode,
    SelfUpdateState state,
    SystemStartReadiness readiness,
  ) async {
    final controller = SelfUpdateController(
      release: _release(),
      platform: _NoopSelfUpdatePlatform(),
      isVpnConnected: () => state.vpnConnected,
      initialState: state,
    );
    addTearDown(controller.dispose);
    await pumpScreen(
      tester,
      Builder(
        builder:
            (context) => Center(
              child: TextButton(
                onPressed:
                    () => showGlitchDialogWidget<void>(
                      context,
                      mode: mode,
                      scrimCancels: true,
                      child: SelfUpdateDialog(
                        release: _release(),
                        installedVersion: '1.0.1',
                        controller: controller,
                        mode: mode,
                        onOpenRelease: () async {},
                      ),
                    ),
                child: const Text('open'),
              ),
            ),
      ),
      mode: mode,
      variant: variant,
      settle: false,
      tickersEnabled: true,
      overrides: [
        systemStartReadinessProvider.overrideWith((ref) async => readiness),
      ],
    );
    await tester.tap(find.text('open'));
    await pumpFrames(tester);
  }

  void installFrame(
    String name,
    String label,
    SelfUpdateState state,
    SystemStartReadiness readiness,
  ) {
    goldenFrames(
      file: 'autostart',
      name: name,
      label: label,
      variants: goldenVariants,
      pump:
          (tester, variant) =>
              pumpInstall(tester, variant, ShellMode.mobile, state, readiness),
    );
  }

  const connected = SelfUpdateState(
    step: SelfUpdateStep.install,
    apkPath: '/tmp/update.apk',
    vpnConnected: true,
  );
  const down = SelfUpdateState(
    step: SelfUpdateStep.install,
    apkPath: '/tmp/update.apk',
  );

  // Design golden: GM4 goldens/autostart_gm4
  installFrame('gm4', 'install, the tunnel returns', connected, _ready);

  // Design golden: GM5 goldens/autostart_gm5
  installFrame('gm5', 'install, open the app', connected, _notReady);

  // Design golden: GM7 goldens/autostart_gm7
  installFrame('gm7', 'install, the tunnel was down', down, _ready);

  Future<void> pumpTvInstall(
    WidgetTester tester,
    ThemeVariant variant,
    SystemStartReadiness readiness,
  ) async {
    final controller = SelfUpdateController(
      release: _release(),
      platform: _NoopSelfUpdatePlatform(),
      isVpnConnected: () => true,
      initialState: connected,
    );
    addTearDown(controller.dispose);
    late BuildContext inside;
    await pumpScreen(
      tester,
      Builder(
        builder: (context) {
          inside = context;
          return const SizedBox.expand();
        },
      ),
      mode: ShellMode.television,
      variant: variant,
      settle: false,
      tickersEnabled: true,
      overrides: [
        systemStartReadinessProvider.overrideWith((ref) async => readiness),
      ],
    );
    showTvSelfUpdate(
      inside,
      release: _release(),
      installedVersion: '1.0.1',
      controller: controller,
    );
    await pumpFrames(tester);
  }

  // Design golden: TV158 goldens/autostart_tv158
  goldenFrames(
    file: 'autostart',
    name: 'tv158',
    label: 'both off, the D-pad on Start automatically',
    settleDPad: true,
    pump: (tester, variant) async {
      await pumpTvSettings(tester, variant: variant);
      await pressKeys(tester, [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowDown,
      ]);
    },
  );

  // Design golden: TV159 goldens/autostart_tv159
  goldenFrames(
    file: 'autostart',
    name: 'tv159',
    label: 'VPN access missing, the D-pad on it',
    settleDPad: true,
    pump: (tester, variant) async {
      await pumpTvSettings(
        tester,
        variant: variant,
        startWithSystem: true,
        connectOnLaunch: true,
        extraOverrides: [vpnConsentProvider.overrideWith((ref) async => false)],
      );
      await pumpFrames(tester);
      await pressKeys(tester, [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowDown,
      ]);
    },
  );

  // Design golden: TV160 goldens/autostart_tv160
  goldenFrames(
    file: 'autostart',
    name: 'tv160',
    label: 'install, the path under the line',
    settleDPad: true,
    pump: (tester, variant) => pumpTvInstall(tester, variant, _notReady),
  );

  // Design golden: TV161 goldens/autostart_tv161
  goldenFrames(
    file: 'autostart',
    name: 'tv161',
    label: 'install, the tunnel returns',
    settleDPad: true,
    pump: (tester, variant) => pumpTvInstall(tester, variant, _ready),
  );
}
