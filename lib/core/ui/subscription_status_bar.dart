// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../data/sources/parsed_server.dart';
import '../../i18n/translations.g.dart';
import '../format/deadline.dart';
import '../format/subscription_usage.dart';
import '../format/units.dart';
import '../l10n/subscription_text.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_colors.dart';
import '../theme/glitch_tokens.dart';
import 'badges/protocol_line.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'traffic_bar.dart';

/// What K4's bar says about one subscription. [stateLine] is the danger line of
/// a subscription that did not answer well, drawn in place of the figures.
class SubscriptionStatus {
  const SubscriptionStatus({
    required this.providerName,
    required this.usage,
    this.deadline,
    this.stateLine,
  });

  final String providerName;
  final SubscriptionUsage usage;
  final SubscriptionDeadline? deadline;
  final String? stateLine;
}

/// K4's subscription status in the one form the shell draws: the desktop's
/// 48 bar across the window, or the phone's line under the select-server
/// button. The desktop leads with the session's duration while one runs and
/// ends in Details; the phone has the traffic and one dated fact.
///
/// The deadline arrives in the form of its slot (`barDeadline` or
/// `noteDeadline`), and the widget reads no clock.
class SubscriptionStatusBar extends StatelessWidget {
  const SubscriptionStatusBar({
    required this.mode,
    required this.status,
    this.sessionDuration,
    this.detailsOpen = false,
    this.onToggleDetails,
    super.key,
  });

  /// The desktop bar's height; the shell reserves it.
  static const height = 48.0;
  static const phoneWidth = 500.0;
  static const trafficBarWidth = 100.0;
  static const subscriptionInfoOpacity = 0.8;
  static const chevronSize = 12.0;

  final ShellMode mode;
  final SubscriptionStatus status;

  /// The session's length, written; null while there is no session.
  final String? sessionDuration;
  final bool detailsOpen;
  final VoidCallback? onToggleDetails;

  @override
  Widget build(BuildContext context) =>
      mode.isDesktop ? _desktop(context) : _phone(context);

  Widget _desktop(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return Material(
      color: colors.surface,
      child: SizedBox(
        height: height * metrics.scale,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: colors.border, width: metrics.scale),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    spacing: metrics.spacingLg,
                    children: [
                      if (sessionDuration case final duration?)
                        Text(
                          duration,
                          maxLines: 1,
                          style: tokens.typography.code.copyWith(
                            color: colors.accentGreen,
                          ),
                        ),
                      Text(
                        status.providerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.body.copyWith(
                          color: colors.strongMuted,
                        ),
                      ),
                      Flexible(child: _Info(status: status, mode: mode)),
                    ],
                  ),
                ),
                _DetailsToggle(open: detailsOpen, onTap: onToggleDetails),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _phone(BuildContext context) {
    final metrics = context.tokens.metrics;

    return Material(
      type: MaterialType.transparency,
      child: Align(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: phoneWidth * metrics.scale),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.all(metrics.spacingXs),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _Info(status: status, mode: mode),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The subscription's own facts: the traffic bar with its figures and the dated
/// fact, or the danger line that replaces them.
class _Info extends StatelessWidget {
  const _Info({required this.status, required this.mode});

  final SubscriptionStatus status;
  final ShellMode mode;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final labels = context.t.subscription;
    final bodyS = tokens.typography.bodyS;
    final usage = status.usage;
    final desktop = mode.isDesktop;

    final Widget content;
    if (status.stateLine case final line?) {
      content = Text(
        line,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: bodyS.copyWith(color: colors.danger),
      );
    } else {
      final units = context.t.notification.units;
      final tone = _usageColors(colors, usageToneOf(usage));

      final traffic = [
        if (usage.metered) ...[
          desktop
              ? SizedBox(
                width: SubscriptionStatusBar.trafficBarWidth * metrics.scale,
                child: TrafficBar(fraction: usage.fraction, color: tone.bar),
              )
              : Expanded(
                child: TrafficBar(fraction: usage.fraction, color: tone.bar),
              ),
          Text(
            '${formatBytes(usage.used, units)} / '
            '${formatBytes(usage.total!, units)}',
            maxLines: 1,
            style: bodyS.copyWith(color: tone.text),
          ),
        ],
      ];

      final deadline = status.deadline;
      content = Row(
        mainAxisSize: desktop ? MainAxisSize.min : MainAxisSize.max,
        spacing: desktop ? metrics.spacingXs : metrics.spacingLg,
        children: [
          if (desktop)
            ...traffic
          else if (traffic.isNotEmpty)
            Expanded(child: Row(spacing: metrics.spacingXs, children: traffic)),
          if (deadline != null)
            Flexible(
              child: Text(
                deadline.localized(
                  labels,
                  desktop ? DeadlineSlot.bar : DeadlineSlot.note,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: bodyS.copyWith(
                  color: deadlineToneColor(colors, deadline.tone),
                ),
              ),
            ),
        ],
      );
    }

    return Opacity(
      opacity: SubscriptionStatusBar.subscriptionInfoOpacity,
      child: content,
    );
  }
}

({Color bar, Color text}) _usageColors(GlitchColors colors, UsageTone tone) =>
    switch (tone) {
      UsageTone.spent => (bar: colors.danger, text: colors.danger),
      UsageTone.nearlySpent => (
        bar: colors.accentYellow,
        text: colors.accentYellow,
      ),
      UsageTone.calm => (bar: colors.accentGreen, text: colors.mutedFg),
    };

/// The colour a deadline's tone is drawn in, on the bar, in the summary and on
/// K10's provider line.
Color deadlineToneColor(GlitchColors colors, DeadlineTone tone) =>
    switch (tone) {
      DeadlineTone.calm => colors.mutedFg,
      DeadlineTone.warning => colors.accentYellow,
      DeadlineTone.danger => colors.danger,
    };

class _DetailsToggle extends StatelessWidget {
  const _DetailsToggle({required this.open, required this.onTap});

  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;

    return Semantics(
      button: true,
      expanded: open,
      child: GlitchSurface(
        calm: colors.surface,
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
                context.t.serverSelection.details,
                style: tokens.typography.bodyS.copyWith(
                  color: colors.strongMuted,
                ),
              ),
              GlyphSlot(
                icon: open ? tokens.icons.chevronDown : tokens.icons.chevronUp,
                size: SubscriptionStatusBar.chevronSize,
                color: colors.strongMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// K4's status-details: what floats above the desktop bar while Details is
/// open. A value the session has not produced is a dash.
class SubscriptionStatusDetails extends StatelessWidget {
  const SubscriptionStatusDetails({
    required this.ipv4,
    required this.ipv6,
    required this.downloaded,
    required this.uploaded,
    this.protocol,
    this.transport,
    super.key,
  });

  static const protocolMinWidth = 152.0;

  final String ipv4;
  final String ipv6;
  final String downloaded;
  final String uploaded;
  final ServerProtocol? protocol;
  final String? transport;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final labels = context.t.connectionInfo;

    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.border, width: metrics.scale),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: metrics.spacingSm,
            horizontal: metrics.spacingMd,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spacingMd,
            children: [
              _Cells([
                (labels.ipv4, _value(ipv4)),
                (labels.ipv6, _value(ipv6)),
              ]),
              SizedBox(
                width: protocolMinWidth * metrics.scale,
                child: _Cells([
                  (
                    labels.protocol,
                    protocol == null
                        ? _value('-')
                        : ProtocolLine(
                          protocol: protocol!,
                          transport: transport,
                        ),
                  ),
                ]),
              ),
              _Cells([
                (labels.downloaded, _value(downloaded)),
                (labels.uploaded, _value(uploaded)),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _value(String text) => Builder(
    builder:
        (context) => Text(
          text,
          maxLines: 1,
          style: context.tokens.typography.code.copyWith(
            color: context.tokens.colors.fg,
          ),
        ),
  );
}

class _Cells extends StatelessWidget {
  const _Cells(this.cells);

  final List<(String, Widget)> cells;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: metrics.spacingMd,
      children: [
        for (final (label, value) in cells)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spacingXs,
            children: [
              Text(
                label,
                maxLines: 1,
                style: tokens.typography.labelS.copyWith(
                  color: tokens.colors.mutedFg,
                ),
              ),
              value,
            ],
          ),
      ],
    );
  }
}
