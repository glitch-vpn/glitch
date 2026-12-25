// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderContainer, ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/table_column_widths.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/presentation/advanced_home.dart';

import 'fake_vpn_service.dart';
import 'home_harness.dart';
import 'pump_screen.dart' show pumpFrames;
import 'seed_servers.dart';

/// The advanced window 300 wider than its frame, where the servers table
/// stretches.
final wideAdvancedWindow = Size(
  ShellMode.desktopAdvanced.frame.width + wideAdvancedExtraWidth,
  ShellMode.desktopAdvanced.frame.height,
);
const wideAdvancedExtraWidth = 300.0;

/// A store of its own with the group of own configs holding [names] and a
/// subscription group holding [remoteNames], read back as the screen reads
/// them.
Future<({AppDatabase db, List<ProviderWithServers> groups})> storeWithGroups({
  List<String> names = const [],
  List<String> remoteNames = const [],
  bool remoteFolded = false,
}) async {
  final db = inMemoryStore();
  final manual = await (db.select(db.providers)..limit(1)).getSingle();
  final remote = await db
      .into(db.providers)
      .insertReturning(
        ProvidersCompanion.insert(
          name: 'Remote',
          kind: ProviderKind.subscription,
          folded: Value(remoteFolded),
        ),
      );

  return (
    db: db,
    groups: [
      ProviderWithServers(
        provider: manual,
        servers: await seedServers(db, manual.id, [
          for (final name in names) (name, null),
        ]),
      ),
      if (remoteNames.isNotEmpty)
        ProviderWithServers(
          provider: remote,
          servers: await seedServers(db, remote.id, [
            for (final name in remoteNames) (name, null),
          ]),
        ),
    ],
  );
}

Future<void> pumpAdvancedHome(
  WidgetTester tester, {
  required AppDatabase db,
  required List<ProviderWithServers> groups,
  FakeVpnService? vpn,
  Stream<List<ProviderWithServers>>? groupsStream,
  Map<int, SubscriptionWithProvider> subscriptions = const {},
  AppPreferences? preferences,
  TableColumnWidths columnWidths = const TableColumnWidths(),
  List<Override> extra = const [],
  Size? size,
  double scale = 1,
}) {
  final service = vpn ?? FakeVpnService();
  return pumpHome(
    tester,
    root: const AdvancedHome(),
    mode: ShellMode.desktopAdvanced,
    size: size,
    scale: scale,
    overrides: [
      ...homeOverrides(
        vpn: service,
        db: db,
        active: ActiveConnection(service, SettingsRepository(db)),
        groups: groups,
        groupsStream: groupsStream,
        subscriptions: subscriptions,
        preferences: preferences,
        columnWidths: columnWidths,
      ),
      ...extra,
    ],
  );
}

ProviderContainer advancedHomeContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(AdvancedHome)));

/// A click of the mouse's secondary button on [target], and the frames its
/// menu needs to open.
Future<void> rightClickOn(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    buttons: kSecondaryButton,
  );
  addTearDown(mouse.removePointer);
  await mouse.down(tester.getCenter(target));
  await mouse.up();
  await pumpFrames(tester);
}
