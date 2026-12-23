// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:glitch/core/result.dart';
import 'package:glitch/data/repositories/hotspot_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch_vpn_core/vpn_hotspot_channel.dart';

/// The platform side of the plugin's hotspot channel, answering as Windows does.
class FakeHotspotNative implements HotspotNative {
  final calls = <String>[];
  void Function(String method)? onInvoke;
  final started = <Map<String, Object?>>[];
  Map<Object?, Object?> capability = {
    'supported': true,
    'bands': ['auto', '2.4', '5'],
  };
  Map<Object?, Object?> startAnswer = {'running': true};
  Map<Object?, Object?>? status = {'ours': false};
  Map<Object?, Object?> stopAnswer = {'running': false};
  List<Map<String, String>> clients = [];

  @override
  Future<Map<Object?, Object?>?> invoke(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    calls.add(method);
    onInvoke?.call(method);
    switch (method) {
      case 'hotspotCapability':
        return capability;
      case 'hotspotStart':
        started.add(arguments!);
        return startAnswer;
      case 'hotspotStop':
        return stopAnswer;
      case 'hotspotStatus':
        return status;
      case 'hotspotClients':
        return {'clients': clients};
    }
    return null;
  }
}

class FakeHotspotCore implements HotspotCore {
  final sent = <Map<String, Object?>>[];

  @override
  Future<int> prepare() async => 0;

  @override
  Future<int> setSharing(String json) async {
    sent.add(jsonDecode(json) as Map<String, Object?>);
    return 0;
  }
}

/// A hotspot store that refuses to read, and to write once [writesFail] is set.
/// Clearing [readsFail] lets the real rows be read back.
class FailingHotspotRepository extends HotspotRepository {
  FailingHotspotRepository(super.db);

  bool readsFail = true;
  bool writesFail = false;

  static const _refusal = Err<void, RepositoryFailure>(
    StoreUnavailable(StoreUnreadable()),
  );

  @override
  Future<HotspotSettings> read() async {
    if (readsFail) throw const StoreUnreadable();
    return super.read();
  }

  @override
  Future<Result<void, RepositoryFailure>> block(
    String mac, {
    String? lastName,
  }) async => writesFail ? _refusal : super.block(mac, lastName: lastName);

  @override
  Future<Result<void, RepositoryFailure>> unblock(String mac) async =>
      writesFail ? _refusal : super.unblock(mac);

  @override
  Future<Result<void, RepositoryFailure>> setEnabled(bool enabled) async =>
      writesFail ? _refusal : super.setEnabled(enabled);
}
