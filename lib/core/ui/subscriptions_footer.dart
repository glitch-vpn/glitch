// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'chevron_text_button.dart';
import 'glitch_section.dart';
import 'measure_line_width.dart';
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

  /// The least of a name that still tells the provider: a row that leaves it
  /// less puts the name on a line of its own.
  static const minimumNameWidth = 40.0;

  final List<SubscriptionStatus> statuses;
  final VoidCallback onManageAll;

  /// The order the rows stand in: what [runsLow] first.
  static List<T> runningLowFirst<T>(
    Iterable<T> all,
    bool Function(T one) runsLow,
  ) {
    final low = <T>[];
    final rest = <T>[];
    for (final one in all) {
      (runsLow(one) ? low : rest).add(one);
    }
    return [...low, ...rest];
  }

  /// The deadline column every row shares: the design's width, or the widest
  /// deadline when that is wider, so a deadline is never cut.
  static double _noteColumnWidth(
    BuildContext context,
    List<SubscriptionStatus> shown,
  ) {
    final bodyS = context.tokens.typography.bodyS;
    var widest =
        SubscriptionInfo.minimumRowNoteWidth * context.tokens.metrics.scale;
    for (final status in shown) {
      final label = SubscriptionInfo.deadlineLabel(
        context,
        status,
        SubscriptionInfoForm.row,
      );
      if (label != null && status.stateLine == null) {
        widest = math.max(widest, measureLineWidth(context, label, bodyS));
      }
    }
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labels = context.t.statusBar;

    final ordered = runningLowFirst(statuses, (status) => status.runningLow);
    final shown = ordered.take(maxRows).toList();
    final noteWidth = _noteColumnWidth(context, shown);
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
                  Flexible(
                    child: _Heading(
                      count:
                          statuses.isEmpty ? labels.none : '${statuses.length}',
                    ),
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
                  children: [
                    for (final status in shown)
                      _Row(status: status, noteWidth: noteWidth),
                  ],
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
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingSm,
        children: [
          Flexible(
            child: GlitchSectionTitle(
              context.t.statusBar.subscriptions,
              color: color,
            ),
          ),
          Text(count, style: typography.labelS.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// One subscription: its name, then the bar with its figures and the dated
/// fact, or the danger line that replaces them. The name takes what the rest of
/// the row leaves, to at most [SubscriptionsFooter.nameWidth], and stands over
/// the facts where that is under [SubscriptionsFooter.minimumNameWidth].
class _Row extends StatelessWidget {
  const _Row({required this.status, required this.noteWidth});

  final SubscriptionStatus status;
  final double noteWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final bodyS = tokens.typography.bodyS;
    final figures = SubscriptionInfo.figuresLabel(
      status,
      context.t.notification.units,
    );
    final figuresWidth =
        figures == null ? 0.0 : measureLineWidth(context, figures, bodyS);

    final name = Text(
      status.providerName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: bodyS.copyWith(color: colors.strongMuted),
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: metrics.spacingXs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final keptByInfo =
              noteWidth +
              figuresWidth +
              SubscriptionInfo.minimumBarWidth * metrics.scale +
              2 * metrics.spacingSm +
              metrics.spacingXs;
          final nameSlot = math.min(
            constraints.maxWidth - keptByInfo,
            SubscriptionsFooter.nameWidth * metrics.scale,
          );
          if (nameSlot < SubscriptionsFooter.minimumNameWidth * metrics.scale) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spacing2xs,
              children: [
                name,
                SubscriptionInfo(
                  status: status,
                  form: SubscriptionInfoForm.line,
                ),
              ],
            );
          }
          return Row(
            spacing: metrics.spacingSm,
            children: [
              SizedBox(width: nameSlot, child: name),
              Expanded(
                child: SubscriptionInfo(
                  status: status,
                  form: SubscriptionInfoForm.row,
                  rowNoteWidth: noteWidth,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
