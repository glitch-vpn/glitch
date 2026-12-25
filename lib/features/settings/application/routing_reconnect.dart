// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

import '../../../core/result.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/vpn/session_routing.dart' show SessionRouting;
import '../../../data/vpn/vpn_service.dart'
    show ConnectFailure, SwitchFailed, VpnService;

part 'routing_reconnect.g.dart';

/// Starts the connection again on the current selection with nobody having
/// pressed for it, so a change the running session has not taken takes hold.
/// Null where it was not begun, since something else is under way whose end
/// asks again. A failure leaves the VPN as it was where nothing had to be
/// stopped for the change, and otherwise ends it as a failed connect does.
/// Settings never imports the home feature: the composition root wires this to
/// the home's own (`lib/app/app_container.dart`), and where nothing is wired it
/// does nothing. `keepsRules` is for a change nobody asked for: one that would cost
/// the running session a geo rule is not made (`RulesWouldBeLost`).
@Riverpod(keepAlive: true)
Future<Result<void, ConnectFailure>?> Function({bool keepsRules})
routingReconnect(Ref ref) => ({bool keepsRules = false}) async => null;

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

  /// Not begun: this session cannot be changed in place.
  notInPlace,

  /// Begun, and given up for a reason that passes before the core was asked.
  putOff,

  /// Begun and over, whichever session runs now.
  ended,
}

/// Reconnects the session with this routing on its own servers, so that it takes
/// up the geo files it lacked. A failure is the core's, which went back to that
/// session. Wired as [routingReconnect] is.
@Riverpod(keepAlive: true)
Future<Result<GeoFilesReconnect, SwitchFailed>> Function(SessionRouting session)
geoFilesReconnect(Ref ref) =>
    (_) async => const Ok(GeoFilesReconnect.notInPlace);

/// Whether a session is up or coming up, which is when a change has one to reach.
bool sessionIsLive(VpnService vpn) {
  final status = vpn.status.status;
  return status == VpnStatus.connected || status == VpnStatus.connecting;
}
