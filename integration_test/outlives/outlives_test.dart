// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/i18n/translations.g.dart';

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

  outlives('The VPN comes back after a crash, with one notification', (
    glitch,
  ) async {
    await glitch.connect();
    await glitch.crash();
    expect(await glitch.siteOpens(), glitch.server.page);
    expect(await glitch.notifications(settleAt: 1), 1);
    expect(await glitch.vpnRestarts(), isNotEmpty);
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
      await glitch.showTile();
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
}

/// Android 13 and older can stop the VPN's service as idle where they start the
/// app for its tile before that service's restart: here the tile is always first.
Future<void> holdRestartsBack() async {
  const setting = 'global activity_manager_constants';
  addTearDown(() => runInAndroid('settings delete $setting'));
  await runInAndroid('settings put $setting service_restart_duration=11000');
}
