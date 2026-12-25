// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'windows_service_presence.g.dart';

/// Whether the current copy can use the installer's `GlitchVpnCore` service.
///
/// A portable copy sees the service as absent, even when it runs on this PC.
enum WindowsServicePresence { absent, stopped, running }

/// Reads [WindowsServicePresence] for this copy of the app.
abstract interface class WindowsServicePresenceSource {
  Future<WindowsServicePresence> read();

  /// Answers once the service runs and takes connects, starting it when it is
  /// stopped, which the installer lets an interactive user do. False when
  /// Windows refuses the start or the service does not come up.
  Future<bool> ensureRunning();

  /// Sets a disabled service to start automatically, after Windows' question
  /// for administrator rights. False when that is declined or fails, and,
  /// with nothing asked, for a service that is not disabled.
  Future<bool> enableDisabled();

  /// Whether the kill switch's block holds the internet, asked of Windows and
  /// not of the service. Null when it is installed and nothing shows whether it
  /// is in force, as with no network.
  Future<bool?> blockHolds();
}

/// `presence`, `ensureRunning`, `enableDisabled` and `blockHolds` on
/// `io.github.glitchvpn/vpn_service`, answered by the Windows runner. Named also in `windows/runner/flutter_window.cpp`. Off Windows, and
/// where the runner is not there to answer, the service is absent.
const vpnServiceChannel = MethodChannel('io.github.glitchvpn/vpn_service');

WindowsServicePresence windowsServicePresenceFrom(String? value) =>
    switch (value) {
      'running' => WindowsServicePresence.running,
      'stopped' => WindowsServicePresence.stopped,
      _ => WindowsServicePresence.absent,
    };

class PlatformWindowsServicePresence implements WindowsServicePresenceSource {
  PlatformWindowsServicePresence({
    bool? isWindows,
    Future<String?> Function()? readChannel,
    Future<bool?> Function()? ensureRunningChannel,
  }) : _isWindows = isWindows ?? Platform.isWindows,
       _readChannel = readChannel ?? _readFromChannel,
       _ensureRunningChannel =
           ensureRunningChannel ?? (() => _askChannel('ensureRunning'));

  final bool _isWindows;
  final Future<String?> Function() _readChannel;
  final Future<bool?> Function() _ensureRunningChannel;

  static Future<bool?> _askChannel(String method) async {
    try {
      return await vpnServiceChannel.invokeMethod<bool>(method);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<String?> _readFromChannel() async {
    try {
      return await vpnServiceChannel.invokeMethod<String>('presence');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<WindowsServicePresence> read() async {
    if (!_isWindows) return WindowsServicePresence.absent;
    return windowsServicePresenceFrom(await _readChannel());
  }

  @override
  Future<bool> ensureRunning() async {
    if (!_isWindows) return false;
    return await _ensureRunningChannel() ?? false;
  }

  @override
  Future<bool> enableDisabled() async =>
      _isWindows && (await _askChannel('enableDisabled') ?? false);

  @override
  Future<bool?> blockHolds() async {
    if (!_isWindows) return false;
    try {
      return await vpnServiceChannel.invokeMethod<bool>('blockHolds');
    } on MissingPluginException {
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
WindowsServicePresenceSource windowsServicePresence(Ref ref) =>
    PlatformWindowsServicePresence();
