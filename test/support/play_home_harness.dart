// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/device_network.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import 'fake_vpn_service.dart';
import 'no_servers_store.dart';
import 'pump_screen.dart';
import 'tv_harness.dart';

/// K42's 360 phone, where the provider and the search are drawn.
const playPhone360 = Size(360, 780);

/// K42's narrow screen, 300 wide: the pill and Play do not fit between the
/// sides, so Play floats over the bar.
const playPhoneNarrow = Size(300, 640);

/// K42's tablet held upright, drawn in the phone's shell (LB1).
const playTabletPortrait = Size(800, 1280);

/// Pumps the whole shell, the phone's unless [mode] says otherwise, with Home
/// with Play on, over the groups the television's Home is drawn over, with the
/// choice in force Amsterdam 1 and, connected, the tunnel through it.
Future<FakeVpnService> pumpPlayHome(
  WidgetTester tester, {
  List<ProviderWithServers>? groups,

  /// The store's groups as they change, in place of [groups].
  Stream<List<ProviderWithServers>>? groupsStream,
  Map<int, SubscriptionWithProvider>? subscriptions,
  NoServersStore? noServersStore,
  DeviceNetwork network = const UnknownDeviceNetwork(),
  ServerSelection? selection = const SelectedServer(11),
  ThemeVariant variant = ThemeVariant.dark,
  AppLocale locale = AppLocale.en,
  bool connected = false,
  double scale = 1,

  /// The connected tunnel's link reads down.
  bool linkLost = false,
  bool reduceMotion = false,
  bool collecting = false,
  ConnectionPhase? phase,
  int? liveServerId,

  /// The shell's frame where left out.
  Size? size,
  ShellMode mode = ShellMode.mobile,
  ShellDestination destination = ShellDestination.home,
  AppDatabase? db,
  Stream<List<NoticeItem>>? noticesStream,
  Override? geoFileWaits,
  List<Override> extraOverrides = const [],
}) async {
  final service = await pumpHomeOver(
    tester,
    groups: groups,
    groupsStream: groupsStream,
    scale: scale,
    subscriptions: subscriptions,
    noServersStore: noServersStore,
    network: network,
    selection: selection,
    variant: variant,
    locale: locale,
    connected: connected,
    reduceMotion: reduceMotion,
    phase: phase,
    liveServerId: liveServerId ?? (connected ? 11 : null),
    root: const HomeShell(animate: false),
    mode: mode,
    size: size ?? mode.frame,
    db: db,
    noticesStream: noticesStream,
    geoFileWaits: geoFileWaits,
    extraOverrides: [
      homeStyleProvider.overrideWithValue(HomeStyle.list),
      homeCollectingProvider.overrideWithValue(collecting),
      ...extraOverrides,
    ],
  );
  if (linkLost) {
    service.emitStats(VpnStats.now(4404019, 439398, 1438000, linkUp: true));
    await pumpFrames(tester);
    service.emitStats(VpnStats.now(4404019, 439398, 1439000, linkUp: false));
    await pumpFrames(tester);
  }
  if (destination != ShellDestination.home) {
    ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(shellControllerProvider.notifier).select(destination);
    await pumpFrames(tester);
  }
  return service;
}
