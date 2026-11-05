// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'chevron_text_button.dart';
import 'glitch_section.dart';
import 'subscription_status_bar.dart';

/// K4's advanced footer under the details column: the subscriptions' traffic
/// and dated fact, the ones running low first, then a line counting what did
/// not fit and saying so when none is running low. Each status carries its
/// deadline in the form of `DeadlineSlot.note`, and the widget reads no clock.
class SubscriptionsFooter extends StatelessWidget {
  const SubscriptionsFooter({
    required this.statuses,
    required this.onManageAll,
    super.key,
  });

  /// How many rows the footer draws before it counts the rest.
  static const maxRows = 3;
  static const nameWidth = 80.0;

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
    final nothingRunningLow =
        statuses.isNotEmpty && !statuses.any((status) => status.runningLow);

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
                  if (statuses.isNotEmpty)
                    ChevronTextButton(
                      label: labels.manageAll,
                      icon: tokens.icons.expand,
                      calm: tokens.colors.bg,
                      onTap: onManageAll,
                    ),
                ],
              ),
              if (shown.isNotEmpty)
                Column(
                  children: [for (final status in shown) _Row(status: status)],
                ),
              if (hidden.isNotEmpty || nothingRunningLow)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: metrics.spacingXs),
                  child: Row(
                    spacing: metrics.spacing2xl,
                    children: [
                      if (hidden.isNotEmpty)
                        _Caption(text: labels.more(n: hidden.length)),
                      if (nothingRunningLow)
                        Flexible(
                          child: _Caption(text: labels.nothingRunningLow),
                        ),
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
          GlitchSectionTitle(context.t.statusBar.subscriptions, color: color),
          Text(count, style: typography.labelS.copyWith(color: color)),
        ],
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
            Expanded(
              child: SubscriptionInfo(
                status: status,
                form: SubscriptionInfoForm.row,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
