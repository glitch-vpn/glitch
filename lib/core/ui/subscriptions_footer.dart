// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../format/subscription_usage.dart';
import '../format/units.dart';
import '../l10n/subscription_text.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'subscription_status_bar.dart';
import 'subscription_tones.dart';
import 'traffic_bar.dart';

/// K4's advanced footer under the details column: the subscriptions' traffic
/// and dated fact, the ones running low first, and a line for what did not
/// fit. Each status carries its deadline in the form of `DeadlineSlot.note`,
/// and the widget reads no clock.
class SubscriptionsFooter extends StatelessWidget {
  const SubscriptionsFooter({
    required this.statuses,
    required this.onManageAll,
    super.key,
  });

  /// How many rows the footer draws before it counts the rest.
  static const maxRows = 3;
  static const nameWidth = 80.0;
  static const noteWidth = 96.0;

  final List<SubscriptionStatus> statuses;
  final VoidCallback onManageAll;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labels = context.t.statusBar;

    final ordered = [
      ...statuses.where((status) => status.runningLow),
      ...statuses.where((status) => !status.runningLow),
    ];
    final shown = ordered.take(maxRows).toList();
    final hidden = ordered.skip(maxRows).toList();

    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: tokens.colors.border, width: metrics.scale),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingSm,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Heading(
                    count:
                        statuses.isEmpty ? labels.none : '${statuses.length}',
                  ),
                  if (statuses.isNotEmpty) _ManageAll(onTap: onManageAll),
                ],
              ),
              if (shown.isNotEmpty)
                Column(
                  children: [for (final status in shown) _Row(status: status)],
                ),
              if (hidden.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: metrics.spacingXs),
                  child: Row(
                    spacing: metrics.spacing2xl,
                    children: [
                      _Caption(text: labels.more(n: hidden.length)),
                      if (!hidden.any((status) => status.runningLow))
                        Flexible(child: _Caption(text: labels.nothingLow)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.bodyS.copyWith(color: tokens.colors.strongMuted),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.count});

  final String count;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final typography = tokens.typography;
    final color = tokens.colors.strongMuted;

    return Padding(
      padding: EdgeInsets.all(metrics.spacingXs),
      child: Row(
        spacing: metrics.spacingSm,
        children: [
          Text(
            context.t.statusBar.subscriptions.toUpperCase(),
            style: typography.overline.copyWith(color: color),
          ),
          Text(count, style: typography.labelS.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _ManageAll extends StatelessWidget {
  const _ManageAll({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final color = tokens.colors.strongMuted;

    return Semantics(
      button: true,
      child: GlitchSurface(
        calm: tokens.colors.bg,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundControl),
            ),
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingXs),
          child: Row(
            spacing: metrics.spacing2xs,
            children: [
              Text(
                context.t.statusBar.manageAll,
                style: tokens.typography.bodyS.copyWith(color: color),
              ),
              GlyphSlot(
                icon: tokens.icons.expand,
                size: GlitchMetrics.chevronGlyphSize,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One subscription: its name, then the bar with its figures and the dated
/// fact, or the danger line that replaces them.
class _Row extends StatelessWidget {
  const _Row({required this.status});

  final SubscriptionStatus status;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final bodyS = tokens.typography.bodyS;
    final usage = status.usage;
    final units = context.t.notification.units;

    final List<Widget> cells;
    if (status.stateLine case final line?) {
      cells = [
        Expanded(
          child: Text(
            line,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bodyS.copyWith(color: colors.danger),
          ),
        ),
      ];
    } else {
      final barColor = usageToneColor(colors, usageToneOf(usage));
      final deadline = status.deadline;
      cells = [
        Expanded(
          child:
              usage.metered
                  ? Row(
                    spacing: metrics.spacingXs,
                    children: [
                      Expanded(
                        child: TrafficBar(
                          fraction: usage.fraction,
                          color: barColor,
                        ),
                      ),
                      Text(
                        '${formatBytes(usage.used, units)} / '
                        '${formatBytes(usage.total!, units)}',
                        maxLines: 1,
                        style: bodyS.copyWith(color: barColor),
                      ),
                    ],
                  )
                  : const SizedBox.shrink(),
        ),
        SizedBox(
          width: SubscriptionsFooter.noteWidth * metrics.scale,
          child:
              deadline == null
                  ? null
                  : Text(
                    deadline.localized(
                      context.t.subscription,
                      DeadlineSlot.note,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: bodyS.copyWith(
                      color: deadlineToneColor(colors, deadline.tone),
                    ),
                  ),
        ),
      ];
    }

    return Opacity(
      opacity: SubscriptionStatusBar.subscriptionInfoOpacity,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: metrics.spacingXs),
        child: Row(
          spacing: metrics.spacingSm,
          children: [
            SizedBox(
              width: SubscriptionsFooter.nameWidth * metrics.scale,
              child: Text(
                status.providerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: bodyS.copyWith(color: colors.strongMuted),
              ),
            ),
            ...cells,
          ],
        ),
      ),
    );
  }
}
