// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart' as fixtures;
import 'pump_screen.dart';

/// Closed with the test, so no drift query stream outlives the tree it was
/// opened for.
AppDatabase inMemoryStore() {
  final db = AppDatabase.inMemory();
  addTearDown(db.close);
  return db;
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
  ActiveConnection? active,
}) => [
  appDatabaseProvider.overrideWithValue(db ?? inMemoryStore()),
  vpnServiceProvider.overrideWithValue(vpn),
  if (active case final ActiveConnection connection)
    activeConnectionProvider.overrideWithValue(connection),
  // Like the groups, a plain stream: the settings row's query stream would
  // outlive the tree.
  preferencesProvider.overrideWith(
    (ref) => Stream.value(fixtures.preferences()),
  ),
  configGroupsProvider.overrideWith(
    (ref) => groupsStream ?? Stream.value(groups),
  ),
  subscriptionsProvider.overrideWith((ref) => Stream.value(subscriptions)),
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
}) async {
  await pumpScreen(
    tester,
    root,
    overrides: overrides,
    mode: mode,
    size: size,
    scale: scale,
    settle: false,
    tickersEnabled: true,
  );
  await pumpFrames(tester);
}

/// A home controller that counts the refreshes asked of it.
class CountingRefresh extends HomeController {
  static final refreshed = <int>[];

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId,
  ) async {
    refreshed.add(providerId);
    return const Ok(RefreshRefusals());
  }
}

/// A home controller that starts with [selection] already made.
class SelectedHomeController extends HomeController {
  SelectedHomeController(this._selection);

  final ServerSelection _selection;

  @override
  HomeState build() => HomeState(selection: _selection);
}
