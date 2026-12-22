// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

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

  bool pointThrows = false;

  /// The port the system points at; null while the person's own setting stands.
  int? pointedAt;

  /// Every call in order: the port of a point, null for a restore.
  final List<int?> calls = [];

  final _taken = StreamController<void>.broadcast();

  @override
  Stream<void> get onTaken => _taken.stream;

  bool get isHeard => _taken.hasListener;

  /// Another program sets the system elsewhere, which the runner tells at once
  /// unless [tells] is false.
  void takeOver({bool tells = true}) {
    pointedAt = null;
    pointOutcome = const SystemProxyNotOurs();
    restoreOutcome = const SystemProxyNotOurs();
    if (tells) _taken.add(null);
  }

  /// Holds the calls made while it is set until it completes. They take effect
  /// and answer in the order sent, as the runner's do.
  Completer<void>? gate;
  Future<void>? _earlierCalls;

  Future<SystemProxyOutcome> _inOrder(SystemProxyOutcome Function() answer) {
    final earlier = _earlierCalls;
    final held = gate?.future;
    final answered = () async {
      await earlier;
      await held;
      return answer();
    }();
    _earlierCalls = answered;
    return answered;
  }

  @override
  Future<SystemProxyOutcome> point(int port) {
    calls.add(port);
    if (pointThrows) throw StateError('no answer');
    return _inOrder(() => _point(port));
  }

  SystemProxyOutcome _point(int port) {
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
  Future<SystemProxyOutcome> restore() {
    calls.add(null);
    return _inOrder(_restore);
  }

  SystemProxyOutcome _restore() {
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
