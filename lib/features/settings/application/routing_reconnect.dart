// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/vpn_service.dart' show ConnectFailure;

part 'routing_reconnect.g.dart';

/// Starts the connection again on the current selection, so a routing change
/// takes hold now. Settings never imports the home feature: the shell wires
/// this to the home's own reconnect (`lib/app/app_container.dart`), and where
/// nothing is wired it does nothing. The result is what the caller reports.
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>> Function() routingReconnect(Ref ref) =>
    () async => const Ok(null);

/// Whether a session is up or coming up, which is when a routing change waits
/// for the next connection.
bool sessionIsLive(WidgetRef ref) {
  final status = ref.read(vpnServiceProvider).status.status;
  return status == VpnStatus.connected || status == VpnStatus.connecting;
}
