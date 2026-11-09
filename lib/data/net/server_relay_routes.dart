// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../../core/result.dart';
import '../vpn/engine_support.dart';
import '../vpn/server_relay.dart';
import '../vpn/vpn_service.dart';
import 'update_route.dart';

/// Turns a server's link into a route that downloads leave through, keeping the
/// relay it opened for the next download.
///
/// One relay is kept per link and engine. It is reused for [reuseWindow], which
/// stays well inside [ServerRelay.idle]: the core closes a relay nobody
/// connected to, and a download must not be handed one that is about to go. A
/// later request opens another and closes the one it replaces, and concurrent
/// requests for one link share the open that is under way.
class ServerRelayRoutes {
  ServerRelayRoutes({
    required VpnService vpn,
    DateTime Function() now = DateTime.now,
  }) : _vpn = vpn,
       _now = now;

  static const reuseWindow = Duration(seconds: 45);

  final VpnService _vpn;
  final DateTime Function() _now;
  final _held = <_RelayKey, _HeldRelay>{};

  /// The route through [link], on the engine [engineMode] pins. A relay the core
  /// will not open, or whose address reads as none, is [UnusableUpdateRoute]: a
  /// download never goes round the server it was asked to go through.
  Future<UpdateRoute> routeThrough(String link, EngineMode engineMode) {
    final key = (link, engineMode);
    var held = _held[key];
    if (held != null && _now().difference(held.openedAt) >= reuseWindow) {
      unawaited(held.close());
      held = null;
    }
    return (_held[key] = held ?? _open(key)).route;
  }

  /// Closes the relay for [link] after a download through it did not connect, so
  /// the next one opens a new relay.
  Future<void> discard(String link, EngineMode engineMode) async {
    await _held.remove((link, engineMode))?.close();
  }

  /// Closes every relay still open.
  Future<void> close() async {
    final all = _held.values.toList();
    _held.clear();
    await Future.wait(all.map((held) => held.close()));
  }

  _HeldRelay _open((String, EngineMode) key) {
    final (link, engineMode) = key;
    late final _HeldRelay held;
    held = _HeldRelay(
      openedAt: _now(),
      opening: _vpn.openRelay(link, engine: engineFor(engineMode)),
      onUnusable: () {
        if (identical(_held[key], held)) _held.remove(key);
      },
    );
    return held;
  }
}

typedef _RelayKey = (String link, EngineMode engineMode);

/// A relay being opened or open, and the route it gives.
class _HeldRelay {
  _HeldRelay({
    required this.openedAt,
    required Future<Result<ServerRelay, RelayFailure>> opening,
    required void Function() onUnusable,
  }) {
    _relay = _resolve(opening);
    route = _routeOf(onUnusable);
  }

  final DateTime openedAt;
  late final Future<ServerRelay?> _relay;
  late final Future<UpdateRoute> route;

  Future<ServerRelay?> _resolve(
    Future<Result<ServerRelay, RelayFailure>> opening,
  ) async {
    try {
      return switch (await opening) {
        Ok(:final value) => value,
        Err() => null,
      };
    } on Object {
      // A relay that did not open is the same refusal whatever the plugin said,
      // and its message may name the link.
      return null;
    }
  }

  Future<UpdateRoute> _routeOf(void Function() onUnusable) async {
    final relay = await _relay;
    if (relay != null) {
      switch (ProxyAddress.parse(relay.address)) {
        case Ok(:final value):
          return ProxiedUpdates(value);
        case Err():
          await close();
      }
    }
    onUnusable();
    return const UnusableUpdateRoute();
  }

  Future<void> close() async {
    try {
      await (await _relay)?.close();
    } on Object {
      // A relay the core closed on its own is already gone.
    }
  }
}
