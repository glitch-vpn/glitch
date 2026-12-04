// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/app_update_window.dart';
import 'package:glitch_vpn/app/self_update_flow.dart';
import 'package:glitch_vpn/app/tv_app_update.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/updates/app_update.dart';
import 'package:glitch_vpn/data/updates/release_manifest.dart';
import 'package:glitch_vpn/data/updates/self_update_platform.dart';

import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';

const _notes = {
  'en':
      'Connecting is faster after a network change.\n'
      'Fixes a rare disconnect on Wi-Fi.',
};

ReleaseManifest _release({bool security = false}) => ReleaseManifest(
  version: '1.4.0',
  security: security,
  play: true,
  notes: _notes,
);

const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

/// Design frames: TV140 (the window from Play), TV141 (GitHub offer), TV142
/// (the security fix), TV143 (About with Check for updates first, a newer
/// version found), TV144 (allow installs), TV146 (downloading) and TV147
/// (Android refused with release QR).
void main() {
  setUpAll(loadAppFonts);

  Future<void> openWindow(
    WidgetTester tester,
    ThemeVariant variant,
    ReleaseManifest release,
  ) async {
    late WidgetRef captured;
    late BuildContext inside;
    await pumpScreen(
      tester,
      Consumer(
        builder: (context, ref, _) {
          captured = ref;
          inside = context;
          return const SizedBox.expand();
        },
      ),
      mode: ShellMode.television,
      variant: variant,
      settle: false,
      tickersEnabled: true,
      overrides: [installedFromPlayProvider.overrideWith((ref) async => true)],
    );
    showAppUpdateWindow(inside, captured, release);
    await pumpFrames(tester);
    // A key from the remote puts the ring on the focused button, as a D-pad
    // does; ← stays on Update.
    await pressKeys(tester, [_left]);
  }

  Future<void> openSelfUpdate(
    WidgetTester tester,
    ThemeVariant variant,
    SelfUpdateState initialState, {
    LogicalKeyboardKey focusKey = _left,
  }) async {
    final controller = SelfUpdateController(
      release: _release(),
      platform: _NoopSelfUpdatePlatform(),
      isVpnConnected: () => initialState.vpnConnected,
      initialState: initialState,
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
    );
    showTvSelfUpdate(
      inside,
      release: _release(),
      installedVersion: '1.0.1',
      controller: controller,
    );
    await pumpFrames(tester);
    await pressKeys(tester, [focusKey]);
  }

  // Design golden: TV140 goldens/app_update_tv_tv140
  goldenFrames(
    file: 'app_update_tv',
    name: 'tv140',
    label: 'the window from Play',
    pump: (tester, variant) => openWindow(tester, variant, _release()),
    settleDPad: true,
  );

  // Design golden: TV141 goldens/app_update_tv_tv141
  goldenFrames(
    file: 'app_update_tv',
    name: 'tv141',
    label: 'the window from GitHub',
    pump:
        (tester, variant) => openSelfUpdate(
          tester,
          variant,
          const SelfUpdateState(step: SelfUpdateStep.offer, apkSizeMb: 31),
        ),
    settleDPad: true,
  );

  // Design golden: TV144 goldens/app_update_tv_tv144
  goldenFrames(
    file: 'app_update_tv',
    name: 'tv144',
    label: 'allow installs from Glitch VPN',
    pump:
        (tester, variant) => openSelfUpdate(
          tester,
          variant,
          const SelfUpdateState(step: SelfUpdateStep.allow),
        ),
    settleDPad: true,
  );

  // Design golden: TV146 goldens/app_update_tv_tv146
  goldenFrames(
    file: 'app_update_tv',
    name: 'tv146',
    label: 'downloading with Cancel focused',
    pump:
        (tester, variant) => openSelfUpdate(
          tester,
          variant,
          const SelfUpdateState(
            step: SelfUpdateStep.downloading,
            receivedBytes: 12 * 1024 * 1024,
            totalBytes: 31 * 1024 * 1024,
          ),
          focusKey: _right,
        ),
    settleDPad: true,
  );

  // Design golden: TV147 goldens/app_update_tv_tv147
  goldenFrames(
    file: 'app_update_tv',
    name: 'tv147',
    label: 'Android refused with release QR',
    pump:
        (tester, variant) => openSelfUpdate(
          tester,
          variant,
          const SelfUpdateState(step: SelfUpdateStep.refused),
        ),
    settleDPad: true,
  );

  // Design golden: TV142 goldens/app_update_tv_tv142
  goldenFrames(
    file: 'app_update_tv',
    name: 'tv142',
    label: 'the security fix',
    pump:
        (tester, variant) =>
            openWindow(tester, variant, _release(security: true)),
    settleDPad: true,
  );

  // Design golden: TV143 goldens/app_update_tv_tv143
  goldenFrames(
    file: 'app_update_tv',
    name: 'tv143',
    label: 'About, a newer version found',
    pump: (tester, variant) async {
      await pumpTvSettings(
        tester,
        variant: variant,
        appUpdate: const AppUpdateView(
          waiting: WaitingVersion('1.4.0', security: false),
        ),
      );
      await pressKeys(tester, [_down, _down, _down, _down, _right]);
    },
    settleDPad: true,
  );

  testWidgets('Later closes the TV window and the D-pad starts on Update', (
    tester,
  ) async {
    await underAndroid(() async {
      await openWindow(tester, ThemeVariant.dark, _release());
      expect(find.text('Glitch VPN 1.4.0'), findsWidgets);
      expect(focusedSpot(), 'tv update');

      await pressKeys(tester, [_right, _select]);
      await settleTv(tester);

      expect(find.text('Glitch VPN 1.4.0'), findsNothing);
    });
  });
}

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

  @override
  Future<void> setWasConnected(bool wasConnected) async {}

  @override
  Future<bool> takeWasConnected() async => false;

  @override
  Future<void> markReconnectDone() async {}
}
