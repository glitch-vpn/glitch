// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/ui/row_order_hold.dart';
import '../../../core/ui/row_order_move.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/server_choice.dart';
import '../application/home_notifier.dart';

/// How a list of servers is ranked: [HeldServerOrder.rankedByPing]'s shape,
/// which a widget below the page takes.
typedef RankedByPing =
    List<SavedServer> Function(Object? key, List<SavedServer> servers);

const _acrossProviders = 'search';

/// What a list was ranked by, kept across a tablet turn without carrying the
/// movement of the rows into the new page.
class ServerOrderHistory {
  final _drawn = <Object?, _DrawnOrder>{};
  final _checked = <int>{};
}

/// A list of servers ranked by ping that does not move when one server's ping
/// lands: «Check ping» leaves the row under the finger or the pointer where it
/// is, during the measure and after it (flow S, step 18).
///
/// [rankedByPing] is the one place a list takes its order from, and this the one
/// owner of when that order is a new one. It remembers what each list was ranked
/// by last. Where the servers rank otherwise and only those checked one by one
/// have another ping, the order drawn is held. A measure of a whole provider or of
/// every provider ranks them again, and a search does through [rankAnew]. A list
/// is told apart by its [rankedByPing] key.
///
/// A new order that comes while somebody is at a row ([RowOrderHold]) waits
/// until they are not. As it comes [rowOrderClock] begins, which every list below
/// this state reads by itself.
mixin HeldServerOrder<T extends ConsumerStatefulWidget> on ConsumerState<T>
    implements RowOrderOwner {
  late final orderHistory = ServerOrderHistory();

  Map<Object?, _DrawnOrder> get _drawn => orderHistory._drawn;

  /// The servers checked one by one since the last measure of many.
  Set<int> get _checked => orderHistory._checked;
  bool _waitingForProviders = false;

  @override
  final rowOrderClock = RowOrderClock();

  /// Another number each time the lists are to be ranked again over the same
  /// servers, for a caller that keeps what it was given.
  int get serverRanking => _ranking;
  int _ranking = 0;

  /// A new order waits for [RowOrderHold].
  bool _waits = false;

  @override
  void initState() {
    super.initState();
    RowOrderHold.instance.addListener(_onLetGo);
    // Its answer takes a while, and the first new order may be the first to ask.
    ref.listenManual(reduceMotionProvider, (_, _) {});
    ref.listenManual(
      homeControllerProvider.select((state) => state.pingingServers),
      (_, pinging) => _noteChecks(pinging),
      fireImmediately: true,
    );
    ref.listenManual(
      homeControllerProvider.select(
        (state) => state.pinging.isNotEmpty || state.pingingEveryProvider,
      ),
      (_, measuring) {
        if (measuring) return;
        // A refused run has no write to invalidate the cached order.
        if (_checked.isNotEmpty) {
          _checked.clear();
          setState(() => _ranking++);
        }
        _finishAcrossProviders();
      },
    );
    // The last provider's write can reach the list after the run ends.
    ref.listenManual(unstoredPingsProvider.select((pings) => pings.isEmpty), (
      _,
      empty,
    ) {
      if (empty) {
        _finishAcrossProviders();
      } else {
        // A check queued during Ping all has now produced its own answer.
        _noteChecks(ref.read(homeControllerProvider).pingingServers);
      }
    });
  }

  void _noteChecks(Set<int> servers) {
    final home = ref.read(homeControllerProvider);
    if (home.pinging.isEmpty && !home.pingingEveryProvider) {
      _checked.addAll(servers);
    }
  }

  void _finishAcrossProviders() {
    if (!_waitingForProviders ||
        ref.read(homeControllerProvider).pingingEveryProvider ||
        !ref.read(unstoredPingsProvider).isEmpty) {
      return;
    }
    _waitingForProviders = false;
    setState(() => _ranking++);
  }

  @override
  void dispose() {
    RowOrderHold.instance.removeListener(_onLetGo);
    rowOrderClock.dispose();
    super.dispose();
  }

  /// A press that let the rows go is answered first, and a drag may let them
  /// scroll on.
  void _onLetGo() {
    if (!_waits) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_waits || RowOrderHold.instance.isHeld) return;
      setState(() {
        _waits = false;
        _ranking++;
      });
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Lists what follows as a list seen for the first time: a search has other
  /// servers to show, and none of them goes anywhere.
  void rankAnew() {
    _drawn.clear();
    _waitingForProviders = false;
    _waits = false;
    _ranking++;
  }

  /// [servers] fastest first, or in the order held for [key]; a server that was
  /// not in it follows.
  List<SavedServer> rankedByPing(Object? key, List<SavedServer> servers) {
    final ranked = serversByPing(servers);
    final drawn = _drawn[key];
    if (drawn == null) {
      _drawn[key] = _DrawnOrder(ranked);
      return ranked;
    }
    if (keepsOrder(drawn.ids, [for (final server in ranked) server.id])) {
      _drawn[key] = _DrawnOrder(ranked);
      return ranked;
    }

    if ((key == _acrossProviders || key == GroupKey.favourites) &&
        (_waitingForProviders ||
            ref.read(homeControllerProvider).pingingEveryProvider)) {
      _waitingForProviders = true;
      return drawn.hold(ranked);
    }
    final pinged = drawn.pingedAmong(ranked);
    final checkedAlone = pinged.isNotEmpty && pinged.every(_checked.contains);
    if (!checkedAlone && !RowOrderHold.instance.isHeld) {
      _drawn[key] = _DrawnOrder(ranked);
      if (pinged.isNotEmpty) _beginNewOrder();
      return ranked;
    }
    _waits |= !checkedAlone;
    return drawn.hold(ranked);
  }

  void _beginNewOrder() => rowOrderClock.begin(
    moves:
        !ref.read(reduceMotionProvider) &&
        !MediaQuery.disableAnimationsOf(context),
  );

  /// The members of [group] that match [query], ranked as [rankedByPing] ranks
  /// the list drawn from [group].
  List<GroupMember> rankedMembers(
    GroupKey group,
    List<GroupMember> members,
    String query,
  ) {
    final words = queryWords(query);
    final memberOf = {for (final member in members) member.server.id: member};
    return [
      for (final server in rankedByPing(group, [
        for (final member in members)
          if (serverMatchesQuery(member.server, words)) member.server,
      ]))
        memberOf[server.id]!,
    ];
  }
}

/// The order a list was drawn in, and the pings that gave it.
class _DrawnOrder {
  _DrawnOrder(List<SavedServer> ranked)
    : ids = [for (final server in ranked) server.id],
      _pings = {for (final server in ranked) server.id: _ping(server)};

  List<int> ids;
  final Map<int, (bool, int?)> _pings;

  static (bool, int?) _ping(SavedServer server) => (
    pingFailed(server),
    server.lastPingMs,
  );

  /// Those of [servers] with another ping.
  List<int> pingedAmong(List<SavedServer> servers) => [
    for (final server in servers)
      if (_pings.containsKey(server.id) && _pings[server.id] != _ping(server))
        server.id,
  ];

  /// [ranked] in this order, and after it those that came since.
  List<SavedServer> hold(List<SavedServer> ranked) {
    final byId = {for (final server in ranked) server.id: server};
    final held = [
      for (final id in ids)
        if (byId.remove(id) case final server?) server,
      ...byId.values,
    ];
    for (final server in byId.values) {
      _pings[server.id] = _ping(server);
    }
    ids = [for (final server in held) server.id];
    return held;
  }
}

/// A shelf keeps the outlined rows of the open list only. Its display copy
/// never feeds the stored selection or the balancer.
class ShelfGroups {
  List<ServerGroup>? _source;
  List<ServerGroup>? _shown;
  GroupKey? _open;

  /// The stored choice can move to Auto while the user is still in this list.
  GroupKey? get keepOpen {
    final key = _open;
    if (key == null) return null;
    final group = groupIn(_source!, key);
    return group != null && !group.kind.hasSubscription && group.members.isEmpty
        ? key
        : null;
  }

  AsyncValue<List<ServerGroup>> watch(WidgetRef ref, Object? tile) {
    final previous = _shown;
    final listed =
        tile is GroupKey && previous != null ? groupIn(previous, tile) : null;
    final open =
        listed != null && !listed.kind.hasSubscription ? listed.key : null;
    final stored = ref.watch(serverGroupsProvider(byLastUse: true, open: open));
    final groups = stored.value;
    if (groups == null) return stored;
    if (identical(_source, groups) && _open == open) return AsyncData(_shown!);
    _source = groups;
    _open = open;
    _shown = groups;
    if (previous == null || open != GroupKey.favourites) return stored;

    final before = groupIn(previous, GroupKey.favourites);
    final current = groupIn(groups, GroupKey.favourites);
    if (before == null || current == null) return stored;
    final members = membersKeepingUnmarked(current, groups, {
      for (final member in before.members) member.server.id,
    });
    if (members.length == current.members.length) return stored;
    _shown = [
      for (final group in groups)
        if (group == current)
          ServerGroup(key: group.key, kind: group.kind, members: members)
        else
          group,
    ];
    return AsyncData(_shown!);
  }
}

/// The members of [group] and the servers unstarred in the list drawn from it,
/// which a group of references no longer holds. They keep their place, with
/// the outline, until the list is left: the rows under a finger or a pointer do
/// not jump, and the same star puts the mark back.
List<GroupMember> membersKeepingUnmarked(
  ServerGroup group,
  List<ServerGroup> every,
  Set<int> unmarkedIds,
) {
  if (unmarkedIds.isEmpty) return group.members;
  final held = {for (final member in group.members) member.server.id};
  return [
    ...group.members,
    for (final owner in every)
      for (final member in owner.members)
        if (!member.isReference &&
            unmarkedIds.contains(member.server.id) &&
            !held.contains(member.server.id))
          ReferencedMember(server: member.server, owner: member.owner),
  ];
}

/// The servers of [group] that match [query], in the order [rankedByPing] gives
/// the list drawn from [group].
List<SavedServer> serversMatchingIn(
  ServerGroup group,
  String query,
  RankedByPing rankedByPing,
) {
  final words = queryWords(query);
  return rankedByPing(group.key, [
    for (final server in group.servers)
      if (serverMatchesQuery(server, words)) server,
  ]);
}

/// The servers of every provider that match [query], ranked as one list, and the
/// provider's group each is found in.
({List<SavedServer> ranked, Map<int, ServerGroup> groupOf})
serversMatchingEverywhere(
  List<ServerGroup> groups,
  String query,
  RankedByPing rankedByPing,
) {
  final providerGroups = [
    for (final group in groups)
      if (group.provider != null) group,
  ];
  final words = queryWords(query);
  return (
    ranked: rankedByPing(_acrossProviders, [
      for (final group in providerGroups)
        for (final server in group.servers)
          if (serverMatchesQuery(server, words)) server,
    ]),
    groupOf: {
      for (final group in providerGroups)
        for (final server in group.servers) server.id: group,
    },
  );
}
