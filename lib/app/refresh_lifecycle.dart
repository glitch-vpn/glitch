// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/data_providers.dart';

part 'refresh_lifecycle.g.dart';

/// Runs the subscription scheduler while the app is foregrounded and cancels its
/// timer in the background, so no sweep of this timer starts there; on Android
/// the periodic job (`BackgroundRefreshWorker`) refreshes what is due meanwhile.
/// Watched from the composition root; nothing else reads it.
@Riverpod(keepAlive: true)
void refreshLifecycle(Ref ref) {
  final scheduler = ref.watch(refreshSchedulerProvider);
  scheduler.start();
  final listener = AppLifecycleListener(
    onResume: scheduler.start,
    onPause: scheduler.stop,
    onHide: scheduler.stop,
  );
  ref.onDispose(() {
    listener.dispose();
    scheduler.stop();
  });
}
