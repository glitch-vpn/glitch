// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'shelf_tiles.dart' show autoTileId;
import 'tv/tv_pane_head.dart';

/// Whether the open tile's Update and its Ping all run, which the television's
/// pane and the tablet's both show on their buttons. The Auto tile stands for
/// every provider.
({bool updating, bool pinging}) poolRunsOf(
  HomeState home, {
  required Object id,
  required ServerGroup? group,
}) => (
  updating: switch (id) {
    autoTileId => home.refreshing.isNotEmpty,
    _ => switch (group?.provider) {
      final provider? => home.refreshing.contains(provider.id),
      null => false,
    },
  },
  pinging: switch (id) {
    autoTileId => home.pingingEveryProvider,
    final GroupKey key => home.pinging.contains(key),
    _ => false,
  },
);

/// The facts under the open tile's name: the provider's subscription, else how
/// many servers the pool holds.
List<Widget> poolFacts(
  BuildContext context, {
  required Object id,
  required ServerGroup? group,
  required SubscriptionWithProvider? subscription,
  required int everyServerCount,
  required DateTime now,
  required bool updating,
}) {
  final translations = context.t;

  return switch (id) {
    autoTileId => [
      plainFact(
        context,
        translations.serverSelection.serverCount(n: everyServerCount),
      ),
    ],
    _ when subscription != null => subscriptionFacts(
      context,
      subscription,
      now: now,
      updating: updating,
    ),
    _ => [
      plainFact(
        context,
        translations.serverSelection.serverCount(n: group?.members.length ?? 0),
      ),
    ],
  };
}

/// What stands in the list's place where the open [group] holds no server:
/// Favourites says so in a line, any other pool is the empty state.
class EmptyPoolBody extends StatelessWidget {
  const EmptyPoolBody({required this.group, super.key});

  final ServerGroup group;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    if (!group.key.isBuiltIn) {
      return Center(
        child: EmptyState(
          title: context.t.home.empty.title,
          mode: context.shellMode,
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(left: tokens.metrics.spacingSm),
      child: Align(
        alignment: Alignment.topLeft,
        child: Text(
          context.t.serverSelection.noFavourites,
          style: tokens.typography.body.copyWith(color: tokens.colors.mutedFg),
        ),
      ),
    );
  }
}
