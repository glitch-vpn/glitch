// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/pool_pane_head.dart';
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
  static int stops = 0;

  @override
  HomeState build() => const HomeState();

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) async {
    refreshed.add(providerId);
    return const Ok(RefreshRefusals(fetchFailed: true));
  }

  @override
  Future<void> disconnect() async => stops++;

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
  DateTime? now,
  ValueNotifier<ConnectionPhase>? phase,
  ConnectCause? cause,
}) async {
  _Controller.stops = 0;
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
    extraOverrides: [
      homeControllerProvider.overrideWith(_Controller.new),
      if (cause != null) connectCauseProvider.overrideWithValue(cause),
      if (phase != null)
        connectionPhaseProvider.overrideWith((ref) {
          phase.addListener(ref.invalidateSelf);
          ref.onDispose(() => phase.removeListener(ref.invalidateSelf));
          return phase.value;
        }),
      clockProvider.overrideWithValue(
        () => now ?? DateTime(2026, 7, 20, 13, 5),
      ),
    ],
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

  testWidgets('leaves out an hour of the next try that has passed', (
    tester,
  ) async {
    await _pump(
      tester,
      noServers: NoServers(
        NoServersReason.unreachable,
        nextTryAt: DateTime(2026, 7, 20, 13, 9),
      ),
      now: DateTime(2026, 7, 20, 13, 10),
    );
    expect(find.text(_t.subscription.triedAt(time: '13:04')), findsOneWidget);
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

  for (final (left, groups, body) in [
    ('a subscription with none', [_group(7)], _update),
    (
      'nothing',
      <ProviderWithServers>[],
      const TvSpot(TvZone.addConfig).toString(),
    ),
  ]) {
    testWidgets('the D-pad reaches Connect over a session with $left and stops '
        'it, and leaves it once the session is over', (tester) async {
      final phase = ValueNotifier(ConnectionPhase.connected);
      addTearDown(phase.dispose);
      await _pump(tester, groups: groups, phase: phase);
      expect(focusedSpot(), body);

      await pressKeys(tester, [_left, if (body == _update) _left]);
      expect(focusedSpot(), _connect);
      await pressKeys(tester, [_right]);
      expect(focusedSpot(), body == _update ? _tile : body);
      await pressKeys(tester, [_left]);
      expect(focusedSpot(), _connect);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), body);
      await pressKeys(tester, [_left, if (body == _update) _left, _up, _down]);
      expect(focusedSpot(), _connect);

      await pressKeys(tester, [_select]);
      expect(_Controller.stops, 1);
      phase.value = ConnectionPhase.disconnected;
      await settleTv(tester);
      expect(focusedSpot(), body);
    });
  }

  testWidgets('a session that waits for a network and a subscription without '
      'one say no internet once', (tester) async {
    final phase = ValueNotifier(ConnectionPhase.connected);
    addTearDown(phase.dispose);
    await _pump(
      tester,
      noServers: const NoServers(NoServersReason.offline),
      phase: phase,
      cause: const NoNetwork(),
    );
    expect(find.text(_t.common.noInternet), findsOneWidget);
  });

  testWidgets('with no reason known says that there are none, and updates on '
      'OK', (tester) async {
    await _pump(tester, noServers: null);

    expect(
      find.descendant(
        of: find.byType(TvNoServersBody),
        matching: find.text(_t.home.empty.title),
      ),
      findsOneWidget,
    );
    expect(find.text(_t.addConfig.fetching), findsNothing);
    expect(find.text(_t.subscription.triedAt(time: '13:04')), findsOneWidget);
    await pressKeys(tester, [_select]);
    expect(_Controller.refreshed, [7]);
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

  testWidgets('Cancel over a Delete that a try took away lands on Update, and '
      'the focus stays there once Delete is back', (tester) async {
    final home = await _pump(tester);
    await pressKeys(tester, [_left, _select]);
    await settleTv(tester);
    home.store.fetching = {7};
    await settleTv(tester);
    await pressKeys(tester, [_select]);
    await settleTv(tester);
    expect(focusedSpot(), _update);

    home.store.fetching = {};
    home.groups.add([_group(7)]);
    await settleTv(tester);
    expect(focusedSpot(), _update);
  });

  testWidgets('turns to a subscription added after the open one', (
    tester,
  ) async {
    final home = await _pump(tester);
    home.store.row = subscriptionWithProvider(
      providerId: 9,
      providerName: 'Provider 9',
      noServers: const NoServers(NoServersReason.offline),
    );
    home.groups.add([_group(7), _group(9)]);
    await settleTv(tester);

    expect(
      find.descendant(
        of: find.byType(TvNoServersBody),
        matching: find.text(_t.common.noInternet),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(PoolPaneHead),
        matching: find.text('Provider 9'),
      ),
      findsOneWidget,
    );
  });

  for (final (name, words) in [
    ('many lines', List.generate(40, (line) => 'Line $line').join('\n')),
    ('a language with wide letters', '限' * 300),
    ('300 long lines', List.filled(150, 'W').join('\n')),
  ]) {
    testWidgets('$name of the provider leave its support address and the '
        'buttons on the screen', (tester) async {
      await _pump(
        tester,
        noServers: NoServers(
          NoServersReason.deviceLimit,
          providerText: words,
          nextTryAt: DateTime(2026, 7, 20, 13, 9),
        ),
        supportUrl: 'https://t.me/spellbox_support',
      );
      final screen =
          Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
      final pane = tester.getRect(find.byType(TvNoServersBody));
      for (final part in [
        find.text(_t.subscription.noServers.deviceLimit),
        find.text('t.me/spellbox_support'),
        find.text(_t.home.delete),
        find.text(_t.serverSelection.update),
      ]) {
        final drawn = tester.getRect(part);
        expect(pane.contains(drawn.topLeft), isTrue, reason: '$part');
        expect(pane.contains(drawn.bottomRight), isTrue, reason: '$part');
        expect(screen.contains(drawn.bottomRight), isTrue, reason: '$part');
        expect(part.hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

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
    expect(
      find.descendant(
        of: find.byType(TvNoServersBody),
        matching: find.text(_t.subscription.noServers.unreachable),
      ),
      findsOneWidget,
    );
    expect(focusedSpot(), _update);

    await pressKeys(tester, [_left, _select]);
    await settleTv(tester);
    await pressKeys(tester, [_right, _select]);
    home.store.row = subscriptionWithProvider(
      providerId: 5,
      providerName: 'Provider 5',
      noServers: _unreachable,
    );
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
