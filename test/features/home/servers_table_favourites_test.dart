// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_loader.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/favourites_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;
const _icons = AppIcons();

Future<LiveGroups> _pumpLive(
  WidgetTester tester,
  ({AppDatabase db, List<ProviderWithServers> groups}) store, {
  FakeVpnService? vpn,
}) async {
  final live = LiveGroups(advancedHomeContainer);
  addTearDown(live.stream.close);
  await pumpAdvancedHome(
    tester,
    db: store.db,
    groups: store.groups,
    vpn: vpn,
    groupsStream: live.stream.stream,
  );
  await live.push(tester);
  return live;
}

class _UnwritableFold extends SettingsRepository {
  _UnwritableFold(super.db);

  @override
  Future<Result<void, RepositoryFailure>> setFavouritesFolded(
    bool folded,
  ) async => const Err(KillSwitchHolding());
}

/// The lines of [name]: Favourites' first, when there is one, then the group's.
Finder _line(String name) => find.ancestor(
  of: find.textContaining(name),
  matching: find.byType(GlitchSurface),
);

bool _selected(WidgetTester tester, Finder line) =>
    tester.widget<GlitchSurface>(line).selected;

Future<({AppDatabase db, List<ProviderWithServers> groups})> _store({
  List<String> favourites = const [],
}) async {
  final store = await storeWithGroups(
    names: ['Alpha'],
    remoteNames: ['Beta', 'Gamma'],
  );
  for (final group in store.groups) {
    for (final server in group.servers) {
      if (favourites.contains(server.name)) {
        await markFavourite(store.db, server.name);
      }
    }
  }
  final groups = [
    for (final group in store.groups)
      ProviderWithServers(
        provider: group.provider,
        servers: [
          for (final server in group.servers)
            server.copyWith(favourite: favourites.contains(server.name)),
        ],
      ),
  ];
  return (db: store.db, groups: groups);
}

void main() {
  setUpAll(loadAppFonts);

  group('the actions cell of a server line', () {
    testWidgets('the table names the server and its header actions once', (
      tester,
    ) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      for (final name in [
        'Alpha',
        _labels.serverSelection.updateAll,
        _labels.serverSelection.pingAll,
      ]) {
        // A server's line reads its cells after the name.
        final finder = find.bySemanticsLabel(RegExp('^$name(\n|\$)'));
        expect(finder, findsOneWidget);
        final control = tester.getSemantics(finder).getSemanticsData();
        expect(control.flagsCollection.isButton, isTrue);
        expect(control.hasAction(SemanticsAction.tap), isTrue);
        expect(control.tooltip, isEmpty);
      }
    });

    testWidgets('hides the star at rest and keeps a favourite\'s filled', (
      tester,
    ) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(starOpacity(tester, favouriteStarIn(_line('Alpha').last)), 0);
      expect(starOpacity(tester, favouriteStarIn(_line('Gamma').last)), 0);
      expect(starOpacity(tester, favouriteStarIn(_line('Beta').last)), 1);
      expect(find.byIcon(_icons.favourite), findsWidgets);
    });

    testWidgets('shows the star under the pointer', (tester) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await hoverOver(tester, find.text('Alpha'));

      expect(starOpacity(tester, favouriteStarIn(_line('Alpha').last)), 1);
      expect(starOpacity(tester, favouriteStarIn(_line('Gamma').last)), 0);
    });

    testWidgets('shows the star while the keyboard stands on the line', (
      tester,
    ) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      final star = favouriteStarIn(_line('Alpha').last);
      expect(starOpacity(tester, star), 0);

      for (
        var press = 0;
        press < 20 && starOpacity(tester, star) == 0;
        press++
      ) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(starOpacity(tester, star), 1);
    });

    testWidgets('marks and unmarks a server from its star with no toast', (
      tester,
    ) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      await hoverOver(tester, find.text('Beta'));

      await tester.tap(favouriteStarIn(_line('Beta').last));
      await pumpFrames(tester);

      final marked = await store.db.select(store.db.servers).get();
      expect(marked.where((server) => server.favourite).map((s) => s.name), [
        'Beta',
      ]);
      expect(find.byType(GlitchToast), findsNothing);
    });

    testWidgets('opens the server\'s options by a right click, selecting '
        'nothing', (tester) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await rightClickOn(tester, find.text('Beta'));

      expect(
        find.text(_labels.serverSelection.serverMenu.addFavourite),
        findsOneWidget,
      );
      expect(
        find.text(_labels.serverSelection.serverMenu.checkPing),
        findsOneWidget,
      );
      expect(find.text(_labels.home.rename), findsNothing);
      expect(
        advancedHomeContainer(
          tester,
        ).read(homeControllerProvider).selectedServerId,
        isNull,
      );
    });

    testWidgets('opens the menu from the ⋮ with its right edge on the ⋮, as '
        'a right click does', (tester) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      await hoverOver(tester, find.text('Beta'));
      final trigger = find.descendant(
        of: _line('Beta').last,
        matching: find.byType(GlitchOptionsMenu),
      );

      await tester.tap(trigger);
      await pumpFrames(tester);

      expect(
        tester.getTopRight(find.byType(GlitchMenuPanel)).dx,
        tester.getTopRight(trigger).dx,
      );
    });

    testWidgets('names the favourite in the menu of an own server, with '
        'Rename, Edit config, Share and Send to TV after Check ping', (
      tester,
    ) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await rightClickOn(tester, find.text('Alpha'));

      final labels = [
        _labels.serverSelection.serverMenu.addFavourite,
        _labels.serverSelection.serverMenu.checkPing,
        _labels.home.rename,
        _labels.serverSelection.serverMenu.editConfig,
        _labels.serverSelection.share,
        _labels.deviceLink.sendToTv,
      ];
      final tops = [
        for (final label in labels) tester.getTopLeft(find.text(label)).dy,
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('says Remove from favourites on a favourite and removes it', (
      tester,
    ) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await rightClickOn(tester, find.text('Beta').last);
      await tester.tap(
        find.text(_labels.serverSelection.serverMenu.removeFavourite),
      );
      await pumpFrames(tester);

      final servers = await store.db.select(store.db.servers).get();
      expect(servers.any((server) => server.favourite), isFalse);
    });
  });

  group('Check ping', () {
    testWidgets('puts the loader in the ping slot of that line and leaves '
        'the order alone', (tester) async {
      final store = await _store();
      final vpn = FakeVpnService();
      final live = await _pumpLive(tester, store, vpn: vpn);
      final beta = store.groups.last.servers.first;
      vpn.pingDelays = {beta.rawLink: 40};
      final gate = vpn.pingGate = Completer<void>();
      final before = tester.getTopLeft(find.text('Gamma')).dy;

      await rightClickOn(tester, find.text('Gamma'));
      await tester.tap(find.text(_labels.serverSelection.serverMenu.checkPing));
      await pumpFrames(tester);

      expect(
        find.descendant(
          of: _line('Gamma').last,
          matching: find.byType(GlitchLoader),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _line('Beta').last,
          matching: find.byType(GlitchLoader),
        ),
        findsNothing,
      );

      // The number lands for a server above, which would send Gamma down.
      vpn.pingDelays = {store.groups.last.servers.last.rawLink: 40};
      gate.complete();
      await pumpFrames(tester);
      await live.push(tester);

      expect(tester.getTopLeft(find.text('Gamma')).dy, before);
      expect(
        find.descendant(
          of: _line('Gamma').last,
          matching: find.byType(GlitchLoader),
        ),
        findsNothing,
      );
      expect(vpn.pingedLinks.last, [store.groups.last.servers.last.rawLink]);
    });
  });

  group('the selection of a server in two lists', () {
    testWidgets('is selected only in Favourites', (tester) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.textContaining('Beta').first);
      await pumpFrames(tester);

      final home = advancedHomeContainer(tester).read(homeControllerProvider);
      expect(
        home.selection,
        isA<SelectedServer>().having(
          (pick) => pick.pickedFrom,
          'pickedFrom',
          GroupKey.favourites,
        ),
      );
      expect(_selected(tester, _line('Beta').first), isTrue);
      expect(_selected(tester, _line('Beta').last), isFalse);
    });

    testWidgets('picked under its provider selects that list alone', (
      tester,
    ) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.textContaining('Beta').last);
      await pumpFrames(tester);

      expect(_selected(tester, _line('Beta').first), isFalse);
      expect(_selected(tester, _line('Beta').last), isTrue);
    });
  });

  group('the Favourites group', () {
    testWidgets('stands after Auto and before the providers, with the '
        'provider after each name', (tester) async {
      final store = await _store(favourites: ['Beta', 'Alpha']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      final auto = tester.getTopLeft(
        find.text(_labels.serverSelection.auto.title),
      );
      final favourites = tester.getTopLeft(
        find.text(_labels.serverSelection.favourites),
      );
      final firstGroup = tester.getTopLeft(
        find.text(_labels.serverSelection.myOwnServers),
      );
      expect(favourites.dy, greaterThan(auto.dy));
      expect(favourites.dy, lessThan(firstGroup.dy));
      expect(
        find.text(_labels.serverSelection.serverCount(n: 2)),
        findsWidgets,
      );
      expect(find.textContaining('Remote'), findsWidgets);
      expect(_line('Beta'), findsNWidgets(2));
    });

    testWidgets('has no refresh or menu, its pulse is Ping all and a lone '
        'favourite has no chip', (tester) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.byTooltip(_labels.serverSelection.pingAll), findsNWidgets(2));
      expect(
        find.text(_labels.serverSelection.auto.chip),
        findsOneWidget,
        reason: 'only the provider with two servers has a chip',
      );
    });

    testWidgets('chooses its Auto by the Automatic chip, as a provider group '
        'does', (tester) async {
      final store = await _store(favourites: ['Beta', 'Gamma']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      expect(find.text(_labels.serverSelection.auto.chip), findsNWidgets(2));

      await tester.tap(find.text(_labels.serverSelection.auto.chip).first);
      await pumpFrames(tester);

      final home = advancedHomeContainer(tester).read(homeControllerProvider);
      expect(home.selectedGroupAuto, GroupKey.favourites);
      final chips = find.ancestor(
        of: find.text(_labels.serverSelection.auto.chip),
        matching: find.byType(GlitchSurface),
      );
      expect(
        tester.widget<GlitchSurface>(chips.first).ring,
        isNot(tester.widget<GlitchSurface>(chips.last).ring),
        reason: "the chip of Favourites is lit and the provider's is not",
      );
    });

    testWidgets('pings every favourite in one run from its pulse', (
      tester,
    ) async {
      final store = await _store(favourites: ['Beta', 'Gamma']);
      final vpn = FakeVpnService();
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        vpn: vpn,
      );
      vpn.pingedLinks.clear();

      await tester.tap(find.byTooltip(_labels.serverSelection.pingAll).at(1));
      await pumpFrames(tester, frames: 20);

      expect(vpn.pingedLinks, [
        [
          store.groups.last.servers.first.rawLink,
          store.groups.last.servers.last.rawLink,
        ],
      ]);
    });

    testWidgets('deleting the last outlined server removes its head', (
      tester,
    ) async {
      final store = await _store(favourites: ['Alpha']);
      final live = await _pumpLive(tester, store);
      await tester.tap(favouriteStarIn(_line('Alpha').first));
      await pumpFrames(tester);
      await live.push(tester);
      expect(_line('Alpha'), findsNWidgets(2));
      await (store.db.delete(store.db.servers)
        ..where((row) => row.name.equals('Alpha'))).go();
      await live.push(tester);
      expect(_line('Alpha'), findsNothing);
      expect(find.text(_labels.serverSelection.favourites), findsNothing);
    });

    testWidgets('omits the head until the first star', (tester) async {
      final store = await _store();
      final live = await _pumpLive(tester, store);
      expect(find.text(_labels.serverSelection.favourites), findsNothing);
      expect(find.byTooltip(_labels.serverSelection.pingAll), findsOneWidget);
      await hoverOver(tester, find.text('Beta'));
      await tester.tap(favouriteStarIn(_line('Beta')));
      await pumpFrames(tester);
      await live.push(tester);
      expect(find.text(_labels.serverSelection.favourites), findsOneWidget);
      expect(_line('Beta'), findsOneWidget);
      final settings = await store.db.select(store.db.appSettings).getSingle();
      expect(settings.favouritesFolded, isTrue);
      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);
      expect(_line('Beta'), findsNWidgets(2));
    });

    testWidgets(
      'folded, is folded after a restart, and open once opened again',
      (tester) async {
        final store = await _store(favourites: ['Beta']);
        final favourites = find.text(_labels.serverSelection.favourites);
        Future<void> restart() async {
          await tester.pumpWidget(const SizedBox());
          await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
        }

        await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
        await tester.tap(favourites);
        await pumpFrames(tester);
        await restart();
        expect(_line('Beta'), findsOneWidget);

        await tester.tap(favourites);
        await pumpFrames(tester);
        await restart();
        expect(_line('Beta'), findsNWidgets(2));
      },
    );

    testWidgets('a fold that is not stored is given back', (tester) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        extra: [
          settingsRepositoryProvider.overrideWithValue(
            _UnwritableFold(store.db),
          ),
        ],
      );

      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);

      expect(_line('Beta'), findsNWidgets(2));
    });

    testWidgets('two presses before a frame are two', (tester) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      final favourites = find.text(_labels.serverSelection.favourites);

      await tester.tap(favourites);
      await tester.tap(favourites);
      await pumpFrames(tester);

      expect(_line('Beta'), findsNWidgets(2));
      final settings = await store.db.select(store.db.appSettings).getSingle();
      expect(settings.favouritesFolded, isFalse);
    });

    testWidgets('comes back as it was left when its last server is restored', (
      tester,
    ) async {
      final store = await _store(favourites: ['Alpha']);
      final live = await _pumpLive(tester, store);
      final alpha =
          await (store.db.select(store.db.servers)
            ..where((row) => row.name.equals('Alpha'))).getSingle();

      await (store.db.delete(store.db.servers)
        ..where((row) => row.id.equals(alpha.id))).go();
      await live.push(tester);
      expect(find.text(_labels.serverSelection.favourites), findsNothing);
      await store.db.into(store.db.servers).insert(alpha);
      await live.push(tester);

      expect(_line('Alpha'), findsNWidgets(2));
    });

    testWidgets('a fold among the results is not stored', (tester) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      await tester.enterText(find.byType(EditableText), 'Beta');
      await pumpFrames(tester);

      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);
      expect(_line('Beta'), findsOneWidget);

      final settings = await store.db.select(store.db.appSettings).getSingle();
      expect(settings.favouritesFolded, isFalse);
    });

    testWidgets('removing the last star keeps Stop until the ping ends', (
      tester,
    ) async {
      final store = await _store(favourites: ['Beta']);
      final vpn = FakeVpnService()..holdPingRun = true;
      final live = await _pumpLive(tester, store, vpn: vpn);
      final ping = find.byTooltip(_labels.serverSelection.pingAll);
      final before = ping.evaluate().length;
      await tester.tap(ping.last);
      await pumpFrames(tester);
      final stop = find.byTooltip(
        _labels.serverSelection.stopPing(measured: '0', total: '1'),
      );
      expect(stop, findsOneWidget);

      await tester.tap(favouriteStarIn(_line('Beta').first));
      await live.push(tester);
      expect(stop, findsOneWidget);
      await tester.tap(stop);
      await tester.pump();
      expect(vpn.pingSubscriptionCancelled, isTrue);
      vpn.endPingRun();
      await tester.pump(
        advancedHomeContainer(
          tester,
        ).read(homeControllerProvider.notifier).pingCancelGrace,
      );
      await pumpFrames(tester);
      expect(stop, findsNothing);
      expect(ping, findsNWidgets(before - 1));
    });

    for (final searching in [false, true]) {
      testWidgets('the last star leaves its row without Ping all, searching '
          '$searching', (tester) async {
        final store = await _store(favourites: ['Beta']);
        final live = await _pumpLive(tester, store);
        if (searching) {
          await tester.enterText(find.byType(EditableText), 'Beta');
          await pumpFrames(tester);
        }
        final ping = find.byTooltip(_labels.serverSelection.pingAll);
        final before = ping.evaluate().length;
        expect(before, greaterThan(0));
        await tester.tap(favouriteStarIn(_line('Beta').first));
        await pumpFrames(tester);
        await live.push(tester);
        expect(_line('Beta'), findsNWidgets(2));
        expect(ping, findsNWidgets(before - 1));
      });
    }

    testWidgets('folded among the results, it lets go of a line unmarked '
        'there', (tester) async {
      final store = await _store(favourites: ['Beta', 'Gamma']);
      final live = await _pumpLive(tester, store);
      final favourites = find.text(_labels.serverSelection.favourites);
      await tester.enterText(find.byType(EditableText), 'a');
      await pumpFrames(tester);

      await tester.tap(favouriteStarIn(_line('Beta').first));
      await pumpFrames(tester);
      await live.push(tester);
      expect(_line('Beta'), findsNWidgets(2));

      await tester.tap(favourites);
      await pumpFrames(tester);
      expect(_line('Beta'), findsOneWidget);
      await tester.tap(favourites);
      await pumpFrames(tester);
      expect(_line('Gamma'), findsNWidgets(2));
      expect(_line('Beta'), findsOneWidget);
    });

    testWidgets(
      'draws the outline star at rest on a held unstarred line only',
      (tester) async {
        final store = await _store(favourites: ['Beta']);
        final live = await _pumpLive(tester, store);

        await tester.tap(favouriteStarIn(_line('Beta').first));
        await pumpFrames(tester);
        await live.push(tester);
        await hoverOver(tester, find.text('Alpha'));

        expect(starOpacity(tester, favouriteStarIn(_line('Beta').first)), 1);
        expect(starOpacity(tester, favouriteStarIn(_line('Beta').last)), 0);
        expect(starOpacity(tester, favouriteStarIn(_line('Gamma').last)), 0);
      },
    );

    testWidgets('keeps a line unmarked here, with the outline, until the '
        'group is folded', (tester) async {
      final store = await _store(favourites: ['Beta']);
      final live = await _pumpLive(tester, store);

      await hoverOver(tester, find.textContaining('Beta').first);
      await tester.tap(favouriteStarIn(_line('Beta').first));
      await pumpFrames(tester);
      await live.push(tester);

      expect(_line('Beta'), findsNWidgets(2));
      expect(
        find.text(_labels.serverSelection.serverCount(n: 1)),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: _line('Beta').first,
          matching: find.byIcon(_icons.favouriteOutline),
        ),
        findsOneWidget,
      );

      // The same star puts the mark back.
      await tester.tap(favouriteStarIn(_line('Beta').first));
      await pumpFrames(tester);
      await live.push(tester);
      expect(
        find.descendant(
          of: _line('Beta').first,
          matching: find.byIcon(_icons.favourite),
        ),
        findsOneWidget,
      );

      await tester.tap(favouriteStarIn(_line('Beta').first));
      await pumpFrames(tester);
      await live.push(tester);
      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);

      expect(_line('Beta'), findsOneWidget);
      expect(find.text(_labels.serverSelection.favourites), findsNothing);
    });
  });
}
