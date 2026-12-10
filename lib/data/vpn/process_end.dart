// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// `ProcessEnd`'s channel in `ProcessEnd.kt`.
const processChannel = MethodChannel('io.github.glitchvpn/process');

/// `ApplicationExitInfo` reason codes. The same numbers are the platform's.
const processExitLowMemory = 3;
const processExitCrash = 4;
const processExitCrashNative = 5;
const processExitUserRequested = 10;
const processExitOther = 13;
const processExitFreezer = 14;
const processExitPackageUpdated = 16;

/// What Android recorded of the process that last held a tunnel.
class PreviousProcessFacts {
  const PreviousProcessFacts({
    required this.available,
    required this.recordedBootCount,
    required this.currentBootCount,
    required this.reason,
  });

  /// Exit reasons exist from Android 11. Earlier releases have nothing to read.
  final bool available;

  /// `Settings.Global.BOOT_COUNT` when the tunnel was recorded, and now.
  final int? recordedBootCount;
  final int? currentBootCount;

  /// The main process's most recent `ApplicationExitInfo` reason, when one exists.
  final int? reason;

  static const unavailable = PreviousProcessFacts(
    available: false,
    recordedBootCount: null,
    currentBootCount: null,
    reason: null,
  );
}

/// A kill by the system: low memory, the freezer, or [processExitOther], which
/// is the system's own reason for a kill it does not name. A reboot is a
/// record from an earlier boot. An update, a force-stop and a crash are not
/// this, and neither is a release before Android 11.
bool systemKilledTheTunnel(PreviousProcessFacts facts) {
  if (!facts.available) return false;
  final recorded = facts.recordedBootCount;
  final current = facts.currentBootCount;
  if (recorded == null || current == null || recorded != current) return false;
  return switch (facts.reason) {
    processExitLowMemory || processExitFreezer || processExitOther => true,
    _ => false,
  };
}

/// The previous process's end, as Android recorded it, and the boot count
/// stored while a tunnel was up.
abstract interface class PreviousProcessEnd {
  Future<void> rememberBoot();

  Future<PreviousProcessFacts> read();
}

/// Android's answers. Any other platform, and a channel that cannot answer,
/// has no exit reason to read.
class PlatformPreviousProcessEnd implements PreviousProcessEnd {
  @override
  Future<void> rememberBoot() async {
    await _call(() => processChannel.invokeMethod<void>('rememberBoot'));
  }

  @override
  Future<PreviousProcessFacts> read() async {
    final answer = await _call(
      () => processChannel.invokeMapMethod<Object?, Object?>('read'),
    );
    if (answer == null) return PreviousProcessFacts.unavailable;
    return PreviousProcessFacts(
      available: answer['available'] == true,
      recordedBootCount: _count(answer['recordedBootCount']),
      currentBootCount: _count(answer['currentBootCount']),
      reason: _count(answer['reason']),
    );
  }

  /// Nothing stored and nothing read leaves a reboot indistinguishable from a
  /// kill, so the toast stays down. A call before the binding exists is the
  /// same case.
  Future<T?> _call<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    } on FlutterError {
      return null;
    }
  }

  int? _count(Object? value) => value is int ? value : null;
}
