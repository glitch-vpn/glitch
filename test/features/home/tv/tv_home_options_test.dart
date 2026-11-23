// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/tv_focus.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_server_list.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_share_server.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// TV50 to TV54: a long OK, or the remote's Menu key, on a server of the user's
// own opens its options at the row; a provider's server, Auto and the tiles take
// none. Delete asks first and leaves no toast.

const _right = LogicalKeyboardKey.arrowRight;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;

final _t = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  group('opening', () {
    testWidgets('a long OK opens the menu with the focus on Rename, and the '
        'release that ends it chooses nothing', (tester) async {
      await pumpTvOwnServers(tester);
      await focusOwnRow(tester, 2);

      await holdOk(tester);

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
      expect(menuItemInFocus(), _t.home.rename);

      await releaseOk(tester);

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      expect(
        homeStateOf(tester).choosesServerIn(const ProviderGroupKey(1), 2),
        isFalse,
        reason: 'the release that ended the long OK chose nothing',
      );
    });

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

    testWidgets('the menu stands at the row, the row raised without a ring', (
      tester,
    ) async {
      await pumpTvOwnServers(tester);
      await focusOwnRow(tester, 2);
      final row = tester.getRect(
        find.byWidgetPredicate(
          (widget) => widget is TvServerRow && widget.server.id == 2,
        ),
      );

      await holdOk(tester);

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
      await pumpTvOwnServers(tester);

      // A provider's server.
      await pressKeys(tester, [_right, _right, _right]);
      await settleTv(tester);
      await pressKeys(tester, [_down, _down]);
      expect(focusedSpot(), ownRowSpot(11));
      await holdOk(tester);
      expect(find.byType(GlitchMenuPanel), findsNothing);
      await releaseOk(tester);

      // Auto, pinned under the head.
      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
      expect(focusedSpot(), TvSpot(TvZone.auto).toString());
      await holdOk(tester);
      expect(find.byType(GlitchMenuPanel), findsNothing);
      await releaseOk(tester);
    });

    testWidgets('nothing opens on a tile, the user\'s own included, or the '
        '«+»', (tester) async {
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

  group('Delete', () {
    Future<void> openDialog(WidgetTester tester, int id) async {
      await focusOwnRow(tester, id);
      await holdOk(tester);
      await releaseOk(tester);
      await chooseInMenu(tester, _t.home.delete);
      await pumpFrames(tester, frames: 12);
      expect(find.byType(GlitchDialog), findsOneWidget);
    }

    testWidgets('asks first, with Cancel in focus, and Cancel keeps the '
        'server', (tester) async {
      final setup = await pumpTvOwnServers(tester);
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
      expect(focusedSpot(), ownRowSpot(2));
    });

    testWidgets('Back keeps the server too', (tester) async {
      final setup = await pumpTvOwnServers(tester);
      await openDialog(tester, 2);

      await pressBack(tester);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchDialog), findsNothing);
      expect(await setup.store.select(setup.store.servers).get(), hasLength(3));
      expect(focusedSpot(), ownRowSpot(2));
    });

    Future<void> confirm(WidgetTester tester, TvOwnServers setup) async {
      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);
      await setup.reload();
      await pumpFrames(tester, frames: 12);
    }

    testWidgets('removes the server with no toast, the ring on the row that '
        'took its place', (tester) async {
      final setup = await pumpTvOwnServers(tester);
      await openDialog(tester, 2);

      await confirm(tester, setup);

      expect(await setup.store.select(setup.store.servers).get(), hasLength(2));
      expect(find.byType(GlitchToast), findsNothing);
      expect(find.byType(GlitchDialog), findsNothing);
      expect(focusedSpot(), ownRowSpot(3));
    });

    testWidgets('after the list\'s last row, the ring goes to the row above', (
      tester,
    ) async {
      final setup = await pumpTvOwnServers(tester);
      await openDialog(tester, 3);

      await confirm(tester, setup);

      expect(focusedSpot(), ownRowSpot(2));
      expect(find.byType(GlitchToast), findsNothing);
    });

    testWidgets('after a country\'s last row, the ring goes to the next '
        'country\'s first', (tester) async {
      final setup = await pumpTvOwnServers(
        tester,
        servers: const [('Helsinki', 'fi'), ('Berlin', 'de'), ('Bonn', 'de')],
      );
      await openDialog(tester, 1);

      await confirm(tester, setup);

      expect(focusedSpot(), ownRowSpot(2));
    });

    testWidgets('after the last configuration, Home is empty and the ring '
        'stands on Add configuration', (tester) async {
      final setup = await pumpTvOwnServers(
        tester,
        servers: const [('Office', null)],
        withGlitch: false,
      );
      await focusOwnRow(tester, 1);
      await holdOk(tester);
      await releaseOk(tester);
      await chooseInMenu(tester, _t.home.delete);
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
    final setup = await pumpTvOwnServers(tester);
    await focusOwnRow(tester, 2);
    await holdOk(tester);
    await releaseOk(tester);

    await chooseInMenu(tester, _t.home.rename);
    await pumpFrames(tester, frames: 12);
    await typeOnKeyboard(tester, 'Back office');
    await pressKeyboardDone(tester);
    await pumpFrames(tester, frames: 12);

    final stored = await setup.store.select(setup.store.servers).get();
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
