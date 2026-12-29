// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_motion.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_content_warning.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/tv_focus.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/shelf_tiles.dart';
import 'package:glitch/features/home/presentation/tv/tv_shelf.dart';
import 'package:glitch/features/home/presentation/tv/tv_subscription_details.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/fake_device_network.dart';
import '../../../support/fake_vpn_service.dart';
import '../../../support/focused_menu_item.dart';
import '../../../support/fixtures.dart';
import '../../../support/home_harness.dart';
import '../../../support/no_servers_store.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_providers_harness.dart';

// TV55 to TV57 and TV63 to TV65: a long OK, or the remote's Menu key, on a
// subscription's tile opens its options under the tile; Details opens the
// subscription as a screen under Home, and Delete asks first.

const _right = LogicalKeyboardKey.arrowRight;
const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;
const _select = LogicalKeyboardKey.select;

final _t = AppLocale.en.translations;

/// The label of the button the D-pad stands on, null where it stands on none.
String? _buttonInFocus() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<GlitchButton>()
        ?.label;

ShelfTile _tile(WidgetTester tester, Object id) => tester
    .widgetList<TvShelf>(find.byType(TvShelf))
    .single
    .tiles
    .firstWhere((tile) => tile.id == id);

Future<void> _openDetails(WidgetTester tester) async {
  await openGlitchDetails(tester);
  expect(find.byType(TvSubscriptionDetails), findsOneWidget);
}

void main() {
  setUpAll(loadAppFonts);
  setUp(CountingRefresh.reset);

  group('opening', () {
    testWidgets('a long OK opens the menu under the tile, left edge on it, '
        'Details in focus, and the release chooses nothing', (tester) async {
      await pumpTvProviders(tester);
      await focusTile(tester, exampleTileSpot);
      await holdOk(tester);
      // The tile is grown while it holds the focus and settles back once the
      // menu takes it.
      await tester.pump(GlitchMotion.stateDuration);
      final tile = tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is TvFocusFrame &&
              widget.node.debugLabel == exampleTileSpot,
        ),
      );

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      expect(find.text(_t.serverSelection.details), findsOneWidget);
      expect(find.text(_t.home.delete), findsOneWidget);
      for (final absent in [
        _t.home.rename,
        _t.serverSelection.account,
        _t.serverSelection.support,
      ]) {
        expect(find.text(absent), findsNothing);
      }
      expect(menuItemInFocus(), _t.serverSelection.details);
      final panel = tester.getRect(find.byType(GlitchMenuPanel));
      expect(panel.left, closeTo(tile.left, 1));
      expect(panel.top, greaterThanOrEqualTo(tile.bottom));

      await releaseOk(tester);

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      expect(menuItemInFocus(), _t.serverSelection.details);
      expect(
        find.byType(TvSubscriptionDetails),
        findsNothing,
        reason: 'the release that ended the long OK chose nothing',
      );
    });

    testWidgets('the tile stands raised with no ring while its menu is open', (
      tester,
    ) async {
      await pumpTvProviders(tester);
      await focusTile(tester, exampleTileSpot);

      await openTileMenu(tester);

      expect(focusedSpot(), isNot(exampleTileSpot));
      expect(menuItemInFocus(), isNotNull);
      final shelf = tester.widget<TvShelf>(find.byType(TvShelf));
      expect(shelf.liftedId, const ProviderGroupKey(2));
    });

    testWidgets('the Menu key opens it', (tester) async {
      await pumpTvProviders(tester);
      await focusTile(tester, exampleTileSpot);

      await tester.sendKeyEvent(tvMenuKey);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      expect(menuItemInFocus(), _t.serverSelection.details);
    });

    testWidgets('a short OK still opens the tile', (tester) async {
      await pumpTvProviders(tester);
      await focusTile(tester, exampleTileSpot);

      await pressKeys(tester, [_select]);
      await settleTv(tester);

      expect(find.byType(GlitchMenuPanel), findsNothing);
      expect(focusedSpot(), isNot(exampleTileSpot));
      expect(
        focusedSpot(),
        anyOf(contains('TvZone.auto'), contains('TvZone.server')),
        reason: 'the D-pad went down into the list',
      );
    });

    testWidgets('Back closes the menu onto the tile', (tester) async {
      await pumpTvProviders(tester);
      await focusTile(tester, exampleTileSpot);
      await openTileMenu(tester);

      await pressBack(tester);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchMenuPanel), findsNothing);
      expect(focusedSpot(), exampleTileSpot);
    });

    testWidgets('Auto, the user\'s own tile and «+» take no menu, a '
        'subscription\'s tile does', (tester) async {
      await pumpTvProviders(tester);

      expect(_tile(tester, 'auto').menuItems, isNull);
      expect(_tile(tester, const ProviderGroupKey(1)).menuItems, isNull);
      expect(_tile(tester, const ProviderGroupKey(2)).menuItems, hasLength(2));

      await focusTile(tester, ownTileSpot);
      await holdOk(tester);
      expect(find.byType(GlitchMenuPanel), findsNothing);
      await releaseOk(tester);
      await pressBack(tester);
      await settleTv(tester);

      await focusTile(tester, TvSpot(TvZone.addTile).toString());
      await holdOk(tester);
      expect(find.byType(GlitchMenuPanel), findsNothing);
    });

    testWidgets('the list keeps its order under an open menu', (tester) async {
      final providers = await pumpTvProviders(tester);
      await focusTile(tester, exampleTileSpot);
      await settleTv(tester);
      final top = tester.getTopLeft(find.text('Amsterdam 1'));
      await openTileMenu(tester);

      final shown = homeGroups().take(3).toList();
      providers.groups.add([
        for (final group in shown)
          if (group.provider.id != 2)
            group
          else
            ProviderWithServers(
              provider: group.provider,
              servers: [
                for (final server in group.servers)
                  server.id == 11
                      ? server.copyWith(lastPingMs: const Value(900))
                      : server,
              ],
            ),
      ]);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchMenuPanel), findsOneWidget);
      expect(tester.getTopLeft(find.text('Amsterdam 1')), top);
    });
  });

  group('Delete', () {
    Future<void> openDialog(WidgetTester tester, String tile) async {
      await focusTile(tester, tile);
      await openTileMenu(tester);
      await chooseInMenu(tester, _t.home.delete);
      await pumpFrames(tester, frames: 12);
      expect(find.byType(GlitchDialog), findsOneWidget);
    }

    Future<int> providerCount(TvProviders providers) async =>
        (await providers.store.select(providers.store.providers).get())
            .where((row) => row.kind == ProviderKind.subscription)
            .length;

    testWidgets('asks first, Cancel in focus, and Cancel keeps the provider', (
      tester,
    ) async {
      final providers = await pumpTvProviders(tester);
      await openDialog(tester, secureNetTileSpot);
      expect(
        find.descendant(
          of: find.byType(GlitchDialog),
          matching: find.text(_t.home.confirmDelete.providerTitle),
        ),
        findsOneWidget,
      );
      expect(find.text(_t.home.confirmDelete.providerBody), findsOneWidget);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(GlitchDialog), findsNothing);
      expect(await providerCount(providers), 2);
      expect(focusedSpot(), secureNetTileSpot);
    });

    testWidgets('of the provider in use says the VPN disconnects, and one '
        'press disconnects and deletes', (tester) async {
      final providers = await pumpTvProviders(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      await container.read(activeConnectionProvider).started([
        exampleServers().first.id,
      ]);
      await openDialog(tester, exampleTileSpot);
      expect(
        find.text(_t.home.confirmDelete.providerInUseBody),
        findsOneWidget,
      );

      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);

      expect(
        (container.read(vpnServiceProvider) as FakeVpnService).disconnects,
        1,
      );
      expect(await providerCount(providers), 1);
    });

    testWidgets('Back keeps it too', (tester) async {
      final providers = await pumpTvProviders(tester);
      await openDialog(tester, secureNetTileSpot);

      await pressBack(tester);
      await pumpFrames(tester, frames: 12);

      expect(await providerCount(providers), 2);
      expect(focusedSpot(), secureNetTileSpot);
    });

    testWidgets('removes the provider with no toast, the ring on Auto', (
      tester,
    ) async {
      final providers = await pumpTvProviders(tester);
      await openDialog(tester, secureNetTileSpot);

      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);
      await providers.without(3, homeGroups().take(3).toList());
      await pumpFrames(tester, frames: 12);

      expect(await providerCount(providers), 1);
      expect(find.byType(GlitchToast), findsNothing);
      expect(find.byType(GlitchDialog), findsNothing);
      expect(focusedSpot(), const TvSpot(TvZone.tile, autoTileId).toString());
    });

    testWidgets('the last tile before «+» goes and the ring is on Auto', (
      tester,
    ) async {
      final providers = await pumpTvProviders(tester, withOwn: false);
      await openDialog(tester, secureNetTileSpot);

      await pressKeys(tester, [_right, _select]);
      await pumpFrames(tester, frames: 12);
      await providers.without(3, homeGroups().take(2).toList());
      await pumpFrames(tester, frames: 12);

      expect(focusedSpot(), const TvSpot(TvZone.tile, autoTileId).toString());
    });
  });

  group('Details', () {
    testWidgets('open with the D-pad on Update, ↓ walks Interval and the '
        'reading stops, Back returns to the tile', (tester) async {
      await pumpTvProviders(tester);
      await _openDetails(tester);

      expect(
        find.descendant(
          of: find.byType(TvSubscriptionDetails),
          matching: find.text('Example VPN'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('https://panel.glitch.example/********'),
        findsOneWidget,
      );
      expect(_buttonInFocus(), _t.serverSelection.update);

      await pressKeys(tester, [_down]);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        _t.subscriptionDetails.row.interval,
      );

      await pressKeys(tester, [_down]);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        _t.subscriptionDetails.section.routingProfile,
      );

      await pressKeys(tester, [_down]);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        _t.settings.routing.dns.title,
      );
      await settleTv(tester);
      final stop =
          (FocusManager.instance.primaryFocus!.context!.findRenderObject()!
                  as RenderBox)
              .localToGlobal(Offset.zero) &
          (FocusManager.instance.primaryFocus!.context!.findRenderObject()!
                  as RenderBox)
              .size;
      final viewport = tester.getRect(find.byType(Scrollable).last);
      expect(
        stop.top >= viewport.top && stop.bottom <= viewport.bottom,
        isTrue,
        reason: 'the DNS block stands whole: $stop in $viewport',
      );

      await pressKeys(tester, [_up, _up, _up]);
      expect(_buttonInFocus(), _t.serverSelection.update);

      await pressBack(tester);
      await pumpFrames(tester, frames: 12);

      expect(find.byType(TvSubscriptionDetails), findsNothing);
      expect(focusedSpot(), exampleTileSpot);
    });

    testWidgets('↑ back to Update scrolls the column to hold the button and '
        'its ring', (tester) async {
      await pumpTvProviders(tester);
      await _openDetails(tester);
      await pressKeys(tester, [_down, _down, _down]);
      await settleTv(tester);

      await pressKeys(tester, [_up, _up, _up]);
      await settleTv(tester);

      expect(_buttonInFocus(), _t.serverSelection.update);
      final button = tester.getRect(
        find.widgetWithText(GlitchButton, _t.serverSelection.update),
      );
      final viewport = tester.getRect(find.byType(Scrollable).last);
      expect(
        button.top >= viewport.top && button.bottom <= viewport.bottom,
        isTrue,
        reason: 'Update stands in view: $button in $viewport',
      );
    });

    testWidgets('the TV has no show or copy for the address, and the '
        'D-pad does not enter the lead', (tester) async {
      await pumpTvProviders(tester);
      await _openDetails(tester);

      expect(
        [
          for (final button in tester.widgetList<GlitchButton>(
            find.descendant(
              of: find.byType(TvSubscriptionDetails),
              matching: find.byType(GlitchButton),
            ),
          ))
            button.label,
        ],
        [_t.navigation.home, _t.serverSelection.update],
        reason: 'the way back and Update: no show or copy of the address',
      );
    });

    testWidgets('OK on Update asks that subscription to refresh', (
      tester,
    ) async {
      await pumpTvProviders(tester);
      await _openDetails(tester);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 6);

      expect(CountingRefresh.refreshed, [2]);
      expect(find.byType(GlitchContentWarning), findsNothing);
    });

    testWidgets(
      'online again, Details shows the failed update until recovery',
      (tester) async {
        final rows = NoServersStore(
          subscriptionWithProvider(
            providerId: 2,
            state: SubscriptionState.transient,
          ),
        );
        final network = FakeDeviceNetwork(offline: true);
        await pumpTvProviders(tester, rows: rows, network: network);
        await _openDetails(tester);
        expect(find.text(_t.common.noInternet), findsOneWidget);
        network.arrive();
        await pumpFrames(tester);
        expect(find.text(_t.common.noInternet), findsNothing);
        expect(find.text(_t.subscription.updateFailed), findsOneWidget);
        rows.row = subscriptionWithProvider(
          providerId: 2,
          state: SubscriptionState.rejected,
        );
        await pumpFrames(tester);
        expect(find.text(_t.subscription.updateRejected), findsOneWidget);
        rows.row = subscriptionWithProvider(providerId: 2);
        await pumpFrames(tester);
        expect(find.byType(GlitchContentWarning), findsNothing);
      },
    );

    testWidgets('Details reads a 410 even on first opening', (tester) async {
      final rows = NoServersStore(
        subscriptionWithProvider(
          providerId: 2,
          state: SubscriptionState.ended,
          lastSuccessAt: tvMoment,
        ),
      );
      await pumpTvProviders(tester, rows: rows);
      await _openDetails(tester);
      expect(find.text(_t.subscription.updateRejected), findsOneWidget);
      expect(find.text(_t.subscription.updateFailed), findsNothing);
    });

    testWidgets('the D-pad reaches the full refusal in Details', (
      tester,
    ) async {
      final words = 'Renew at https://pay.example/plan ${'x' * 260}';
      final rows = NoServersStore(
        subscriptionWithProvider(
          providerId: 2,
          state: SubscriptionState.rejected,
          refusalText: words,
        ),
      );
      await pumpTvProviders(tester, rows: rows);
      await _openDetails(tester);
      await pressKeys(tester, [_down, _down]);
      await settleTv(tester);
      final message = find.text(words);
      expect(message, findsOneWidget);
      final frame = find.ancestor(
        of: message,
        matching: find.byType(TvFocusFrame),
      );
      expect(tester.widget<TvFocusFrame>(frame).node.hasPrimaryFocus, isTrue);
      expectFocusOnScreen();
    });

    testWidgets('Details of a subscription with no servers says that its link '
        'leads to plain http', (tester) async {
      final rows = NoServersStore(
        subscriptionWithProvider(
          providerId: 2,
          state: SubscriptionState.transient,
          noServers: const NoServers(NoServersReason.insecureRedirect),
        ),
      );
      await pumpTvProviders(tester, rows: rows);
      await _openDetails(tester);

      expect(
        find.text(_t.subscription.noServers.insecureRedirect),
        findsOneWidget,
      );
      expect(find.text(_t.subscription.updateFailed), findsNothing);
    });

    testWidgets('a failed update shows the warning under Updates and the '
        'D-pad stays on Update', (tester) async {
      final rows = NoServersStore(subscriptionWithProvider(providerId: 2));
      CountingRefresh.fetchFails = true;
      await pumpTvProviders(tester, rows: rows);
      await _openDetails(tester);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 6);

      rows.row = subscriptionWithProvider(
        providerId: 2,
        state: SubscriptionState.transient,
      );
      await pumpFrames(tester);
      expect(find.text(_t.subscription.updateFailed), findsOneWidget);
      expect(_buttonInFocus(), _t.serverSelection.update);
      expect(find.byType(GlitchToast), findsNothing);
      rows.row = subscriptionWithProvider(providerId: 2);
      CountingRefresh.fetchFails = false;
      await refreshProvider(
        tester.element(find.byType(TvSubscriptionDetails)),
        2,
      );
      await pumpFrames(tester);
      expect(find.text(_t.subscription.updateFailed), findsNothing);
    });

    testWidgets('← and → on Interval pick at once', (tester) async {
      final providers = await pumpTvProviders(tester);
      await _openDetails(tester);
      await pressKeys(tester, [_down]);

      await pressKeys(tester, [_right]);
      await pumpFrames(tester, frames: 6);

      final stored =
          await providers.store.select(providers.store.subscriptions).get();
      expect(
        stored.firstWhere((row) => row.providerId == 2).refreshIntervalHours,
        1,
      );
    });

    testWidgets('↑ back to Update brings the Updates title and the card top '
        'into view with it', (tester) async {
      await pumpTvProviders(tester);
      await _openDetails(tester);

      await pressKeys(tester, [_down, _down, _down]);
      await settleTv(tester);
      await pressKeys(tester, [_up, _up, _up]);
      await settleTv(tester);

      expect(_buttonInFocus(), _t.serverSelection.update);
      final viewport = tester.getRect(find.byType(Scrollable).last);
      final title = tester.getRect(
        find.descendant(
          of: find.byType(TvSubscriptionDetails),
          matching: find.text(
            _t.subscriptionDetails.section.updates.toUpperCase(),
          ),
        ),
      );
      expect(title.top, greaterThanOrEqualTo(viewport.top));
    });

    testWidgets('OK on a reading stop does nothing', (tester) async {
      await pumpTvProviders(tester);
      await _openDetails(tester);
      await pressKeys(tester, [_down, _down]);

      await pressKeys(tester, [_select]);

      expect(find.byType(TvSubscriptionDetails), findsOneWidget);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        _t.subscriptionDetails.section.routingProfile,
      );
    });
  });
}
