// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch/data/vpn/system_proxy.dart';

/// A system whose proxy setting a test reads as [pointedAt], with the answers it
/// chooses.
class FakeSystemProxy implements SystemProxy {
  FakeSystemProxy({
    this.pointOutcome = const SystemProxyDone(),
    this.restoreOutcome = const SystemProxyDone(),
  });

  SystemProxyOutcome pointOutcome;
  SystemProxyOutcome restoreOutcome;

  /// The port the system points at; null while the person's own setting stands.
  int? pointedAt;

  /// Every call in order: the port of a point, null for a restore.
  final List<int?> calls = [];

  @override
  Future<SystemProxyOutcome> point(int port) async {
    calls.add(port);
    switch (pointOutcome) {
      case SystemProxyDone():
        pointedAt = port;
      case SystemProxyNotOurs():
        pointedAt = null;
      // An earlier point stands, which only a restore ends.
      case SystemProxyFailed() ||
          SystemProxyPolicyForbids() ||
          SystemProxyAnotherAccount() ||
          SystemProxyUnsupported():
        break;
    }
    return pointOutcome;
  }

  @override
  Future<SystemProxyOutcome> restore() async {
    calls.add(null);
    switch (restoreOutcome) {
      case SystemProxyDone() || SystemProxyNotOurs():
        pointedAt = null;
      case SystemProxyPolicyForbids() ||
          SystemProxyAnotherAccount() ||
          SystemProxyFailed() ||
          SystemProxyUnsupported():
        break;
    }
    return restoreOutcome;
  }
}
