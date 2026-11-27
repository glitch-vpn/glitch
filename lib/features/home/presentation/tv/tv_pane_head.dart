// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../../core/format/deadline.dart';
import '../../../../core/format/subscription_usage.dart';
import '../../../../core/format/units.dart';
import '../../../../core/l10n/subscription_text.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/measure_line_width.dart';
import '../../../../core/ui/subscription_tones.dart';
import '../../../../core/ui/traffic_bar.dart';
import '../../../../core/ui/tv_running_text.dart';
import '../../../../core/utils/timestamp_format.dart';
import '../../../../data/repositories/subscription_repository.dart';
import '../../../../data/server_choice.dart';
import '../../../../i18n/translations.g.dart';

/// The heading gives the open pool's name the full column above its facts.
class TvPaneHead extends StatelessWidget {
  const TvPaneHead({
    required this.name,
    required this.facts,
    this.running = false,
    super.key,
  });

  final String name;
  final List<Widget> facts;

  /// A long provider name can run while either of the pool actions has focus.
  final bool running;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final titleStyle = tokens.typography.title;
    final factLine = lineHeightOf(context, tokens.typography.bodyS);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacing2xs,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: metrics.control),
          child: Padding(
            padding: EdgeInsets.only(
              top: (metrics.control - lineHeightOf(context, titleStyle)) / 2,
            ),
            child: _HeadName(
              name,
              running: running,
              style: titleStyle.copyWith(color: tokens.colors.fg),
            ),
          ),
        ),
        // A fact that does not fit wraps to a line the clip hides, so what is
        // left out is the end of the line, as K4's bar shortens.
        ClipRect(
          child: SizedBox(
            height: factLine,
            child: Wrap(
              spacing: metrics.spacingLg,
              runSpacing: factLine,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: facts,
            ),
          ),
        ),
      ],
    );
  }
}

/// The facts of a subscription, one line of slots with no separators: K4's bar
/// with its figures, the expiry and the last update. What does not fit goes
/// from the end.
List<Widget> subscriptionFacts(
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
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.metrics.spacingXs,
        children: [
          SizedBox(
            width: TvLayout.usageBarWidth * tokens.metrics.scale,
            child: TrafficBar(
              fraction: usage.fraction,
              color: usageToneColor(colors, usageToneOf(usage)),
            ),
          ),
          Text(
            '${formatBytes(usage.used, units)} / '
            '${formatBytes(usage.total!, units)}',
            maxLines: 1,
            style: tokens.typography.codeS.copyWith(
              color: usage.exhausted ? colors.dangerFg : colors.strongMuted,
            ),
          ),
        ],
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

/// A fact that is only words: a server count, what a pool balances.
Widget plainFact(BuildContext context, String text) {
  final tokens = context.tokens;

  return Text(
    text,
    maxLines: 1,
    style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
  );
}

/// The head's name: two lines, and past them the second line is a running text
/// under a fixed first line, so it runs while [running] and is cut with an
/// ellipsis otherwise.
class _HeadName extends StatelessWidget {
  const _HeadName(this.name, {required this.running, required this.style});

  final String name;
  final bool running;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: name,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          locale: locale,
          textDirection: direction,
          textScaler: textScaler,
        )..layout(maxWidth: constraints.maxWidth);
        final lines = painter.computeLineMetrics();
        final firstLineEnd =
            painter
                .getLineBoundary(
                  painter.getPositionForOffset(
                    Offset(0, lines.first.height / 2),
                  ),
                )
                .end;
        painter.dispose();
        if (lines.length <= 2) {
          return Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name.substring(0, firstLineEnd).trimRight(),
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: style,
            ),
            TvRunningText(
              name.substring(firstLineEnd).trimLeft(),
              running: running,
              style: style,
            ),
          ],
        );
      },
    );
  }
}
