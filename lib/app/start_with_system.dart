// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/data_providers.dart';
import '../data/repositories/store_failure.dart';

part 'start_with_system.g.dart';

/// Tells the plugin the stored Start automatically switch. Off Android the
/// plugin has no receivers and the call does nothing.
Future<void> applyStartWithSystem(bool enabled) async {
  try {
    await GlitchVpnCore.setStartWithSystem(enabled);
  } on PlatformException catch (error) {
    debugPrint('Start with system was not applied: ${error.code}');
  }
}

@Riverpod(keepAlive: true)
Future<void> Function(bool enabled) startWithSystemApply(Ref ref) =>
    applyStartWithSystem;

/// Applies the stored switch now, and again whenever it changes. Read at
/// every start so the receivers match the stored switch.
@Riverpod(keepAlive: true)
Future<void> startWithSystemSync(Ref ref) async {
  final apply = ref.watch(startWithSystemApplyProvider);
  final settings = ref.watch(settingsRepositoryProvider);
  try {
    final preferences = await settings.read();
    await apply(preferences.startWithSystem);
    var applied = preferences.startWithSystem;
    final subscription = settings.watch().listen(
      (next) {
        final enabled = next.startWithSystem;
        if (enabled == applied) return;
        applied = enabled;
        unawaited(apply(enabled));
      },
      onError: (Object error) {
        debugPrint('Start with system was not read: ${error.runtimeType}');
      },
    );
    ref.onDispose(subscription.cancel);
  } on StoreFailure {
    debugPrint('Start with system was not read: StoreFailure');
  }
}
