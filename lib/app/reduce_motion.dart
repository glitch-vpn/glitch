// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/utils/platform_channels.dart';
import '../data/data_providers.dart';

part 'reduce_motion.g.dart';

const weakDeviceMemoryBytes = 1536 * 1024 * 1024;

/// Whether the device is weak enough that Reduce motion is on until the person
/// chooses: Android's own low-RAM flag, or total memory under
/// [weakDeviceMemoryBytes]. A 32-bit userspace alone does not count, since many
/// televisions that run well have one. Every other platform reports nothing and
/// reads as not weak. Asked once per process.
@Riverpod(keepAlive: true)
Future<bool> isWeakDevice(Ref ref) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    final facts = await deviceChannel.invokeMapMethod<String, Object?>(
      'memory',
    );
    if (facts == null) return false;
    final totalMemoryBytes = facts['totalMemoryBytes'];
    return facts['isLowRamDevice'] == true ||
        (totalMemoryBytes is int && totalMemoryBytes < weakDeviceMemoryBytes);
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

/// Whether Reduce motion is on: the person's choice once made, otherwise the
/// device's verdict. While the preferences load there is no choice yet, so the
/// verdict decides.
@Riverpod(keepAlive: true)
bool reduceMotion(Ref ref) {
  final chosen = ref.watch(preferencesProvider).value?.reduceMotion;
  if (chosen != null) return chosen;
  return ref.watch(isWeakDeviceProvider).value ?? false;
}
