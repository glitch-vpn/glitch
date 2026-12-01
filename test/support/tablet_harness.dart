// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tablet_shell.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/live_session.dart' show ConnectionPhase;
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart'
    show ProviderGroupKey;
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/home/presentation/tablet/tablet_home.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import 'fake_vpn_service.dart';
import 'pump_screen.dart';
import 'tv_harness.dart';

/// The status bar and the gesture bar the tablet's frames draw over the app's
/// background, 24 each (K36), which `pumpScreen` zeroes out.
const tabletSystemBars = EdgeInsets.symmetric(vertical: 24);

/// [child] between the system's bars.
Widget betweenTabletBars(Widget child) => Builder(
  builder:
      (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(padding: tabletSystemBars, viewPadding: tabletSystemBars),
        child: child,
      ),
);

/// The tablet's shell at the landscape size its frames are drawn at.
const goldenTablet = <String, ShellMode>{'tablet': ShellMode.tablet};

/// The tablet's shell on Home, held still at one seed's frame.
Widget tabletShell({
  ShellDestination selected = ShellDestination.home,
  bool unread = false,
  Widget? page,
}) => TabletShell(
  destinations: ShellDestination.of(ShellMode.tablet),
  selected: selected,
  onSelected: (_) {},
  onAdd: () {},
  onScanQr: () {},
  onNotifications: () {},
  unreadNotifications: unread,
  page: page ?? TabletHome(onAddConfig: () {}, animate: false),
);

/// Pumps the tablet's Home shell as a tablet holds it, 1280×800, over the groups
/// the television's Home is drawn over, with the choice in force Glitch VPN's
/// Auto and, connected, the tunnel through Amsterdam 1.
Future<FakeVpnService> pumpTabletHome(
  WidgetTester tester, {
  List<ProviderWithServers>? groups,
  Map<int, SubscriptionWithProvider>? subscriptions,
  ServerSelection? selection = const SelectedBalancer(ProviderGroupKey(2)),
  ThemeVariant variant = ThemeVariant.dark,
  AppLocale locale = AppLocale.en,
  bool connected = false,
  bool unread = false,
  bool reduceMotion = false,
  ConnectionPhase? phase,
  int? liveServerId,
  Size? size,
  AppDatabase? db,
  List<Override> extraOverrides = const [],
}) => pumpTvHome(
  tester,
  groups: groups,
  subscriptions: subscriptions,
  selection: selection,
  variant: variant,
  locale: locale,
  connected: connected,
  reduceMotion: reduceMotion,
  phase: phase,
  liveServerId: liveServerId,
  db: db,
  extraOverrides: extraOverrides,
  root: betweenTabletBars(tabletShell(unread: unread)),
  mode: goldenTablet.values.single,
  size: size,
);

/// A long press on [finder], released.
Future<void> longPress(WidgetTester tester, Finder finder) async {
  final gesture = await tester.startGesture(tester.getCenter(finder));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
  await gesture.up();
  await pumpFrames(tester, frames: 6);
}
