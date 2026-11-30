// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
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

/// Whether the system has animations off, followed while the app runs. Flutter's
/// `disableAnimations` says so everywhere but Windows, whose embedder ignores
/// the «Animation effects» switch: there the runner answers and pushes it over
/// the device channel. A failed call reads as not disabled.
@Riverpod(keepAlive: true)
class SystemAnimationsDisabled extends _$SystemAnimationsDisabled {
  /// Completes once the first answer is in, so `main` can wait for it before the
  /// first frame. Immediate where Flutter's flag is already known.
  late Future<void> firstAnswer;

  @override
  bool build() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
      firstAnswer = _followRunner();
      return false;
    }
    firstAnswer = Future.value();
    final binding = WidgetsBinding.instance;
    bool read() =>
        binding.platformDispatcher.accessibilityFeatures.disableAnimations;
    final observer = _AccessibilityFeaturesObserver(() => state = read());
    binding.addObserver(observer);
    ref.onDispose(() => binding.removeObserver(observer));
    return read();
  }

  /// A push that arrives before the answer is the newer fact, so it wins.
  Future<void> _followRunner() async {
    var pushed = false;
    deviceChannel.setMethodCallHandler((call) async {
      if (call.method == 'systemAnimationsDisabledChanged') {
        pushed = true;
        state = call.arguments == true;
      }
    });
    ref.onDispose(() => deviceChannel.setMethodCallHandler(null));
    try {
      final disabled = await deviceChannel.invokeMethod<bool>(
        'systemAnimationsDisabled',
      );
      if (!pushed && ref.mounted) state = disabled ?? false;
    } on PlatformException {
      // Reads as not disabled.
    } on MissingPluginException {
      // Reads as not disabled.
    }
  }
}

class _AccessibilityFeaturesObserver with WidgetsBindingObserver {
  _AccessibilityFeaturesObserver(this._onChanged);

  final VoidCallback _onChanged;

  @override
  void didChangeAccessibilityFeatures() => _onChanged();
}

/// Whether Reduce motion is on: the person's choice once made, otherwise on for
/// a weak device or when the system has animations off. While the preferences
/// load there is no choice yet, so that verdict decides.
@Riverpod(keepAlive: true)
bool reduceMotion(Ref ref) {
  final chosen = ref.watch(preferencesProvider).value?.reduceMotion;
  if (chosen != null) return chosen;
  return (ref.watch(isWeakDeviceProvider).value ?? false) ||
      ref.watch(systemAnimationsDisabledProvider);
}
