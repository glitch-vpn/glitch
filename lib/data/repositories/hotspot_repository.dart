// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../../core/client_name.dart';
import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'repository_failure.dart';
import 'store_failure.dart';

/// A device the user blocked: [mac] is upper case and colon-separated, and
/// [lastName] is what it last called itself.
class BlockedDevice {
  const BlockedDevice({required this.mac, this.lastName});

  final String mac;
  final String? lastName;

  @override
  bool operator ==(Object other) =>
      other is BlockedDevice && other.mac == mac && other.lastName == lastName;

  @override
  int get hashCode => Object.hash(mac, lastName);
}

/// What the user set for the Windows hotspot. [name] and [passphrase] are null
/// until the first switch-on mints them.
class HotspotSettings {
  const HotspotSettings({
    required this.enabled,
    required this.blockWhileVpnOff,
    required this.name,
    required this.passphrase,
    required this.band,
    required this.blockedDevices,
  });

  final bool enabled;
  final bool blockWhileVpnOff;
  final String? name;
  final String? passphrase;
  final HotspotBandChoice band;
  final List<BlockedDevice> blockedDevices;

  @override
  bool operator ==(Object other) =>
      other is HotspotSettings &&
      other.enabled == enabled &&
      other.blockWhileVpnOff == blockWhileVpnOff &&
      other.name == name &&
      other.passphrase == passphrase &&
      other.band == band &&
      listEquals(other.blockedDevices, blockedDevices);

  @override
  int get hashCode => Object.hash(
    enabled,
    blockWhileVpnOff,
    name,
    passphrase,
    band,
    Object.hashAll(blockedDevices),
  );
}

class HotspotRepository {
  HotspotRepository(this._db);

  final AppDatabase _db;

  // `SELECT 1` only names the tables whose change re-reads.
  Stream<HotspotSettings> watch() =>
      _db
          .customSelect(
            'SELECT 1',
            readsFrom: {_db.appSettings, _db.hotspotBlockedDevices},
          )
          .watch()
          .asyncMap((_) => _read())
          .distinct()
          .reportingReadFailures();

  Future<HotspotSettings> read() => guardedRead(_read);

  /// Turning it on mints the name and the passphrase the first time, so the
  /// screen has them to show; later switch-ons keep what the user has.
  Future<Result<void, RepositoryFailure>> setEnabled(bool enabled) =>
      guardedWrite(() async {
        await _db.transaction(() async {
          final row = await _settingsRow();
          await _write(
            AppSettingsCompanion(
              hotspotEnabled: Value(enabled),
              hotspotName:
                  enabled && row.hotspotName == null
                      ? Value(mintHotspotName())
                      : const Value.absent(),
              hotspotPassphrase:
                  enabled && row.hotspotPassphrase == null
                      ? Value(mintHotspotPassphrase())
                      : const Value.absent(),
            ),
          );
        });
        return const Ok(null);
      });

  Future<Result<void, RepositoryFailure>> setBlockWhileVpnOff(bool block) =>
      guardedWrite(() async {
        await _write(
          AppSettingsCompanion(hotspotBlockWhileVpnOff: Value(block)),
        );
        return const Ok(null);
      });

  /// Not validated here: the plugin's channel refuses a name or a passphrase
  /// the adapter cannot take, and the screen checks before it saves.
  Future<Result<void, RepositoryFailure>> setNetwork({
    required String name,
    required String passphrase,
    required HotspotBandChoice band,
  }) => guardedWrite(() async {
    await _write(
      AppSettingsCompanion(
        hotspotName: Value(name),
        hotspotPassphrase: Value(passphrase),
        hotspotBand: Value(band),
      ),
    );
    return const Ok(null);
  });

  /// Blocks [mac]; one already blocked keeps its row and takes the newer name
  /// when [lastName] is given.
  Future<Result<void, RepositoryFailure>> block(
    String mac, {
    String? lastName,
  }) => guardedWrite(() async {
    await _db.transaction(() async {
      await _db
          .into(_db.hotspotBlockedDevices)
          .insert(
            HotspotBlockedDevicesCompanion.insert(mac: mac),
            mode: InsertMode.insertOrIgnore,
          );
      if (lastName != null) await _writeName(mac, lastName);
    });
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> unblock(String mac) =>
      guardedWrite(() async {
        await (_db.delete(_db.hotspotBlockedDevices)
          ..where((d) => d.mac.equals(mac))).go();
        return const Ok(null);
      });

  /// Keeps the name a blocked device last called itself; a device that is not
  /// blocked is left out.
  Future<Result<void, RepositoryFailure>> rememberName(
    String mac,
    String lastName,
  ) => guardedWrite(() async {
    await _writeName(mac, lastName);
    return const Ok(null);
  });

  Future<void> _writeName(String mac, String lastName) =>
      (_db.update(_db.hotspotBlockedDevices)..where(
        (d) => d.mac.equals(mac),
      )).write(HotspotBlockedDevicesCompanion(lastName: Value(lastName)));

  Future<Settings> _settingsRow() =>
      (_db.select(_db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).getSingle();

  Future<void> _write(AppSettingsCompanion values) =>
      (_db.update(_db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).write(values);

  Future<HotspotSettings> _read() async {
    final row = await _settingsRow();
    final devices =
        await (_db.select(_db.hotspotBlockedDevices)
          ..orderBy([(d) => OrderingTerm.asc(d.mac)])).get();
    return HotspotSettings(
      enabled: row.hotspotEnabled,
      blockWhileVpnOff: row.hotspotBlockWhileVpnOff,
      name: row.hotspotName,
      passphrase: row.hotspotPassphrase,
      band: row.hotspotBand,
      blockedDevices: [
        for (final device in devices)
          BlockedDevice(mac: device.mac, lastName: device.lastName),
      ],
    );
  }
}

const _nameSuffixDigits = '0123456789ABCDEF';

// No 0, o, 1, l or i: the passphrase is read off a screen and typed on a TV.
const _passphraseAlphabet = 'abcdefghjkmnpqrstuvwxyz23456789';
const hotspotPassphraseLength = 12;
const _nameSuffixLength = 4;

/// The client's name, a space, and four hex digits.
String mintHotspotName({Random? random}) {
  final source = random ?? Random.secure();
  final suffix =
      [
        for (var i = 0; i < _nameSuffixLength; i++)
          _nameSuffixDigits[source.nextInt(_nameSuffixDigits.length)],
      ].join();
  return '$clientName $suffix';
}

/// Lower-case letters and digits: valid WPA2 on any adapter.
String mintHotspotPassphrase({Random? random}) =>
    mintReadableSecret(hotspotPassphraseLength, random: random);

/// [length] characters of the passphrase alphabet, drawn from a secure source
/// unless a test hands in its own.
String mintReadableSecret(int length, {Random? random}) {
  final source = random ?? Random.secure();
  return [
    for (var i = 0; i < length; i++)
      _passphraseAlphabet[source.nextInt(_passphraseAlphabet.length)],
  ].join();
}
