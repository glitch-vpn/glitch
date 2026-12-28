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
/// One relay is kept per link and engine: every download through that server
/// shares it for as long as one is on it, and it is reused for [reuseWindow]
/// after the last. Two at once would each greet a WireGuard or AmneziaWG server
/// with the same keys, and it answers only the last to greet it. The window stays
/// well inside [ServerRelay.idle], after which the core closes a relay nobody is
/// connected to: a download must not be handed one that is about to go.
///
/// Whoever asked for a route gives it back with [letGo], and no relay is closed
/// under a download.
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

  /// Those handed out no more that a download is still on.
  final _dropped = <_HeldRelay>{};

  /// The route through [link], on the engine [engineMode] pins. A relay the core
  /// will not open, or whose address reads as none, is [UnusableUpdateRoute]: a
  /// download never goes round the server it was asked to go through.
  Future<UpdateRoute> routeThrough(String link, EngineMode engineMode) {
    final key = (link, engineMode);
    var held = _held[key];
    if (held != null &&
        held.users == 0 &&
        _now().difference(held.freeSince) >= reuseWindow) {
      unawaited(held.close());
      held = null;
    }
    final given = _held[key] = held ?? _open(key);
    given.users++;
    return given.route;
  }

  /// Takes back [route] from a download that is done with it. The last one done
  /// closes the relay where its download [failed], so the next request opens
  /// another, and where it is not to be [kept].
  void letGo(UpdateRoute route, {bool failed = false, bool kept = true}) {
    for (final held in [..._held.values, ..._dropped]) {
      if (!identical(held.resolved, route)) continue;
      if (--held.users > 0) return;
      held.freeSince = _now();
      if (!_dropped.remove(held)) {
        if (!failed && kept) return;
        _held.removeWhere((_, other) => identical(other, held));
      }
      unawaited(held.close());
      return;
    }
  }

  /// Hands out no relay there is: whoever carried them has ended them, or what
  /// they were opened under has changed. With [butInUse] one that a download is
  /// on stays.
  void dropAll({bool butInUse = false}) {
    _held.removeWhere((_, held) {
      if (held.users == 0) {
        unawaited(held.close());
      } else if (butInUse) {
        return false;
      } else {
        _dropped.add(held);
      }
      return true;
    });
  }

  /// Closes every relay, whoever is on it.
  Future<void> close() async {
    final all = [..._held.values, ..._dropped];
    _held.clear();
    _dropped.clear();
    await Future.wait(all.map((held) => held.close()));
  }

  _HeldRelay _open((String, EngineMode) key) {
    final (link, engineMode) = key;
    late final _HeldRelay held;
    held = _HeldRelay(
      freeSince: _now(),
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
    required this.freeSince,
    required Future<Result<ServerRelay, RelayFailure>> opening,
    required void Function() onUnusable,
  }) {
    _relay = _resolve(opening);
    route = _routeOf(onUnusable);
  }

  /// The downloads on this relay.
  int users = 0;

  /// Since when none is.
  DateTime freeSince;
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
