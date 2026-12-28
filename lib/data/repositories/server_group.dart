// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/app_database.dart';
import '../db/tables.dart';
import 'config_repository.dart';

/// What names a group: a provider's row, or the built-in Favourites. A group's
/// Auto is chosen by this key, so the key is what the choice stores.
sealed class GroupKey {
  const GroupKey();

  static const favourites = FavouritesGroupKey();

  /// The kind of a built-in group; null for a provider's, whose kind is its
  /// row's.
  ServerGroupKind? get builtInKind;

  bool get isBuiltIn => builtInKind != null;

  bool get isOfferedAsRouteTarget =>
      builtInKind?.isOfferedAsRouteTarget ?? true;

  bool get poolsAcrossProviders => builtInKind?.poolsAcrossProviders ?? false;
}

final class ProviderGroupKey extends GroupKey {
  const ProviderGroupKey(this.providerId);

  final int providerId;

  @override
  ServerGroupKind? get builtInKind => null;

  @override
  bool operator ==(Object other) =>
      other is ProviderGroupKey && other.providerId == providerId;

  @override
  int get hashCode => Object.hash(ProviderGroupKey, providerId);

  @override
  String toString() => 'ProviderGroupKey($providerId)';
}

final class FavouritesGroupKey extends GroupKey {
  const FavouritesGroupKey();

  @override
  ServerGroupKind get builtInKind => ServerGroupKind.favourites;

  @override
  bool operator ==(Object other) => other is FavouritesGroupKey;

  @override
  int get hashCode => (FavouritesGroupKey).hashCode;

  @override
  String toString() => 'GroupKey.favourites';
}

/// Sets a group's parameters; the rest of what a group does is the same code.
enum ServerGroupKind {
  /// A subscription's group: refreshed, with details, deletable.
  subscription,

  /// The user's own servers («Мои серверы»): no subscription, renamable.
  user,

  /// The built-in group of the starred servers of every provider.
  favourites;

  bool get hasSubscription => this == subscription;

  /// Whether the pulse of the group's head reads «Ping all», its members being
  /// several providers' servers, rather than «Check ping».
  bool get labelsPingAll => this == favourites;

  /// Whether each row names the provider that owns its server.
  bool get namesOwnerOnRows => this == favourites;

  bool get isRenamable => this == user;

  /// Whether Route to and Download updates offer the group.
  bool get isOfferedAsRouteTarget => this != favourites;

  /// Whether the members may come from several providers for routing scope.
  bool get poolsAcrossProviders => this == favourites;
}

/// A server in a group: one the group owns, or a reference to one another group
/// owns. Either way [owner] is the provider whose row holds the server.
sealed class GroupMember {
  const GroupMember({required this.server, required this.owner});

  final SavedServer server;
  final ConfigProvider owner;

  bool get isReference => this is ReferencedMember;

  /// A favourite kept in its list after its star was removed, until the list is
  /// left: the one place that says which lines are held, so each list draws
  /// them the same way.
  bool get heldUnstarred => isReference && !server.favourite;
}

/// The servers of [candidates] a new session or a download may take. The ones
/// kept only for the running session are left out while there are others: a pool
/// of nothing would end a VPN that works.
Iterable<SavedServer> serversToPool(Iterable<SavedServer> candidates) {
  final listed = _stillListed(candidates);
  return listed.isEmpty ? candidates : listed;
}

Iterable<SavedServer> _stillListed(Iterable<SavedServer> servers) =>
    servers.where((server) => !server.pendingRemoval);

/// [sources] with the servers [serversToPool] takes of all of them together, so
/// one source's kept servers are left out where another source has listed ones.
List<ProviderWithServers> sourcesToPool(List<ProviderWithServers> sources) {
  if (_stillListed(sources.expand((source) => source.servers)).isEmpty) {
    return sources;
  }
  return [
    for (final source in sources)
      ProviderWithServers(
        provider: source.provider,
        servers: _stillListed(source.servers).toList(),
      ),
  ];
}

/// Pasted into the group, or synced from its subscription.
final class OwnMember extends GroupMember {
  const OwnMember({required super.server, required super.owner});
}

/// Held by the server's key and gone when its owner drops the server.
final class ReferencedMember extends GroupMember {
  const ReferencedMember({required super.server, required super.owner});
}

/// Reads which servers a group holds by reference. One place reads the mark, so
/// a later table of memberships replaces it without the groups noticing.
abstract interface class ReferenceMembership {
  List<ReferencedMember> referencesIn(List<ProviderWithServers> sources);
}

/// The starred servers of every provider, in the store's order.
final class FavouriteMarks implements ReferenceMembership {
  const FavouriteMarks();

  @override
  List<ReferencedMember> referencesIn(List<ProviderWithServers> sources) => [
    for (final source in sources)
      for (final server in source.servers)
        if (server.favourite)
          ReferencedMember(server: server, owner: source.provider),
  ];
}

/// One group of servers as the interface reads it.
class ServerGroup {
  const ServerGroup({
    required this.key,
    required this.kind,
    required this.members,
    this.provider,
  });

  final GroupKey key;
  final ServerGroupKind kind;
  final List<GroupMember> members;

  /// The row of a group that has one, which is every group but Favourites.
  final ConfigProvider? provider;

  /// The members' servers. A list of thousands is read from many rows, and
  /// building it on every read allocates it again, so the first read is kept.
  /// The list sits beside the group: a const group cannot hold it. It cannot
  /// be changed: the one list is shared by every reader.
  List<SavedServer> get servers =>
      _serversOf[this] ??= List.unmodifiable([
        for (final member in members) member.server,
      ]);

  static final Expando<List<SavedServer>> _serversOf = Expando();

  /// The members but those held in the list after their star was removed.
  Iterable<GroupMember> get _candidates =>
      members.where((member) => !member.heldUnstarred);

  bool get hasPingCandidates => _candidates.isNotEmpty;

  bool get offersAuto =>
      serversToPool(
        _candidates.map((member) => member.server),
      ).skip(1).isNotEmpty;

  /// The members Auto may pick, as each owner's slice, in the shape the
  /// connect's pool takes.
  List<ProviderWithServers> get poolSources {
    final byOwner = <int, List<SavedServer>>{};
    final owners = <int, ConfigProvider>{};
    for (final member in _candidates) {
      owners.putIfAbsent(member.owner.id, () => member.owner);
      byOwner.putIfAbsent(member.owner.id, () => []).add(member.server);
    }
    return sourcesToPool([
      for (final entry in owners.entries)
        ProviderWithServers(
          provider: entry.value,
          servers: byOwner[entry.key]!,
        ),
    ]);
  }
}

/// The group [key] names among [sources], or null when none: a provider that
/// is gone. Favourites is always one, empty when nothing is starred.
ServerGroup? serverGroupFor(
  GroupKey key,
  List<ProviderWithServers> sources, {
  ReferenceMembership favourites = const FavouriteMarks(),
}) =>
    serverGroupsOf(
      sources,
      favourites: favourites,
    ).where((group) => group.key == key).firstOrNull;

/// The group [key] names among already built [groups], or null.
ServerGroup? groupIn(List<ServerGroup> groups, GroupKey key) =>
    groups.where((group) => group.key == key).firstOrNull;

/// A subscription keeps its Update action even when it has no servers.
bool hasProviderGroup(ProviderWithServers source) =>
    source.provider.kind == ProviderKind.subscription ||
    source.servers.isNotEmpty;

/// Visibility is independent of membership. Hidden groups retain their stored
/// order, and a row kept for Undo never adds a server to a pool.
List<ServerGroup> listedServerGroups(
  List<ProviderWithServers> sources, {
  required GroupKey? open,
  required bool favouritesInUse,
  required bool undoOffered,
}) {
  final groups = serverGroupsOf([
    for (final source in sources)
      if (hasProviderGroup(source) ||
          undoOffered ||
          open == ProviderGroupKey(source.provider.id))
        source,
  ]);
  if (open != GroupKey.favourites && !favouritesInUse) {
    groups.removeWhere(
      (group) => group.key == GroupKey.favourites && group.members.isEmpty,
    );
  }
  return groups;
}

/// All groups, including empty ones, for resolving stored choices.
/// Auto across all is not a group.
List<ServerGroup> serverGroupsOf(
  List<ProviderWithServers> sources, {
  ReferenceMembership favourites = const FavouriteMarks(),
}) {
  return [
    ServerGroup(
      key: GroupKey.favourites,
      kind: ServerGroupKind.favourites,
      members: favourites.referencesIn(sources),
    ),
    for (final source in sources)
      ServerGroup(
        key: ProviderGroupKey(source.provider.id),
        kind:
            source.provider.kind == ProviderKind.subscription
                ? ServerGroupKind.subscription
                : ServerGroupKind.user,
        provider: source.provider,
        members: [
          for (final server in source.servers)
            OwnMember(server: server, owner: source.provider),
        ],
      ),
  ];
}
