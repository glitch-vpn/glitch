// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/select_server_button.dart';

import 'another_server_test.dart' show choose, openProviders, openServers;
import 'subscription_moves_test.dart' show startProvider, update;
import 'support/scenario.dart';

/// What the provider is called at its new address.
const _newTitle = 'Fake New';

void main() {
  scenario('A new link added by hand and the old one that moves to it are one '
      'subscription once the VPN is off, and Connect connects', (glitch) async {
    final servers = await glitch.startServers(['Harbor 01']);
    final [harbor] = servers;
    final old = await startProvider(servers);
    final moved = await startProvider(servers, title: _newTitle);
    await glitch.openForTheFirstTime();
    await glitch.addSubscription(link: old.liveUri);
    await glitch.addSubscription(link: moved.liveUri);
    await glitch.finishFirstRun();
    await choose(glitch, harbor, provider: _newTitle);
    await glitch.connect();

    old.movedTo = moved.liveUri;
    await openServers(glitch);
    await update(glitch, asks: moved);
    final providers = find.widgetWithText(ProviderChoiceRow, _newTitle);
    await _goBackTo(glitch, providers);
    expect(providers, findsNWidgets(2));
    await _goBackTo(glitch, find.byType(SelectServerButton));
    await glitch.disconnect();

    await openProviders(glitch);
    await glitch.see(
      find.byWidgetPredicate(
        (widget) =>
            widget is ProviderChoiceRow && providers.evaluate().length == 1,
        description: 'the list with one $_newTitle',
      ),
    );
    await _goBackTo(glitch, find.byType(SelectServerButton));
    await glitch.connect();
    expect(await glitch.open(site), harbor.page);
  });
}

Future<void> _goBackTo(Glitch glitch, Finder target) async {
  await glitch.tester.binding.handlePopRoute();
  await glitch.see(target);
}
