// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/tablet_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart'
    show ProviderGroupKey;
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_home.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'connection_info_fixtures.dart';
import 'fake_system_kill_switch.dart';
import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'inspector_host.dart';
import 'pump_screen.dart';
import 'tv_harness.dart';

/// The status bar and the gesture bar the tablet's frames draw over the app's
/// background, 24 each (K36), which `pumpScreen` zeroes out.
const tabletSystemBars = EdgeInsets.symmetric(vertical: 24);

/// The moment the tablet's pages count their time from.
final tabletClockEpoch = DateTime.utc(2026, 11, 26, 12);

/// The height of the system keyboard the tablet's frames draw (TB15).
const tabletKeyboardHeight = 320.0;

/// [child] between the system's bars, with the keyboard up where [keyboard] is,
/// or as high as [keyboardHeight] says, which a test moves frame by frame.
Widget betweenTabletBars(
  Widget child, {
  bool keyboard = false,
  ValueListenable<double>? keyboardHeight,
}) => ValueListenableBuilder(
  valueListenable:
      keyboardHeight ??
      AlwaysStoppedAnimation(keyboard ? tabletKeyboardHeight : 0.0),
  builder:
      (context, height, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: tabletSystemBars,
          viewPadding: tabletSystemBars,
          viewInsets: EdgeInsets.only(bottom: height),
        ),
        child: child!,
      ),
  child: child,
);

/// The window of an 800 by 1280 tablet in portrait, where the phone's shell
/// holds its content in a column (TB16).
const tabletPortrait = Size(800, 1280);

/// The smallest landscape window the tablet's layout takes (TB17, TB25).
const tabletCompact = Size(960, 600);

/// The tablet's shell on [selected] over [page], or over Home with Connect's
/// motion held still. The frame Connect holds at is `homeOverrides`'s seed.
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
/// the television's Home is drawn over, with the choice in force Example VPN's
/// Auto and, connected, the tunnel through Amsterdam 1.
Future<FakeVpnService> pumpTabletHome(
  WidgetTester tester, {
  List<ProviderWithServers>? groups,
  Stream<List<ProviderWithServers>>? groupsStream,
  Map<int, SubscriptionWithProvider>? subscriptions,
  ServerSelection? selection = const SelectedBalancer(ProviderGroupKey(2)),
  ThemeVariant variant = ThemeVariant.dark,
  AppLocale locale = AppLocale.en,
  bool connected = false,
  bool linkLost = false,
  bool unread = false,
  bool reduceMotion = false,
  bool keyboard = false,
  ValueListenable<double>? keyboardHeight,
  ConnectionPhase? phase,
  int? liveServerId,
  Size? size,
  AppDatabase? db,
  List<Override> extraOverrides = const [],
  AppPreferences? preferences,
}) => pumpHomeOver(
  tester,
  groups: groups,
  groupsStream: groupsStream,
  subscriptions: subscriptions,
  selection: selection,
  variant: variant,
  locale: locale,
  connected: connected,
  linkLost: linkLost,
  reduceMotion: reduceMotion,
  phase: phase,
  liveServerId: liveServerId,
  db: db,
  extraOverrides: extraOverrides,
  preferences: preferences,
  root: betweenTabletBars(
    tabletShell(unread: unread),
    keyboard: keyboard,
    keyboardHeight: keyboardHeight,
  ),
  mode: ShellMode.tablet,
  size: size,
);

final tabletConnectionInfo = connectedInfo(
  name: 'Amsterdam 1',
  host: 'ams1.example.com',
);

/// A page of the tablet's shell, 1280×800, with the logs and the connection the
/// Info page draws over.
Future<FakeVpnService> pumpTabletPage(
  WidgetTester tester,
  ThemeVariant variant,
  ShellDestination destination,
  Widget page, {
  List<Override> extraOverrides = const [],

  /// Applied after the page's own preferences, so a frame can replace them.
  /// A provider the page already overrides cannot be named here again.
  List<Override> overPage = const [],

  /// The preferences the page draws. The page's own otherwise, with this
  /// variant's theme.
  AppPreferences? storedPreferences,
  AppLocale locale = AppLocale.en,
  Size? size,
  bool keyboard = false,

  /// The moment a recording of the Inspector counts its time from.
  DateTime Function()? clock,

  /// The session K22's card draws; the tablet's sample otherwise.
  ConnectionInfo? info,
}) async {
  final vpn = FakeVpnService()..loggedLines.addAll(sampleLogs);
  reduceMotion(tester);
  await pumpScreen(
    tester,
    betweenTabletBars(
      tabletShell(selected: destination, page: page),
      keyboard: keyboard,
    ),
    mode: ShellMode.tablet,
    size: size,
    locale: locale,
    variant: variant,
    overrides: [
      ...inspectorOverrides(vpn, clock: clock ?? () => tabletClockEpoch),
      connectionInfoProvider(
        ConnectionSelection.none,
      ).overrideWithValue(info ?? tabletConnectionInfo),
      systemKillSwitchProvider.overrideWithValue(FakeSystemKillSwitch(false)),
      ...extraOverrides,
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          storedPreferences ??
              preferences(
                themeMode: variant.mode,
                lightPalette: LightPalette.neutral,
              ),
        ),
      ),
      ...overPage,
    ],
    // The system setting `reduceMotion(tester)` set above stands, so the
    // provider is left alone.
    reduceMotion: null,
    // The recording's dot repeats, so the page never settles.
    settle: false,
    // The tabs and sections are widget state, which a tap drives.
    tickersEnabled: true,
  );
  await pumpFrames(tester);
  await precacheVisibleImages(tester, settle: false);
  await pumpFrames(tester);
  return vpn;
}
