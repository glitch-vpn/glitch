// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/shell/bottom_bar.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/play_button.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/play_status_head.dart';
import 'package:glitch_vpn/features/home/presentation/provider_servers.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/home_harness.dart' show inMemoryStore;
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/seed_servers.dart';

// K42's Home on the phone: what Play does, what the page lists and how it
// answers a tap. The goldens hold how it looks.
void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi']);
  });

  final labels = AppLocale.en.translations;

  Finder inHead(String text) => find.descendant(
    of: find.byType(ProviderPaneHead),
    matching: find.textContaining(text),
  );

  testWidgets('Play with nothing chosen connects Auto across every provider', (
    tester,
  ) async {
    final store = inMemoryStore();
    await seedServers(store, 1, [('Amsterdam', 'nl')]);
    final vpn = await pumpPlayHome(tester, selection: null, db: store);

    await tester.tap(find.byType(PlayButton));
    await pumpFrames(tester);

    final home = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(homeControllerProvider);
    expect(home.selectedAllProviders, isTrue);
    expect(vpn.connected, isNotEmpty);
  });

  testWidgets('Stop ends a connect that is still coming up', (tester) async {
    final vpn = await pumpPlayHome(tester);
    vpn.emit(VpnStatus.connecting);
    await pumpFrames(tester);

    await tester.tap(find.byType(PlayButton));
    await pumpFrames(tester);

    expect(vpn.disconnects, 1);
  });

  testWidgets('Stop ends a connected session', (tester) async {
    final vpn = await pumpPlayHome(tester, connected: true);

    await tester.tap(find.byType(PlayButton));
    await pumpFrames(tester);

    expect(vpn.disconnects, 1);
  });

  testWidgets('a connected session reads Connected', (tester) async {
    await pumpPlayHome(tester, connected: true);

    expect(
      find.descendant(
        of: find.byType(PlayStatusHead),
        matching: find.text(labels.connectionInfo.state.connected),
      ),
      findsOne,
    );
  });

  testWidgets('a connected session whose link dropped reads Reconnecting', (
    tester,
  ) async {
    await pumpPlayHome(tester, connected: true, linkLost: true);

    final status = find.byType(PlayStatusHead);
    expect(
      find.descendant(
        of: status,
        matching: find.text(labels.connectionInfo.state.reconnecting),
      ),
      findsOne,
    );
    expect(
      find.descendant(
        of: status,
        matching: find.text(labels.connectionInfo.state.connected),
      ),
      findsNothing,
    );
  });

  testWidgets('the status names the choice in every state', (tester) async {
    await pumpPlayHome(tester);
    expect(find.text(labels.home.status.notConnected), findsOne);
    expect(
      find.descendant(
        of: find.byType(Scaffold),
        matching: find.text('Amsterdam 1'),
      ),
      findsWidgets,
    );
  });

  testWidgets('the traffic stands in the status line from 340', (tester) async {
    await pumpPlayHome(tester, connected: true);

    expect(find.text('4.2 MB'), findsOne);
  });

  testWidgets('the traffic leaves the status line under 340', (tester) async {
    await pumpPlayHome(tester, connected: true, size: playPhoneNarrow);

    expect(find.text('4.2 MB'), findsNothing);
  });

  testWidgets('a server row shows its star, not its ping', (tester) async {
    await pumpPlayHome(tester);

    // Auto's best ping stands once; no server writes its own.
    expect(find.textContaining('87'), findsOne);
    expect(find.textContaining('94'), findsNothing);
    expect(find.textContaining('112'), findsNothing);
  });

  testWidgets('a screen reader hears the status word and not the figures', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpPlayHome(tester, connected: true);

    final status = find.descendant(
      of: find.byType(PlayStatusHead),
      matching: find.bySemanticsLabel(labels.connectionInfo.state.connected),
    );
    expect(
      tester.getSemantics(status).flagsCollection.isLiveRegion,
      isTrue,
      reason: 'the word is a live region',
    );
    expect(
      tester
          .getSemantics(find.byType(PlayStatusHead))
          .flagsCollection
          .isLiveRegion,
      isFalse,
      reason: 'the head, whose time and traffic change every second, is not',
    );
    semantics.dispose();
  });

  testWidgets('a country tab takes a tap from a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPlayHome(tester);

    final tab = tester.getSemantics(find.bySemanticsLabel('Germany'));
    expect(tab.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets('the head writes the traffic whole or leaves it out', (
    tester,
  ) async {
    await pumpPlayHome(tester);
    expect(
      find.descendant(
        of: find.byType(ProviderPaneHead),
        matching: find.textContaining(' / '),
      ),
      findsOne,
    );

    await pumpPlayHome(tester, size: playPhoneNarrow);
    expect(
      find.descendant(
        of: find.byType(ProviderPaneHead),
        matching: find.textContaining(' / '),
      ),
      findsNothing,
    );
  });

  testWidgets('a tap on a country scrolls the list to it', (tester) async {
    await pumpPlayHome(tester);
    final scroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(RefreshIndicator),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scroll.position.pixels, 0);

    await tester.tap(find.text('Germany'));
    await pumpFrames(tester, frames: 12);

    expect(scroll.position.pixels, greaterThan(0));
  });

  testWidgets('the search inside the provider lists its matches alone', (
    tester,
  ) async {
    await pumpPlayHome(tester);
    await tester.enterText(find.byType(EditableText), 'Amst');
    await pumpFrames(tester);

    expect(find.text('Amsterdam 1'), findsWidgets);
    expect(find.text('Amsterdam 3'), findsOne);
    expect(find.text('Frankfurt 1'), findsNothing);
    expect(find.text(labels.serverSelection.auto.title), findsNothing);
    expect(find.text('Germany'), findsNothing);
  });

  testWidgets('a search that matches nothing says so', (tester) async {
    await pumpPlayHome(tester);
    await tester.enterText(find.byType(EditableText), 'Tokyo');
    await pumpFrames(tester);

    expect(find.text(labels.serverSelection.noResults), findsOne);
  });

  testWidgets('another provider starts with no search', (tester) async {
    await pumpPlayHome(tester);
    await tester.enterText(find.byType(EditableText), 'Amst');
    await pumpFrames(tester);
    expect(find.text('Frankfurt 1'), findsNothing);

    await tester.tap(inHead('Glitch VPN'));
    await pumpFrames(tester, frames: 14);
    await tester.tap(find.text('My own servers'));
    await pumpFrames(tester, frames: 14);
    expect(find.text('Home router'), findsWidgets);
    expect(find.text('Office'), findsWidgets);

    await tester.tap(inHead('My own servers'));
    await pumpFrames(tester, frames: 14);
    await tester.tap(find.text('Glitch VPN').last);
    await pumpFrames(tester, frames: 14);

    expect(find.text('Frankfurt 1'), findsWidgets);
  });

  testWidgets('the head opens the providers and a pick shows that provider', (
    tester,
  ) async {
    await pumpPlayHome(tester);
    expect(inHead('Glitch VPN'), findsOne);

    await tester.tap(inHead('Glitch VPN'));
    await pumpFrames(tester, frames: 14);
    expect(find.text(labels.serverSelection.chooseProvider), findsOne);

    await tester.tap(find.text('My own servers'));
    await pumpFrames(tester, frames: 14);

    expect(find.text(labels.serverSelection.chooseProvider), findsNothing);
    expect(inHead('My own servers'), findsOne);
    expect(find.text('Home router'), findsWidgets);
  });

  testWidgets('a server found across every provider is picked and shown', (
    tester,
  ) async {
    await pumpPlayHome(tester);
    await tester.tap(inHead('Glitch VPN'));
    await pumpFrames(tester, frames: 14);
    await tester.enterText(find.byType(EditableText).last, 'Helsinki 2');
    await pumpFrames(tester);

    await tester.tap(find.text('Helsinki 2').last);
    await pumpFrames(tester, frames: 14);

    expect(find.text(labels.serverSelection.chooseProvider), findsNothing);
    expect(find.text('Helsinki 2'), findsWidgets);
  });

  testWidgets('narrow: Play floats over the bar at its right end', (
    tester,
  ) async {
    await pumpPlayHome(tester, size: playPhoneNarrow);

    final play = tester.getRect(find.byType(PlayButton));
    final bar = tester.getRect(find.byType(GlitchBottomBar));
    final metrics = tester.element(find.byType(PlayButton)).tokens.metrics;
    expect(play.right, playPhoneNarrow.width - metrics.spacingMd);
    expect(play.bottom, bar.top - metrics.spacingMd);
  });

  testWidgets('a tablet held upright keeps the mascot Home and no Play', (
    tester,
  ) async {
    await pumpPlayHome(tester, size: const Size(800, 1280));

    expect(find.byType(PlayButton), findsNothing);
    expect(find.byType(PlayStatusHead), findsNothing);
  });

  testWidgets('Play stands in the same place on Settings', (tester) async {
    await pumpPlayHome(tester, destination: ShellDestination.settings);

    final play = tester.getRect(find.byType(PlayButton));
    final bar = tester.getRect(find.byType(GlitchBottomBar));
    final metrics = tester.element(find.byType(PlayButton)).tokens.metrics;
    expect(play.left - bar.right, metrics.spacingSm);
    expect(play.center.dy, bar.center.dy);
  });
}
