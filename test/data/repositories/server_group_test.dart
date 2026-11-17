// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';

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
    final groups = serverGroupsOf(sources(star: false));

    expect(
      [for (final g in groups) g.key],
      [const ProviderGroupKey(1), const ProviderGroupKey(2)],
    );
    expect(
      [for (final g in groups) g.kind],
      [ServerGroupKind.user, ServerGroupKind.subscription],
    );
    expect(groups.first.title, manualProvider.name);
    expect(groups.first.members.every((m) => !m.isReference), isTrue);
    expect([for (final s in groups.last.servers) s.id], [3]);
  });

  test('Favourites follows the groups and references the starred servers', () {
    final groups = serverGroupsOf(sources());
    final favourites = groups.last;

    expect(favourites.key, GroupKey.favourites);
    expect(favourites.kind, ServerGroupKind.favourites);
    expect(favourites.members.every((m) => m.isReference), isTrue);
    expect([for (final m in favourites.members) m.server.id], [1, 3]);
    expect([for (final m in favourites.members) m.owner.id], [1, 2]);
  });

  test('Favourites is not a group while nothing is starred', () {
    expect(
      serverGroupsOf(sources(star: false)).map((g) => g.key),
      isNot(contains(GroupKey.favourites)),
    );
  });

  test('a reference goes when its owner drops the server', () {
    final after = [
      ProviderWithServers(provider: manualProvider, servers: [plain]),
      ProviderWithServers(provider: gemini, servers: [starred]),
    ];

    expect(serverGroupsOf(after).last.servers.map((s) => s.id), [3]);
  });

  test('a group hands the pool each owner its own slice', () {
    final pool = serverGroupsOf(sources()).last.poolSources;

    expect([for (final s in pool) s.provider.id], [1, 2]);
    expect(
      [for (final s in pool) s.servers.map((x) => x.id).toList()],
      [
        [1],
        [3],
      ],
    );
  });

  test('the kind sets what the group offers', () {
    expect(ServerGroupKind.favourites.isRenamable, isFalse);
    expect(ServerGroupKind.favourites.isOfferedAsRouteTarget, isFalse);
    expect(ServerGroupKind.favourites.namesOwnerOnRows, isTrue);
    expect(ServerGroupKind.subscription.hasSubscription, isTrue);
    expect(ServerGroupKind.user.hasSubscription, isFalse);
  });
}
