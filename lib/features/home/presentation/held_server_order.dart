// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/server_choice.dart';
import '../application/home_notifier.dart';

/// How a list of servers is ranked: [HeldServerOrder.rankedByPing]'s shape,
/// which a widget below the page takes.
typedef RankedByPing =
    List<SavedServer> Function(Object? key, List<SavedServer> servers);

/// A list of servers ranked by ping that does not move when one server's ping
/// lands: «Check ping» leaves the row under the finger or the pointer where it
/// is, during the measure and after it (flow S, step 18).
///
/// [rankedByPing] is the one place a list takes its order from. It remembers the
/// order each list was drawn in; when one server's ping starts, that order is
/// held for the lists that were drawn. A measure of a whole provider or of every
/// provider ranks them again, and so does [releaseHeldOrder], which a search
/// calls. A list is told apart by its [rankedByPing] key.
mixin HeldServerOrder<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  final _drawn = <Object?, List<int>>{};
  Map<Object?, List<int>>? _held;

  /// The order lists are held in, or null while they rank by ping. The same
  /// map stays until a hold starts or ends, so a caller can tell the two apart
  /// without reading the ids.
  Map<Object?, List<int>>? get heldServerOrder => _held;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      homeControllerProvider.select((state) => state.pingingServers.isNotEmpty),
      (_, pinging) => _held ??= pinging ? {..._drawn} : null,
    );
    ref.listenManual(
      homeControllerProvider.select(
        (state) => state.pinging.isNotEmpty || state.pingingEveryProvider,
      ),
      (_, measuring) {
        if (!measuring || _held == null) return;
        _held = null;
        setState(() {});
      },
    );
  }

  void releaseHeldOrder() => _held = null;

  /// [servers] fastest first, or in the order held for [key]; a server that was
  /// not in it follows.
  List<SavedServer> rankedByPing(Object? key, List<SavedServer> servers) {
    final ranked = serversByPing(servers);
    final held = _held?[key];
    if (held == null) {
      _drawn[key] = [for (final server in ranked) server.id];
      return ranked;
    }

    final byId = {for (final server in ranked) server.id: server};
    return [
      for (final id in held)
        if (byId.remove(id) case final server?) server,
      ...byId.values,
    ];
  }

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
    ranked: rankedByPing('search', [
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
