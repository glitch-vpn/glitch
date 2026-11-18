// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/tables.dart' show HotspotBandChoice;
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/vpn/hotspot_service.dart';

/// The hotspot service as a screen sees it: what it reports is [snapshot]'s
/// value, and what it is asked to do is written to [calls]. It reports no
/// hotspot (not a Windows platform) unless it is made [supported], which is
/// what every screen sees by default.
class FakeHotspotService implements HotspotService {
  FakeHotspotService({
    this.isSupportedPlatform = false,
    HotspotSnapshot snapshot = HotspotSnapshot.idle,
  }) : snapshot = ValueNotifier(snapshot);

  FakeHotspotService.supported({
    HotspotSnapshot snapshot = HotspotSnapshot.idle,
  }) : this(isSupportedPlatform: true, snapshot: snapshot);

  @override
  final bool isSupportedPlatform;

  @override
  final ValueNotifier<HotspotSnapshot> snapshot;

  final calls = <String>[];

  /// What [retry] answers.
  Result<void, RepositoryFailure> retryResult = const Ok(null);

  @override
  Future<Result<void, RepositoryFailure>> setEnabled(bool enabled) async {
    calls.add('setEnabled $enabled');
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> retry() async {
    calls.add('retry');
    return retryResult;
  }

  @override
  Future<Result<void, RepositoryFailure>> saveNetwork({
    required String name,
    required String passphrase,
    required HotspotBandChoice band,
  }) async {
    calls.add('saveNetwork $name $passphrase ${band.name}');
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setBlockWhileVpnOff(
    bool block,
  ) async {
    calls.add('setBlockWhileVpnOff $block');
    return const Ok(null);
  }

  @override
  Future<Result<void, HotspotBlockFailure>> block(String mac) async {
    calls.add('block $mac');
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> unblock(String mac) async {
    calls.add('unblock $mac');
    return const Ok(null);
  }

  @override
  void dispose() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
