// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/shelf_tiles.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/tv/tv_no_servers_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/fixtures.dart';
import '../../../support/no_servers_store.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_providers_harness.dart';

// A subscription with no servers on the television's Home (TV191 to TV193):
// what the page says, and where the D-pad stands as the reason, the servers and
// Delete change it.

const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _select = LogicalKeyboardKey.select;

final _t = AppLocale.en.translations;

final _update = TvNoServersBody.updateSpot.toString();
final _delete = TvNoServersBody.deleteSpot.toString();
final _tile = const TvSpot(TvZone.tile, ProviderGroupKey(7)).toString();
final _home = const TvSpot(TvZone.pill, ShellDestination.home).toString();
final _connect = const TvSpot(TvZone.connect).toString();

const _unreachable = NoServers(NoServersReason.unreachable);

ProviderWithServers _group(int id, {bool withServers = false}) =>
    ProviderWithServers(
      provider: subscriptionProvider(id, 'Provider $id'),
      servers: [
        if (withServers) savedServer(id * 10, 'Amsterdam 1', providerId: id),
      ],
    );

SubscriptionWithProvider _row(NoServers? noServers, {String? supportUrl}) =>
    subscriptionWithProvider(
      providerId: 7,
      providerName: 'Provider 7',
      noServers: noServers,
      supportUrl: supportUrl,
      lastTryAt: DateTime(2026, 7, 20, 13, 4),
    );

class _Controller extends HomeController {
  static final refreshed = <int>[];
  static final deleted = <int>[];

  @override
  HomeState build() => const HomeState();

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId,
  ) async {
    refreshed.add(providerId);
    return const Ok(RefreshRefusals(fetchFailed: true));
  }

  @override
  Future<Result<void, RepositoryFailure>> deleteProvider(int providerId) async {
    deleted.add(providerId);
    return const Ok(null);
  }
}

class _Home {
  _Home(this.store, this.groups);

  final NoServersStore store;
  final StreamController<List<ProviderWithServers>> groups;
}

Future<_Home> _pump(
  WidgetTester tester, {
  NoServers? noServers = _unreachable,
  String? supportUrl,
  List<ProviderWithServers>? groups,
}) async {
  _Controller.refreshed.clear();
  _Controller.deleted.clear();
  final store = NoServersStore(_row(noServers, supportUrl: supportUrl));
  final stream =
      StreamController<List<ProviderWithServers>>()..add(groups ?? [_group(7)]);
  // Not awaited: a stream nobody listened to never finishes closing.
  addTearDown(() => unawaited(stream.close()));
  await pumpHomeOver(
    tester,
    groupsStream: stream.stream,
    noServersStore: store,
    selection: null,
    extraOverrides: [homeControllerProvider.overrideWith(_Controller.new)],
  );
  await settleTv(tester);
  return _Home(store, stream);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('says why, and opens on Update', (tester) async {
    await _pump(tester);

    expect(find.text(_t.subscription.noServers.unreachable), findsOneWidget);
    expect(find.text(_t.subscription.triedAt(time: '13:04')), findsOneWidget);
    expect(find.text(_t.home.empty.description), findsNothing);
    expect(focusedSpot(), _update);

    await pressKeys(tester, [_select]);
    expect(_Controller.refreshed, [7]);
  });

  testWidgets('names the hour of the next try', (tester) async {
    await _pump(
      tester,
      noServers: NoServers(
        NoServersReason.unreachable,
        nextTryAt: DateTime(2026, 7, 20, 13, 9),
      ),
    );

    expect(
      find.text(_t.subscription.triedAtNext(time: '13:04', next: '13:09')),
      findsOneWidget,
    );
  });

  testWidgets('the D-pad walks Update, Delete, the navigation and the shelf', (
    tester,
  ) async {
    await _pump(tester);

    await pressKeys(tester, [_right, _down]);
    expect(focusedSpot(), _update);
    await pressKeys(tester, [_left]);
    expect(focusedSpot(), _delete);
    await pressKeys(tester, [_right]);
    expect(focusedSpot(), _update);
    await pressKeys(tester, [_left, _left]);
    expect(focusedSpot(), _home);
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _update);
    await pressKeys(tester, [_up]);
    expect(focusedSpot(), _tile);
    await pressKeys(tester, [_right]);
    expect(focusedSpot(), const TvSpot(TvZone.addTile).toString());
    await pressKeys(tester, [_left, _left]);
    expect(focusedSpot(), _home);
  });

  testWidgets('Back asks to leave the app', (tester) async {
    await _pump(tester);

    await pressBack(tester);

    expect(find.text(_t.home.exit.title), findsOneWidget);
  });

  testWidgets('a try keeps the focus on Update, and Delete leaves meanwhile', (
    tester,
  ) async {
    final home = await _pump(tester);

    home.store.fetching = {7};
    await settleTv(tester);
    expect(find.text(_t.addConfig.fetching), findsOneWidget);
    expect(find.text(_t.subscription.updating), findsOneWidget);
    expect(find.text(_t.home.delete), findsNothing);
    expect(focusedSpot(), _update);

    home.store
      ..row = _row(const NoServers(NoServersReason.offline))
      ..fetching = {};
    await settleTv(tester);
    expect(find.text(_t.common.noInternet), findsOneWidget);
    expect(focusedSpot(), _update);
  });

  testWidgets('a try that starts under Delete moves the focus to Update', (
    tester,
  ) async {
    final home = await _pump(tester);
    await pressKeys(tester, [_left]);

    home.store.fetching = {7};
    await settleTv(tester);

    expect(focusedSpot(), _update);
  });

  testWidgets('the servers take the place, and the focus goes to Connect', (
    tester,
  ) async {
    final home = await _pump(tester);
    home.store.fetching = {7};
    await settleTv(tester);

    home.store
      ..row = _row(null)
      ..fetching = {};
    home.groups.add([_group(7, withServers: true)]);
    await settleTv(tester);

    expect(find.byType(TvNoServersBody), findsNothing);
    expect(find.text('Amsterdam 1'), findsWidgets);
    expect(focusedSpot(), _connect);
  });

  testWidgets('Delete asks on Cancel, which returns to Delete', (tester) async {
    await _pump(tester);
    await pressKeys(tester, [_left, _select]);
    await settleTv(tester);
    expect(find.text(_t.home.confirmDelete.providerTitle), findsOneWidget);

    await pressKeys(tester, [_select]);
    await settleTv(tester);

    expect(_Controller.deleted, isEmpty);
    expect(focusedSpot(), _delete);
  });

  testWidgets('after Delete the focus is on Add configuration', (tester) async {
    final home = await _pump(tester);
    await pressKeys(tester, [_left, _select]);
    await settleTv(tester);
    await pressKeys(tester, [_right, _select]);
    home.groups.add(const []);
    await settleTv(tester);

    expect(_Controller.deleted, [7]);
    expect(find.text(_t.home.empty.description), findsOneWidget);
    expect(focusedSpot(), const TvSpot(TvZone.addConfig).toString());
  });

  testWidgets('of two with no servers it opens the one added last', (
    tester,
  ) async {
    final home = await _pump(tester, groups: [_group(7), _group(5)]);
    expect(find.text(_t.subscription.noServers.unreachable), findsOneWidget);
    expect(focusedSpot(), _update);

    await pressKeys(tester, [_left, _select]);
    await settleTv(tester);
    await pressKeys(tester, [_right, _select]);
    home.groups.add([_group(5)]);
    await settleTv(tester);

    expect(_Controller.deleted, [7]);
    expect(find.byType(TvNoServersBody), findsOneWidget);
    expect(focusedSpot(), _update);
  });

  testWidgets('beside a provider with servers Home opens as usual', (
    tester,
  ) async {
    final home = await _pump(
      tester,
      groups: [_group(5, withServers: true), _group(7)],
    );
    expect(focusedSpot(), _connect);
    expect(find.byType(TvNoServersBody), findsNothing);
    final tile = tester
        .widgetList<ShelfTileContent>(find.byType(ShelfTileContent))
        .map((content) => content.tile)
        .singleWhere((tile) => tile.id == const ProviderGroupKey(7));
    expect(tile.meta, _t.subscription.noServers.unreachable);

    await focusTile(tester, _tile);
    await settleTv(tester);
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _update);
    await pressBack(tester);
    expect(focusedSpot(), _tile);

    await pressKeys(tester, [_down, _left, _left]);
    expect(focusedSpot(), _connect);

    await focusTile(tester, _tile);
    await pressKeys(tester, [_down]);
    home.store.row = _row(null);
    home.groups.add([
      _group(5, withServers: true),
      _group(7, withServers: true),
    ]);
    await settleTv(tester);
    expect(focusedSpot(), _connect);
  });

  testWidgets("a device limit shows the provider's words and its support "
      'address as text', (tester) async {
    await _pump(
      tester,
      noServers: const NoServers(
        NoServersReason.deviceLimit,
        providerText: 'Limit reached, see [devices](https://example.com/d)',
      ),
      supportUrl: 'https://t.me/spellbox_support',
    );

    expect(find.text(_t.subscription.noServers.deviceLimit), findsOneWidget);
    expect(find.text('Limit reached, see devices'), findsOneWidget);
    expect(find.text('t.me/spellbox_support'), findsOneWidget);
  });
}
