// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/format/deadline.dart';
import '../../../core/format/subscription_usage.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/subscription_tones.dart';
import '../../../core/ui/traffic_bar.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_choice.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'pool_pane_head.dart' show WholeFact;
import 'shelf_tiles.dart' show autoTileId;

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
      _plainFact(
        context,
        translations.serverSelection.serverCount(n: everyServerCount),
      ),
    ],
    _ when subscription != null => _subscriptionFacts(
      context,
      subscription,
      now: now,
      updating: updating,
    ),
    _ => [
      _plainFact(
        context,
        translations.serverSelection.serverCount(n: group?.members.length ?? 0),
      ),
    ],
  };
}

/// The facts of a subscription, one line of slots with no separators: K4's bar
/// with its figures, the expiry and the last update. What does not fit goes
/// from the end.
List<Widget> _subscriptionFacts(
  BuildContext context,
  SubscriptionWithProvider subscription, {
  required DateTime now,
  required bool updating,
}) {
  final tokens = context.tokens;
  final colors = tokens.colors;
  final translations = context.t;
  final labels = translations.subscription;
  final units = translations.notification.units;
  final usage = usageOf(subscription);
  final expiry = summaryExpiry(expiresAt: subscription.expiresAt, now: now);
  final updatedAt = subscription.lastSuccessAt?.toLocal();
  final muted = tokens.typography.bodyS.copyWith(color: colors.mutedFg);

  return [
    if (usage.metered)
      _TrafficFact(
        fraction: usage.fraction,
        barColor: usageToneColor(colors, usageToneOf(usage)),
        figures:
            '${formatBytes(usage.used, units)} / '
            '${formatBytes(usage.total!, units)}',
        figuresStyle: tokens.typography.codeS.copyWith(
          color: usage.exhausted ? colors.dangerFg : colors.strongMuted,
        ),
      ),
    if (expiry != null)
      Text(
        expiry.localized(labels, DeadlineSlot.summary),
        maxLines: 1,
        style: muted.copyWith(color: deadlineToneColor(colors, expiry.tone)),
      ),
    if (updating)
      Text(labels.updating, maxLines: 1, style: muted)
    else if (updatedAt != null)
      Text(
        labels.updatedAt(
          date: '${formatTime(updatedAt)} ${formatDayAndMonth(updatedAt)}',
        ),
        maxLines: 1,
        style: muted,
      ),
  ];
}

/// A fact that is only words: a server count.
Widget _plainFact(BuildContext context, String text) {
  final tokens = context.tokens;

  return Text(
    text,
    maxLines: 1,
    style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
  );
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

/// K4's bar with its figures as one fact, whole or not at all: a column too
/// narrow for it holds nothing rather than a cut figure.
class _TrafficFact extends StatelessWidget implements WholeFact {
  const _TrafficFact({
    required this.fraction,
    required this.barColor,
    required this.figures,
    required this.figuresStyle,
  });

  final double fraction;
  final Color barColor;
  final String figures;
  final TextStyle figuresStyle;

  double _barWidth(GlitchMetrics metrics) =>
      TvLayout.usageBarWidth * metrics.scale;

  @override
  double widthOf(BuildContext context) {
    final metrics = context.tokens.metrics;
    return _barWidth(metrics) +
        metrics.spacingXs +
        measureLineWidth(context, figures, figuresStyle);
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacingXs,
      children: [
        SizedBox(
          width: _barWidth(metrics),
          child: TrafficBar(fraction: fraction, color: barColor),
        ),
        Text(figures, maxLines: 1, style: figuresStyle),
      ],
    );
  }
}
