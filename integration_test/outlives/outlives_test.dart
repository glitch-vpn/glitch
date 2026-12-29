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
    await glitch.waitFor(_noActivity, 'gone');
    await glitch.open();
    await glitch.see(t.connectionInfo.state.connected);
    expect(before, contains('network{'));
    expect(await runInAndroid(_vpnNetwork), before);
    await glitch.press(t.accessibility.disconnect);
    expect(await glitch.siteCloses(), isNull);
  });

  outlives('Swiped away, the app starts the same whoever opens it, and has the '
      'same VPN', (glitch) async {
    await glitch.connect();
    final before = await runInAndroid(_vpnAndProcess);
    expect(before, matches(r'^network\{\d+\}\s+\d+\s*$'));
    for (final extra in _embeddingExtras) {
      printOnFailure('Opened with $extra');
      await _swipeAway(glitch);
      await runInAndroid(
        'am start -W -n $installedApp/$installedApp.launcher.Glitch '
        '--es $extra other',
      );
      await glitch.see(t.accessibility.disconnect);
      expect(await runInAndroid(_vpnAndProcess), before, reason: extra);
    }

    printOnFailure('Opened with the link');
    await _swipeAway(glitch);
    await glitch.followLink();
    await glitch.see(t.addConfig.submit);
    expect(await runInAndroid(_vpnAndProcess), before, reason: 'the link');
    expect(await glitch.siteOpens(), glitch.server.page);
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
  outlives('A disguise hides the name, takes the tile and keeps the VPN', (
    glitch,
  ) async {
    // Under its other name the app has another icon to open.
    addTearDown(() => runInAndroid('pm uninstall $installedApp'));
    await glitch.putTileInShade();
    await glitch.connect();
    final before = await runInAndroid(_vpnNetwork);
    await glitch.open();
    await glitch.openSettings(t.settings.interfaceSection);
    await glitch.pressRowBelow(t.settings.mimic.weather);
    await glitch.press(t.settings.mimic.confirm.action);
    await glitch.tileSays(t.settings.mimic.weather);
    // Android's word for a tile that cannot be pressed.
    await glitch.tileSays('state=0');
    expect(await glitch.siteOpens(), glitch.server.page);
    expect(await runInAndroid(_vpnNetwork), before);
    await _checkDisguisedNotification(glitch);

    await glitch.disconnectInNotification(title: t.notification.connected);
    expect(await glitch.vpnNetworks(), isEmpty);
    await runInAndroid(
      'cmd statusbar collapse; am start -W -n $installedApp/$installedApp.launcher.Weather',
    );
    await glitch.press(t.accessibility.connect);
    await glitch.see(t.connectionInfo.state.connected);
    expect(
      await runInAndroid(_connectedVpn),
      matches(RegExp(r'VpnTransportInfo\{[^}]*sessionId=VPN[,}]')),
    );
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

/// Names Flutter's activity knows and the app answers none of.
const _embeddingExtras = [
  'cached_engine_id',
  'cached_engine_group_id',
  'dart_entrypoint',
  'dart_entrypoint_args',
  'background_mode',
];

Future<void> _swipeAway(InstalledGlitch glitch) async {
  await runInAndroid(
    r"am stack remove $(am stack list | sed -n 's|^ *taskId=\([0-9]*\): "
    "$installedApp/.*|\\1|p')",
  );
  await glitch.waitFor(_noActivity, 'gone');
}

const _noActivity =
    "dumpsys activity activities | grep -q 'ActivityRecord.*$installedApp' "
    '|| echo gone';

/// The VPN's number, and that of the process that holds it. The start time `ps`
/// gives moves by a second between two calls, so it is not asked for.
const _vpnAndProcess = '$_vpnNetwork; pidof $installedApp';

/// Android adds the installed name above the notification. The active record
/// holds the app's own words, including expanded text, actions and channel.
Future<void> _checkDisguisedNotification(InstalledGlitch glitch) async {
  expect(await glitch.notifications(settleAt: 1), 1);
  const record =
      'cmd notification get "\$(cmd notification list | grep -F \'|$installedApp|\')"';
  final title = 'android.title=String (${t.notification.connected})';
  await glitch.waitFor(record, title);
  final notification = await runInAndroid(record);
  expect(notification, contains(title));
  expect(notification, contains('"${t.notification.disconnectAction}"'));
  expect(notification, contains('mName=${t.notification.channel},'));
  expect(notification, isNot(contains(t.appName)));
}

const _connectedVpn = "dumpsys connectivity | grep 'VPN CONNECTED'";

/// Android gives every VPN that comes up a number of its own.
const _vpnNetwork = "$_connectedVpn | grep -o 'network{[0-9]*}'";
