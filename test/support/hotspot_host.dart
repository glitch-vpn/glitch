// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/tables.dart' show HotspotBandChoice;
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/repositories/hotspot_repository.dart';
import 'package:glitch_vpn/data/vpn/hotspot_service.dart';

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
  connectionPhaseProvider.overrideWithValue(
    tunnelUp ? ConnectionPhase.connected : ConnectionPhase.disconnected,
  ),
];
