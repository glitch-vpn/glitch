// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/data_providers.dart';
import '../data/live_session.dart';
import '../data/updates/app_update.dart';
import '../data/vpn/windows_kill_switch.dart';

part 'refresh_lifecycle.g.dart';

/// The foreground sweep and daily check share a gate. Android's
/// `BackgroundRefreshWorker` has its own lifecycle.
@Riverpod(keepAlive: true)
void refreshLifecycle(Ref ref) {
  final scheduler = ref.watch(refreshSchedulerProvider);
  var foreground = true;
  var running = false;

  void reconcile(bool trafficAllowed) {
    final shouldRun = foreground && trafficAllowed;
    if (running == shouldRun) return;
    running = shouldRun;
    if (shouldRun) {
      scheduler.start();
      unawaited(ref.read(appUpdateProvider.notifier).checkDaily());
    } else {
      scheduler.stop();
    }
  }

  void setForeground(bool value) {
    foreground = value;
    reconcile(ref.read(windowsAutomaticTrafficAllowedProvider));
  }

  ref.listen(windowsAutomaticTrafficAllowedProvider, (
    previous,
    trafficAllowed,
  ) {
    if (previous == null && !trafficAllowed) {
      unawaited(ref.read(appUpdateProvider.notifier).offerWaiting());
    }
    reconcile(trafficAllowed);
  }, fireImmediately: true);
  // The link can go and come back within one session, which leaves the gate
  // above as it was.
  ref.listen(reportedStatsProvider.select((stats) => stats?.linkUp ?? false), (
    _,
    linkUp,
  ) {
    if (linkUp && running) unawaited(scheduler.linkReturned());
  });
  final listener = AppLifecycleListener(
    // Focus returns without a pause or a hide, and the sweep is already
    // running. A subscription with no servers is tried again, and the daily
    // check still runs; it skips what is not due.
    onResume: () {
      foreground = true;
      final trafficAllowed = ref.read(windowsAutomaticTrafficAllowedProvider);
      if (running && trafficAllowed) {
        unawaited(scheduler.appReturned());
        unawaited(ref.read(appUpdateProvider.notifier).checkDaily());
      } else {
        reconcile(trafficAllowed);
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
