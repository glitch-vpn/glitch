// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';

import 'support/scenario.dart';

void main() {
  scenario('A new person adds a subscription and opens a site through it', (
    glitch,
  ) async {
    final [harbor] = await glitch.startServers(['Harbor 01']);
    await glitch.openForTheFirstTime();
    await glitch.addSubscription();
    await glitch.finishFirstRun();

    await glitch.connect();
    expect(await glitch.open(site), harbor.page);

    await glitch.disconnect();
    expect(await glitch.open(site), isNull);
  });
}
