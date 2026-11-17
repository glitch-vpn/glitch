// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_loader.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/advanced_home.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;
const _icons = AppIcons();

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(AdvancedHome)));

/// The groups the table reads, pushed again from the store after a write: the
/// harness's groups are a plain stream, and the store's own streams would
/// outlive the tree.
class _LiveGroups {
  final stream = StreamController<List<ProviderWithServers>>();

  Future<void> push(WidgetTester tester) async {
    final groups =
        await _container(tester).read(configRepositoryProvider).loadProviders();
    stream.add(groups);
    await pumpFrames(tester);
  }
}

Future<_LiveGroups> _pumpLive(
  WidgetTester tester,
  ({AppDatabase db, List<ProviderWithServers> groups}) store, {
  FakeVpnService? vpn,
}) async {
  final live = _LiveGroups();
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

/// The lines of [name]: Favourites' first, when there is one, then the group's.
Finder _line(String name) => find.ancestor(
  of: find.textContaining(name),
  matching: find.byType(GlitchSurface),
);

Finder _star(Finder line) => find.descendant(
  of: line,
  matching: find.byWidgetPredicate(
    (widget) => widget is GlitchButton && widget.toggledOn != null,
  ),
);

double _opacityOf(WidgetTester tester, Finder star) =>
    tester
        .widget<Opacity>(
          find.ancestor(of: star, matching: find.byType(Opacity)).first,
        )
        .opacity;

Future<void> _rightClick(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    buttons: kSecondaryButton,
  );
  addTearDown(mouse.removePointer);
  await mouse.down(tester.getCenter(target));
  await mouse.up();
  await pumpFrames(tester);
}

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
        await (store.db.update(store.db.servers)..where(
          (table) => table.id.equals(server.id),
        )).write(const ServersCompanion(favourite: Value(true)));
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
    testWidgets('hides the star at rest and keeps a favourite\'s filled', (
      tester,
    ) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(_opacityOf(tester, _star(_line('Alpha').last)), 0);
      expect(_opacityOf(tester, _star(_line('Gamma').last)), 0);
      expect(_opacityOf(tester, _star(_line('Beta').last)), 1);
      expect(find.byIcon(_icons.favourite), findsWidgets);
    });

    testWidgets('shows the star under the pointer', (tester) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await hoverOver(tester, find.text('Alpha'));

      expect(_opacityOf(tester, _star(_line('Alpha').last)), 1);
      expect(_opacityOf(tester, _star(_line('Gamma').last)), 0);
    });

    testWidgets('shows the star while the keyboard stands on the line', (
      tester,
    ) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      final star = _star(_line('Alpha').last);
      expect(_opacityOf(tester, star), 0);

      for (
        var press = 0;
        press < 20 && _opacityOf(tester, star) == 0;
        press++
      ) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(_opacityOf(tester, star), 1);
    });

    testWidgets('marks and unmarks a server from its star with no toast', (
      tester,
    ) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      await hoverOver(tester, find.text('Beta'));

      await tester.tap(_star(_line('Beta').last));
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

      await _rightClick(tester, find.text('Beta'));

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
        _container(tester).read(homeControllerProvider).selectedServerId,
        isNull,
      );
    });

    testWidgets('names the favourite in the menu of an own server, with '
        'Rename and Share after Check ping', (tester) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await _rightClick(tester, find.text('Alpha'));

      final labels = [
        _labels.serverSelection.serverMenu.addFavourite,
        _labels.serverSelection.serverMenu.checkPing,
        _labels.home.rename,
        _labels.serverSelection.share,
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

      await _rightClick(tester, find.text('Beta').last);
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

      await _rightClick(tester, find.text('Gamma'));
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

    testWidgets('has no refresh, chip or menu, and its pulse is Ping all', (
      tester,
    ) async {
      final store = await _store(favourites: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.byTooltip(_labels.serverSelection.pingAll), findsNWidgets(2));
      final head = find.ancestor(
        of: find.text(_labels.serverSelection.favourites),
        matching: find.byType(SizedBox),
      );
      expect(
        find.descendant(
          of: head.first,
          matching: find.text(_labels.serverSelection.auto.chip),
        ),
        findsNothing,
      );
    });

    testWidgets('pings every favourite from its pulse', (tester) async {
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
        [store.groups.last.servers.first.rawLink],
        [store.groups.last.servers.last.rawLink],
      ]);
    });

    testWidgets('stays with no favourites: the head alone, no pulse', (
      tester,
    ) async {
      final store = await _store();
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.text(_labels.serverSelection.favourites), findsOneWidget);
      expect(find.text(_labels.serverSelection.noFavourites), findsOneWidget);
      expect(find.byTooltip(_labels.serverSelection.pingAll), findsOneWidget);

      await tester.tap(find.text(_labels.serverSelection.noFavourites));
      await pumpFrames(tester);
      expect(find.text(_labels.serverSelection.noFavourites), findsOneWidget);
    });

    testWidgets('keeps a line unmarked here, with the outline, until the '
        'group is folded', (tester) async {
      final store = await _store(favourites: ['Beta']);
      final live = await _pumpLive(tester, store);

      await hoverOver(tester, find.textContaining('Beta').first);
      await tester.tap(_star(_line('Beta').first));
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
      await tester.tap(_star(_line('Beta').first));
      await pumpFrames(tester);
      await live.push(tester);
      expect(
        find.descendant(
          of: _line('Beta').first,
          matching: find.byIcon(_icons.favourite),
        ),
        findsOneWidget,
      );

      await tester.tap(_star(_line('Beta').first));
      await pumpFrames(tester);
      await live.push(tester);
      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);

      expect(_line('Beta'), findsOneWidget);
      expect(find.text(_labels.serverSelection.noFavourites), findsOneWidget);
    });
  });
}
