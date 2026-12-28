// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/updates/app_update.dart' show AppUpdateView;
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/device_network.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/table_column_widths.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/home_connect.dart';
import 'package:glitch/features/notifications/application/notices.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart' as fixtures;
import 'geo_downloads.dart';
import 'no_servers_store.dart';
import 'pump_screen.dart';

/// Closed with the test, so no drift query stream outlives the tree it was
/// opened for.
AppDatabase inMemoryStore() {
  final db = AppDatabase.inMemory();
  addTearDown(db.close);
  return db;
}

const serverActivationKeys = [
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.space,
  LogicalKeyboardKey.select,
];

/// The groups stream stands in for the store, but a pick writes a foreign key.
Future<AppDatabase> storeForServerPicks(
  List<ProviderWithServers> groups,
) async {
  final db = inMemoryStore();
  await db.batch((batch) {
    for (final group in groups) {
      batch.insertAllOnConflictUpdate(db.providers, [group.provider]);
      batch.insertAll(db.servers, group.servers);
    }
  });
  return db;
}

/// Every choice made by the key, including one replaced before the next frame.
Future<void> expectMovingServerPick(
  WidgetTester tester,
  LogicalKeyboardKey key,
  int serverId,
) async {
  final container = ProviderScope.containerOf(
    FocusManager.instance.primaryFocus!.context!,
    listen: false,
  );
  final picked = <int?>[];
  final subscription = container.listen(
    homeControllerProvider.select((state) => state.selectedServerId),
    (_, id) => picked.add(id),
  );
  addTearDown(subscription.close);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.sendKeyEvent(key);
  await pumpFrames(tester);
  expect(picked, [serverId]);
}

/// What the home destination reads, with the group list handed over as a value.
/// Without a [db] the test gets a store of its own, in memory, so the app's
/// encrypted database is never opened.
///
/// A [groupsStream] stands for a store that has not answered yet.
///
/// [groups] stays a plain stream even where [db] is a real store the test
/// writes through: drift's own query streams outlive the widget tree and trip
/// the harness on a pending timer.
List<Override> homeOverrides({
  required FakeVpnService vpn,
  AppDatabase? db,
  List<ProviderWithServers> groups = const [],
  Stream<List<ProviderWithServers>>? groupsStream,
  Map<int, SubscriptionWithProvider> subscriptions = const {},

  /// A subscription whose tries the test drives, in place of the fixed
  /// [subscriptions].
  NoServersStore? noServersStore,
  List<NoticeItem> notices = const [],

  /// Notices that change as the test writes them, in place of the fixed
  /// [notices].
  Stream<List<NoticeItem>>? noticesStream,
  ActiveConnection? active,
  TableColumnWidths columnWidths = const TableColumnWidths(),
  AppPreferences? preferences,

  /// Preferences that change as the test writes them, in place of the fixed
  /// [preferences].
  Stream<AppPreferences>? preferencesStream,

  /// What rules wait for a geo file: none, where left out.
  Override? geoFileWaits,
  DeviceNetwork network = const UnknownDeviceNetwork(),
}) => [
  deviceNetworkProvider.overrideWithValue(network),
  appDatabaseProvider.overrideWithValue(db ?? inMemoryStore()),
  vpnServiceProvider.overrideWithValue(vpn),
  // The live mascot is held at one seed's frame, so a picture of Home is the
  // same on every run.
  connectSeedProvider.overrideWithValue(11),
  if (active case final ActiveConnection connection)
    activeConnectionProvider.overrideWithValue(connection),
  // Like the groups, a plain stream: the settings row's query stream would
  // outlive the tree.
  preferencesProvider.overrideWith(
    (ref) =>
        preferencesStream ??
        Stream.value(preferences ?? fixtures.preferences()),
  ),
  configGroupsProvider.overrideWith(
    (ref) => groupsStream ?? Stream.value(groups),
  ),
  geoFileWaits ?? geoFileWaitsOverride(const [], GeoDownloads()),
  if (noServersStore != null)
    ...noServersStore.overrides
  else
    subscriptionsProvider.overrideWith((ref) => Stream.value(subscriptions)),
  noticeItemsProvider.overrideWith(
    (ref) => noticesStream ?? Stream.value(notices),
  ),
  tableColumnWidthsProvider(
    StoredTable.servers,
  ).overrideWith((ref) => Stream.value(columnWidths)),
  // Read once, for the same reason: a change on screen is the table's own to
  // draw, and the next tree reads what it stored.
  favouritesFoldedProvider.overrideWith(
    (ref) => Stream.fromFuture(
      ref.watch(settingsRepositoryProvider).readFavouritesFolded(),
    ),
  ),
  tableColumnWidthsProvider(
    StoredTable.inspector,
  ).overrideWith((ref) => Stream.value(const TableColumnWidths())),
];

/// The whole shell by default, or the [root] a test names, with live tickers
/// and a bounded run of frames (`pumpFrames`): the mascot animates forever.
Future<void> pumpHome(
  WidgetTester tester, {
  required List<Override> overrides,
  Widget root = const HomeShell(),
  ShellMode mode = ShellMode.mobile,
  Size? size,
  double scale = 1,
  AppLocale locale = AppLocale.en,
  ThemeVariant variant = ThemeVariant.dark,
  bool? reduceMotion = false,
  ShellMode? windowDevice,
  AppUpdateView appUpdate = const AppUpdateView(),
}) async {
  await pumpScreen(
    tester,
    root,
    overrides: overrides,
    appUpdate: appUpdate,
    variant: variant,
    mode: mode,
    size: size,
    scale: scale,
    locale: locale,
    reduceMotion: reduceMotion,
    windowDevice: windowDevice,
    settle: false,
    tickersEnabled: true,
  );
  await pumpFrames(tester);
}

/// A home controller that counts the refreshes and ping runs asked of it, and
/// answers with the counts a test sets. [refreshing] and [pingingEvery] start
/// it with those runs already open, [selection] with that choice made.
class CountingRefresh extends HomeController {
  CountingRefresh({
    this.refreshing = const {},
    this.pingingEvery = false,
    this.selection,
  });

  static final refreshed = <int>[];
  static var refreshedEvery = 0;
  static var refreshedOwnGeoFiles = 0;
  static var pingedEvery = 0;
  static var failedToUpdate = 0;
  static var fetchFails = false;
  static var refusals = RefreshRefusals.empty;

  static void reset() {
    refreshed.clear();
    refreshedEvery = 0;
    refreshedOwnGeoFiles = 0;
    pingedEvery = 0;
    failedToUpdate = 0;
    fetchFails = false;
    refusals = RefreshRefusals.empty;
  }

  final Set<int> refreshing;
  final bool pingingEvery;
  final ServerSelection? selection;

  @override
  HomeState build() =>
      refreshing.isEmpty && !pingingEvery && selection == null
          ? super.build()
          : HomeState(
            selection: selection,
            refreshing: refreshing,
            pingingEveryProvider: pingingEvery,
          );

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) async {
    refreshed.add(providerId);
    return Ok(
      RefreshRefusals(
        refused: refusals.refused,
        fetchFailed: fetchFails,
        chosenRoute: refusals.chosenRoute,
      ),
    );
  }

  @override
  Future<Result<void, RepositoryFailure>> refreshOwnGeoFiles() async {
    refreshedOwnGeoFiles++;
    return const Ok(null);
  }

  @override
  Future<Result<EveryRefresh, RepositoryFailure>> refreshEverySubscription({
    Map<int, FetchLeave>? letThrough,
    Set<int> except = const {},
    bool Function()? stillWanted,
  }) async {
    refreshedEvery++;
    return Ok({
      for (var id = 1; id <= failedToUpdate; id++)
        id: RefreshRefusals(
          fetchFailed: true,
          chosenRoute: refusals.chosenRoute,
        ),
      if (refusals.isNotEmpty) failedToUpdate + 1: refusals,
    });
  }

  @override
  Future<Result<void, RepositoryFailure>> measureEveryProviderPings() async {
    pingedEvery++;
    return const Ok(null);
  }
}

/// A home controller that starts with [selection] already made.
class SelectedHomeController extends HomeController {
  SelectedHomeController(this._selection);

  final ServerSelection _selection;

  @override
  HomeState build() => HomeState(selection: _selection);
}
