// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import 'link_lost.dart';

part 'let_through_offer.g.dart';

/// Whether the core knows how to let one download past the kill switch. It is
/// asked on Windows only.
@Riverpod(keepAlive: true)
Future<bool> fetchPassSupported(Ref ref) =>
    ref.watch(vpnServiceProvider).fetchPassSupported();

/// Whether the person can be asked to let one download of a subscription past
/// the kill switch: it is on and kept, and nothing is connected. While anything
/// is, the service lets a download past only with the link lost, and under a VPN
/// it is asked for only once an ordinary download has failed
/// ([afterFailedFetch]); under a proxy the block refuses that one unasked.
@riverpod
bool letThroughOffered(Ref ref, {required bool afterFailedFetch}) {
  if (defaultTargetPlatform != TargetPlatform.windows) return false;
  final killSwitch = ref.watch(windowsKillSwitchProvider);
  if (!killSwitch.on || killSwitch.awaitingKeep != null) return false;
  final connected =
      ref.watch(connectionPhaseProvider) == ConnectionPhase.connected;
  final linkLost = ref.watch(linkLostProvider);
  final blocked =
      ref.watch(windowsKillSwitchHoldsProvider)
          ? !connected || linkLost
          : afterFailedFetch && linkLost;
  return blocked && (ref.watch(fetchPassSupportedProvider).value ?? false);
}

/// The origin to name when asking to let an update of [providerId] through, or
/// null where it cannot be asked.
@riverpod
Future<FetchOrigin?> updateLetThroughOffer(
  Ref ref,
  int providerId, {
  required bool afterFailedFetch,
}) async {
  if (!ref.watch(
    letThroughOfferedProvider(afterFailedFetch: afterFailedFetch),
  )) {
    return null;
  }
  final subscriptions = ref.watch(subscriptionRepositoryProvider);
  final row = await subscriptions.read(providerId);
  return row == null ? null : letThroughOriginOf(row.url);
}
