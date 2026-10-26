// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/format/deadline.dart';
import '../../../core/format/subscription_usage.dart';
import '../../../core/format/units.dart';
import '../../../core/theme/glitch_colors.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/traffic_bar.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/server_choice.dart';

/// K11's summary at the top of a provider's servers: the usage bar and its
/// value, the status and the dates under it, four F1 buttons, and when the
/// subscription was last updated. A subscription that did not answer well
/// draws its one danger line in place of the figures.
///
/// The widget reads no clock: [now] is what the dates are counted from.
class SubscriptionSummary extends StatelessWidget {
  const SubscriptionSummary({
    required this.subscription,
    required this.now,
    required this.refreshing,
    required this.measuring,
    required this.onRefresh,
    required this.onMeasurePings,
    this.onOpenAccount,
    this.onOpenSupport,
    super.key,
  });

  final SubscriptionWithProvider subscription;
  final DateTime now;
  final bool refreshing;
  final bool measuring;
  final VoidCallback onRefresh;
  final VoidCallback onMeasurePings;

  /// Null when the subscription gave no such link, which leaves the button out.
  final VoidCallback? onOpenAccount;
  final VoidCallback? onOpenSupport;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.subscription;
    final colors = tokens.colors;
    final body = tokens.typography.bodyS;
    final updatedAt = subscription.lastSuccessAt?.toLocal();

    final line = switch (subscription.state) {
      SubscriptionState.ok => null,
      SubscriptionState.paymentRequired => labels.paymentRequired,
      SubscriptionState.transient => labels.updateFailed,
      SubscriptionState.rejected => labels.updateRejected,
      SubscriptionState.ended => labels.ended,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        if (subscription.insecure)
          Text(
            labels.insecure,
            style: body.copyWith(color: colors.accentYellow),
          ),
        if (line != null)
          Text(line, style: body.copyWith(color: colors.danger))
        else
          _Figures(subscription: subscription, now: now),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              spacing: tokens.metrics.spacingSm,
              children: [
                if (onOpenAccount != null)
                  GlitchButton.secondaryIcon(
                    icon: tokens.icons.account,
                    semanticLabel: translations.serverSelection.account,
                    onPressed: onOpenAccount,
                  ),
                if (onOpenSupport != null)
                  GlitchButton.secondaryIcon(
                    icon: tokens.icons.support,
                    semanticLabel: translations.serverSelection.support,
                    onPressed: onOpenSupport,
                  ),
              ],
            ),
            Row(
              spacing: tokens.metrics.spacingSm,
              children: [
                GlitchButton.secondaryIcon(
                  icon: tokens.icons.refresh,
                  semanticLabel: translations.accessibility.update,
                  loading: refreshing,
                  onPressed: onRefresh,
                ),
                GlitchButton.secondaryIcon(
                  icon: tokens.icons.measurePing,
                  semanticLabel: translations.serverSelection.summary.checkPing,
                  loading: measuring,
                  onPressed: onMeasurePings,
                ),
              ],
            ),
          ],
        ),
        if (updatedAt != null)
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              labels.updatedAt(
                date:
                    '${formatTime(updatedAt)} ${formatDayAndMonth(updatedAt)}',
              ),
              style: body.copyWith(color: colors.mutedFg),
            ),
          ),
      ],
    );
  }
}

/// The bar and the two dates. An unlimited plan has no bar: only its end.
class _Figures extends StatelessWidget {
  const _Figures({required this.subscription, required this.now});

  final SubscriptionWithProvider subscription;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final units = translations.notification.units;
    final body = tokens.typography.bodyS;

    final usage = usageOf(subscription);
    final expiry = summaryExpiry(expiresAt: subscription.expiresAt, now: now);
    final refill = summaryRefill(
      resetsAt: subscription.refillAt,
      now: now,
      usage: usage,
    );

    // A limit that has come back with a date names that date in the right
    // slot, and the end of the plan moves to the left one; otherwise the
    // right slot holds the end, with the limit's status before it.
    final left = refill != null ? expiry : null;
    final status =
        refill == null && usage.exhausted
            ? Text(
              translations.serverSelection.summary.limitReached,
              style: body.copyWith(color: colors.danger),
            )
            : null;
    final right = refill ?? expiry;

    final tone = switch (usageToneOf(usage)) {
      UsageTone.spent => colors.danger,
      UsageTone.nearlySpent => colors.accentYellow,
      UsageTone.calm => colors.accentGreen,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        if (usage.metered)
          Row(
            spacing: tokens.metrics.spacingXs,
            children: [
              Expanded(
                child: TrafficBar(fraction: usage.fraction, color: tone),
              ),
              Text(
                '${formatBytes(usage.used, units)} / '
                '${formatBytes(usage.total!, units)}',
                style: tokens.typography.codeS.copyWith(
                  color: usage.exhausted ? colors.danger : colors.mutedFg,
                ),
              ),
            ],
          ),
        if (left != null || status != null || right != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: tokens.metrics.spacingSm,
            children: [
              if (left != null)
                _DeadlineText(left)
              else
                status ?? const SizedBox.shrink(),
              if (right != null) _DeadlineText(right),
            ],
          ),
      ],
    );
  }
}

/// A deadline in its words and its tone.
class _DeadlineText extends StatelessWidget {
  const _DeadlineText(this.deadline);

  final SubscriptionDeadline deadline;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.subscription;
    final tone = deadlineToneColor(tokens.colors, deadline.tone);
    final text = switch (deadline) {
      DeadlineLapsed() => labels.expired,
      DeadlineOnDate(:final dateLabel, :final kind) => _dated(
        labels,
        kind,
        dateLabel,
      ),
      DeadlineAtTime(:final timeLabel, :final kind) => _dated(
        labels,
        kind,
        timeLabel,
      ),
      DeadlineInDays(:final days) => labels.expiresIn(n: days),
    };
    return Text(text, style: tokens.typography.bodyS.copyWith(color: tone));
  }

  String _dated(
    Translations$subscription$en labels,
    DeadlineKind kind,
    String date,
  ) => switch (kind) {
    DeadlineKind.refill => labels.refill(date: date),
    DeadlineKind.expiry => labels.expires(date: date),
  };
}

/// The colour a deadline's tone is drawn in, in the summary and on K10's
/// provider line.
Color deadlineToneColor(GlitchColors colors, DeadlineTone tone) =>
    switch (tone) {
      DeadlineTone.calm => colors.mutedFg,
      DeadlineTone.warning => colors.accentYellow,
      DeadlineTone.danger => colors.danger,
    };
