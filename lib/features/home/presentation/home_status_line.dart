// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/proxy_session.dart';
import '../../../data/connect_cause.dart';
import '../../../data/live_session.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';

/// K9's status words, which every Home says alike.
ProxyStatusLine watchHomeStatusLine(WidgetRef ref, Translations translations) {
  if (ref.watch(tunnelGoneProvider)) {
    return ProxyStatusLine(
      status: translations.connectionInfo.state.tunnelGone,
      tunnelGone: true,
    );
  }
  return proxyStatusLine(
    translations: translations,
    phase: ref.watch(statusPhaseProvider),
    mode: ref.watch(statusModeProvider),
    port: ref.watch(runningProxyProvider)?.port,
    collecting: ref.watch(homeCollectingProvider),
    reconnecting: ref.watch(linkLostProvider),
    waitingForNetwork: ref.watch(connectCauseProvider) is NoNetwork,
  );
}

/// Whether Home says that the kill switch holds traffic (K15), in whichever
/// style. It says nothing before the core's first status.
bool watchHomeKillSwitchHolds(WidgetRef ref) =>
    !ref.watch(homeCollectingProvider) &&
    ref.watch(windowsKillSwitchHoldsProvider);
