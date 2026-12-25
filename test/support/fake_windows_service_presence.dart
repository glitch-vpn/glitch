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
  Future<bool?> blockHolds() async => false;
}

/// A stopped service that a test starts, refuses to start or keeps waiting.
class FakeStartableServicePresence implements WindowsServicePresenceSource {
  FakeStartableServicePresence({this.startAnswer});

  /// Completes the start; a null one answers true at once.
  final Completer<bool>? startAnswer;

  int starts = 0;

  @override
  Future<WindowsServicePresence> read() async => WindowsServicePresence.stopped;

  @override
  Future<bool> ensureRunning() async {
    starts++;
    return await (startAnswer?.future ?? Future.value(true));
  }

  @override
  Future<bool?> blockHolds() async => false;
}
