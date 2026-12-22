// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart' show HotspotBandChoice;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/hotspot_repository.dart';
import 'package:glitch/data/vpn/hotspot_service.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/features/hotspot/presentation/hotspot_screen.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import 'fake_hotspot_service.dart';
import 'fake_system_kill_switch.dart';
import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'pump_screen.dart';

const hotspotTestName = 'Glitch 7F3A';
const hotspotTestPassphrase = 'k7rm2xqp9vtd';

/// The devices K37 draws: two named, one the lease gave no name, and a blocked
/// one that is away.
const hotspotTestDevices = [
  HotspotDevice(
    mac: '5C:E8:83:4A:21:0F',
    name: 'LivingRoom-TV',
    ipv4: '192.168.137.12',
    blocked: false,
  ),
  HotspotDevice(
    mac: '78:C8:81:0A:3C:91',
    name: 'PS5-0A3C',
    ipv4: '192.168.137.47',
    blocked: false,
  ),
  HotspotDevice(
    mac: '3A:1F:9E:D2:44:07',
    ipv4: '192.168.137.88',
    blocked: false,
  ),
  HotspotDevice(mac: 'A4:6C:F1:9B:02:5E', name: 'Galaxy-S21', blocked: true),
];

const hotspotBothBands = HotspotAvailability(
  bands: [
    HotspotBandChoice.auto,
    HotspotBandChoice.ghz2_4,
    HotspotBandChoice.ghz5,
  ],
);

HotspotSnapshot hotspotSnapshot({
  HotspotStatus status = const HotspotStatus(HotspotPhase.on),
  List<HotspotDevice> devices = hotspotTestDevices,
  HotspotAvailability? availability = hotspotBothBands,
  bool canBlockMore = true,
}) => HotspotSnapshot(
  status: status,
  devices: devices,
  availability: availability,
  canBlockMore: canBlockMore,
);

HotspotSettings storedHotspotSettings({
  bool enabled = true,
  bool blockWhileVpnOff = true,
  HotspotBandChoice band = HotspotBandChoice.auto,
  String name = hotspotTestName,
  String passphrase = hotspotTestPassphrase,
}) => HotspotSettings(
  enabled: enabled,
  blockWhileVpnOff: blockWhileVpnOff,
  name: name,
  passphrase: passphrase,
  band: band,
  blockedDevices: const [],
);

/// What the hotspot's screen and its switch read besides the service, which
/// `pumpScreen` takes as `hotspot:`.
List<Override> hotspotOverrides({
  HotspotSettings? settings,
  bool tunnelUp = true,
}) => [
  hotspotSettingsProvider.overrideWith(
    (ref) => Stream.value(settings ?? storedHotspotSettings()),
  ),
  vpnServiceProvider.overrideWith(
    (ref) =>
        FakeVpnService(platform: RoutingPlatform.desktop)
          ..emit(tunnelUp ? VpnStatus.connected : VpnStatus.disconnected),
  ),
  reportedStatusProvider.overrideWithValue(
    VpnStatusUpdate(
      tunnelUp ? VpnStatus.connected : VpnStatus.disconnected,
      at: DateTime.utc(2026),
    ),
  ),
];

/// The hotspot's screen over a supported service in the state [snapshot] says.
///
/// `tickersEnabled: true` because the stored settings arrive through a stream
/// provider, which Riverpod rebuilds on a ticker; `settle: false` because a
/// drawer's autofocused field blinks its caret for as long as it is open, which
/// `pumpAndSettle` would wait on.
Future<FakeHotspotService> pumpHotspotScreen(
  WidgetTester tester, {
  ShellMode mode = ShellMode.desktopSimple,
  ThemeVariant variant = ThemeVariant.dark,
  HotspotSnapshot? snapshot,
  HotspotSettings? settings,
  bool tunnelUp = true,
}) async {
  final service = FakeHotspotService.supported(
    snapshot: snapshot ?? hotspotSnapshot(),
  );
  await pumpScreen(
    tester,
    framed(const HotspotScreen()),
    mode: mode,
    variant: variant,
    hotspot: service,
    overrides: hotspotOverrides(settings: settings, tunnelUp: tunnelUp),
    settle: false,
    tickersEnabled: true,
  );
  await pumpFrames(tester);
  return service;
}

/// Settings with its Connection tab open, over a service that is [supported]
/// or not and in the state [snapshot] says (off, with the switch off, unless
/// given). The flags are [pumpHotspotScreen]'s.
Future<FakeHotspotService> pumpHotspotConnection(
  WidgetTester tester, {
  required ShellMode mode,
  ThemeVariant variant = ThemeVariant.dark,
  HotspotSnapshot? snapshot,
  HotspotSettings? settings,
  bool supported = true,
}) async {
  final service = FakeHotspotService(
    isSupportedPlatform: supported,
    snapshot: snapshot ?? hotspotSnapshot(status: HotspotStatus.off),
  );
  final List<Override> overrides = [
    ...hotspotOverrides(
      settings: settings ?? storedHotspotSettings(enabled: false),
    ),
    systemKillSwitchProvider.overrideWithValue(FakeSystemKillSwitch(false)),
    subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
    preferencesProvider.overrideWith(
      (ref) => Stream.value(
        preferences(desktopAdvanced: mode == ShellMode.desktopAdvanced),
      ),
    ),
  ];
  await pumpScreen(
    tester,
    framed(const SettingsScreen()),
    mode: mode,
    variant: variant,
    hotspot: service,
    overrides: overrides,
    settle: false,
    tickersEnabled: true,
  );
  await pumpFrames(tester);
  if (supported) {
    await tester.tap(
      find.text(AppLocale.en.buildSync().settings.tab.connection),
    );
    await pumpFrames(tester);
  }
  return service;
}
