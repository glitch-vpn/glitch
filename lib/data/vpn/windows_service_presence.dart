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
}

/// `presence` on `io.github.glitchvpn/vpn_service`, answered by the Windows
/// runner. Named also in `windows/runner/flutter_window.cpp`. Off Windows, and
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
  }) : _isWindows = isWindows ?? Platform.isWindows,
       _readChannel = readChannel ?? _readFromChannel;

  final bool _isWindows;
  final Future<String?> Function() _readChannel;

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
}

@Riverpod(keepAlive: true)
WindowsServicePresenceSource windowsServicePresence(Ref ref) =>
    PlatformWindowsServicePresence();
