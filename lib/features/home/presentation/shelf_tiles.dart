// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/deadline.dart' show DeadlineTone;
import '../../../core/l10n/provider_fact_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_motion.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/badges/ping_badge.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/subscription_tones.dart';
import '../../../core/ui/tv_running_text.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/config_repository.dart'
    show ProviderWithServers;
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_choice.dart';
import '../../../i18n/translations.g.dart';
import '../application/empty_subscription.dart';
import '../application/home_notifier.dart';
import '../application/live_node.dart' show allServers;

/// One tile of K33's shelf, which K36's draws too: Auto across every
/// provider, or a group.
@immutable
class ShelfTile {
  const ShelfTile({
    required this.id,
    required this.name,
    required this.factAt,
    this.factTurnsAt = const [],
    this.icon,
    this.pingMilliseconds,
    this.chosen = false,
    this.nameFromData = true,
    this.menuItems,
  });

  /// `'auto'` or a group's key.
  final Object id;
  final String name;

  /// The one fact under the name at a moment, which [watchFact] keeps true.
  final ProviderFactWords Function(DateTime now) factAt;

  /// The moments that change [factAt]; none for a fact no time changes.
  final List<DateTime?> factTurnsAt;

  /// The glyph before the name; Auto and Favourites have one.
  final IconData? icon;
  final int? pingMilliseconds;

  /// The group the choice in force stands in: a check at the end of its name.
  final bool chosen;

  final bool nameFromData;

  /// What a long OK, or on a touch screen a long press, on the tile offers;
  /// null for a tile with no options.
  final List<GlitchMenuItem>? menuItems;

  ProviderFactWords watchFact(WidgetRef ref) =>
      watchDated(ref, factTurnsAt, factAt);
}

/// What a tile shows inside its box, the television's and the tablet's alike:
/// the name with the glyph before it and the check after it, over the meta line
/// and the best ping.
class ShelfTileContent extends StatelessWidget {
  const ShelfTileContent({
    required this.tile,
    this.nameRuns = false,
    super.key,
  });

  final ShelfTile tile;

  /// Whether a name the box cuts slides to show its end, as the focused tile's
  /// does on the television.
  final bool nameRuns;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: TvLayout.tileInsetX * metrics.scale,
        vertical: TvLayout.tileInsetY * metrics.scale,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            spacing: metrics.spacingXs,
            children: [
              if (tile.icon != null)
                GlyphSlot(
                  icon: tile.icon!,
                  size: TvLayout.rowGlyph,
                  color: colors.fg,
                ),
              Expanded(
                child: TvRunningText(
                  tile.name,
                  running: nameRuns && tile.nameFromData,
                  style: tokens.typography.rowTitle.copyWith(color: colors.fg),
                ),
              ),
              if (tile.chosen)
                GlyphSlot(
                  icon: tokens.icons.check,
                  size: TvLayout.rowGlyph,
                  color: colors.accentGreenFg,
                ),
            ],
          ),
          _TileFact(tile: tile),
        ],
      ),
    );
  }
}

/// A tile's fact with its best ping at the end of its line. A fact that wraps
/// takes one line while the whole of it fits beside the ping, else two, broken
/// at its last ordinary space: the first has the tile's whole width and the
/// second stands beside the ping, closer to it where it would be cut.
class _TileFact extends ConsumerWidget {
  const _TileFact({required this.tile});

  final ShelfTile tile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final fact = tile.watchFact(ref);
    final style = tokens.typography.bodyS.copyWith(
      color: deadlineToneColor(tokens.colors, fact.tone),
    );
    final ping = tile.pingMilliseconds;

    Widget words(String text) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    Widget besidePing(String text, {double? gap}) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: gap ?? metrics.spacingXs,
      children: [
        Expanded(child: words(text)),
        if (ping != null) PingBadge(milliseconds: ping),
      ],
    );

    final breakAt = fact.text.lastIndexOf(' ');
    if (!fact.wraps || breakAt < 0) return besidePing(fact.text);

    return LayoutBuilder(
      builder: (context, constraints) {
        final room =
            ping == null
                ? constraints.maxWidth
                : constraints.maxWidth -
                    metrics.spacingXs -
                    measureLineWidth(
                      context,
                      '$ping${context.t.ping.unit}',
                      tokens.typography.codeS,
                    );
        if (measureLineWidth(context, fact.text, style) <= room) {
          return besidePing(fact.text);
        }
        final rest = fact.text.substring(breakAt + 1);
        final fits = measureLineWidth(context, rest, style) <= room;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            words(fact.text.substring(0, breakAt)),
            besidePing(rest, gap: fits ? null : metrics.spacing2xs),
          ],
        );
      },
    );
  }
}

/// The fade where a shelf's row runs on past one side, laid over the shelf's
/// side as a [Positioned]. [shown] false lets it go, for a row that scrolls
/// under a finger and drops the fade once it has no more that way.
class ShelfFade extends StatelessWidget {
  const ShelfFade({
    required this.color,
    required this.left,
    this.shown = true,
    super.key,
  });

  final Color color;
  final bool left;
  final bool shown;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      bottom: 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      width: TvLayout.shelfFade * context.tokens.metrics.scale,
      child: IgnorePointer(
        child: AnimatedOpacity(
          duration: GlitchMotion.stateDuration,
          curve: GlitchMotion.stateCurve,
          opacity: shown ? 1 : 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: left ? Alignment.centerRight : Alignment.centerLeft,
                end: left ? Alignment.centerLeft : Alignment.centerRight,
                colors: [color.withValues(alpha: 0), color],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The thin thumb under a shelf: a `surface2` track across the column and a
/// `divider` thumb on it for the view's place in the row. [start] and [extent]
/// are fractions of the row's length. It takes the width it is given.
class ShelfThumb extends StatelessWidget {
  const ShelfThumb({required this.start, required this.extent, super.key});

  final double start;
  final double extent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.metrics.roundPill);

    return SizedBox(
      height: TvLayout.thumbHeight * tokens.metrics.scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.surface2,
          borderRadius: radius,
        ),
        child: LayoutBuilder(
          builder:
              (context, constraints) => Stack(
                children: [
                  Positioned(
                    left: start * constraints.maxWidth,
                    width: extent * constraints.maxWidth,
                    top: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.colors.divider,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                ],
              ),
        ),
      ),
    );
  }
}

/// The Auto tile's id on the shelf; a group's tile is its [GroupKey].
const autoTileId = 'auto';

/// What the shelf of Home holds, on the television and the tablet alike: Auto
/// across every provider, then each group in the order given.
///
/// [menuOf] is a group's options on its tile, which the caller wires to its own
/// way of opening details and asking before a delete.
List<ShelfTile> shelfTiles(
  BuildContext context, {
  required List<ServerGroup> groups,
  required Map<int, SubscriptionWithProvider> subscriptions,
  required HomeState home,
  required Map<Object, int?> pings,
  required List<GlitchMenuItem>? Function(ServerGroup group, String name)
  menuOf,
}) {
  final translations = context.t;
  final tokens = context.tokens;
  final every = allServers(groups);
  final chosenGroup = _chosenGroup(groups, home);
  // The page of the only subscription says why it is empty itself.
  final onlyEmpty =
      every.isEmpty && groups.where(isEmptySubscription).length == 1;

  return [
    if (every.isNotEmpty)
      ShelfTile(
        id: autoTileId,
        nameFromData: false,
        icon: tokens.icons.vpnLock,
        name: translations.serverSelection.auto.title,
        factAt:
            (_) => (
              text: translations.serverSelection.auto.allProviders,
              tone: DeadlineTone.calm,
              wraps: true,
            ),
        pingMilliseconds: pings[autoTileId],
        chosen: home.selectedAllProviders,
      ),
    for (final group in groups)
      _groupTile(
        context,
        group,
        group.provider == null ? null : subscriptions[group.provider!.id],
        pingMilliseconds: pings[group.key],
        chosen: group.key == chosenGroup,
        saysWhyEmpty: !onlyEmpty,
        menuOf: menuOf,
      ),
  ];
}

Map<Object, int?> watchShelfPings(WidgetRef ref, List<ServerGroup> groups) {
  int? pingOf(GroupKey? group) => ref.watch(
    autoChoicePoolProvider(
      group,
    ).select((pool) => bestPingOf(pool.value?.savedServers ?? const [])),
  );
  return {
    autoTileId: pingOf(null),
    for (final group in groups) group.key: pingOf(group.key),
  };
}

/// The tile the choice in force stands in. With no choice yet the default is
/// about to settle on Auto across every provider, so that is the tile drawn as
/// open, not the first provider's. With no server anywhere it is the
/// subscription Home speaks for.
Object chosenTileId(
  List<ServerGroup> groups,
  HomeState home,
  List<ShelfTile> tiles,
) {
  final empty = emptySubscriptionOfHome(groups);
  if (empty != null) return empty.key;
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

/// [tiles] with [home]'s choice marked, the same list when the marks already
/// match. The shelf's other facts come from the groups, not from [home].
List<ShelfTile> tilesMarkedChosen(
  List<ShelfTile> tiles,
  List<ServerGroup> groups,
  HomeState home,
) {
  final chosenGroup = _chosenGroup(groups, home);
  var changed = false;
  final marked = [
    for (final tile in tiles)
      _withChosen(
        tile,
        tile.id == autoTileId
            ? home.selectedAllProviders
            : tile.id == chosenGroup,
        () => changed = true,
      ),
  ];
  return changed ? marked : tiles;
}

ShelfTile _withChosen(ShelfTile tile, bool chosen, VoidCallback mark) {
  if (tile.chosen == chosen) return tile;
  mark();
  return ShelfTile(
    id: tile.id,
    name: tile.name,
    factAt: tile.factAt,
    factTurnsAt: tile.factTurnsAt,
    icon: tile.icon,
    pingMilliseconds: tile.pingMilliseconds,
    chosen: chosen,
    nameFromData: tile.nameFromData,
    menuItems: tile.menuItems,
  );
}

ShelfTile _groupTile(
  BuildContext context,
  ServerGroup group,
  SubscriptionWithProvider? subscription, {
  required bool chosen,
  required int? pingMilliseconds,
  required bool saysWhyEmpty,
  required List<GlitchMenuItem>? Function(ServerGroup group, String name)
  menuOf,
}) {
  final translations = context.t;
  final tokens = context.tokens;
  final provider = group.provider;
  ProviderFactWords factAt(DateTime now) => switch (group.kind) {
    ServerGroupKind.favourites => (
      text: translations.serverSelection.serverCount(n: group.members.length),
      tone: DeadlineTone.calm,
      wraps: false,
    ),
    ServerGroupKind.subscription || ServerGroupKind.user => providerFactText(
      translations,
      group: ProviderWithServers(
        provider: group.provider!,
        servers: group.servers,
      ),
      subscription: subscription,
      now: now,
      saysWhyEmpty: saysWhyEmpty,
    ),
  };

  final tileName = serverGroupTitle(translations, group);

  return ShelfTile(
    id: group.key,
    icon:
        group.kind == ServerGroupKind.favourites
            ? tokens.icons.favourite
            : null,
    name: tileName,
    nameFromData:
        group.kind != ServerGroupKind.favourites &&
        (provider == null || !providerHasDefaultManualName(provider)),
    factAt: factAt,
    factTurnsAt: deadlineMoments(subscription),
    pingMilliseconds: pingMilliseconds,
    chosen: chosen,
    menuItems:
        provider == null || provider.kind != ProviderKind.subscription
            ? null
            : menuOf(group, tileName),
  );
}
