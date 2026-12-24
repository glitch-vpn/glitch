// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

import '../../../core/result.dart';
import '../../../data/repositories/proxy_settings.dart' show ProxySettings;
import '../../../data/repositories/server_selection.dart';
import '../../../data/vpn/session_routing.dart' show SessionRouting;
import '../../../data/vpn/vpn_service.dart' show ConnectFailure, VpnService;

part 'routing_reconnect.g.dart';

/// Starts the connection again on the current selection, so a routing change
/// takes hold now. Settings never imports the home feature: the shell wires
/// this to the home's own reconnect (`lib/app/app_container.dart`), and where
/// nothing is wired it does nothing. The result is what the caller reports.
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>> Function() routingReconnect(Ref ref) =>
    () async => const Ok(null);

/// What the proxy's panel calls once it has closed, with the settings it was
/// opened on: a running session takes up the stored ones. Wired as
/// [routingReconnect] is.
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>> Function(ProxySettings opened)
proxyPanelReconnect(Ref ref) => (_) async => const Ok(null);

/// Picks a server or an Auto; `onPicked` is called once the pick goes ahead.
typedef ServerPick =
    Future<void> Function(
      BuildContext context,
      WidgetRef ref,
      ServerSelection selection, {
      VoidCallback? onPicked,
    });

/// The home's own pick, with its VPN disclosure and its report of a failure.
/// Wired as [routingReconnect] is.
@Riverpod(keepAlive: true)
ServerPick serverPick(Ref ref) => (_, _, _, {onPicked}) async {};

/// What came of asking the app to reconnect by itself for geo files.
enum GeoFilesReconnect {
  /// Not begun: a start, a stop or a change is under way, or the link is down.
  waits,

  /// Not begun: only a press may reconnect this session.
  needsPress,

  /// Begun, and given up for a reason that passes before the core was asked.
  putOff,

  /// Begun and over, whichever session runs now.
  ended,
}

/// Reconnects the session with this routing on its own servers, so that it takes
/// up the geo files it lacked. The person hears nothing of how it goes. Wired as
/// [routingReconnect] is.
@Riverpod(keepAlive: true)
Future<GeoFilesReconnect> Function(SessionRouting session) geoFilesReconnect(
  Ref ref,
) => (_) async => GeoFilesReconnect.needsPress;

/// Whether a session is up or coming up, which is when a routing change waits
/// for the next connection.
bool sessionIsLive(VpnService vpn) {
  final status = vpn.status.status;
  return status == VpnStatus.connected || status == VpnStatus.connecting;
}
