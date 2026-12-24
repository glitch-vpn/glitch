// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_session_change_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:glitch_vpn_core/vpn_traffic_block_channel.dart';

import 'fake_system_proxy.dart';

/// A core that reports only what a test has it report, but for the end that
/// follows a stop.
class ReportingCore implements GlitchVpnCore {
  ReportingCore(this._setting);

  final FakeSystemProxy _setting;
  final _statuses = StreamController<VpnStatusUpdate>.broadcast(sync: true);

  @override
  VpnStatusUpdate status = VpnStatusUpdate.now(VpnStatus.disconnected);

  @override
  Stream<VpnStatusUpdate> get onStatusChanged => _statuses.stream;

  @override
  TrafficBlockEvent? trafficBlock;

  @override
  Stream<TrafficBlockEvent> get onTrafficBlockChanged => const Stream.empty();

  @override
  Stream<VpnSessionChange> get onSessionChange => const Stream.empty();

  /// Where Windows pointed as the core was asked for each start and stop, which
  /// is before the running listener goes.
  final pointedAtStarts = <int?>[];
  final pointedAtStops = <int?>[];

  bool stopThrows = false;

  /// A stop is acknowledged and its end is never reported.
  bool stopHangs = false;

  bool get isHeard => _statuses.hasListener;

  /// Answers each start. By default the core takes it and comes up later.
  Future<void> Function()? onStart;

  void report(VpnStatus next, {String? reason}) {
    status = VpnStatusUpdate.now(next, reason: reason);
    _statuses.add(status);
  }

  @override
  Future<void> disconnect() async {
    pointedAtStops.add(_setting.pointedAt);
    if (stopThrows) throw PlatformException(code: 'STOP');
    if (status.status == VpnStatus.disconnected ||
        status.status == VpnStatus.disconnecting) {
      return;
    }
    report(VpnStatus.disconnecting);
    if (stopHangs) return;
    report(VpnStatus.disconnected);
  }

  Future<void> _start() async {
    pointedAtStarts.add(_setting.pointedAt);
    if (onStart case final answer?) return answer();
    report(VpnStatus.connecting);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #connect
          ? _start()
          : super.noSuchMethod(invocation);
}
