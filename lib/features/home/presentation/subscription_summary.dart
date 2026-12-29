// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/deadline.dart';
import '../../../core/format/subscription_usage.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/subscription_tones.dart';
import '../../../core/ui/traffic_bar.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/server_choice.dart';
import 'ping_all_button.dart';
import 'provider_words_card.dart';

/// K11's summary at the top of a provider's servers: the usage bar and its
/// value, the status and the dates under it, F1 ghost icon buttons (the links
/// at the left, refresh and ping at the right), and when the subscription was
/// last updated. An update that went wrong takes the place of the figures with
/// its line in danger and, where the traffic is spent, the date it comes back.
class SubscriptionSummary extends ConsumerWidget {
  const SubscriptionSummary({
    required this.group,
    required this.subscription,
    required this.serverCount,
    required this.onMeasurePings,
    required this.refreshing,
    required this.onRefresh,
    this.onOpenAccount,
    this.onOpenSupport,
    super.key,
  });

  final GroupKey group;
  final SubscriptionWithProvider subscription;
  final int serverCount;
  final VoidCallback onMeasurePings;
  final bool refreshing;
  final VoidCallback onRefresh;

  /// Null when the subscription gave no such link, which leaves the button out.
  final VoidCallback? onOpenAccount;
  final VoidCallback? onOpenSupport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.subscription;
    final colors = tokens.colors;
    final body = tokens.typography.bodyS;
    final updatedAt = subscription.lastSuccessAt?.toLocal();

    final (:line, :detail) = watchDated(
      ref,
      deadlineMoments(subscription),
      (now) => (
        line: subscription.line(labels, now),
        detail: subscription.answerWords(labels, now)?.detail,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        if (subscription.insecure)
          Text(labels.insecure, style: body.copyWith(color: colors.warningFg)),
        if (line != null && detail != null)
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: tokens.metrics.spacingSm,
            overflowSpacing: tokens.metrics.spacing2xs,
            children: [
              Text(line, style: body.copyWith(color: colors.dangerFg)),
              Text(detail, style: body.copyWith(color: colors.warningFg)),
            ],
          )
        else if (line != null)
          Text(line, style: body.copyWith(color: colors.dangerFg))
        else
          _Figures(subscription: subscription),
        if (subscription.refusalText case final text?) RefusalCard(text: text),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              spacing: tokens.metrics.spacingMd,
              children: [
                if (onOpenAccount != null)
                  GlitchButton.icon(
                    icon: tokens.icons.account,
                    semanticLabel: translations.serverSelection.account,
                    onPressed: onOpenAccount,
                  ),
                if (onOpenSupport != null)
                  GlitchButton.icon(
                    icon: tokens.icons.support,
                    semanticLabel: translations.serverSelection.support,
                    onPressed: onOpenSupport,
                  ),
              ],
            ),
            Row(
              spacing: tokens.metrics.spacingMd,
              children: [
                Tooltip(
                  message: translations.accessibility.update,
                  excludeFromSemantics: true,
                  child: GlitchButton.icon(
                    icon: tokens.icons.refresh,
                    semanticLabel: translations.accessibility.update,
                    loading: refreshing,
                    onPressed: onRefresh,
                  ),
                ),
                PingAllButton(
                  group: group,
                  restingName: translations.serverSelection.summary.checkPing,
                  onPressed: onMeasurePings,
                ),
              ],
            ),
          ],
        ),
        OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          spacing: tokens.metrics.spacingSm,
          overflowSpacing: tokens.metrics.spacing2xs,
          children: [
            Text(
              translations.serverSelection.serverCount(n: serverCount),
              style: body.copyWith(color: colors.mutedFg),
            ),
            if (updatedAt != null)
              Text(
                labels.updatedAt(
                  date:
                      '${formatTime(updatedAt)} ${formatDayAndMonth(updatedAt)}',
                ),
                style: body.copyWith(color: colors.mutedFg),
              ),
          ],
        ),
      ],
    );
  }
}

/// The bar and the two dates. An unlimited plan has no bar: only its end.
class _Figures extends ConsumerWidget {
  const _Figures({required this.subscription});

  final SubscriptionWithProvider subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final units = translations.notification.units;
    final body = tokens.typography.bodyS;

    final usage = usageOf(subscription);
    final SubscriptionWithProvider(:expiresAt, refillAt: resetsAt) =
        subscription;
    final (:expiry, :refill) = watchDated(
      ref,
      [expiresAt, resetsAt],
      (now) => (
        expiry: summaryExpiry(expiresAt: expiresAt, now: now),
        refill: summaryRefill(resetsAt: resetsAt, now: now, usage: usage),
      ),
    );

    // A limit that has come back with a date names that date in the right
    // slot, and the end of the plan moves to the left one; otherwise the
    // right slot holds the end, with the limit's status before it.
    final left = refill != null ? expiry : null;
    final status =
        refill == null && usage.exhausted
            ? Text(
              translations.serverSelection.summary.limitReached,
              style: body.copyWith(color: colors.dangerFg),
            )
            : null;
    final right = refill ?? expiry;

    final tone = usageToneColor(colors, usageToneOf(usage));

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
                  color: usage.exhausted ? colors.dangerFg : colors.mutedFg,
                ),
              ),
            ],
          ),
        if (left != null || status != null || right != null)
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: tokens.metrics.spacingSm,
            overflowSpacing: tokens.metrics.spacing2xs,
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
    final text = deadline.localized(labels, DeadlineSlot.note);
    return Text(text, style: tokens.typography.bodyS.copyWith(color: tone));
  }
}
