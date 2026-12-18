// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show ConnectionMode;
import '../../../data/vpn/vpn_service.dart' show ConnectFailure;

part 'routing_reconnect.g.dart';

/// The routing toast captures this action before its settings route closes.
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>> Function() routingReconnect(Ref ref) =>
    () async => const Ok(null);

/// Replaces a session to apply proxy settings while the requested mode still
/// matches the panel's mode. The composition root supplies the Home action.
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>> Function(ConnectionMode)
proxyPanelReconnect(Ref ref) => (_) async => const Ok(null);

/// Whether a session is up or coming up, which is when a routing change waits
/// for the next connection.
bool sessionIsLive(WidgetRef ref) {
  final status = ref.read(vpnServiceProvider).status.status;
  return status == VpnStatus.connected || status == VpnStatus.connecting;
}
