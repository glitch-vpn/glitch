// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart' show FocusManager;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/tv_focus.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_server_list.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_share_server.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/fixtures.dart';
import '../../../support/home_harness.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// TV50 to TV54: a long OK, or the remote's Menu key, on a server of the user's
// own opens its options at the row; a provider's server, Auto and the tiles take
// none. Delete asks first and leaves no toast.

const _right = LogicalKeyboardKey.arrowRight;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;

final _t = AppLocale.en.translations;

final _ownTile = TvSpot(TvZone.tile, const ProviderGroupKey(1)).toString();

String _row(int id) => TvSpot(TvZone.server, id).toString();

/// Made-up servers of the user's own, ids 1 to 3 in this order.
Future<void> _seed(
  AppDatabase store,
  List<(String name, String? country)> servers,
) async {
  for (final (index, (name, country)) in servers.indexed) {
    await store
        .into(store.servers)
        .insert(
          ServersCompanion.insert(
            id: Value(index + 1),
            providerId: 1,
            rawLink: xrayCarriedLink('vless', name),
            protocol: ServerProtocol.vless,
            name: name,
            host: '$name.example.com',
            port: 443,
            addedAt: DateTime.utc(2026),
            countryCode: Value(country),
            sortIndex: Value(index),
          ),
        );
  }
}

Future<List<ProviderWithServers>> _groups(
  AppDatabase store, {
  bool withGlitch = true,
}) async {
  final own = await store.select(store.servers).get();

  return [
    if (withGlitch) tvGroups().first,
    ProviderWithServers(provider: manualProvider, servers: own),
  ];
}

class _Setup {
  _Setup(this.store, this.groups);

  final AppDatabase store;
  final StreamController<List<ProviderWithServers>> groups;

  Future<void> reload({bool withGlitch = true}) async =>
      groups.add(await _groups(store, withGlitch: withGlitch));
}

Future<_Setup> _pumpOwn(
  WidgetTester tester, {
  List<(String, String?)> servers = const [
    ('Home router', null),
    ('Office', null),
    ('Cabin', null),
  ],
  bool withGlitch = true,
}) async {
  final store = inMemoryStore();
  await _seed(store, servers);
  final groups = StreamController<List<ProviderWithServers>>();
  addTearDown(groups.close);
  groups.add(await _groups(store, withGlitch: withGlitch));
  await pumpTvHome(
    tester,
    groupsStream: groups.stream,
    selection: null,
    db: store,
  );
  return _Setup(store, groups);
}

/// The D-pad on the user's own tile, then down onto [id]'s row.
Future<void> _toRow(WidgetTester tester, int id) async {
  await pressKeys(tester, [_right]);
  for (var step = 0; step < 6 && focusedSpot() != _ownTile; step++) {
    await pressKeys(tester, [_right]);
  }
  expect(focusedSpot(), _ownTile);
  await settleTv(tester);
  await downTo(tester, _row(id));
}

Future<void> _holdOk(WidgetTester tester) async {
  await tester.sendKeyDownEvent(_select);
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 1));
  await pumpFrames(tester, frames: 12);
}

Future<void> _release(WidgetTester tester) async {
  await tester.sendKeyUpEvent(_select);
  await pumpFrames(tester, frames: 3);
}

HomeState _home(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(TvServerList)),
).read(homeControllerProvider);

String? _menuItemInFocus() {
  final focus = FocusManager.instance.primaryFocus?.context;
  return focus?.findAncestorWidgetOfExactType<GlitchMenuRow>()?.label;
}

Future<void> _chooseInMenu(WidgetTester tester, String label) async {
  for (var step = 0; step < 4 && _menuItemInFocus() != label; step++) {
    await pressKeys(tester, [_down]);
  }
  expect(_menuItemInFocus(), label);
  await pressKeys(tester, [_select]);
}

void main() {
  setUpAll(loadAppFonts);

  group('opening', () {
    testWidgets('a long OK opens the menu with the focus on Rename, and the '
        'release that ends it chooses nothing', (tester) async {
      await _pumpOwn(tester);
      await _toRow(tester, 2);

      await _holdOk(tester);

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      for (final label in [_t.home.rename, _t.serverSelection.share]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text(_t.home.delete), findsOneWidget);
      expect(find.text(_t.serverSelection.serverMenu.checkPing), findsNothing);
      expect(
        find.text(_t.serverSelection.serverMenu.addFavourite),
        findsNothing,
      );
      expect(_menuItemInFocus(), _t.home.rename);

      await _release(tester);

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      expect(
        _home(tester).choosesServerIn(const ProviderGroupKey(1), 2),
        isFalse,
        reason: 'the release that ended the long OK chose nothing',
      );
    });

    testWidgets('the Menu key opens it', (tester) async {
      await _pumpOwn(tester);
      await _toRow(tester, 2);

      await tester.sendKeyEvent(tvMenuKey);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      expect(_menuItemInFocus(), _t.home.rename);
    });

    testWidgets('a short OK still chooses the server', (tester) async {
      await _pumpOwn(tester);
      await _toRow(tester, 2);

      await pressKeys(tester, [_select]);
      await settleTv(tester);

      expect(find.byType(GlitchMenuPanel), findsNothing);
      expect(
        _home(tester).choosesServerIn(const ProviderGroupKey(1), 2),
        isTrue,
      );
    });

    testWidgets('the menu stands at the row, the row raised without a ring', (
      tester,
    ) async {
      await _pumpOwn(tester);
      await _toRow(tester, 2);
      final row = tester.getRect(
        find.byWidgetPredicate(
          (widget) => widget is TvServerRow && widget.server.id == 2,
        ),
      );

      await _holdOk(tester);

      final panel = tester.getRect(find.byType(GlitchMenuPanel));
      expect(panel.right, closeTo(row.right, 1));
      expect(
        panel.overlaps(row) && panel.top < row.top || panel.top >= row.bottom,
        isTrue,
        reason: 'above or under the row, never over it',
      );
      expect(
        tester
            .widget<TvServerRow>(
              find.byWidgetPredicate(
                (widget) => widget is TvServerRow && widget.server.id == 2,
              ),
            )
            .menuOpen,
        isTrue,
      );
    });

    testWidgets('nothing opens on a provider\'s server, Auto, a tile or the '
        '«+»', (tester) async {
      await _pumpOwn(tester);

      // A provider's server.
      await pressKeys(tester, [_right, _right, _right]);
      await settleTv(tester);
      await pressKeys(tester, [_down, _down]);
      expect(focusedSpot(), _row(11));
      await _holdOk(tester);
      expect(find.byType(GlitchMenuPanel), findsNothing);
      await _release(tester);

      // Auto, pinned under the head.
      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
      expect(focusedSpot(), TvSpot(TvZone.auto).toString());
      await _holdOk(tester);
      expect(find.byType(GlitchMenuPanel), findsNothing);
      await _release(tester);
    });

    testWidgets('nothing opens on a tile, the user\'s own included, or the '
        '«+»', (tester) async {
      await _pumpOwn(tester);
      await pressKeys(tester, [_right]);
      for (var step = 0; step < 8; step++) {
        final spot = focusedSpot();
        await _holdOk(tester);
        expect(find.byType(GlitchMenuPanel), findsNothing, reason: 'on $spot');
        await _release(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await pumpFrames(tester, frames: 2);
        if (focusedSpot() == spot) break;
      }
    });
  });

  testWidgets('Back closes the menu onto the row', (tester) async {
    await _pumpOwn(tester);
    await _toRow(tester, 2);
    await _holdOk(tester);
    await _release(tester);

    await pressBack(tester);
    await pumpFrames(tester, frames: 12);

    expect(find.byType(GlitchMenuPanel), findsNothing);
    expect(focusedSpot(), _row(2));
  });

  group('Delete', () {
    Future<void> openDialog(WidgetTester tester, int id) async {
      await _toRow(tester, id);
      await _holdOk(tester);
      await _release(tester);
      await _chooseInMenu(tester, _t.home.delete);
      await pumpFrames(tester, frames: 12);
      expect(find.byType(GlitchDialog), findsOneWidget);
    }

    testWidgets('asks first, with Cancel in focus, and Cancel keeps the '
        'server', (tester) async {
      final setup = await _pumpOwn(tester);
      await openDialog(tester, 2);
      expect(
        find.descendant(
          of: find.byType(GlitchDialog),
          matching: find.text(_t.home.confirmDelete.serverTitle),
        ),
        findsOneWidget,
      );

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchDialog), findsNothing);
      expect(await setup.store.select(setup.store.servers).get(), hasLength(3));
      expect(focusedSpot(), _row(2));
    });

    testWidgets('Back keeps the server too', (tester) async {
      final setup = await _pumpOwn(tester);
      await openDialog(tester, 2);

      await pressBack(tester);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchDialog), findsNothing);
      expect(await setup.store.select(setup.store.servers).get(), hasLength(3));
      expect(focusedSpot(), _row(2));
    });

    Future<void> confirm(WidgetTester tester, _Setup setup) async {
      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);
      await setup.reload();
      await pumpFrames(tester, frames: 12);
    }

    testWidgets('removes the server with no toast, the ring on the row that '
        'took its place', (tester) async {
      final setup = await _pumpOwn(tester);
      await openDialog(tester, 2);

      await confirm(tester, setup);

      expect(await setup.store.select(setup.store.servers).get(), hasLength(2));
      expect(find.byType(GlitchToast), findsNothing);
      expect(find.byType(GlitchDialog), findsNothing);
      expect(focusedSpot(), _row(3));
    });

    testWidgets('after the list\'s last row, the ring goes to the row above', (
      tester,
    ) async {
      final setup = await _pumpOwn(tester);
      await openDialog(tester, 3);

      await confirm(tester, setup);

      expect(focusedSpot(), _row(2));
      expect(find.byType(GlitchToast), findsNothing);
    });

    testWidgets('after a country\'s last row, the ring goes to the next '
        'country\'s first', (tester) async {
      final setup = await _pumpOwn(
        tester,
        servers: const [('Helsinki', 'fi'), ('Berlin', 'de'), ('Bonn', 'de')],
      );
      await openDialog(tester, 1);

      await confirm(tester, setup);

      expect(focusedSpot(), _row(2));
    });

    testWidgets('after the last configuration, Home is empty and the ring '
        'stands on Add configuration', (tester) async {
      final setup = await _pumpOwn(
        tester,
        servers: const [('Office', null)],
        withGlitch: false,
      );
      await _toRow(tester, 1);
      await _holdOk(tester);
      await _release(tester);
      await _chooseInMenu(tester, _t.home.delete);
      await pumpFrames(tester, frames: 12);

      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);
      await setup.reload(withGlitch: false);
      await pumpFrames(tester, frames: 12);

      expect(find.text(_t.home.empty.title), findsOneWidget);
      expect(focusedSpot(), const TvSpot(TvZone.addConfig).toString());
      expect(find.byType(GlitchToast), findsNothing);
    });
  });

  testWidgets('Rename types the name through the overlay and writes it', (
    tester,
  ) async {
    final setup = await _pumpOwn(tester);
    await _toRow(tester, 2);
    await _holdOk(tester);
    await _release(tester);

    await _chooseInMenu(tester, _t.home.rename);
    await pumpFrames(tester, frames: 12);
    await typeOnKeyboard(tester, 'Back office');
    await pressKeyboardDone(tester);
    await pumpFrames(tester, frames: 12);

    final stored = await setup.store.select(setup.store.servers).get();
    expect(stored.firstWhere((server) => server.id == 2).name, 'Back office');
    expect(focusedSpot(), _row(2));
  });

  testWidgets('Share opens TV58, and Back returns to the row', (tester) async {
    await _pumpOwn(tester);
    await _toRow(tester, 2);
    await _holdOk(tester);
    await _release(tester);

    await _chooseInMenu(tester, _t.serverSelection.share);
    await pumpFrames(tester, frames: 12);

    expect(find.byType(TvShareServer), findsOneWidget);

    await pressBack(tester);
    await pumpFrames(tester, frames: 12);

    expect(find.byType(TvShareServer), findsNothing);
    expect(focusedSpot(), _row(2));
  });
}
