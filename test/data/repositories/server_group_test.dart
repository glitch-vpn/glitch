// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';

import '../../support/fixtures.dart';

void main() {
  final gemini = subscriptionProvider(2, 'Gemini');
  final own = savedServer(1, 'Own', favourite: true);
  final plain = savedServer(2, 'Plain');
  final starred = savedServer(3, 'Starred', providerId: 2, favourite: true);

  List<ProviderWithServers> sources({bool star = true}) => [
    ProviderWithServers(
      provider: manualProvider,
      servers: [own.copyWith(favourite: star), plain],
    ),
    ProviderWithServers(
      provider: gemini,
      servers: [starred.copyWith(favourite: star)],
    ),
  ];

  test('every provider is a group of its own servers, in order', () {
    final groups = serverGroupsOf(sources(star: false)).skip(1).toList();

    expect(
      [for (final g in groups) g.key],
      [const ProviderGroupKey(1), const ProviderGroupKey(2)],
    );
    expect(
      [for (final g in groups) g.kind],
      [ServerGroupKind.user, ServerGroupKind.subscription],
    );
    expect(groups.first.members.every((m) => !m.isReference), isTrue);
    expect([for (final s in groups.last.servers) s.id], [3]);
  });

  test('Favourites stands first and references the starred servers', () {
    final groups = serverGroupsOf(sources());
    final favourites = groups.first;

    expect(
      [for (final g in groups) g.key],
      [
        GroupKey.favourites,
        const ProviderGroupKey(1),
        const ProviderGroupKey(2),
      ],
    );
    expect(favourites.kind, ServerGroupKind.favourites);
    expect(favourites.members.every((m) => m.isReference), isTrue);
    expect([for (final m in favourites.members) m.server.id], [1, 3]);
    expect([for (final m in favourites.members) m.owner.id], [1, 2]);
  });

  test('Favourites is a group while nothing is starred, with no members', () {
    final favourites = serverGroupsOf(sources(star: false)).first;

    expect(favourites.key, GroupKey.favourites);
    expect(favourites.members, isEmpty);
    expect(favourites.poolSources, isEmpty);
  });

  test('a reference goes when its owner drops the server', () {
    final after = [
      ProviderWithServers(provider: manualProvider, servers: [plain]),
      ProviderWithServers(provider: gemini, servers: [starred]),
    ];

    expect(serverGroupsOf(after).first.servers.map((s) => s.id), [3]);
  });

  test('a group hands the pool each owner its own slice', () {
    final pool = serverGroupsOf(sources()).first.poolSources;

    expect([for (final s in pool) s.provider.id], [1, 2]);
    expect(
      [for (final s in pool) s.servers.map((x) => x.id).toList()],
      [
        [1],
        [3],
      ],
    );
  });

  test('each kind sets what its group offers', () {
    expect(
      {
        for (final kind in ServerGroupKind.values)
          kind: (
            kind.hasSubscription,
            kind.namesOwnerOnRows,
            kind.isRenamable,
            kind.isOfferedAsRouteTarget,
            kind.poolsAcrossProviders,
          ),
      },
      {
        ServerGroupKind.subscription: (true, false, false, true, false),
        ServerGroupKind.user: (false, false, true, true, false),
        ServerGroupKind.favourites: (false, true, false, false, true),
      },
    );
  });

  test('the servers of a group are one list that cannot be changed', () {
    final group = serverGroupsOf(sources()).last;
    final servers = group.servers;

    expect(identical(servers, group.servers), isTrue);
    expect(() => servers.add(servers.first), throwsUnsupportedError);
  });

  test('a key reads the kind of a built-in group, and a provider has none', () {
    expect(GroupKey.favourites.builtInKind, ServerGroupKind.favourites);
    expect(GroupKey.favourites.isOfferedAsRouteTarget, isFalse);
    expect(GroupKey.favourites.poolsAcrossProviders, isTrue);
    expect(const ProviderGroupKey(1).builtInKind, isNull);
    expect(const ProviderGroupKey(1).isOfferedAsRouteTarget, isTrue);
    expect(const ProviderGroupKey(1).poolsAcrossProviders, isFalse);
  });
}
