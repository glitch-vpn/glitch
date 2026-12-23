// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:glitch_vpn_core/vpn_hotspot_channel.dart';

import '../../core/result.dart';
import '../db/tables.dart' show HotspotBandChoice;
import '../repositories/hotspot_repository.dart';
import '../repositories/repository_failure.dart';
import '../repositories/store_failure.dart';

enum HotspotPhase { off, starting, on, failed }

/// Why a hotspot did not start or stopped, for the screens to give words to.
/// A failure with no entry here (a start, a configure or a stop that Windows
/// refused, or one nothing names) is a [HotspotStatus] with no reason.
enum HotspotReason {
  noAdapter,
  cannotHost,
  noConnection,
  wifiOff,
  busy,
  bandUnavailable,
  sharingBroken,
  serviceUnavailable,
  needsAdmin,
}

enum HotspotUnavailableReason { noAdapter, hardware, noConnection }

/// Stops the hotspot Glitch started, whether or not the app still runs, and puts
/// the person's own Mobile hotspot settings back; one Glitch did not start is
/// left alone. The core is told nothing. False when the hotspot did not stop or
/// the settings could not be put back.
Future<bool> stopOwnHotspot([
  HotspotNative native = const MethodChannelHotspotNative(),
]) async {
  final status = await native.invoke('hotspotStatus');
  if (status == null) return false;
  if (status['ours'] != true) return true;
  final stopped = await native.invoke('hotspotStop');
  return stopped?['running'] == false && stopped?['reason'] == null;
}

class HotspotStatus {
  const HotspotStatus(this.phase, [this.reason]);

  final HotspotPhase phase;

  /// Set only on [HotspotPhase.failed], and not always then.
  final HotspotReason? reason;

  static const off = HotspotStatus(HotspotPhase.off);

  @override
  bool operator ==(Object other) =>
      other is HotspotStatus && other.phase == phase && other.reason == reason;

  @override
  int get hashCode => Object.hash(phase, reason);
}

/// One device on the hotspot, or a blocked one that is away: [name] and
/// [ipv4] are then what it last had, or null.
class HotspotDevice {
  const HotspotDevice({
    required this.mac,
    required this.blocked,
    this.name,
    this.ipv4,
  });

  /// Upper case, colon-separated.
  final String mac;
  final String? name;
  final String? ipv4;
  final bool blocked;

  @override
  bool operator ==(Object other) =>
      other is HotspotDevice &&
      other.mac == mac &&
      other.name == name &&
      other.ipv4 == ipv4 &&
      other.blocked == blocked;

  @override
  int get hashCode => Object.hash(mac, name, ipv4, blocked);
}

class HotspotAvailability {
  const HotspotAvailability({
    this.unavailableReason,
    this.bands = const [HotspotBandChoice.auto],
  });

  /// Set exactly when the system cannot host a hotspot.
  final HotspotUnavailableReason? unavailableReason;

  bool get supported => unavailableReason == null;

  /// The bands the adapter offers, [HotspotBandChoice.auto] first.
  final List<HotspotBandChoice> bands;

  @override
  bool operator ==(Object other) =>
      other is HotspotAvailability &&
      other.unavailableReason == unavailableReason &&
      listEquals(other.bands, bands);

  @override
  int get hashCode => Object.hash(unavailableReason, Object.hashAll(bands));
}

/// Everything a screen reads about the hotspot, replaced whole on a change.
class HotspotSnapshot {
  const HotspotSnapshot({
    required this.status,
    required this.devices,
    required this.availability,
    this.canBlockMore = true,
  });

  final HotspotStatus status;
  final List<HotspotDevice> devices;

  /// Null until the system has been asked.
  final HotspotAvailability? availability;

  /// Whether another device can be blocked: the core takes a fixed number.
  final bool canBlockMore;

  @override
  bool operator ==(Object other) =>
      other is HotspotSnapshot &&
      other.status == status &&
      other.availability == availability &&
      other.canBlockMore == canBlockMore &&
      listEquals(other.devices, devices);

  @override
  int get hashCode =>
      Object.hash(status, availability, canBlockMore, Object.hashAll(devices));

  static const idle = HotspotSnapshot(
    status: HotspotStatus.off,
    devices: [],
    availability: null,
  );
}

sealed class HotspotBlockFailure {
  const HotspotBlockFailure();
}

/// The core blocks at most [HotspotService.maxBlockedDevices] devices.
final class BlockLimitReached extends HotspotBlockFailure {
  const BlockLimitReached();
}

final class BlockNotStored extends HotspotBlockFailure {
  const BlockNotStored(this.failure);

  final RepositoryFailure failure;
}

/// The only code that touches the plugin's hotspot channel. It keeps the
/// channel in step with what the user stored, and answers with app-level types.
/// Where the platform has no hotspot every call does nothing and the snapshot
/// stays [HotspotSnapshot.idle].
class HotspotService {
  HotspotService({
    required HotspotRepository repository,
    required this.isSupportedPlatform,
    VpnHotspotChannel? channel,
  }) : _repository = repository,
       _channel = channel ?? VpnHotspotChannel.instance {
    if (!isSupportedPlatform) return;
    _channel.listenable.addListener(_publish);
    _channel.clients.addListener(_onClients);
    _channel.capability.addListener(_publish);
  }

  static const maxBlockedDevices = VpnHotspotChannel.maxBlockedClients;

  final HotspotRepository _repository;
  final VpnHotspotChannel _channel;
  final bool isSupportedPlatform;

  final _snapshot = ValueNotifier<HotspotSnapshot>(HotspotSnapshot.idle);

  List<BlockedDevice> _blocked = const [];
  bool _credentialsRefused = false;
  bool _disposed = false;

  /// Whether the switch is on, once [start], [setEnabled] or [coreUnavailable]
  /// has read it: a hotspot the plugin reports off while it is on has stopped,
  /// which is a failure to start again, not a start still to come.
  bool _switchOn = false;

  /// False until the switch has been read, when «off» means a start not yet
  /// made.
  bool _switchRead = false;
  bool _applying = false;
  bool _coreUnavailable = false;

  ValueListenable<HotspotSnapshot> get snapshot => _snapshot;

  /// The limits `VpnHotspotChannel.isValidSsid` and `isValidPassphrase` hold,
  /// which the plugin states only inside its checks; a test holds these to them.
  static const nameMaxBytes = 32;
  static const passphraseMinLength = 8;
  static const passphraseMaxLength = 63;

  static bool isValidName(String name) => VpnHotspotChannel.isValidSsid(name);

  /// Whether every character is one the adapter takes in a password: printable
  /// ASCII.
  static bool hasPassphraseCharacters(String passphrase) =>
      RegExp(r'^[ -~]*$').hasMatch(passphrase);

  static bool isValidPassphrase(String passphrase) =>
      VpnHotspotChannel.isValidPassphrase(passphrase);

  /// At app start: adopts a hotspot a previous run left, then starts one when
  /// the switch is on, or stops an adopted one when it is off.
  Future<Result<void, RepositoryFailure>> start() => _run(() async {
    await _channel.refreshCapability();
    await _channel.reconcile();
    final settings = await _repository.read();
    _blocked = settings.blockedDevices;
    _coreUnavailable = false;
    _switchOn = settings.enabled;
    _switchRead = true;
    _publish();
    if (settings.enabled) {
      await _apply(settings);
    } else {
      await _stopIfOurs();
    }
  });

  /// The core did not load, so no hotspot can be started: with the switch on the
  /// snapshot reads failed, with the service unavailable.
  Future<Result<void, RepositoryFailure>> coreUnavailable() => _run(() async {
    final settings = await _repository.read();
    _switchOn = settings.enabled;
    _switchRead = true;
    _coreUnavailable = true;
    _publish();
  });

  /// Stops the hotspot and puts the user's own Mobile hotspot settings back,
  /// for the app quitting. The switch stays as it was, so the next start
  /// brings the hotspot back. A hotspot that is not ours is left running.
  Future<void> stopForQuit() => _run(_stopIfOurs);

  Future<Result<void, RepositoryFailure>> setEnabled(bool enabled) async {
    final stored = await _repository.setEnabled(enabled);
    if (stored is Err || !isSupportedPlatform) return stored;
    _switchOn = enabled;
    _switchRead = true;
    return _run(() async {
      if (enabled) {
        final settings = await _repository.read();
        _blocked = settings.blockedDevices;
        await _apply(settings);
      } else {
        await _stopIfOurs();
      }
    });
  }

  Future<Result<void, RepositoryFailure>> retry() => _run(() async {
    _coreUnavailable = false;
    final settings = await _repository.read();
    _blocked = settings.blockedDevices;
    await _apply(settings);
  });

  /// Throws [ArgumentError] on a name or a passphrase the adapter cannot take:
  /// the screen holds Save until both are valid. A running hotspot restarts
  /// with the new network.
  Future<Result<void, RepositoryFailure>> saveNetwork({
    required String name,
    required String passphrase,
    required HotspotBandChoice band,
  }) async {
    if (!isValidName(name)) throw ArgumentError.value(name, 'name');
    if (!isValidPassphrase(passphrase)) {
      throw ArgumentError.value('(hidden)', 'passphrase');
    }
    final stored = await _repository.setNetwork(
      name: name,
      passphrase: passphrase,
      band: band,
    );
    if (stored is Err || !isSupportedPlatform) return stored;
    return _run(() async {
      _credentialsRefused = false;
      await _channel.configure(
        ssid: name,
        passphrase: passphrase,
        band: _bandOf(band),
      );
    });
  }

  Future<Result<void, RepositoryFailure>> setBlockWhileVpnOff(
    bool block,
  ) async {
    final stored = await _repository.setBlockWhileVpnOff(block);
    if (stored is Ok && isSupportedPlatform) {
      _channel.setBlockWhileTunnelDown(block);
    }
    return stored;
  }

  /// Blocks the device and keeps it blocked across launches: it is blocked on
  /// the channel and in the store, or in neither. One past [maxBlockedDevices] is refused.
  Future<Result<void, HotspotBlockFailure>> block(String mac) async {
    final normalized = HotspotClient.normalizeMac(mac);
    if (normalized == null || !isSupportedPlatform) return const Ok(null);
    final HotspotSettings settings;
    try {
      settings = await _repository.read();
    } on StoreFailure catch (failure) {
      return Err(BlockNotStored(StoreUnavailable(failure)));
    }
    final already = settings.blockedDevices.any((d) => d.mac == normalized);
    if (!already && settings.blockedDevices.length >= maxBlockedDevices) {
      return const Err(BlockLimitReached());
    }
    final name = _listedName(normalized);
    final stored = await _repository.block(normalized, lastName: name);
    if (stored case Err(:final failure)) return Err(BlockNotStored(failure));
    _blocked = [
      for (final device in settings.blockedDevices)
        if (device.mac != normalized) device,
      BlockedDevice(mac: normalized, lastName: name),
    ];
    _channel.blockClient(normalized);
    _publish();
    return const Ok(null);
  }

  Future<Result<void, RepositoryFailure>> unblock(String mac) async {
    final normalized = HotspotClient.normalizeMac(mac);
    if (normalized == null || !isSupportedPlatform) return const Ok(null);
    final stored = await _repository.unblock(normalized);
    if (stored is Ok) {
      _blocked = [
        for (final device in _blocked)
          if (device.mac != normalized) device,
      ];
      _channel.unblockClient(normalized);
      _publish();
    }
    return stored;
  }

  /// Reads the devices now rather than at the channel's next poll.
  Future<void> refreshDevices() => _run(_channel.refreshClients);

  Future<void> refreshCapability() => _run(_channel.refreshCapability);

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (isSupportedPlatform) {
      _channel.listenable.removeListener(_publish);
      _channel.clients.removeListener(_onClients);
      _channel.capability.removeListener(_publish);
    }
    _snapshot.dispose();
  }

  /// Stops the channel's hotspot only when it is ours: its state leaves `off`
  /// only through our own start or through `reconcile()` adopting ours, and
  /// the plugin's stop ends whatever hotspot runs.
  Future<void> _stopIfOurs() async {
    if (_channel.value.state != HotspotState.off) await _channel.stop();
  }

  /// Hands the channel what is stored and starts it. A name or a passphrase
  /// that was never minted is minted first.
  Future<void> _apply(HotspotSettings stored) async {
    _applying = true;
    _publish();
    try {
      await _applyStored(stored);
    } finally {
      _applying = false;
      _publish();
    }
  }

  Future<void> _applyStored(HotspotSettings stored) async {
    var settings = stored;
    if (settings.name == null || settings.passphrase == null) {
      await _repository.setEnabled(true);
      settings = await _repository.read();
    }
    _channel.setBlockWhileTunnelDown(settings.blockWhileVpnOff);
    for (final device in settings.blockedDevices) {
      _channel.blockClient(device.mac);
    }
    try {
      await _channel.configure(
        ssid: settings.name!,
        passphrase: settings.passphrase!,
        band: _bandOf(settings.band),
      );
    } on ArgumentError {
      _credentialsRefused = true;
      _publish();
      return;
    }
    _credentialsRefused = false;
    await _channel.start();
  }

  /// A call into the channel may fail at the platform; the next poll or the
  /// user's retry reads again, and nothing about the failure is shown beyond
  /// what the channel reports. A store that cannot be read is the caller's
  /// failure to show.
  Future<Result<void, RepositoryFailure>> _run(
    Future<void> Function() call,
  ) async {
    if (!isSupportedPlatform) return const Ok(null);
    try {
      await call();
    } on PlatformException catch (error) {
      debugPrint('hotspot call failed: PlatformException(${error.code})');
    } on StoreFailure catch (failure) {
      return Err(StoreUnavailable(failure));
    }
    return const Ok(null);
  }

  String? _listedName(String mac) {
    for (final client in _channel.clients.value) {
      if (client.mac == mac) return client.name;
    }
    return null;
  }

  /// A blocked device that tells the router a new name keeps it in the store,
  /// so the list can still name it once it has gone.
  void _onClients() {
    for (final client in _channel.clients.value) {
      final name = client.name;
      if (!client.blocked || name == null) continue;
      final known = _blocked.where((device) => device.mac == client.mac);
      if (known.isEmpty || known.first.lastName == name) continue;
      _blocked = [
        for (final device in _blocked)
          if (device.mac == client.mac)
            BlockedDevice(mac: device.mac, lastName: name)
          else
            device,
      ];
      unawaited(_repository.rememberName(client.mac, name));
    }
    _publish();
  }

  void _publish() {
    if (_disposed) return;
    final capability = _channel.capability.value;
    final update = _channel.value;
    final next = HotspotSnapshot(
      status:
          _credentialsRefused
              ? const HotspotStatus(HotspotPhase.failed)
              : _statusOf(update, capability),
      devices: _devices(),
      canBlockMore: _blocked.length < maxBlockedDevices,
      availability: capability == null ? null : _availabilityOf(capability),
    );
    if (next != _snapshot.value) _snapshot.value = next;
  }

  List<HotspotDevice> _devices() {
    final listed = _channel.clients.value;
    final listedMacs = {for (final client in listed) client.mac};
    final names = {for (final device in _blocked) device.mac: device.lastName};
    return [
      for (final client in listed)
        HotspotDevice(
          mac: client.mac,
          name: client.name ?? names[client.mac],
          ipv4: client.ipv4,
          blocked: client.blocked,
        ),
      for (final device in _blocked)
        if (!listedMacs.contains(device.mac))
          HotspotDevice(mac: device.mac, name: device.lastName, blocked: true),
    ];
  }

  HotspotStatus _statusOf(
    HotspotUpdate update,
    HotspotCapability? capability,
  ) => switch (update.state) {
    HotspotState.off => _offStatus(),
    HotspotState.starting => const HotspotStatus(HotspotPhase.starting),
    HotspotState.on => const HotspotStatus(HotspotPhase.on),
    HotspotState.failed => HotspotStatus(
      HotspotPhase.failed,
      _reasonOf(update.failure?.reason, capability),
    ),
  };

  /// The plugin reports `off` before a start, after a stop and when Windows
  /// turned the hotspot off. With the switch on only the first is not a failure.
  HotspotStatus _offStatus() {
    if (!_switchOn || !_switchRead) return HotspotStatus.off;
    if (_applying) return const HotspotStatus(HotspotPhase.starting);
    return HotspotStatus(
      HotspotPhase.failed,
      _coreUnavailable ? HotspotReason.serviceUnavailable : null,
    );
  }

  static HotspotReason? _reasonOf(
    HotspotFailureReason? reason,
    HotspotCapability? capability,
  ) => switch (reason) {
    HotspotFailureReason.unsupported => switch (_unavailableOf(capability)) {
      HotspotUnavailableReason.noAdapter => HotspotReason.noAdapter,
      HotspotUnavailableReason.noConnection => HotspotReason.noConnection,
      _ => HotspotReason.cannotHost,
    },
    HotspotFailureReason.noConnection => HotspotReason.noConnection,
    HotspotFailureReason.wifiOff => HotspotReason.wifiOff,
    HotspotFailureReason.operationInProgress => HotspotReason.busy,
    HotspotFailureReason.bandUnsupported => HotspotReason.bandUnavailable,
    HotspotFailureReason.sharingFailed ||
    HotspotFailureReason.sharingRepairFailed => HotspotReason.sharingBroken,
    HotspotFailureReason.coreUnreachable => HotspotReason.serviceUnavailable,
    HotspotFailureReason.sharingNeedsElevation => HotspotReason.needsAdmin,
    HotspotFailureReason.startFailed ||
    HotspotFailureReason.configureFailed ||
    HotspotFailureReason.invalidCredentials ||
    HotspotFailureReason.stopFailed ||
    HotspotFailureReason.unknown ||
    null => null,
  };

  static HotspotUnavailableReason? _unavailableOf(
    HotspotCapability? capability,
  ) {
    if (capability == null || capability.supported) return null;
    return switch (capability.unsupportedReason) {
      HotspotUnsupportedReason.noAdapter => HotspotUnavailableReason.noAdapter,
      HotspotUnsupportedReason.noConnection =>
        HotspotUnavailableReason.noConnection,
      _ => HotspotUnavailableReason.hardware,
    };
  }

  static HotspotAvailability _availabilityOf(HotspotCapability capability) =>
      HotspotAvailability(
        unavailableReason: _unavailableOf(capability),
        bands: [
          HotspotBandChoice.auto,
          for (final band in capability.bands)
            if (band != HotspotBand.auto) _choiceOf(band),
        ],
      );

  static HotspotBandChoice _choiceOf(HotspotBand band) => switch (band) {
    HotspotBand.auto => HotspotBandChoice.auto,
    HotspotBand.ghz2_4 => HotspotBandChoice.ghz2_4,
    HotspotBand.ghz5 => HotspotBandChoice.ghz5,
  };

  static HotspotBand _bandOf(HotspotBandChoice choice) => switch (choice) {
    HotspotBandChoice.auto => HotspotBand.auto,
    HotspotBandChoice.ghz2_4 => HotspotBand.ghz2_4,
    HotspotBandChoice.ghz5 => HotspotBand.ghz5,
  };
}
