// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show HotspotBandChoice;
import '../../../data/live_session.dart';
import '../../../data/repositories/hotspot_repository.dart';
import '../../../data/vpn/hotspot_service.dart';
import '../../../data/vpn/windows_kill_switch.dart';

part 'hotspot_screen_state.g.dart';

/// How many devices Windows lets join the hotspot.
const hotspotDeviceLimit = 8;

/// What the state row says: running is told by the tunnel and by what the
/// devices get while it is down (K37).
enum HotspotLook {
  running,

  /// The tunnel is down and «Block connections without VPN» is on: the Wi-Fi
  /// is there and the internet is not.
  withoutInternet,

  /// The tunnel is down and the block is off: the devices go out directly.
  withoutVpn,
  starting,
  failed;

  /// The network is on the air, so Share Wi-Fi is there and devices are counted.
  bool get onAir => switch (this) {
    running || withoutInternet || withoutVpn => true,
    starting || failed => false,
  };
}

/// Everything the hotspot's screen draws, from the plugin's report, what the
/// user stored and the tunnel.
@immutable
class HotspotScreenState {
  const HotspotScreenState({
    required this.look,
    required this.reason,
    required this.name,
    required this.passphrase,
    required this.band,
    required this.bands,
    required this.blockWithoutVpn,
    required this.blockHeldByKillSwitch,
    required this.devices,
    required this.canBlockMore,
  });

  final HotspotLook look;

  /// Why a failed start failed, when the report names it.
  final HotspotReason? reason;
  final String name;
  final String passphrase;
  final HotspotBandChoice band;

  /// The bands the adapter offers, `auto` first.
  final List<HotspotBandChoice> bands;

  /// The user's stored block. [blockHeldByKillSwitch] draws the row on top of
  /// it and does not write it.
  final bool blockWithoutVpn;

  /// The kill switch is on, so the block row is held on and locked.
  final bool blockHeldByKillSwitch;
  final List<HotspotDevice> devices;
  final bool canBlockMore;

  /// Windows counts a blocked device that is still on the network, and a
  /// blocked device that is away holds no place.
  int get devicesOnNetwork =>
      devices.where((device) => !device.blocked || device.ipv4 != null).length;

  @override
  bool operator ==(Object other) =>
      other is HotspotScreenState &&
      other.look == look &&
      other.reason == reason &&
      other.name == name &&
      other.passphrase == passphrase &&
      other.band == band &&
      listEquals(other.bands, bands) &&
      other.blockWithoutVpn == blockWithoutVpn &&
      other.blockHeldByKillSwitch == blockHeldByKillSwitch &&
      listEquals(other.devices, devices) &&
      other.canBlockMore == canBlockMore;

  @override
  int get hashCode => Object.hash(
    look,
    reason,
    name,
    passphrase,
    band,
    Object.hashAll(bands),
    blockWithoutVpn,
    blockHeldByKillSwitch,
    Object.hashAll(devices),
    canBlockMore,
  );
}

HotspotScreenState hotspotScreenStateOf({
  required HotspotSnapshot snapshot,
  required HotspotSettings settings,
  required bool tunnelUp,
  required bool killSwitchOn,
}) {
  final blocks = settings.blockWhileVpnOff || killSwitchOn;
  final look = switch (snapshot.status.phase) {
    HotspotPhase.on =>
      tunnelUp
          ? HotspotLook.running
          : blocks
          ? HotspotLook.withoutInternet
          : HotspotLook.withoutVpn,
    // A switch that is on with the plugin still `off` is a hotspot about to
    // start: the screen reads it as starting.
    HotspotPhase.starting || HotspotPhase.off => HotspotLook.starting,
    HotspotPhase.failed => HotspotLook.failed,
  };
  return HotspotScreenState(
    look: look,
    reason: snapshot.status.reason,
    name: settings.name ?? '',
    passphrase: settings.passphrase ?? '',
    band: settings.band,
    bands: snapshot.availability?.bands ?? const [HotspotBandChoice.auto],
    blockWithoutVpn: settings.blockWhileVpnOff,
    blockHeldByKillSwitch: killSwitchOn,
    // A blocked device stands after the others, whatever order the plugin lists.
    devices: [
      for (final device in snapshot.devices)
        if (!device.blocked) device,
      for (final device in snapshot.devices)
        if (device.blocked) device,
    ],
    canBlockMore: snapshot.canBlockMore,
  );
}

/// Null until the stored settings have been read.
@riverpod
HotspotScreenState? hotspotScreenState(Ref ref) {
  final settings = ref.watch(hotspotSettingsProvider).value;
  if (settings == null) return null;
  return hotspotScreenStateOf(
    snapshot: ref.watch(reportedHotspotProvider),
    settings: settings,
    tunnelUp: ref.watch(connectionPhaseProvider) == ConnectionPhase.connected,
    killSwitchOn: ref.watch(windowsKillSwitchProvider).on,
  );
}
