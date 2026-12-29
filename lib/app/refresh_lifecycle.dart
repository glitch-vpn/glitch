// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/data_providers.dart';
import '../data/live_session.dart';
import '../data/updates/app_update.dart';
import '../data/vpn/windows_kill_switch.dart';

part 'refresh_lifecycle.g.dart';

/// The foreground sweep and the daily check, each behind its own gate of the
/// Windows kill switch. Android's
/// `BackgroundRefreshWorker` has its own lifecycle.
@Riverpod(keepAlive: true)
void refreshLifecycle(Ref ref) {
  final scheduler = ref.watch(refreshSchedulerProvider);
  var foreground = true;
  var running = false;
  var checking = false;
  var throughTunnel = false;

  void reconcile() {
    final trafficAllowed =
        foreground && ref.read(windowsAutomaticTrafficAllowedProvider);
    final shouldRun = foreground && ref.read(windowsDownloadsAllowedProvider);
    final checksNow = trafficAllowed && !checking;
    final tunnel =
        defaultTargetPlatform == TargetPlatform.windows &&
        ref.read(connectedTunnelProvider);
    final connected = tunnel && !throughTunnel;
    throughTunnel = tunnel;
    // A VPN that comes up over a chosen server's sweeps begins them anew: what
    // that server did not bring is asked for by the new way.
    if (shouldRun && (!running || checksNow)) scheduler.start();
    if (!shouldRun && running) scheduler.stop();
    running = shouldRun;
    checking = trafficAllowed;
    if (checksNow || trafficAllowed && connected) {
      unawaited(ref.read(appUpdateProvider.notifier).checkDaily());
    }
  }

  void setForeground(bool value) {
    foreground = value;
    reconcile();
  }

  ref.listen(windowsDownloadsAllowedProvider, (_, _) => reconcile());
  if (defaultTargetPlatform == TargetPlatform.windows) {
    ref.listen(connectedTunnelProvider, (_, _) => reconcile());
  }
  for (final passes in [
    windowsDownloadsKnownToPassProvider,
    windowsChosenServerCarriesProvider,
  ]) {
    ref.listen(passes, (_, isPassing) {
      if (isPassing) scheduler.downloadsPass();
    });
  }
  ref.listen(windowsAutomaticTrafficAllowedProvider, (
    previous,
    trafficAllowed,
  ) {
    if (previous == null && !trafficAllowed) {
      unawaited(ref.read(appUpdateProvider.notifier).offerWaiting());
    }
    reconcile();
  }, fireImmediately: true);
  final listener = AppLifecycleListener(
    // Focus returns without a pause or a hide, and the sweep is already
    // running. A subscription with no servers is tried again, and the daily
    // check still runs; it skips what is not due.
    onResume: () {
      foreground = true;
      // The service stops, and the Start menu's item takes its block off, while
      // another window is in front.
      if (defaultTargetPlatform == TargetPlatform.windows) {
        unawaited(
          ref.read(windowsKillSwitchProvider.notifier).refreshServicePresence(),
        );
      }
      if (running && ref.read(windowsDownloadsAllowedProvider)) {
        unawaited(scheduler.appReturned());
        unawaited(ref.read(appUpdateProvider.notifier).checkDaily());
      } else {
        reconcile();
      }
    },
    onPause: () => setForeground(false),
    onHide: () => setForeground(false),
  );
  ref.onDispose(() {
    listener.dispose();
    scheduler.stop();
  });
}
