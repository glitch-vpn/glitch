// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_loader.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/inline_name_field.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/favourites_harness.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;
const _icons = AppIcons();

typedef _Store = ({AppDatabase db, List<ProviderWithServers> groups});

Future<LiveGroups> _pump(
  WidgetTester tester,
  _Store store,
  Widget body, {
  FakeVpnService? vpn,
  ShellMode mode = ShellMode.mobile,
}) async {
  final live = LiveGroups(
    (tester) => ProviderScope.containerOf(
      tester.element(find.byType(CustomScrollView)),
    ),
  );
  addTearDown(live.stream.close);
  await pumpHome(
    tester,
    root: CustomScrollView(slivers: [body]),
    mode: mode,
    overrides: homeOverrides(
      vpn: vpn ?? FakeVpnService(),
      db: store.db,
      groupsStream: live.stream.stream,
    ),
  );
  await live.push(tester);
  return live;
}

Widget _providers({
  ValueChanged<ChosenGroup>? onOpen,
  VoidCallback? onPicked,
}) => ProviderChoiceBody(
  onOpen: onOpen ?? (_) {},
  onDetails: (_) {},
  onShare: (_) {},
  onSendToTv: (_) {},
  onPicked: onPicked ?? () {},
);

Widget _group(GroupKey group, {VoidCallback? onPicked}) => ServerChoiceBody(
  group: group,
  onShare: (_) {},
  onEditConfig: (_) {},
  onSendToTv: (_) {},
  onPicked: onPicked ?? () {},
);

Widget _servers(int providerId, {VoidCallback? onPicked}) =>
    _group(ProviderGroupKey(providerId), onPicked: onPicked);

Widget _favourites({VoidCallback? onPicked}) =>
    _group(GroupKey.favourites, onPicked: onPicked);

Finder _row(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(ServerChoiceRow));

Finder _starOf(String name) => favouriteStarIn(_row(name));

Future<_Store> _own() => storeWithGroups(names: ['Alpha', 'Beta', 'Gamma']);

void main() {
  setUpAll(loadAppFonts);

  group('the Favourites row of the provider choice', () {
    testWidgets('stands after Auto and before the providers', (tester) async {
      final store = await storeWithGroups(
        names: ['Alpha', 'Beta'],
        remoteNames: ['Gamma'],
      );
      await markFavourite(store.db, 'Gamma');
      await _pump(tester, store, _providers());

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      final auto = top(_labels.serverSelection.auto.title);
      final favourites = top(_labels.serverSelection.favourites);

      expect(favourites, greaterThan(auto));
      expect(favourites, lessThan(top(_labels.serverSelection.myOwnServers)));
      expect(
        find.text(_labels.serverSelection.serverCount(n: 1)),
        findsWidgets,
      );
    });

    testWidgets('opens the favourites on a tap', (tester) async {
      final store = await _own();
      await markFavourite(store.db, 'Beta');
      final opened = <ChosenGroup>[];
      await _pump(tester, store, _providers(onOpen: opened.add));

      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);

      expect(opened, [
        (
          key: GroupKey.favourites,
          name: _labels.serverSelection.favourites,
          kind: ServerGroupKind.favourites,
        ),
      ]);
    });

    testWidgets('only opens the list and picks nothing', (tester) async {
      final store = await _own();
      await markFavourite(store.db, 'Beta');
      var picked = 0;
      await _pump(tester, store, _providers(onPicked: () => picked++));

      await tester.tap(find.text(_labels.serverSelection.favourites));
      await pumpFrames(tester);

      expect(picked, 0);
    });

    testWidgets(
      'deleting a subscription on the phone keeps the keyboard closed',
      (tester) async {
        final store = await storeWithGroups(
          names: ['Alpha'],
          remoteNames: ['Beta'],
        );
        final live = await _pump(tester, store, _providers());
        await tester.tap(find.byType(GlitchOptionsMenu).last);
        await pumpFrames(tester);
        await tester.tap(find.text(_labels.home.delete));
        await pumpFrames(tester);
        await tester.tap(
          find
              .descendant(
                of: find.byType(GlitchDialog),
                matching: find.byType(GlitchButton),
              )
              .last,
        );
        await pumpFrames(tester);
        await live.push(tester);
        expect(find.text('Remote'), findsNothing);
        expect(find.text(_labels.serverSelection.myOwnServers), findsOneWidget);
        expect(tester.testTextInput.isVisible, isFalse);
      },
    );

    for (final count in [1, 2]) {
      testWidgets('losing focus on My servers with $count other servers', (
        tester,
      ) async {
        final store = await storeWithGroups(
          names: ['Alpha'],
          remoteNames: ['Beta', if (count > 1) 'Gamma'],
        );
        final live = await _pump(
          tester,
          store,
          _providers(),
          mode: ShellMode.desktopSimple,
        );
        final own = Focus.of(
          tester.element(find.text(_labels.serverSelection.myOwnServers)),
        );
        own.requestFocus();
        await tester.pump();
        expect(own.hasFocus, isTrue);
        live.stream.add([store.groups.last]);
        await pumpFrames(tester);
        if (count == 1) {
          expect(
            tester
                .widget<EditableText>(find.byType(EditableText))
                .focusNode
                .hasFocus,
            isTrue,
          );
        } else {
          expect(
            Focus.of(
              tester.element(find.text(_labels.serverSelection.auto.title)),
            ).hasFocus,
            isTrue,
          );
        }
      });
    }

    testWidgets('omits Favourites until the first star', (tester) async {
      final store = await _own();
      await _pump(tester, store, _providers());
      expect(find.text(_labels.serverSelection.favourites), findsNothing);
    });
  });

  group('a server row on the phone', () {
    testWidgets('has the star and no ⋮, own servers included', (tester) async {
      final store = await _own();
      await _pump(tester, store, _servers(store.groups.first.provider.id));

      expect(find.byType(GlitchOptionsMenu), findsNothing);
      for (final name in ['Alpha', 'Beta', 'Gamma']) {
        expect(_starOf(name), findsOneWidget);
      }
    });

    testWidgets('marks a server from the star and does not pick it', (
      tester,
    ) async {
      final store = await _own();
      var picked = 0;
      await _pump(
        tester,
        store,
        _servers(store.groups.first.provider.id, onPicked: () => picked++),
      );

      await tester.tap(_starOf('Beta'));
      await pumpFrames(tester);

      final servers = await store.db.select(store.db.servers).get();
      expect(servers.where((s) => s.favourite).map((s) => s.name), ['Beta']);
      expect(picked, 0);
    });

    testWidgets('opens the options of an own server by a long press, which '
        'does not pick it', (tester) async {
      final store = await _own();
      var picked = 0;
      await _pump(
        tester,
        store,
        _servers(store.groups.first.provider.id, onPicked: () => picked++),
      );

      await longPress(tester, find.text('Beta'));

      for (final label in [
        _labels.serverSelection.serverMenu.addFavourite,
        _labels.serverSelection.serverMenu.checkPing,
        _labels.home.rename,
        _labels.serverSelection.serverMenu.editConfig,
        _labels.serverSelection.share,
        _labels.home.delete,
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(picked, 0);
    });

    testWidgets('offers a provider\'s server the favourite and Check ping '
        'alone', (tester) async {
      final store = await storeWithGroups(remoteNames: ['Alpha', 'Beta']);
      await _pump(tester, store, _servers(store.groups.last.provider.id));

      await longPress(tester, find.text('Beta'));

      expect(
        find.text(_labels.serverSelection.serverMenu.addFavourite),
        findsOneWidget,
      );
      expect(
        find.text(_labels.serverSelection.serverMenu.checkPing),
        findsOneWidget,
      );
      expect(find.text(_labels.home.rename), findsNothing);
      expect(find.text(_labels.serverSelection.share), findsNothing);
    });

    testWidgets('says Remove from favourites on a favourite and removes it', (
      tester,
    ) async {
      final store = await _own();
      await markFavourite(store.db, 'Beta');
      final live = await _pump(
        tester,
        store,
        _servers(store.groups.first.provider.id),
      );
      await live.push(tester);

      await longPress(tester, find.text('Beta'));
      await tester.tap(
        find.text(_labels.serverSelection.serverMenu.removeFavourite),
      );
      await pumpFrames(tester);

      final servers = await store.db.select(store.db.servers).get();
      expect(servers.any((server) => server.favourite), isFalse);
    });

    testWidgets('renames an own server from its options', (tester) async {
      final store = await _own();
      await _pump(tester, store, _servers(store.groups.first.provider.id));

      await longPress(tester, find.text('Beta'));
      await tester.tap(find.text(_labels.home.rename));
      await pumpFrames(tester);

      expect(find.byType(InlineNameField), findsOneWidget);
      expect(_starOf('Beta'), findsNothing);
    });

    testWidgets('puts the loader in the ping slot while Check ping runs, and '
        'does not re-sort', (tester) async {
      final vpn = FakeVpnService();
      final store = await _own();
      await _pump(
        tester,
        store,
        _servers(store.groups.first.provider.id),
        vpn: vpn,
      );
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      final before = [top('Alpha'), top('Beta'), top('Gamma')];
      final gate = vpn.pingGate = Completer<void>();
      vpn.pingDelays = {
        for (final s in store.groups.first.servers) s.rawLink: 5,
      };

      await longPress(tester, find.text('Beta'));
      await tester.tap(find.text(_labels.serverSelection.serverMenu.checkPing));
      await pumpFrames(tester);

      expect(
        find.descendant(of: _row('Beta'), matching: find.byType(GlitchLoader)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _row('Alpha'), matching: find.byType(GlitchLoader)),
        findsNothing,
      );
      expect([top('Alpha'), top('Beta'), top('Gamma')], before);

      gate.complete();
      await pumpFrames(tester);
      expect([top('Alpha'), top('Beta'), top('Gamma')], before);
    });
  });

  group('Check ping on one server', () {
    Future<void> checkLast({
      required WidgetTester tester,
      required Widget body,
      required _Store store,
      ShellMode mode = ShellMode.mobile,
    }) async {
      final vpn = FakeVpnService();
      final live = await _pump(tester, store, body, vpn: vpn, mode: mode);
      final names = ['Alpha', 'Beta', 'Gamma'];
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      final before = [for (final name in names) top(name)];
      final gate = vpn.pingGate = Completer<void>();
      vpn.pingDelays = {store.groups.first.servers.last.rawLink: 40};

      if (mode == ShellMode.mobile) {
        await longPress(tester, find.text('Gamma'));
      } else {
        await rightClickOn(tester, find.text('Gamma'));
      }
      await tester.tap(find.text(_labels.serverSelection.serverMenu.checkPing));
      await pumpFrames(tester);
      gate.complete();
      await pumpFrames(tester);
      await live.push(tester);

      expect(
        [for (final name in names) top(name)],
        before,
        reason: 'the measured server would rank first',
      );
    }

    testWidgets('holds the order of a provider list on the phone', (
      tester,
    ) async {
      final store = await _own();
      await checkLast(
        tester: tester,
        store: store,
        body: _servers(store.groups.first.provider.id),
      );
    });

    testWidgets('holds the order of the simple drawer list', (tester) async {
      final store = await _own();
      await checkLast(
        tester: tester,
        store: store,
        body: _servers(store.groups.first.provider.id),
        mode: ShellMode.desktopSimple,
      );
    });

    testWidgets('holds the order of Favourites', (tester) async {
      final store = await _own();
      for (final name in ['Alpha', 'Beta', 'Gamma']) {
        await markFavourite(store.db, name);
      }
      await checkLast(tester: tester, store: store, body: _favourites());
    });
  });

  group('a server row in the desktop drawer', () {
    Future<_Store> open(
      WidgetTester tester, {
      List<String> starred = const [],
    }) async {
      final store = await _own();
      for (final name in starred) {
        await markFavourite(store.db, name);
      }
      await _pump(
        tester,
        store,
        _servers(store.groups.first.provider.id),
        mode: ShellMode.desktopSimple,
      );
      return store;
    }

    testWidgets('hides the star and keeps a favourite\'s filled one at rest', (
      tester,
    ) async {
      await open(tester, starred: ['Beta']);

      expect(starOpacity(tester, _starOf('Alpha')), 0);
      expect(starOpacity(tester, _starOf('Beta')), 1);
    });

    testWidgets('draws the outline star at rest on an unstarred favourite held '
        'in the list', (tester) async {
      final store = await _own();
      await markFavourite(store.db, 'Beta');
      final live = await _pump(
        tester,
        store,
        _favourites(),
        mode: ShellMode.desktopSimple,
      );

      final before = tester.getCenter(_starOf('Beta'));
      await tester.tap(_starOf('Beta'));
      await live.push(tester);

      expect(find.byIcon(_icons.favouriteOutline), findsOneWidget);
      expect(tester.getCenter(_starOf('Beta')), before);
      expect(starOpacity(tester, _starOf('Beta')), 1);
    });

    testWidgets('shows the star and the ⋮ under the pointer', (tester) async {
      await open(tester);

      await hoverOver(tester, find.text('Alpha'));

      expect(starOpacity(tester, _starOf('Alpha')), 1);
      expect(starOpacity(tester, _starOf('Gamma')), 0);
      expect(
        find.descendant(
          of: _row('Alpha'),
          matching: find.byType(GlitchOptionsMenu),
        ),
        findsOneWidget,
      );
    });

    testWidgets('opens the options by the ⋮ and by a right click, picking '
        'nothing', (tester) async {
      await open(tester);

      await hoverOver(tester, find.text('Beta'));
      await tester.tap(
        find.descendant(
          of: _row('Beta'),
          matching: find.byType(GlitchOptionsMenu),
        ),
      );
      await pumpFrames(tester);
      expect(find.text(_labels.home.rename), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await pumpFrames(tester);
      expect(find.text(_labels.home.rename), findsNothing);

      await tester.tap(find.text('Beta'), buttons: kSecondaryMouseButton);
      await pumpFrames(tester);
      expect(find.text(_labels.home.rename), findsOneWidget);
    });

    testWidgets('marks a server from the star', (tester) async {
      final store = await open(tester);

      await hoverOver(tester, find.text('Beta'));
      await tester.tap(_starOf('Beta'));
      await pumpFrames(tester);

      final servers = await store.db.select(store.db.servers).get();
      expect(servers.where((s) => s.favourite).map((s) => s.name), ['Beta']);
    });
  });

  group('the favourites list', () {
    Future<LiveGroups> open(WidgetTester tester, _Store store) =>
        _pump(tester, store, _favourites());

    testWidgets('names each server\'s provider in the protocol\'s place', (
      tester,
    ) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta'],
      );
      await markFavourite(store.db, 'Alpha');
      await markFavourite(store.db, 'Beta');
      await open(tester, store);

      expect(find.text('Remote'), findsOneWidget);
      expect(find.text(_labels.serverSelection.myOwnServers), findsOneWidget);
    });

    testWidgets('keeps an unstarred row, outlined, until the list is left, '
        'and the same star puts the mark back', (tester) async {
      final store = await _own();
      await markFavourite(store.db, 'Beta');
      final live = await open(tester, store);
      expect(find.byIcon(_icons.favourite), findsOneWidget);
      final ping = find.byTooltip(_labels.serverSelection.pingAll);
      expect(ping, findsOneWidget);

      await tester.tap(_starOf('Beta'));
      await live.push(tester);

      expect(find.text('Beta'), findsOneWidget);
      expect(find.byIcon(_icons.favouriteOutline), findsOneWidget);
      expect(find.byIcon(_icons.favourite), findsNothing);
      expect(ping, findsNothing);

      await tester.tap(_starOf('Beta'));
      await live.push(tester);

      expect(find.byIcon(_icons.favourite), findsOneWidget);
      expect(ping, findsOneWidget);
    });

    testWidgets('hides the Favourites row once the list is left', (
      tester,
    ) async {
      final store = await _own();
      await markFavourite(store.db, 'Beta');
      final live = await open(tester, store);
      await tester.tap(_starOf('Beta'));
      await live.push(tester);

      await tester.pumpWidget(const SizedBox.shrink());
      final next = await _pump(tester, store, _providers());
      await next.push(tester);

      expect(find.text(_labels.serverSelection.favourites), findsNothing);
    });

    testWidgets('pings the favourites in one run from the pulse', (
      tester,
    ) async {
      final vpn = FakeVpnService();
      final store = await _own();
      await markFavourite(store.db, 'Alpha');
      await markFavourite(store.db, 'Gamma');
      await _pump(tester, store, _favourites(), vpn: vpn);
      vpn.pingGate = null;

      await tester.tap(find.byTooltip(_labels.serverSelection.pingAll));
      await pumpFrames(tester);

      expect(vpn.pingedLinks.single.length, 2);
    });
  });

  group('the favourites as a group', () {
    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(
          tester.element(find.byType(CustomScrollView)),
        );

    HomeState home(WidgetTester tester) =>
        containerOf(tester).read(homeControllerProvider);

    Finder choiceRowOf(Finder content) =>
        find.ancestor(of: content, matching: find.byType(ChoiceRow)).first;

    Finder serverChoice(String name) =>
        find.descendant(of: _row(name), matching: find.byType(ChoiceRow));

    bool selected(WidgetTester tester, Finder row) =>
        tester.widget<ChoiceRow>(row).selected;

    Future<_Store> starred() async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      await markFavourite(store.db, 'Alpha');
      await markFavourite(store.db, 'Beta');
      return store;
    }

    final favouritesAuto = find.byType(AutoChoiceRow);

    testWidgets('start with their Auto, as a provider\'s list does', (
      tester,
    ) async {
      await _pump(tester, await starred(), _favourites());

      expect(favouritesAuto, findsOneWidget);
    });

    testWidgets('choose their Auto from that row and close', (tester) async {
      var picked = 0;
      await _pump(
        tester,
        await starred(),
        _favourites(onPicked: () => picked++),
      );

      await tester.tap(favouritesAuto);
      await pumpFrames(tester);

      expect(home(tester).selectedGroupAuto, GroupKey.favourites);
      expect(picked, 1);
    });

    testWidgets('mark their row while their Auto is the choice', (
      tester,
    ) async {
      await _pump(tester, await starred(), _providers());
      final row = choiceRowOf(find.text(_labels.serverSelection.favourites));
      expect(selected(tester, row), isFalse);

      await containerOf(tester)
          .read(homeControllerProvider.notifier)
          .selectGroupAuto(GroupKey.favourites);
      await pumpFrames(tester);

      expect(selected(tester, row), isTrue);
    });

    testWidgets('mark a server picked from them in their own list', (
      tester,
    ) async {
      await _pump(tester, await starred(), _favourites());

      await tester.tap(find.text('Beta'));
      await pumpFrames(tester);

      expect(
        home(tester).selection,
        isA<SelectedServer>().having(
          (choice) => choice.pickedFrom,
          'pickedFrom',
          GroupKey.favourites,
        ),
      );
      expect(selected(tester, serverChoice('Beta')), isTrue);
    });

    testWidgets('mark their row and not the provider\'s for a server picked '
        'from them, and the provider\'s for the same server picked there', (
      tester,
    ) async {
      final store = await starred();
      await _pump(tester, store, _providers());
      final controller = containerOf(
        tester,
      ).read(homeControllerProvider.notifier);
      final beta = store.groups.last.servers.firstWhere(
        (server) => server.name == 'Beta',
      );
      final favouritesRow = choiceRowOf(
        find.text(_labels.serverSelection.favourites),
      );
      final providerRow = choiceRowOf(
        find.text(store.groups.last.provider.name),
      );

      await controller.selectServer(beta.id, pickedFrom: GroupKey.favourites);
      await pumpFrames(tester);
      expect(selected(tester, favouritesRow), isTrue);
      expect(selected(tester, providerRow), isFalse);

      await controller.selectServer(beta.id);
      await pumpFrames(tester);
      expect(selected(tester, favouritesRow), isFalse);
      expect(selected(tester, providerRow), isTrue);
    });

    testWidgets('leave the same server unmarked in its provider\'s list when '
        'it was picked from them', (tester) async {
      final store = await starred();
      await _pump(tester, store, _servers(store.groups.last.provider.id));
      final beta = store.groups.last.servers.firstWhere(
        (server) => server.name == 'Beta',
      );

      await containerOf(tester)
          .read(homeControllerProvider.notifier)
          .selectServer(beta.id, pickedFrom: GroupKey.favourites);
      await pumpFrames(tester);

      expect(selected(tester, serverChoice('Beta')), isFalse);
    });
  });
}
