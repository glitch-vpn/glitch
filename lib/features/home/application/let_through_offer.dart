// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import 'link_lost.dart';

part 'let_through_offer.g.dart';

/// Whether the core knows how to let one download past the kill switch.
@Riverpod(keepAlive: true)
Future<bool> fetchPassSupported(Ref ref) =>
    ref.watch(vpnServiceProvider).fetchPassSupported();

/// Whether the service would let one download of a subscription past the kill
/// switch: it is on and kept, and nothing is connected or the link is lost.
@riverpod
bool letThroughOffered(Ref ref) {
  if (defaultTargetPlatform != TargetPlatform.windows) return false;
  final killSwitch = ref.watch(windowsKillSwitchProvider);
  if (!killSwitch.on || killSwitch.awaitingKeep != null) return false;
  final nothingWorks = switch (ref.watch(connectionPhaseProvider)) {
    ConnectionPhase.disconnected || ConnectionPhase.error => true,
    ConnectionPhase.connected => ref.watch(linkLostProvider),
    _ => false,
  };
  return nothingWorks && (ref.watch(fetchPassSupportedProvider).value ?? false);
}
