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
}
