// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../tool/fake_provider/server.dart';
import '../tool/fake_provider/vless_server.dart';
import 'support/scenario.dart';

void main() {
  scenario('Another server chosen while connected carries the next page', (
    glitch,
  ) async {
    final [harbor, kestrel] = await glitch.startServers([
      'Harbor 01',
      'Kestrel 02',
    ]);
    await glitch.openForTheFirstTime();
    await glitch.addSubscription();
    await glitch.finishFirstRun();

    await choose(glitch, harbor);
    await glitch.connect();
    expect(await glitch.open(site), harbor.page);

    await choose(glitch, kestrel);
    await glitch.see(homeConnectedThrough(glitch, kestrel));
    expect(await glitch.open(site), kestrel.page);
  });
}

/// Picks [server] in the list Home opens, by its rows: on Windows Home stays in
/// sight beside the list and carries the same names. Ends when Home names it.
Future<void> choose(
  Glitch glitch,
  FakeVlessServer server, {
  String provider = liveProviderTitle,
}) async {
  await openServers(glitch, provider: provider);
  await glitch.pressOn(find.widgetWithText(ServerChoiceRow, server.name));
  await glitch.see(find.widgetWithText(SelectServerButton, server.name));
}

/// Opens the servers of [provider] from Home.
Future<void> openServers(
  Glitch glitch, {
  String provider = liveProviderTitle,
}) async {
  await openProviders(glitch);
  await glitch.pressOn(find.widgetWithText(ProviderChoiceRow, provider));
}

/// Opens the list of providers from Home.
Future<void> openProviders(Glitch glitch) =>
    Platform.isAndroid
        ? glitch.pressOn(find.byType(SelectServerButton))
        : glitch.press(t.serverSelection.change);

/// Home says «Connected» and names [server]. It says both from the pick on,
/// before «Switching» comes, so [displayedLiveConnectionProvider], which Home
/// takes the running server from, has to name it too.
Finder homeConnectedThrough(Glitch glitch, FakeVlessServer server) =>
    find.byWidgetPredicate(
      (widget) =>
          widget is ConnectionStatus &&
          widget.status == t.connectionInfo.state.connected &&
          widget.location == server.name &&
          switch (glitch.app.read(displayedLiveConnectionProvider)) {
            LiveSavedServer(server: final live) => live.name == server.name,
            _ => false,
          },
      description: 'Home connected through ${server.name}',
    );
