// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/format/deadline.dart' show DeadlineTone;
import '../../../core/l10n/provider_fact_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/subscription_tones.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/config_repository.dart'
    show ProviderWithServers;
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_choice.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/live_node.dart' show allServers;
import 'tv/tv_shelf.dart' show TvTile;

/// The Auto tile's id on the shelf; a group's tile is its [GroupKey].
const autoTileId = 'auto';

/// What the shelf of Home holds, on the television and the tablet alike: Auto
/// across every provider, then each group in the order given.
///
/// [menuOf] is a group's options on its tile, which the caller wires to its own
/// way of opening details and asking before a delete.
List<TvTile> shelfTiles(
  BuildContext context, {
  required List<ServerGroup> groups,
  required Map<int, SubscriptionWithProvider> subscriptions,
  required HomeState home,
  required DateTime now,
  required List<GlitchMenuItem>? Function(ServerGroup group, String name)
  menuOf,
}) {
  final translations = context.t;
  final tokens = context.tokens;
  final every = allServers(groups);
  final chosenGroup = _chosenGroup(groups, home);

  return [
    if (every.isNotEmpty)
      TvTile(
        id: autoTileId,
        nameFromData: false,
        wrapMeta: true,
        icon: tokens.icons.vpnLock,
        name: translations.serverSelection.auto.title,
        meta: translations.serverSelection.auto.allProviders,
        metaColor: tokens.colors.mutedFg,
        pingMilliseconds: bestPingOf(every),
        chosen: home.selectedAllProviders,
      ),
    for (final group in groups)
      _groupTile(
        context,
        group,
        group.provider == null ? null : subscriptions[group.provider!.id],
        now,
        chosen: group.key == chosenGroup,
        menuOf: menuOf,
      ),
  ];
}

/// The tile the choice in force stands in. With no choice yet the default is
/// about to settle on Auto across every provider, so that is the tile drawn as
/// open, not the first provider's.
Object chosenTileId(
  List<ServerGroup> groups,
  HomeState home,
  List<TvTile> tiles,
) {
  final every = allServers(groups);
  final firstProvider =
      groups.where((group) => group.provider != null).firstOrNull;
  final Object chosen =
      home.selectedAllProviders
          ? autoTileId
          : _chosenGroup(groups, home) ??
              (every.isNotEmpty || firstProvider == null
                  ? autoTileId
                  : firstProvider.key);

  return tiles.any((tile) => tile.id == chosen)
      ? chosen
      : tiles.firstOrNull?.id ?? autoTileId;
}

GroupKey? _chosenGroup(List<ServerGroup> groups, HomeState home) =>
    groups.where(home.choiceIsIn).map((group) => group.key).firstOrNull;

TvTile _groupTile(
  BuildContext context,
  ServerGroup group,
  SubscriptionWithProvider? subscription,
  DateTime now, {
  required bool chosen,
  required List<GlitchMenuItem>? Function(ServerGroup group, String name)
  menuOf,
}) {
  final translations = context.t;
  final tokens = context.tokens;
  final colors = tokens.colors;
  final provider = group.provider;
  final fact = switch (group.kind) {
    ServerGroupKind.favourites => (
      text:
          group.members.isEmpty
              ? translations.serverSelection.noFavourites
              : translations.serverSelection.serverCount(
                n: group.members.length,
              ),
      tone: DeadlineTone.calm,
    ),
    ServerGroupKind.subscription || ServerGroupKind.user => providerFactText(
      translations,
      group: ProviderWithServers(
        provider: group.provider!,
        servers: group.servers,
      ),
      subscription: subscription,
      now: now,
    ),
  };

  final tileName = serverGroupTitle(translations, group);

  return TvTile(
    id: group.key,
    icon:
        group.kind == ServerGroupKind.favourites
            ? tokens.icons.favourite
            : null,
    name: tileName,
    nameFromData:
        group.kind != ServerGroupKind.favourites &&
        (provider == null || !providerHasDefaultManualName(provider)),
    meta: fact.text,
    metaColor: deadlineToneColor(colors, fact.tone),
    pingMilliseconds: bestPingOf(group.servers),
    chosen: chosen,
    menuItems:
        provider == null || provider.kind != ProviderKind.subscription
            ? null
            : menuOf(group, tileName),
  );
}
