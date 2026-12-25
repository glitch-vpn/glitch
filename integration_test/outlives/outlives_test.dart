// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:patrol/patrol.dart';

import '../support/another_program.dart';
import 'installed_glitch.dart';

void main() {
  outlives('The tile connects a closed app, and its notification disconnects', (
    glitch,
  ) async {
    await glitch.putTileInShade();
    await glitch.endInBackground();
    await glitch.pressTile();
    expect(await glitch.siteOpens(), glitch.server.page);

    await glitch.disconnectInNotification();
    expect(await glitch.siteCloses(), isNull);
    expect(await glitch.vpnNetworks(), isEmpty);
    expect(await glitch.notifications(settleAt: 0), 0);
  });

  outlives('The tile names what is chosen, and a second press disconnects', (
    glitch,
  ) async {
    await glitch.putTileInShade();
    await glitch.endInBackground();
    await glitch.pressTile();
    await glitch.tileSays(t.serverSelection.auto.title);
    await _shortcutSays(glitch, t.accessibility.disconnect);

    await glitch.pressTile();
    await glitch.tileSays(t.home.status.notConnected);
    await _shortcutSays(glitch, t.accessibility.connect);
    expect(await glitch.siteCloses(), isNull);
  });

  outlives('Left with Back and opened again, the app has the same VPN', (
    glitch,
  ) async {
    await glitch.connect();
    final before = await runInAndroid(_vpnNetwork);
    await glitch.open();
    await glitch.see(t.accessibility.disconnect);
    await runInAndroid('input keyevent KEYCODE_BACK');
    await glitch.waitFor(
      "dumpsys activity activities | grep -q 'ActivityRecord.*$installedApp' "
          '|| echo gone',
      'gone',
    );
    await glitch.open();
    await glitch.see(t.connectionInfo.state.connected);
    expect(before, contains('network{'));
    expect(await runInAndroid(_vpnNetwork), before);
    await glitch.press(t.accessibility.disconnect);
    expect(await glitch.siteCloses(), isNull);
  });

  outlives('The VPN comes back after a crash with one notification, and stays '
      'off after a second crash right then', (glitch) async {
    await glitch.connect();
    await glitch.crash();
    expect(await glitch.siteOpens(), glitch.server.page);
    expect(await glitch.notifications(settleAt: 1), 1);
    expect(await glitch.vpnRestarts(), isNotEmpty);

    await glitch.crash();
    await glitch.waitFor(
      "logcat -d | grep -o 'a restart that did not last: stopping'",
      'stopping',
    );
    expect(await glitch.siteCloses(), isNull);
    expect(await glitch.notifications(settleAt: 0), 0);
  });

  outlives('The VPN comes back after a crash with the tile in the shade', (
    glitch,
  ) async {
    await glitch.putTileInShade();
    await holdRestartsBack();
    // The harder return is the one after Android's idle stop, which not every
    // crash brings: another try for it, and the VPN is back after each.
    for (var crash = 1; crash <= 3; crash++) {
      await glitch.stop();
      await _showTile(glitch);
      await glitch.connect();
      await glitch.crash();
      expect(await glitch.siteOpens(), glitch.server.page, reason: '#$crash');
      final starts = await glitch.logged('Start proc .*glitch.outlives/');
      final last = starts.trim().split('\n').last;
      expect(last, contains('QuickTileService'), reason: 'the tile was first');
      expect(await glitch.notifications(settleAt: 1), 1);
      final idle = await glitch.logged('due to app idle.*GlitchVpnService');
      if (idle.isNotEmpty) break;
    }
  });

  outlives('After Disconnect a crash leaves the VPN off', (glitch) async {
    await glitch.connect();
    await glitch.disconnectInNotification();
    expect(await glitch.siteCloses(), isNull);
    await glitch.crash();
    await glitch.open();
    await glitch.see(t.home.status.notConnected);
    expect(await glitch.vpnRestarts(), isEmpty);
    expect(await glitch.siteCloses(), isNull);
  });

  outlives('An added link is not offered again after Android ended the app', (
    glitch,
  ) async {
    await glitch.addSubscriptionFromLink();
    await glitch.endInBackground();
    await glitch.connect();
    expect(await glitch.siteOpens(), glitch.server.page);
  });

  // These leave the app or Android changed, so they are the last, and in this
  // order: a new install takes half a minute.
  outlives('A disguise takes the tile, and keeps the VPN', (glitch) async {
    // Under its other name the app has another icon to open.
    addTearDown(() => runInAndroid('pm uninstall $installedApp'));
    await glitch.putTileInShade();
    await glitch.connect();
    final before = await runInAndroid(_vpnNetwork);
    await glitch.open();
    await glitch.openSettings(t.settings.interfaceSection);
    await glitch.pressRowBelow(t.settings.mimic.title);
    await glitch.press(t.settings.mimic.weather);
    await glitch.press(t.settings.mimic.confirm.action);
    await glitch.tileSays(t.settings.mimic.weather);
    // Android's word for a tile that cannot be pressed.
    await glitch.tileSays('state=0');
    expect(await glitch.siteOpens(), glitch.server.page);
    expect(await runInAndroid(_vpnNetwork), before);
  });

  outlives('An update over a connected app keeps its servers and the VPN', (
    glitch,
  ) async {
    await glitch.turnOnStartAutomatically();
    await glitch.connect();
    await glitch.update();
    expect(await glitch.siteOpens(), glitch.server.page);
    await glitch.open();
    await glitch.see(t.connectionInfo.state.connected);
    await glitch.see(glitch.server.name);
  });

  outlives('Always on, the VPN is back after an update nobody opens the app '
      'for', (glitch) async {
    addTearDown(() => runInAndroid('pm uninstall $installedApp'));
    await runInAndroid('am start -W -a android.net.vpn.SETTINGS');
    await glitch.tap(
      AndroidSelector(resourceName: 'com.android.settings:id/settings_button'),
    );
    await glitch.tap(AndroidSelector(text: 'Always-on VPN'));
    expect(await glitch.siteOpens(), glitch.server.page);
    await glitch.update();
    expect(await glitch.siteOpens(), glitch.server.page);
  });
}

/// Android 13 and older can stop the VPN's service as idle where they start the
/// app for its tile before that service's restart: here the tile is always first.
Future<void> holdRestartsBack() async {
  const setting = 'global activity_manager_constants';
  addTearDown(() => runInAndroid('settings delete $setting'));
  await runInAndroid('settings put $setting service_restart_duration=11000');
}

/// Android holds on to a tile the shade has shown.
Future<void> _showTile(InstalledGlitch glitch) async {
  await runInAndroid('cmd statusbar expand-settings');
  await glitch.waitFor(
    'dumpsys activity services $installedApp',
    'QuickTileService',
  );
}

/// Android lists every app's, whichever it is asked for.
const _shortcuts =
    "dumpsys shortcut | awk '/Package: /{own=/$installedApp/} own' "
    '| grep shortLabel=';

Future<void> _shortcutSays(InstalledGlitch glitch, String word) =>
    glitch.waitFor(_shortcuts, 'shortLabel=$word,');

/// Android gives every VPN that comes up a number of its own.
const _vpnNetwork =
    "dumpsys connectivity | grep 'VPN CONNECTED' | grep -o 'network{[0-9]*}'";
