// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/deadline.dart';
import '../../../core/format/subscription_usage.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/geo_files_note.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/subscription_tones.dart';
import '../../../core/ui/traffic_bar.dart';
import '../../../core/utils/timestamp_format.dart';

import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_choice.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/provider_geo_files.dart';
import 'pool_pane_head.dart' show WholeFact;
import 'shelf_tiles.dart' show autoTileId;
import 'subscription_status_host.dart' show geoFilesInUseNote;

/// Whether the open tile's Update runs, which the television's pane and the
/// tablet's both show on their button. The Auto tile stands for every provider.
({bool updating}) poolRunsOf(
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
);

/// The facts under the open tile's name: the provider's subscription, else how
/// many servers the pool holds.
List<Widget> watchPoolFacts(
  BuildContext context,
  WidgetRef ref, {
  required Object id,
  required ServerGroup? group,
  required SubscriptionWithProvider? subscription,
  required int everyServerCount,
  required bool updating,
  required GeoFilesNote? geoFiles,
}) {
  final translations = context.t;

  return switch (id) {
    autoTileId => [
      _CountFact(translations.serverSelection.serverCount(n: everyServerCount)),
      if (geoFiles != null) geoFiles,
    ],
    _ when subscription != null => _subscriptionFacts(
      context,
      ref,
      subscription,
      updating: updating,
      geoFiles: geoFiles,
    ),
    _ => [
      _CountFact(
        translations.serverSelection.serverCount(n: group?.members.length ?? 0),
      ),
      if (geoFiles != null) geoFiles,
    ],
  };
}

/// K4's note for the head of the open tile. A subscription's head has it while
/// the choice is that provider's, with Update as its Refresh; any other says it
/// for the choice, whose provider it names, and offers Refresh where
/// [offersRefresh].
GeoFilesNote? watchHeadGeoFiles(
  WidgetRef ref,
  BuildContext context, {
  required SubscriptionWithProvider? subscription,
  required bool offersRefresh,
}) {
  if (subscription != null) {
    final wait = ref.watch(providerGeoFilesProvider(subscription.providerId));
    return wait == null ? null : GeoFilesNote(wait: wait);
  }
  final inUse = ref.watch(geoFilesInUseProvider);
  if (inUse == null) return null;
  return geoFilesInUseNote(
    ref,
    context,
    inUse,
    namesProvider: true,
    offersRefresh: offersRefresh,
  );
}

/// The facts of a subscription, one line of slots with no separators: K4's bar
/// with its figures, the expiry and the last update. What does not fit goes
/// from the end. While rules wait for their [geoFiles], K4's note
/// takes the dates' place; Update beside it is its Refresh.
List<Widget> _subscriptionFacts(
  BuildContext context,
  WidgetRef ref,
  SubscriptionWithProvider subscription, {
  required bool updating,
  required GeoFilesNote? geoFiles,
}) {
  final tokens = context.tokens;
  final colors = tokens.colors;
  final translations = context.t;
  final labels = translations.subscription;
  final units = translations.notification.units;
  final usage = usageOf(subscription);
  final expiresAt = subscription.expiresAt;
  final expiry =
      geoFiles != null
          ? null
          : watchDated(ref, [
            expiresAt,
          ], (now) => expiryDeadline(expiresAt: expiresAt, now: now));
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
    if (geoFiles != null)
      geoFiles
    else ...[
      if (expiry != null)
        Text(
          expiry.localized(labels, DeadlineSlot.note),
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
    ],
  ];
}

/// How many servers the pool holds. Beside a [GeoFilesNote] it is the first to
/// go.
class _CountFact extends StatelessWidget implements WholeFact {
  const _CountFact(this.text);

  final String text;

  @override
  _CountFact get shorter => this;

  TextStyle _style(BuildContext context) {
    final tokens = context.tokens;
    return tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg);
  }

  @override
  double widthOf(BuildContext context) =>
      measureLineWidth(context, text, _style(context));

  @override
  Widget build(BuildContext context) =>
      Text(text, maxLines: 1, style: _style(context));
}

class EmptyPoolBody extends StatelessWidget {
  const EmptyPoolBody({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: EmptyState(
      title: context.t.home.empty.title,
      mode: context.shellMode,
    ),
  );
}

/// K4's bar with its figures as one fact, whole or not at all: a column too
/// narrow for it holds nothing rather than a cut figure.
class _TrafficFact extends StatelessWidget implements WholeFact {
  const _TrafficFact({
    required this.fraction,
    required this.barColor,
    required this.figures,
    required this.figuresStyle,
    this.showsBar = true,
  });

  final double fraction;
  final Color barColor;
  final String figures;
  final TextStyle figuresStyle;
  final bool showsBar;

  @override
  _TrafficFact get shorter => _TrafficFact(
    fraction: fraction,
    barColor: barColor,
    figures: figures,
    figuresStyle: figuresStyle,
    showsBar: false,
  );

  double _barWidth(GlitchMetrics metrics) =>
      TvLayout.usageBarWidth * metrics.scale;

  @override
  double widthOf(BuildContext context) {
    final metrics = context.tokens.metrics;
    return (showsBar ? _barWidth(metrics) + metrics.spacingXs : 0) +
        measureLineWidth(context, figures, figuresStyle);
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacingXs,
      children: [
        if (showsBar)
          SizedBox(
            width: _barWidth(metrics),
            child: TrafficBar(fraction: fraction, color: barColor),
          ),
        Text(figures, maxLines: 1, style: figuresStyle),
      ],
    );
  }
}
