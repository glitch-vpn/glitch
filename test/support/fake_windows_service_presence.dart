// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch/data/vpn/windows_service_presence.dart';

/// A service-manager answer a test fixes, or holds open until it completes.
class FakeWindowsServicePresence implements WindowsServicePresenceSource {
  const FakeWindowsServicePresence(this.value) : held = null;

  FakeWindowsServicePresence.held(this.held)
    : value = WindowsServicePresence.stopped;

  final WindowsServicePresence value;
  final Completer<WindowsServicePresence>? held;

  @override
  Future<WindowsServicePresence> read() async => held?.future ?? value;

  @override
  Future<bool> ensureRunning() async => value == WindowsServicePresence.running;

  @override
  Future<bool> enableDisabled() async => false;

  @override
  Future<bool?> blockHolds() async => false;
}

/// A stopped service that a test starts, refuses to start or keeps waiting.
class FakeStartableServicePresence implements WindowsServicePresenceSource {
  FakeStartableServicePresence({this.startAnswer, this.enableAnswer});

  /// Completes the start; a null one answers true at once.
  final Completer<bool>? startAnswer;

  /// The answer to Windows' question for a disabled service, which refuses
  /// every start until it is true. Null for a service that is not disabled.
  final Completer<bool>? enableAnswer;

  int starts = 0;
  int enableRequests = 0;
  var _enabled = false;

  @override
  Future<WindowsServicePresence> read() async => WindowsServicePresence.stopped;

  @override
  Future<bool> ensureRunning() async {
    starts++;
    if (enableAnswer != null && !_enabled) return false;
    return await (startAnswer?.future ?? Future.value(true));
  }

  @override
  Future<bool> enableDisabled() async {
    enableRequests++;
    return _enabled = await (enableAnswer?.future ?? Future.value(false));
  }

  @override
  Future<bool?> blockHolds() async => false;
}
