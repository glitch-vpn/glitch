// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../../core/result.dart';
import '../vpn/engine_support.dart';
import '../db/tables.dart' show UpdateRouteChoice;
import '../vpn/server_relay.dart';
import '../vpn/vpn_service.dart';
import 'update_route.dart';

/// Turns a server's link into a route that downloads leave through, keeping the
/// relay it opened for the next download.
///
/// One relay is kept per link and engine. It is reused for [reuseWindow], which
/// stays well inside [ServerRelay.idle]: the core closes a relay nobody
/// connected to, and a download must not be handed one that is about to go. A
/// later request opens another and stops handing out the one it replaces, and
/// concurrent requests for one link share the open that is under way.
///
/// A relay that is no longer handed out is retired, never closed on the spot: a
/// download may still hold its connection, and the core closes the relay once it
/// has been idle for [ServerRelay.idle]. A retired relay is closed here only once
/// it has been retired that long, so it does not hold one of the core's few
/// relay slots past its use; [close] ends every one that is left.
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
  final _retired = <_HeldRelay, DateTime>{};

  /// The route through [link], on the engine [engineMode] pins. A relay the core
  /// will not open, or whose address reads as none, is [UnusableUpdateRoute]: a
  /// download never goes round the server it was asked to go through.
  Future<UpdateRoute> routeThrough(String link, EngineMode engineMode) {
    _closeLongRetired();
    final key = (link, engineMode);
    var held = _held[key];
    if (held != null && _now().difference(held.openedAt) >= reuseWindow) {
      _retire(held);
      held = null;
    }
    return (_held[key] = held ?? _open(key)).route;
  }

  /// Stops handing out the relay [route] came from, after a download through it
  /// failed, so the next request opens another. The relay stays open for
  /// any other download on it, and a route already replaced changes nothing.
  void discard(UpdateRoute route) {
    for (final entry in _held.entries.toList()) {
      if (identical(entry.value.resolved, route)) {
        _held.remove(entry.key);
        _retire(entry.value);
      }
    }
  }

  /// Closes every relay, the retired ones included.
  Future<void> close() async {
    final all = [..._held.values, ..._retired.keys];
    _held.clear();
    _retired.clear();
    await Future.wait(all.map((held) => held.close()));
  }

  void _retire(_HeldRelay held) => _retired[held] = _now();

  void _closeLongRetired() {
    final now = _now();
    final done = [
      for (final entry in _retired.entries)
        if (now.difference(entry.value) >= ServerRelay.idle) entry.key,
    ];
    for (final held in done) {
      _retired.remove(held);
      unawaited(held.close());
    }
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

  /// The route once the relay is open, the one object every request is given.
  UpdateRoute? resolved;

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
          return resolved = RelayedUpdates(value);
        case Err():
          await close();
      }
    }
    onUnusable();
    return const UnusableUpdateRoute(UpdateRouteChoice.server);
  }

  Future<void> close() async {
    try {
      await (await _relay)?.close();
    } on Object {
      // A relay the core closed on its own is already gone.
    }
  }
}
