// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/tv_focus.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart' show ServersCompanion;
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/tv/tv_server_list.dart';
import 'package:glitch/features/home/presentation/tv/tv_share_server.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/fake_vpn_service.dart';
import '../../../support/focused_menu_item.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// TV50 to TV54: a long OK, or the remote's Menu key, on a server of the user's
// own opens its options at the row; a provider's server and Auto take none (a
// subscription's tile has its own: tv_home_provider_options_test.dart). Delete
// asks first and leaves no toast.

const _right = LogicalKeyboardKey.arrowRight;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;

final _t = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  group('opening', () {
    testWidgets(
      'a long OK opens the menu with the focus on Rename, and neither '
      'its key repeats nor its release reach the menu or choose the server',
      (tester) async {
        await pumpTvOwnServers(tester);
        await focusOwnRow(tester, 2);

        await holdOk(tester);

        expect(find.byType(GlitchMenuPanel), findsOneWidget);
        for (final label in [
          _t.home.rename,
          _t.serverSelection.serverMenu.editConfig,
          _t.serverSelection.share,
        ]) {
          expect(find.text(label), findsOneWidget);
        }
        expect(find.text(_t.home.delete), findsOneWidget);
        expect(
          find.text(_t.serverSelection.serverMenu.checkPing),
          findsNothing,
        );
        expect(
          find.text(_t.serverSelection.serverMenu.addFavourite),
          findsNothing,
        );
        expect(menuItemInFocus(), _t.home.rename);

        await releaseOk(tester);

        expect(find.byType(GlitchMenuPanel), findsOneWidget);
        expect(menuItemInFocus(), _t.home.rename);
        expect(
          homeStateOf(tester).choosesServerIn(const ProviderGroupKey(1), 2),
          isFalse,
          reason: 'the release that ended the long OK chose nothing',
        );
      },
    );

    testWidgets('the Menu key opens it', (tester) async {
      await pumpTvOwnServers(tester);
      await focusOwnRow(tester, 2);

      await tester.sendKeyEvent(tvMenuKey);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      expect(menuItemInFocus(), _t.home.rename);
    });

    testWidgets('a short OK still chooses the server', (tester) async {
      await pumpTvOwnServers(tester);
      await focusOwnRow(tester, 2);

      await pressKeys(tester, [_select]);
      await settleTv(tester);

      expect(find.byType(GlitchMenuPanel), findsNothing);
      expect(
        homeStateOf(tester).choosesServerIn(const ProviderGroupKey(1), 2),
        isTrue,
      );
    });

    // TV51: the menu's right edge on the row's end, above the row where
    // under it the menu would cross the safe area's foot, under it otherwise.
    for (final (side, row) in [('above', 3), ('under', 1)]) {
      testWidgets('the menu stands at the row, $side it, the row raised '
          'without a ring', (tester) async {
        await pumpTvOwnServers(tester, servers: tvOwnServersOfficeThird);
        await focusOwnRow(tester, row);
        final rowFinder = find.byWidgetPredicate(
          (widget) => widget is TvServerRow && widget.server.id == row,
        );
        final rowRect = tester.getRect(rowFinder);
        await holdOk(tester);

        final panel = tester.getRect(find.byType(GlitchMenuPanel));
        expect(
          panel.right,
          closeTo(
            rowRect.right - tester.element(rowFinder).tokens.metrics.spacingXs,
            1,
          ),
        );
        if (side == 'above') {
          expect(panel.bottom, lessThanOrEqualTo(rowRect.top));
        } else {
          expect(panel.top, greaterThanOrEqualTo(rowRect.bottom));
        }
        expect(tester.widget<TvServerRow>(rowFinder).lifted, isTrue);
      });
    }

    // TV51: the raised row is drawn with both buttons, so no row's ping slot
    // shuts under the open menu, though the focus is outside the hub.
    testWidgets('an open menu keeps the ping slot of every row', (
      tester,
    ) async {
      await pumpTvOwnServers(tester, servers: tvOwnServersOfficeThird);
      await focusOwnRow(tester, 1);
      await settleTv(tester);
      final rowFinder = find.byWidgetPredicate(
        (widget) => widget is TvServerRow && widget.server.id == 1,
      );
      final starHeld = tester.getRect(
        find
            .descendant(of: rowFinder, matching: find.byType(GlitchButton))
            .first,
      );

      await holdOk(tester);

      for (final row in tester.widgetList<TvServerRow>(
        find.byType(TvServerRow),
      )) {
        expect(row.listHeld, isTrue, reason: 'server ${row.server.id}');
      }
      expect(
        tester
            .getRect(
              find
                  .descendant(
                    of: rowFinder,
                    matching: find.byType(GlitchButton),
                  )
                  .first,
            )
            .left,
        starHeld.left,
      );
    });

    testWidgets("nothing opens on a provider's server or on Auto", (
      tester,
    ) async {
      await pumpTvOwnServers(tester);

      // A provider's server.
      await pressKeys(tester, [_right, _right, _right]);
      await settleTv(tester);
      await pressKeys(tester, [_down, _down]);
      expect(focusedSpot(), ownRowSpot(11));
      await holdOk(tester);
      expect(find.byType(GlitchMenuPanel), findsNothing);
      await releaseOk(tester);
      await settleTv(tester);
      expect(
        homeStateOf(tester).choosesServerIn(const ProviderGroupKey(2), 11),
        isTrue,
      );

      // Auto, pinned under the head.
      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
      expect(focusedSpot(), TvSpot(TvZone.auto).toString());
      await holdOk(tester);
      expect(find.byType(GlitchMenuPanel), findsNothing);
      expect(homeStateOf(tester).selectedGroupAuto, isNull);
      await releaseOk(tester);
      await settleTv(tester);
      expect(homeStateOf(tester).selectedGroupAuto, const ProviderGroupKey(2));
    });

    testWidgets('nothing opens on Auto\'s tile', (tester) async {
      await pumpTvOwnServers(tester);
      await pressKeys(tester, [_right]);
      for (var step = 0; step < 8; step++) {
        final spot = focusedSpot();
        await holdOk(tester);
        expect(find.byType(GlitchMenuPanel), findsNothing, reason: 'on $spot');
        await releaseOk(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await pumpFrames(tester, frames: 2);
        if (focusedSpot() == spot) break;
      }
    });
  });

  testWidgets('Back closes the menu onto the row', (tester) async {
    await pumpTvOwnServers(tester);
    await focusOwnRow(tester, 2);
    await holdOk(tester);
    await releaseOk(tester);

    await pressBack(tester);
    await pumpFrames(tester, frames: 12);

    expect(find.byType(GlitchMenuPanel), findsNothing);
    expect(focusedSpot(), ownRowSpot(2));
  });

  for (final (release, held) in [
    ('before the timeout', const Duration(milliseconds: 100)),
    ('past it', kLongPressTimeout * 2),
  ]) {
    testWidgets('a held OK that moved to another row with an arrow chooses '
        'and opens nothing, released $release', (tester) async {
      await pumpTvOwnServers(tester);
      await focusOwnRow(tester, 1);

      await tester.sendKeyDownEvent(_select);
      await tester.pump(const Duration(milliseconds: 20));
      await tester.sendKeyEvent(_down);
      await tester.pump(held);
      await releaseOk(tester);

      expect(focusedSpot(), ownRowSpot(2));
      expect(find.byType(GlitchMenuPanel), findsNothing);
      final home = homeStateOf(tester);
      for (final id in [1, 2]) {
        expect(home.choosesServerIn(const ProviderGroupKey(1), id), isFalse);
      }
    });
  }

  testWidgets('a row that leaves under its open menu takes the menu with it, '
      'and the focus stays on Home', (tester) async {
    final ownServers = await pumpTvOwnServers(tester);
    await focusOwnRow(tester, 2);
    await holdOk(tester);
    await releaseOk(tester);
    expect(find.byType(GlitchMenuPanel), findsOneWidget);

    final store = ownServers.store;
    await (store.delete(store.servers)..where((row) => row.id.equals(2))).go();
    await ownServers.reload();
    await pumpFrames(tester, frames: 12);

    expect(find.byType(GlitchMenuPanel), findsNothing);
    expect(focusedSpot(), ownRowSpot(1));

    await pressBack(tester);
    await pumpFrames(tester, frames: 12);
    expect(
      focusedSpot(),
      ownTileSpot,
      reason: 'Back climbs, not closes a menu',
    );
  });

  /// Pings to rows 3 and 1, so a fresh sort would put them first: [3, 1, 2].
  Future<void> landPings(TvOwnServers ownServers) async {
    final store = ownServers.store;
    for (final (id, ping) in [(3, 20), (1, 40)]) {
      await (store.update(store.servers)..where(
        (row) => row.id.equals(id),
      )).write(ServersCompanion(lastPingMs: Value(ping)));
    }
    await ownServers.reload();
  }

  testWidgets('a ping that lands under an open menu keeps the order, '
      'and the menu stays', (tester) async {
    final ownServers = await pumpTvOwnServers(tester);
    await focusOwnRow(tester, 2);
    await holdOk(tester);
    await releaseOk(tester);
    final top = tester.getTopLeft(find.text('Office'));

    await landPings(ownServers);
    await pumpFrames(tester, frames: 12);

    expect(find.byType(GlitchMenuPanel), findsOneWidget);
    expect(tester.getTopLeft(find.text('Office')), top);
  });

  group('Delete', () {
    Future<void> openDialog(WidgetTester tester, int id) async {
      await focusOwnRow(tester, id);
      await holdOk(tester);
      await releaseOk(tester);
      await chooseInMenu(tester, _t.home.delete);
      await pumpFrames(tester, frames: 12);
      expect(find.byType(GlitchDialog), findsOneWidget);
    }

    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

    FakeVpnService vpnOf(WidgetTester tester) =>
        containerOf(tester).read(vpnServiceProvider) as FakeVpnService;

    testWidgets('of the server in use says the VPN disconnects, and one press '
        'disconnects and deletes', (tester) async {
      final ownServers = await pumpTvOwnServers(tester);
      await containerOf(tester).read(activeConnectionProvider).started([2]);
      await openDialog(tester, 2);
      expect(find.text(_t.home.confirmDelete.serverInUseBody), findsOneWidget);

      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);

      expect(vpnOf(tester).disconnects, 1);
      expect(
        await ownServers.store.select(ownServers.store.servers).get(),
        hasLength(2),
      );
    });

    testWidgets('keeps the server in use when the disconnect fails', (
      tester,
    ) async {
      final ownServers = await pumpTvOwnServers(tester);
      await containerOf(tester).read(activeConnectionProvider).started([2]);
      vpnOf(tester).disconnectFailure = StateError('no stop');
      await openDialog(tester, 2);

      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);

      expect(
        await ownServers.store.select(ownServers.store.servers).get(),
        hasLength(3),
      );
      expect(
        find.textContaining(_t.providerGroup.serverConnected(name: 'Office')),
        findsOneWidget,
      );
    });

    testWidgets('of a server not in use leaves the connection alone', (
      tester,
    ) async {
      await pumpTvOwnServers(tester);
      await containerOf(tester).read(activeConnectionProvider).started([1]);
      await openDialog(tester, 2);
      expect(find.text(_t.home.confirmDelete.serverInUseBody), findsNothing);

      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);

      expect(vpnOf(tester).disconnects, 0);
    });

    testWidgets('asks first, with Cancel in focus, and Cancel keeps the '
        'server', (tester) async {
      final ownServers = await pumpTvOwnServers(tester);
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
      expect(
        await ownServers.store.select(ownServers.store.servers).get(),
        hasLength(3),
      );
      expect(focusedSpot(), ownRowSpot(2));
    });

    testWidgets('Back keeps the server too', (tester) async {
      final ownServers = await pumpTvOwnServers(tester);
      await openDialog(tester, 2);

      await pressBack(tester);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchDialog), findsNothing);
      expect(
        await ownServers.store.select(ownServers.store.servers).get(),
        hasLength(3),
      );
      expect(focusedSpot(), ownRowSpot(2));
    });

    Future<void> confirm(
      WidgetTester tester,
      TvOwnServers ownServers, {
      bool withGlitch = true,
    }) async {
      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);
      await ownServers.reload(withGlitch: withGlitch);
      await pumpFrames(tester, frames: 12);
    }

    testWidgets('ends a session that reached the server while it was asked', (
      tester,
    ) async {
      final ownServers = await pumpTvOwnServers(tester);
      await openDialog(tester, 2);
      await containerOf(tester).read(activeConnectionProvider).started([2]);

      await confirm(tester, ownServers);

      expect(vpnOf(tester).disconnects, 1);
      expect(
        await ownServers.store.select(ownServers.store.servers).get(),
        hasLength(2),
      );
    });

    testWidgets('leaves a session that moved to another server', (
      tester,
    ) async {
      final ownServers = await pumpTvOwnServers(tester);
      await containerOf(tester).read(activeConnectionProvider).started([2]);
      await openDialog(tester, 2);
      final active = containerOf(tester).read(activeConnectionProvider);
      active.ended();
      await active.started([1]);
      await confirm(tester, ownServers);

      expect(vpnOf(tester).disconnects, 0);
      expect(
        await ownServers.store.select(ownServers.store.servers).get(),
        hasLength(2),
      );
    });

    testWidgets('removes the server with no toast, the ring on the row that '
        'took its place', (tester) async {
      final ownServers = await pumpTvOwnServers(tester);
      await openDialog(tester, 2);

      await confirm(tester, ownServers);

      expect(
        await ownServers.store.select(ownServers.store.servers).get(),
        hasLength(2),
      );
      expect(find.byType(GlitchToast), findsNothing);
      expect(find.byType(GlitchDialog), findsNothing);
      expect(focusedSpot(), ownRowSpot(3));
    });

    testWidgets('a ping that lands under the dialog does not move where the '
        'ring lands', (tester) async {
      final ownServers = await pumpTvOwnServers(tester);
      await openDialog(tester, 2);

      await landPings(ownServers);
      await pumpFrames(tester, frames: 12);
      await confirm(tester, ownServers);

      expect(focusedSpot(), ownRowSpot(3));
    });

    testWidgets('after the list\'s last row, the ring goes to the row above', (
      tester,
    ) async {
      final ownServers = await pumpTvOwnServers(tester);
      await openDialog(tester, 3);

      await confirm(tester, ownServers);

      expect(focusedSpot(), ownRowSpot(2));
      expect(find.byType(GlitchToast), findsNothing);
    });

    testWidgets('after a country\'s last row, the ring goes to the next '
        'country\'s first', (tester) async {
      final ownServers = await pumpTvOwnServers(
        tester,
        servers: const [('Helsinki', 'fi'), ('Berlin', 'de'), ('Bonn', 'de')],
      );
      await openDialog(tester, 1);

      await confirm(tester, ownServers);

      expect(focusedSpot(), ownRowSpot(2));
    });

    testWidgets('after the last configuration, Home is empty and the ring '
        'stands on Add configuration', (tester) async {
      final ownServers = await pumpTvOwnServers(
        tester,
        servers: const [('Office', null)],
        withGlitch: false,
      );
      await openDialog(tester, 1);

      await confirm(tester, ownServers, withGlitch: false);

      expect(find.text(_t.home.empty.title), findsOneWidget);
      expect(focusedSpot(), const TvSpot(TvZone.addConfig).toString());
      expect(find.byType(GlitchToast), findsNothing);
    });
  });

  testWidgets('Rename types the name through the overlay and writes it', (
    tester,
  ) async {
    final ownServers = await pumpTvOwnServers(tester);
    await focusOwnRow(tester, 2);
    await holdOk(tester);
    await releaseOk(tester);

    await chooseInMenu(tester, _t.home.rename);
    await pumpFrames(tester, frames: 12);
    await typeOnKeyboard(tester, 'Back office');
    await pressKeyboardDone(tester);
    await pumpFrames(tester, frames: 12);

    final stored =
        await ownServers.store.select(ownServers.store.servers).get();
    expect(stored.firstWhere((server) => server.id == 2).name, 'Back office');
    expect(focusedSpot(), ownRowSpot(2));
  });

  testWidgets('Share opens TV58, and Back returns to the row', (tester) async {
    await pumpTvOwnServers(tester);
    await focusOwnRow(tester, 2);
    await holdOk(tester);
    await releaseOk(tester);

    await chooseInMenu(tester, _t.serverSelection.share);
    await pumpFrames(tester, frames: 12);

    expect(find.byType(TvShareServer), findsOneWidget);

    await pressBack(tester);
    await pumpFrames(tester, frames: 12);

    expect(find.byType(TvShareServer), findsNothing);
    expect(focusedSpot(), ownRowSpot(2));
  });
}
