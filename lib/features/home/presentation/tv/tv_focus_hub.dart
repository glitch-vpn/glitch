// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Where the D-pad can stand on Home.
enum TvZone {
  /// An item of the navigation; the key is its `ShellDestination`.
  pill,

  /// Connect, whatever it wears.
  connect,

  /// A tile of the shelf; the key is the tile's id.
  tile,
  addTile,

  /// Refresh and ping for the open pool.
  update,
  ping,

  /// The provider's Auto, pinned under the head.
  auto,

  /// A country of the column; the key is its code.
  country,

  /// A server row, its favourite button and its ping button; the key is the
  /// server's id.
  server,
  favourite,
  serverPing,

  /// Update and Delete of a subscription with no servers.
  fetchServers,
  deleteSubscription,

  /// The empty state's one button.
  addConfig,

  /// The failure card's one button, shown where the groups could not be read.
  retry,
}

@immutable
class TvSpot {
  const TvSpot(this.zone, [this.key]);

  final TvZone zone;
  final Object? key;

  /// Whether the spot belongs to the open pool's pane.
  bool get inPane => switch (zone) {
    TvZone.update ||
    TvZone.ping ||
    TvZone.auto ||
    TvZone.country ||
    TvZone.server ||
    TvZone.favourite ||
    TvZone.serverPing ||
    TvZone.fetchServers ||
    TvZone.deleteSubscription => true,
    _ => false,
  };

  /// The shelf gives its space to the rows below the pool controls.
  bool get foldsShelf => zone == TvZone.country || onServerRow;

  /// A spot on a server row or on one of its two buttons.
  bool get onServerRow =>
      zone == TvZone.server ||
      zone == TvZone.favourite ||
      zone == TvZone.serverPing;

  @override
  bool operator ==(Object other) =>
      other is TvSpot && other.zone == zone && other.key == key;

  @override
  int get hashCode => Object.hash(zone, key);

  @override
  String toString() => 'TvSpot($zone, $key)';
}

/// The focus nodes of Home, one per [TvSpot], and the spot that holds the
/// primary focus. Moving is by spot: the page decides where an arrow goes and
/// the hub puts the focus there.
class TvFocusHub extends ChangeNotifier {
  final _nodes = <TvSpot, FocusNode>{};
  TvSpot? _current;

  /// Where the focus stands, or null while it is outside Home.
  TvSpot? get current => _current;

  bool isCurrent(TvSpot spot) => _current == spot;

  FocusNode node(TvSpot spot) => _nodes.putIfAbsent(spot, () {
    final node = FocusNode(debugLabel: spot.toString());
    node.addListener(() {
      if (node.hasPrimaryFocus && _current != spot) {
        _current = spot;
        notifyListeners();
      } else if (!node.hasFocus && _current == spot) {
        _current = null;
        notifyListeners();
      }
    });
    return node;
  });

  /// Whether [spot] is built, which is when it can take the focus at once. A
  /// node keeps its context after its widget has gone, so the parent, which a
  /// widget that leaves the tree takes away, is what tells.
  bool isMounted(TvSpot spot) {
    final node = _nodes[spot];
    return node?.context != null && node?.parent != null;
  }

  void go(TvSpot spot) => node(spot).requestFocus();

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }
}
