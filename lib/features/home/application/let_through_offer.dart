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

/// What the person answered when asked whether a download may go past the kill
/// switch. Without a [leave] and not cancelled, it goes the ordinary way.
typedef BypassAnswer = ({bool isCancelled, FetchLeave? leave});

const BypassAnswer ordinaryDownload = (isCancelled: false, leave: null);

/// Asks about the download of [url]; [last] is the leave it ended with where it
/// led to an origin that leave does not name.
typedef BypassQuestion =
    Future<BypassAnswer> Function(String url, {FetchLeave? last});

/// Whether the core knows how to let one download past the kill switch.
@Riverpod(keepAlive: true)
Future<bool> fetchPassSupported(Ref ref) =>
    ref.watch(vpnServiceProvider).fetchPassSupported();

/// Whether a question about a download stands open. One stands at a time: a press
/// can come before the question of the one before it is on screen.
@Riverpod(keepAlive: true)
class BypassQuestionOpen extends _$BypassQuestionOpen {
  @override
  bool build() => false;

  /// The answer to [question], or false at once where another stands.
  Future<bool> ask(Future<bool> Function() question) async {
    if (state) return false;
    state = true;
    try {
      return await question();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

/// Whether the service would let one download of a subscription past the kill
/// switch: it is on and kept, and nothing is connected or the link is lost.
@riverpod
bool letThroughOffered(Ref ref) {
  if (defaultTargetPlatform != TargetPlatform.windows) return false;
  final killSwitch = ref.watch(windowsKillSwitchProvider);
  if (!killSwitch.on || killSwitch.awaitingKeep != null) return false;
  // The server chosen for downloads brings them, or says why not.
  if (ref.watch(windowsChosenServerCarriesProvider)) return false;
  final nothingWorks = switch (ref.watch(connectionPhaseProvider)) {
    ConnectionPhase.disconnected || ConnectionPhase.error => true,
    ConnectionPhase.connected => ref.watch(linkLostProvider),
    _ => false,
  };
  return nothingWorks && (ref.watch(fetchPassSupportedProvider).value ?? false);
}
