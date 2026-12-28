// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../test/support/localhost_certificate.dart';
import '../tool/fake_provider/scenarios.dart';
import '../tool/fake_provider/server.dart';
import '../tool/fake_provider/vless_server.dart';
import 'another_server_test.dart'
    show choose, homeConnectedThrough, openServers;
import 'support/scenario.dart';

void main() {
  scenario(
    "A subscription goes to its provider's new address by itself, and the "
    'VPN and the chosen server stay',
    (glitch) async {
      final servers = await glitch.startServers(['Harbor 01', 'Kestrel 02']);
      final [_, kestrel] = servers;
      final old = await startProvider(servers);
      final moved = await startProvider(servers);
      await glitch.openForTheFirstTime();
      await glitch.addSubscription(link: old.liveUri);
      await glitch.finishFirstRun();
      await choose(glitch, kestrel);
      await glitch.connect();
      expect(await glitch.open(site), kestrel.page);

      final vpn = glitch.app.read(vpnServiceProvider);
      final interruptions = <Object>[];
      for (final heard in [
        vpn.onStatusChanged.where((now) => now.status != VpnStatus.connected),
        vpn.onSessionChange,
      ]) {
        addTearDown(heard.listen(interruptions.add).cancel);
      }
      final answer = Completer<void>();
      old.movedTo = moved.liveUri;
      moved.answersAfter = answer.future;
      await openServers(glitch);
      await update(
        glitch,
        asks: moved,
        meanwhile: () async {
          expect(await glitch.open(site), kestrel.page);
          answer.complete();
        },
      );
      expect(await glitch.open(site), kestrel.page);

      final askedOfOld = old.timesAsked;
      await update(glitch, asks: moved);
      expect(old.timesAsked, askedOfOld, reason: 'the old address is left');
      for (final server in servers) {
        await glitch.see(find.widgetWithText(ServerChoiceRow, server.name));
      }
      expect(homeConnectedThrough(glitch, kestrel), findsWidgets);
      expect(interruptions, isEmpty);
    },
  );
}

/// A provider of [servers] at an https address of its own: only such a one can
/// move a subscription.
Future<FakeProviderServer> startProvider(
  List<FakeVlessServer> servers, {
  String title = liveProviderTitle,
}) async {
  final provider = await FakeProviderServer.start(
    port: 0,
    liveLinks: [for (final server in servers) server.link],
    security: localhostServerContext(),
  );
  addTearDown(provider.close);
  provider.control.byScenario['live'] =
      ControlOverrides()
        ..hasTitle = true
        ..title = title;
  return provider;
}

/// Presses Update in the open list of a subscription's servers. [asks] is the
/// provider the update has to reach, and [meanwhile] runs once it has. Ends when
/// the update has, with nothing over the button.
Future<void> update(
  Glitch glitch, {
  required FakeProviderServer asks,
  Future<void> Function()? meanwhile,
}) async {
  Finder button(String description, bool Function(GlitchButton button) holds) =>
      find.byWidgetPredicate(
        (widget) =>
            widget is GlitchButton &&
            widget.semanticLabel == t.accessibility.update &&
            holds(widget),
        description: description,
      );

  final before = asks.timesAsked;
  await glitch.pressOn(glitch.control(t.accessibility.update));
  await glitch.see(
    button(
      'Update, with ${asks.liveUri} asked',
      (_) => asks.timesAsked > before,
    ),
  );
  await meanwhile?.call();
  await glitch.see(
    button('Update that has ended', (button) => !button.loading),
  );
}
