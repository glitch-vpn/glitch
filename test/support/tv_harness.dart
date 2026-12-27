// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/tv_more_below.dart';
import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/tv_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/tv_running_text.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/device_network.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_status.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/tv/tv_home.dart';

import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'focused_menu_item.dart';
import 'home_harness.dart';
import 'no_servers_store.dart';
import 'pump_screen.dart';
import 'seed_servers.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';

/// The moment K33's sample is drawn at, so a deadline reads the same on every
/// run.
final tvMoment = DateTime(2026, 7, 20, 13, 4);

SavedServer _server(
  int id,
  String name,
  String country,
  int providerId,
  int ping, {
  String transport = 'xhttp',
  bool favourite = false,
}) => savedServer(
  id,
  name,
  countryCode: country,
  providerId: providerId,
  favourite: favourite,
).copyWith(
  rawLink: xrayCarriedLink('vless', name),
  lastPingMs: Value(ping),
  transport: Value(transport),
);

/// Example VPN: Amsterdam 1 to 3 and Rotterdam in the Netherlands, Frankfurt and
/// Berlin in Germany, Helsinki in Finland, by best ping inside a country. [long]
/// adds three more countries of three servers, so that a list scrolled to
/// Germany has more under it than a screen holds.
List<SavedServer> exampleServers({bool long = false}) => [
  _server(11, 'Amsterdam 1', 'nl', 2, 87),
  _server(12, 'Amsterdam 2', 'nl', 2, 94, favourite: true),
  _server(13, 'Amsterdam 3', 'nl', 2, 112),
  _server(14, 'Rotterdam 1', 'nl', 2, 131),
  _server(15, 'Frankfurt 1', 'de', 2, 112, favourite: true),
  _server(16, 'Frankfurt 2', 'de', 2, 130),
  _server(17, 'Berlin 1', 'de', 2, 341),
  _server(18, 'Helsinki 1', 'fi', 2, 220),
  _server(19, 'Helsinki 2', 'fi', 2, 245),
  if (long)
    for (final (index, (code, city))
        in [('pl', 'Warsaw'), ('se', 'Stockholm'), ('fr', 'Paris')].indexed)
      for (var n = 1; n <= 3; n++)
        _server(40 + index * 3 + n, '$city $n', code, 2, 260 + index * 20 + n),
];

ConfigProvider _provider(int id, String name, DateTime lastUsed) =>
    subscriptionProvider(id, name, lastUsedAt: lastUsed);

/// The shelf K33 draws: Example VPN, the one the choice is in, then SecureNet,
/// a provider with nothing in it, and the user's own servers. [many] is the
/// ten of TV34 and TV35.
List<ProviderWithServers> homeGroups({
  bool many = false,
  bool long = false,
}) => [
  ProviderWithServers(
    provider: _provider(2, 'Example VPN', DateTime(2026, 7, 19)),
    servers: exampleServers(long: long),
  ),
  ProviderWithServers(
    provider: _provider(3, 'SecureNet VPN', DateTime(2026, 7, 18)),
    servers: const [],
  ),
  ProviderWithServers(
    provider: manualProvider.copyWith(lastUsedAt: Value(DateTime(2026, 7, 17))),
    servers: [
      savedServer(31, 'Home router', providerId: 1),
      savedServer(32, 'Office', providerId: 1),
    ],
  ),
  if (many) ...[
    for (final (index, name)
        in [
          'Mug VPN',
          'StreamGuard VPN',
          'SpeedyVPN',
          'NotAVPN',
          'Northern Lights Secure Network',
        ].indexed)
      ProviderWithServers(
        provider: _provider(
          4 + index,
          name,
          DateTime(2026, 7, 16).subtract(Duration(days: index)),
        ),
        servers: [
          for (var n = 1; n <= 3; n++)
            _server(
              100 + index * 10 + n,
              '$name $n',
              n == 1 ? 'fi' : 'gb',
              4 + index,
              150 + n * 10,
            ),
        ],
      ),
  ],
];

/// [groups] with links that parse, so a pool over them holds their servers:
/// the harness names a link's host after the server, spaces and all.
List<ProviderWithServers> parseableGroups(List<ProviderWithServers> groups) => [
  for (final group in groups)
    ProviderWithServers(
      provider: group.provider,
      servers: [
        for (final server in group.servers)
          server.copyWith(
            rawLink: xrayCarriedLink('vless', 'node-${server.id}'),
          ),
      ],
    ),
];

Map<int, SubscriptionWithProvider> homeSubscriptions({bool many = false}) => {
  2: meteredSubscription(
    2,
    'Example VPN',
    12,
    expiresAt: DateTime(2026, 8, 1),
    lastSuccessAt: DateTime(2026, 7, 20, 13, 4),
  ),
  3: subscriptionWithProvider(
    providerId: 3,
    providerName: 'SecureNet VPN',
    noServers: const NoServers(NoServersReason.empty),
    expiresAt: DateTime(2026, 9, 14),
    lastSuccessAt: DateTime(2026, 7, 20, 9, 12),
  ),
  if (many)
    for (var index = 0; index < 5; index++)
      4 + index: meteredSubscription(
        4 + index,
        'Provider',
        index + 2,
        expiresAt: DateTime(2026, 9, 14),
        lastSuccessAt: DateTime(2026, 7, 20, 9, 12),
      ),
};

/// Pumps the television's Home at 960×540 over [groups]. [connected] brings
/// the tunnel up on [liveServerId]'s node; the choice in force is [selection]
/// (Example VPN's Auto when left out). [reduceMotion] stills the look
/// Connect wears, and [phase] holds the connection in a state the fake
/// service has no status for. The tablet's Home is the same page at touch
/// density: it passes its own [root], [mode] and [size].
Future<FakeVpnService> pumpHomeOver(
  WidgetTester tester, {
  List<ProviderWithServers>? groups,
  Stream<List<ProviderWithServers>>? groupsStream,
  Map<int, SubscriptionWithProvider>? subscriptions,
  NoServersStore? noServersStore,
  ServerSelection? selection = const SelectedBalancer(ProviderGroupKey(2)),
  ThemeVariant variant = ThemeVariant.dark,
  AppLocale locale = AppLocale.en,
  bool connected = false,

  /// The connected tunnel's link reads down.
  bool linkLost = false,
  bool reduceMotion = false,
  ConnectionPhase? phase,
  int? liveServerId,
  FakeVpnService? vpn,
  AppDatabase? db,
  Stream<List<NoticeItem>>? noticesStream,
  List<Override> extraOverrides = const [],
  Widget? root,
  ShellMode mode = ShellMode.television,
  Size? size,
  double scale = 1,
  AppPreferences? preferences,
  Override? geoFileWaits,
  DeviceNetwork network = const UnknownDeviceNetwork(),

  /// The app's clock, [tvMoment] when left out.
  DateTime Function()? clock,
}) async {
  final service = vpn ?? FakeVpnService();
  final shown = groups ?? homeGroups();
  final live =
      liveServerId == null
          ? null
          : [
            for (final group in shown)
              for (final server in group.servers)
                if (server.id == liveServerId)
                  LiveSavedServer(provider: group.provider, server: server),
          ].firstOrNull;

  await pumpHome(
    tester,
    root: root ?? tvShell(),
    mode: mode,
    size: size,
    scale: scale,
    variant: variant,
    locale: locale,
    reduceMotion: reduceMotion,
    overrides: [
      if (phase != null) connectionPhaseProvider.overrideWithValue(phase),
      ...homeOverrides(
        db: db ?? inMemoryStore(),
        vpn: service,
        groups: shown,
        network: network,
        groupsStream: groupsStream,
        subscriptions: subscriptions ?? homeSubscriptions(),
        noServersStore: noServersStore,
        noticesStream: noticesStream,
        preferences: preferences,
        geoFileWaits: geoFileWaits,
      ),
      statusBarMomentProvider.overrideWithValue(tvMoment),
      clockProvider.overrideWithValue(clock ?? () => tvMoment),
      if (selection != null)
        homeControllerProvider.overrideWith(
          () => SelectedHomeController(selection),
        ),
      if (live != null) liveConnectionProvider.overrideWithValue(live),
      ...extraOverrides,
    ],
  );
  if (connected) {
    service.emit(VpnStatus.connected);
    await pumpFrames(tester);
    service.emitStats(
      VpnStats.now(4404019, 439398, 1438000, linkUp: linkLost ? true : null),
    );
    await pumpFrames(tester);
    if (linkLost) {
      service.emitStats(VpnStats.now(4404019, 439398, 1439000, linkUp: false));
      await pumpFrames(tester);
    }
  }
  return service;
}

/// The television's shell on [selected], with its Home held still at one seed's
/// frame. [onSelected] answers a choice from the navigation.
Widget tvShell({
  ShellDestination selected = ShellDestination.home,
  ValueChanged<ShellDestination>? onSelected,
  Widget body = const SizedBox.shrink(),
  Widget? lead,
  bool unreadNotifications = false,
}) {
  final destinations = ShellDestination.of(ShellMode.television);
  void select(ShellDestination destination) => onSelected?.call(destination);

  return TvShell(
    destinations: destinations,
    selected: selected,
    onSelected: select,
    unreadNotifications: unreadNotifications,
    home: TvHome(
      destinations: destinations,
      selected: selected,
      onSelected: select,
      onAddConfig: () {},
      animate: false,
      unreadNotifications: unreadNotifications,
    ),
    lead: lead,
    body: body,
  );
}

/// Runs [body] as the stick runs the app, on Android, so the text and the
/// scroll behaviour are Android's. The binding checks the override before a
/// teardown runs, so the override is cleared here and not by one.
Future<void> underAndroid(Future<void> Function() body) =>
    underPlatform(TargetPlatform.android, body);

Future<void> underPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// The remote's Back, and the frames its route change takes.
Future<void> pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await pumpFrames(tester, frames: 3);
}

/// Scrolls the screen's list to its start, where its first row has no room
/// above it.
Future<void> scrollListToStart(WidgetTester tester) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable).last)
      .position
      .jumpTo(0);
  await pumpFrames(tester, frames: 3);
}

/// How far below the top of the screen a row of Home's list stands whole: clear
/// of the country head that holds there.
final headInset = TvLayout.countryHead * 1.25;

/// The debug label of the way back every television screen holds: the one
/// `tv_screen.dart` and `tv_link_screen.dart` give their node.
const tvScreenBackLabel = 'tv screen back';

/// Where the D-pad stands, by the label the hub gave the node.
String? focusedSpot() => FocusManager.instance.primaryFocus?.debugLabel;

/// Sends [keys] one after another, a few frames between.
Future<void> pressKeys(
  WidgetTester tester,
  List<LogicalKeyboardKey> keys,
) async {
  for (final key in keys) {
    await tester.sendKeyEvent(key);
    await pumpFrames(tester, frames: 2);
  }
}

/// Walks the D-pad down until it stands on the element named [spot].
Future<void> downTo(WidgetTester tester, String spot) async {
  for (var step = 0; step < 80 && focusedSpot() != spot; step++) {
    await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
  }
  expect(focusedSpot(), spot);
}

/// Lets the shelf's 300 ms settle and the list's scroll land.
Future<void> settleTv(WidgetTester tester) => pumpFrames(tester, frames: 10);

/// Sends [keys] [gap] apart, the way a thumb on a remote does, with the shelf's
/// 300 ms never allowed to pass.
Future<void> pressKeysQuickly(
  WidgetTester tester,
  List<LogicalKeyboardKey> keys, {
  Duration gap = const Duration(milliseconds: 100),
}) async {
  for (final key in keys) {
    await tester.sendKeyEvent(key);
    await tester.pump(gap);
  }
}

/// Expects the focused element to stand wholly in what its scroll view shows,
/// below the [topInset] a pinned head takes.
void expectFocusOnScreen({double topInset = 0}) {
  final node = FocusManager.instance.primaryFocus!;
  final box = node.context!.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero) & box.size;
  final scrollable = Scrollable.of(node.context!);
  final viewportBox = scrollable.context.findRenderObject()! as RenderBox;
  final viewport = viewportBox.localToGlobal(Offset.zero) & viewportBox.size;
  final room = TvLayout.focusRoom * 1.25;
  final reason = '${node.debugLabel} at $rect in $viewport';

  expect(
    rect.top,
    greaterThanOrEqualTo(viewport.top + room + topInset - 1),
    reason: reason,
  );
  expect(
    rect.bottom,
    lessThanOrEqualTo(viewport.bottom - room + 1),
    reason: reason,
  );
}

/// A Example VPN server with a distinct ping, so the order by ping is the id's.
SavedServer pingedServer(int id, String country, {bool favourite = false}) =>
    _server(id, 'Node $id', country, 2, 40 + id, favourite: favourite);

/// Example VPN with [count] servers, [perCountry] to each of [countries].
List<ProviderWithServers> glitchWithServers(
  int count, {
  required int perCountry,
  required List<String> countries,
}) => [
  ProviderWithServers(
    provider: homeGroups().first.provider,
    servers: [
      for (var id = 1; id <= count; id++)
        pingedServer(id, countries[(id - 1) ~/ perCountry]),
    ],
  ),
];

/// The user's own provider holding only [servers].
ProviderWithServers manualGroupOf(List<SavedServer> servers) =>
    ProviderWithServers(provider: homeGroups().last.provider, servers: servers);

/// Puts the D-pad on [destination]'s item of the navigation.
Future<void> focusPillItem(
  WidgetTester tester,
  ShellDestination destination,
) async {
  FocusManager.instance.rootScope.descendants
      .firstWhere((node) => node.debugLabel == 'pill $destination')
      .requestFocus();
  await pumpFrames(tester, frames: 2);
}

/// Types [text] on the system keyboard of the field that holds it, replacing
/// what it holds.
Future<void> typeOnKeyboard(WidgetTester tester, String text) async {
  tester.testTextInput.enterText(text);
  await pumpFrames(tester, frames: 2);
}

/// K32's five servers of the user's own, with their pings and no country, so
/// the list stays flat; [longName] stands in for «Office», the name longer
/// than its row.
ProviderWithServers ownServersGroup({String? longName}) {
  final named = [
    ('Home router', 61),
    (longName ?? 'Office', 84),
    ('Helsinki VPS', 132),
    ('Old VPS', 240),
    ('Proxy at work', 310),
  ];
  return manualGroupOf([
    for (final (index, (name, ping)) in named.indexed)
      savedServer(31 + index, name).copyWith(lastPingMs: Value(ping)),
  ]);
}

/// The distance a running name has moved, in pixels.
double runShift(WidgetTester tester) =>
    -tester
        .widget<Transform>(
          find.descendant(
            of: find.byType(TvRunningText),
            matching: find.byType(Transform),
          ),
        )
        .transform
        .getTranslation()
        .x;

/// Pumps a run that has begun to the middle of its slide, K32's
/// `round(over / 2)`, in frames of 50 ms.
Future<void> pumpToRunMiddle(
  WidgetTester tester,
  String name, {
  Finder? within,
}) async {
  final text = find.text(name);
  final label =
      within == null ? text : find.descendant(of: within, matching: text);
  final box = find.ancestor(of: label, matching: find.byType(ClipRect));
  final overflow =
      tester.getSize(label).width - tester.getSize(box.first).width;
  for (var frame = 0; frame < 400 && runShift(tester) < overflow / 2; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<List<ProviderWithServers>> ownServerGroups(
  AppDatabase store, {
  bool withGlitch = true,
}) async {
  final own = await store.select(store.servers).get();

  return [
    if (withGlitch) homeGroups().first,
    ProviderWithServers(provider: manualProvider, servers: own),
  ];
}

class TvOwnServers {
  TvOwnServers(this.store, this.groups);

  final AppDatabase store;
  final StreamController<List<ProviderWithServers>> groups;

  Future<void> reload({bool withGlitch = true}) async =>
      groups.add(await ownServerGroups(store, withGlitch: withGlitch));
}

/// Five own servers with Office third: low enough that the menu under its row
/// would cross the safe area's foot, so TV51 draws it above.
const tvOwnServersOfficeThird = <(String, String?)>[
  ('Home router', null),
  ('Helsinki VPS', null),
  ('Office', null),
  ('Old VPS', null),
  ('Proxy at work', null),
];

Future<TvOwnServers> pumpTvOwnServers(
  WidgetTester tester, {
  List<(String, String?)> servers = const [
    ('Home router', null),
    ('Office', null),
    ('Cabin', null),
  ],
  bool withGlitch = true,
  ThemeVariant variant = ThemeVariant.dark,
  List<Override> overrides = const [],
}) async {
  final store = inMemoryStore();
  await seedServers(store, 1, servers);
  final groups = StreamController<List<ProviderWithServers>>();
  addTearDown(groups.close);
  groups.add(await ownServerGroups(store, withGlitch: withGlitch));
  await pumpHomeOver(
    tester,
    groupsStream: groups.stream,
    selection: null,
    variant: variant,
    db: store,
    extraOverrides: overrides,
  );
  return TvOwnServers(store, groups);
}

final ownTileSpot = TvSpot(TvZone.tile, const ProviderGroupKey(1)).toString();

String ownRowSpot(int id) => TvSpot(TvZone.server, id).toString();

/// The D-pad on the user's own tile, then down onto [id]'s row.
Future<void> focusOwnRow(WidgetTester tester, int id) async {
  await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
  for (var step = 0; step < 6 && focusedSpot() != ownTileSpot; step++) {
    await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
  }
  expect(focusedSpot(), ownTileSpot);
  await settleTv(tester);
  await downTo(tester, ownRowSpot(id));
}

/// OK held past the long-press timeout, as Android sends it: a repeat from the
/// timeout on, then one every 50 ms while the key stays down.
Future<void> holdOk(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 1));
  for (var repeat = 0; repeat < 12; repeat++) {
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> releaseOk(WidgetTester tester) async {
  await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
  await pumpFrames(tester, frames: 3);
}

HomeState homeStateOf(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(CountryServerList)),
).read(homeControllerProvider);

Future<void> chooseInMenu(WidgetTester tester, String label) async {
  for (var step = 0; step < 4 && menuItemInFocus() != label; step++) {
    await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
  }
  expect(menuItemInFocus(), label);
  await pressKeys(tester, [LogicalKeyboardKey.select]);
}

/// Whether the fade a list goes on under is showing: the list is short of its
/// end.
bool moreBelowShown(WidgetTester tester) => tester
    .widgetList<AnimatedOpacity>(
      find.descendant(
        of: find.byType(TvMoreBelow),
        matching: find.byType(AnimatedOpacity),
      ),
    )
    .any((opacity) => opacity.opacity > 0);

/// The element holding the D-pad ends above the fade a list goes on under;
/// a fade that has gone says the list is at its end.
void expectFocusAboveFade(WidgetTester tester) {
  if (!moreBelowShown(tester)) {
    for (final fade in tester.widgetList<TvMoreBelow>(
      find.byType(TvMoreBelow),
    )) {
      expect(
        fade.scroll?.position.extentAfter,
        lessThanOrEqualTo(0.5),
        reason: 'a fade is hidden short of its list end',
      );
    }
    return;
  }
  final fadeRect = tester.getRect(
    find
        .descendant(
          of: find.byType(TvMoreBelow),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  expect(
    FocusManager.instance.primaryFocus!.rect.bottom,
    lessThanOrEqualTo(fadeRect.top + 0.5),
  );
}
