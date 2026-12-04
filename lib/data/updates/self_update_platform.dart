// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/utils/platform_channels.dart';

part 'self_update_platform.g.dart';

/// What Android's installer answered for an APK handed to it.
enum ApkInstallOutcome {
  /// The install went through (in practice Android stops the process before
  /// this arrives).
  installed,

  /// The user dismissed Android's installer dialog.
  aborted,

  /// Android refused the APK (signature mismatch, storage, invalid package).
  refused,

  /// Another installer session is already in flight; the caller does nothing.
  busy,
}

/// Persists whether the VPN was on before an in-app update so the package
/// replacement broadcast can reconnect it.
abstract interface class PostUpdateReconnectStore {
  Future<void> setWasConnected(bool wasConnected);
}

/// Platform capabilities for the GitHub flavour's Android self-update.
abstract interface class SelfUpdatePlatform
    implements PostUpdateReconnectStore {
  Future<List<String>> supportedAbis();
  Future<bool> canRequestPackageInstalls();
  Future<bool> openInstallSettings();
  Future<ApkInstallOutcome> installApk(String filePath);
  Future<void> markReconnectDone({required bool succeeded});
}

/// Maps `SelfUpdate.kt`'s `installApk` result string to [ApkInstallOutcome].
@visibleForTesting
ApkInstallOutcome parseApkInstallOutcome(String? raw) => switch (raw) {
  'installed' => ApkInstallOutcome.installed,
  'aborted' => ApkInstallOutcome.aborted,
  'busy' => ApkInstallOutcome.busy,
  _ => ApkInstallOutcome.refused,
};

/// Talks to `SelfUpdate.kt` over [selfUpdateChannel]. Safe to construct on any
/// platform; returns empty/false when the channel is absent.
class MethodChannelSelfUpdatePlatform implements SelfUpdatePlatform {
  const MethodChannelSelfUpdatePlatform([this._channel = selfUpdateChannel]);

  final MethodChannel _channel;

  @override
  Future<List<String>> supportedAbis() async {
    if (!Platform.isAndroid) return const [];
    try {
      final raw = await _channel.invokeListMethod<String>('supportedAbis');
      return raw ?? const [];
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Future<bool> canRequestPackageInstalls() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('canRequestPackageInstalls') ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> openInstallSettings() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('openInstallSettings') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<ApkInstallOutcome> installApk(String filePath) async {
    if (!Platform.isAndroid) return ApkInstallOutcome.refused;
    try {
      final raw = await _channel.invokeMethod<String>('installApk', {
        'path': filePath,
      });
      return parseApkInstallOutcome(raw);
    } on PlatformException {
      return ApkInstallOutcome.refused;
    } on MissingPluginException {
      return ApkInstallOutcome.refused;
    }
  }

  @override
  Future<void> setWasConnected(bool wasConnected) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setReconnectAfterUpdate', {
        'reconnect': wasConnected,
      });
    } on PlatformException {
      // Best-effort persistence.
    } on MissingPluginException {
      // Channel absent on non-github builds.
    }
  }

  @override
  Future<void> markReconnectDone({required bool succeeded}) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('done', {'succeeded': succeeded});
    } on PlatformException {
      // Best-effort completion signal.
    } on MissingPluginException {
      // No headless worker listening.
    }
  }
}

@Riverpod(keepAlive: true)
SelfUpdatePlatform selfUpdatePlatform(Ref ref) =>
    const MethodChannelSelfUpdatePlatform();
