// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/choice_rows.dart';

import 'another_server_test.dart' show openServers;
import 'subscription_moves_test.dart' show startProvider, update;
import 'support/scenario.dart';

void main() {
  scenario('A new address that does not answer yet leaves the servers working, '
      'and is asked again once the old one is shut', (glitch) async {
    final servers = await glitch.startServers(['Harbor 01', 'Kestrel 02']);
    final [harbor, kestrel] = servers;
    final old = await startProvider([harbor]);
    final moved = await startProvider(servers);
    old.movedTo = moved.liveUri;
    moved.answers = false;
    await glitch.openForTheFirstTime();
    await glitch.addSubscription(link: old.liveUri);
    expect(moved.timesAsked, isPositive);
    await glitch.finishFirstRun();
    await glitch.connect();
    expect(await glitch.open(site), harbor.page);

    old.answers = false;
    moved.answers = true;
    await openServers(glitch);
    await update(glitch, asks: moved);
    await glitch.see(find.widgetWithText(ServerChoiceRow, kestrel.name));
    expect(await glitch.open(site), harbor.page);
  });
}
