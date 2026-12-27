// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/sources/parsed_server.dart';
import '../../i18n/translations.g.dart';
import '../format/deadline.dart';
import '../format/subscription_usage.dart';
import '../format/units.dart';
import '../l10n/subscription_text.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import 'badges/protocol_line.dart';
import 'chevron_text_button.dart';
import 'geo_files_note.dart';
import 'glitch_button.dart';
import 'measure_line_width.dart';
import 'subscription_tones.dart';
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

  bool get hasPhoneLine =>
      stateLine != null || usage.metered || deadline != null;

  bool get runningLow =>
      stateLine != null ||
      usageToneOf(usage) != UsageTone.calm ||
      (deadline?.tone ?? DeadlineTone.calm) != DeadlineTone.calm;

  Object get _drawn => (
    providerName,
    usage.used,
    usage.total,
    deadline,
    stateLine,
  );

  @override
  bool operator ==(Object other) =>
      other is SubscriptionStatus && other._drawn == _drawn;

  @override
  int get hashCode => _drawn.hashCode;
}

/// K4's subscription status in the one form the shell draws: the desktop's
/// bar across the window, or the phone's line under the select-server
/// button. The desktop leads with the session's duration while one runs and
/// ends in Details; the phone has the traffic and one dated fact.
///
/// The deadline arrives in the form of its slot (`barDeadline` or
/// `noteDeadline`), and the widget reads no clock.
class SubscriptionStatusBar extends StatelessWidget {
  const SubscriptionStatusBar({
    required this.mode,
    required this.status,
    this.geoFiles,
    this.sessionDuration,
    this.sessionHeld = false,
    this.detailsOpen = false,
    this.onToggleDetails,
    super.key,
  });

  /// The desktop bar's height; the shell reserves it.
  static const height = 48.0;
  static const phoneWidth = 500.0;
  static const trafficBarWidth = 100.0;
  final ShellMode mode;
  final SubscriptionStatus status;

  /// Stands in the deadline's place while rules wait for a file.
  final GeoFilesNote? geoFiles;

  /// The session's length, written; null while there is no session.
  final String? sessionDuration;

  /// The link is lost under the session (K4 `held`): the length reads
  /// `muted-fg`, since it is the last the session knew.
  final bool sessionHeld;
  final bool detailsOpen;
  final VoidCallback? onToggleDetails;

  @override
  Widget build(BuildContext context) =>
      mode.isDesktopScope
          ? _DesktopBar(
            status: status,
            geoFiles: geoFiles,
            sessionDuration: sessionDuration,
            sessionHeld: sessionHeld,
            detailsOpen: detailsOpen,
            onToggleDetails: onToggleDetails,
          )
          : _PhoneLine(status: status, geoFiles: geoFiles);
}

class _DesktopBar extends StatelessWidget {
  const _DesktopBar({
    required this.status,
    required this.geoFiles,
    required this.sessionDuration,
    required this.sessionHeld,
    required this.detailsOpen,
    required this.onToggleDetails,
  });

  final SubscriptionStatus status;
  final GeoFilesNote? geoFiles;
  final String? sessionDuration;
  final bool sessionHeld;
  final bool detailsOpen;
  final VoidCallback? onToggleDetails;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return Material(
      color: colors.surface,
      child: SizedBox(
        height: SubscriptionStatusBar.height * metrics.scale,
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
                          color:
                              sessionHeld
                                  ? colors.mutedFg
                                  : colors.accentGreenFg,
                        ),
                      ),
                    Expanded(
                      child: LayoutBuilder(
                        builder:
                            (context, constraints) => Row(
                              spacing: metrics.spacingLg,
                              children: [
                                // The name gives way to the facts first.
                                Flexible(
                                  child: Text(
                                    status.providerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tokens.typography.body.copyWith(
                                      color: colors.strongMuted,
                                    ),
                                  ),
                                ),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: math.max(
                                      0,
                                      constraints.maxWidth - metrics.spacingLg,
                                    ),
                                  ),
                                  child: SubscriptionInfo(
                                    status: status,
                                    geoFiles: geoFiles,
                                    form: SubscriptionInfoForm.bar,
                                    calmFiguresColor: colors.mutedFg,
                                  ),
                                ),
                              ],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Builder(
                builder:
                    (context) => ChevronTextButton(
                      label: context.t.serverSelection.details,
                      icon:
                          detailsOpen
                              ? context.tokens.icons.chevronDown
                              : context.tokens.icons.chevronUp,
                      calm: context.tokens.colors.surface,
                      expanded: detailsOpen,
                      onTap: onToggleDetails,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneLine extends StatelessWidget {
  const _PhoneLine({required this.status, required this.geoFiles});

  final SubscriptionStatus status;
  final GeoFilesNote? geoFiles;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return Material(
      type: MaterialType.transparency,
      child: Align(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: SubscriptionStatusBar.phoneWidth * metrics.scale,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.all(metrics.spacingXs),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SubscriptionInfo(
                  status: status,
                  geoFiles: geoFiles,
                  form: SubscriptionInfoForm.line,
                  calmFiguresColor: context.tokens.colors.mutedFg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The slot a [SubscriptionInfo] is drawn in.
enum SubscriptionInfoForm {
  /// The desktop bar: a 100 wide bar and the deadline, packed to the left. The
  /// bar gives way to the words, and is left out under
  /// [SubscriptionInfo.minimumBarWidth].
  bar,

  /// The phone's line, and a footer's row too narrow for its name: the bar
  /// takes what the deadline leaves.
  line,

  /// A row of the advanced footer: the bar takes the rest and the deadline
  /// stands in a column at the right edge, as wide as the widest deadline of
  /// the rows it is aligned with.
  row,
}

/// The subscription's own facts: the traffic bar with its figures and the dated
/// fact, or the danger line that replaces them. [geoFiles] takes the dated
/// fact's place, in the bar and in the phone's line. [calmFiguresColor] is the
/// figures' colour while the allowance is calm; null paints them in the bar's.
class SubscriptionInfo extends StatelessWidget {
  const SubscriptionInfo({
    required this.status,
    required this.form,
    this.geoFiles,
    this.calmFiguresColor,
    this.rowNoteWidth = minimumRowNoteWidth,
    super.key,
  });

  /// The narrowest deadline column of [SubscriptionInfoForm.row].
  static const minimumRowNoteWidth = 96.0;

  /// The least a bar keeps beside its words.
  static const minimumBarWidth = 24.0;

  /// The least a bar keeps on the line it shares with [geoFiles] (K4).
  static const minimumBarWidthBesideNote = 48.0;

  final SubscriptionStatus status;
  final SubscriptionInfoForm form;
  final GeoFilesNote? geoFiles;
  final Color? calmFiguresColor;

  /// The deadline column of [SubscriptionInfoForm.row], already scaled.
  final double rowNoteWidth;

  /// The traffic figures as drawn, or null for a subscription with no limit.
  static String? figuresLabel(
    SubscriptionStatus status,
    Translations$notification$units$en units,
  ) =>
      status.usage.metered
          ? '${formatBytes(status.usage.used, units)} / '
              '${formatBytes(status.usage.total!, units)}'
          : null;

  /// The deadline as drawn in [form], or null when there is none.
  static String? deadlineLabel(
    BuildContext context,
    SubscriptionStatus status,
    SubscriptionInfoForm form,
  ) => status.deadline?.localized(
    context.t.subscription,
    form == SubscriptionInfoForm.bar ? DeadlineSlot.bar : DeadlineSlot.note,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final bodyS = tokens.typography.bodyS;
    final usage = status.usage;

    if (status.stateLine case final line?) {
      return Text(
        line,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: bodyS.copyWith(color: colors.dangerFg),
      );
    }

    final units = context.t.notification.units;
    final usageTone = usageToneOf(usage);
    final barColor = usageToneColor(colors, usageTone);
    final figuresColor = usageFiguresColor(
      colors,
      usageTone,
      calm: calmFiguresColor,
    );
    final bar = TrafficBar(fraction: usage.fraction, color: barColor);

    final figures = figuresLabel(status, units);
    final figuresText =
        figures == null
            ? null
            : Text(
              figures,
              maxLines: 1,
              style: bodyS.copyWith(color: figuresColor),
            );
    if (geoFiles case final note?) {
      return LayoutBuilder(
        builder:
            (context, constraints) => _withNote(
              context,
              constraints.maxWidth,
              note,
              bar: bar,
              figures: figuresText,
            ),
      );
    }
    final traffic = [
      if (figuresText != null) ...[Expanded(child: bar), figuresText],
    ];

    final deadline = status.deadline;
    final deadlineText =
        deadline == null
            ? null
            : Text(
              deadlineLabel(context, status, form)!,
              maxLines: form == SubscriptionInfoForm.line ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: bodyS.copyWith(
                color: deadlineToneColor(colors, deadline.tone),
              ),
            );

    return switch (form) {
      SubscriptionInfoForm.bar => LayoutBuilder(
        builder: (context, constraints) {
          final label = deadlineLabel(context, status, form);
          var wordsWidth = 0.0;
          for (final word in [
            if (figures != null) figures,
            if (label != null) label,
          ]) {
            wordsWidth +=
                metrics.spacingXs + measureLineWidth(context, word, bodyS);
          }
          final barWidth = _packedBarWidth(
            context,
            constraints.maxWidth - wordsWidth,
          );
          return Row(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacingXs,
            children: [
              if (figuresText != null) ...[
                if (barWidth >= minimumBarWidth * metrics.scale)
                  SizedBox(width: barWidth, child: bar),
                figuresText,
              ],
              if (deadlineText != null) Flexible(child: deadlineText),
            ],
          );
        },
      ),
      SubscriptionInfoForm.line => LayoutBuilder(
        builder: (context, constraints) {
          // The deadline keeps its whole width and the bar gives way: a
          // flexible deadline beside the bar would split the room evenly.
          final deadlineWidth =
              deadlineText == null
                  ? 0.0
                  : math.min(
                    measureLineWidth(
                      context,
                      deadlineLabel(context, status, form)!,
                      bodyS,
                    ),
                    constraints.maxWidth,
                  );
          if (figures != null &&
              deadlineText != null &&
              measureLineWidth(context, figures, bodyS) +
                      metrics.spacingXs +
                      deadlineWidth +
                      metrics.spacingLg >
                  constraints.maxWidth) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: metrics.spacing2xs,
              children: [
                Row(spacing: metrics.spacingXs, children: traffic),
                deadlineText,
              ],
            );
          }
          return Row(
            spacing: metrics.spacingLg,
            children: [
              if (traffic.isNotEmpty)
                Expanded(
                  child: Row(spacing: metrics.spacingXs, children: traffic),
                ),
              if (deadlineText != null)
                SizedBox(width: deadlineWidth, child: deadlineText),
            ],
          );
        },
      ),
      SubscriptionInfoForm.row => Row(
        spacing: metrics.spacingSm,
        children: [
          Expanded(
            child:
                traffic.isEmpty
                    ? const SizedBox.shrink()
                    : Row(spacing: metrics.spacingXs, children: traffic),
          ),
          SizedBox(width: rowNoteWidth, child: deadlineText),
        ],
      ),
    };
  }

  /// The desktop bar's traffic bar in the [room] its words leave it.
  double _packedBarWidth(BuildContext context, double room) => math.min(
    SubscriptionStatusBar.trafficBarWidth * context.tokens.metrics.scale,
    room,
  );

  /// The traffic beside [note], whose words are never cut: the [bar] gives way,
  /// then goes, and where the figures do not fit beside the note either, the
  /// note takes a line of its own and the bar is back.
  Widget _withNote(
    BuildContext context,
    double width,
    GeoFilesNote note, {
    required Widget bar,
    required Text? figures,
  }) {
    if (figures == null) return note;

    final metrics = context.tokens.metrics;
    final roomBesideFigures =
        width -
        measureLineWidth(context, figures.data!, figures.style!) -
        metrics.spacingXs;
    final roomBesideNote =
        roomBesideFigures +
        metrics.spacingXs -
        metrics.spacingLg -
        note.widthOf(context);
    final sharesLine = roomBesideNote >= 0;
    final room =
        sharesLine ? roomBesideNote - metrics.spacingXs : roomBesideFigures;
    final showsBar =
        room >=
        (sharesLine ? minimumBarWidthBesideNote : minimumBarWidth) *
            metrics.scale;
    final packed = form == SubscriptionInfoForm.bar;
    final traffic = Row(
      mainAxisSize: packed ? MainAxisSize.min : MainAxisSize.max,
      spacing: metrics.spacingXs,
      children: [
        if (showsBar)
          packed
              ? SizedBox(width: _packedBarWidth(context, room), child: bar)
              : Expanded(child: bar),
        figures,
      ],
    );

    if (!sharesLine) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.spacing2xs,
        children: [traffic, note],
      );
    }
    return Row(
      mainAxisSize: packed ? MainAxisSize.min : MainAxisSize.max,
      spacing: metrics.spacingLg,
      children: [packed ? traffic : Expanded(child: traffic), note],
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
    this.rawLink,
    this.transport,
    this.onCopyIpv4,
    this.onCopyIpv6,
    super.key,
  });

  static const protocolMinWidth = 152.0;

  /// What a value the session has not produced is written as.
  static const none = '-';

  final String ipv4;
  final String ipv6;
  final String downloaded;
  final String uploaded;
  final ServerProtocol? protocol;
  final String? rawLink;
  final String? transport;

  /// Each address carries a copy control; one with no address to copy yet has
  /// no callback, and its control is disabled.
  final VoidCallback? onCopyIpv4;
  final VoidCallback? onCopyIpv6;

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
              _Cells(
                cells: [
                  _Cell(
                    labels.ipv4,
                    _MonoValue(ipv4),
                    copyable: true,
                    copy: onCopyIpv4,
                  ),
                  _Cell(
                    labels.ipv6,
                    _MonoValue(ipv6),
                    copyable: true,
                    copy: onCopyIpv6,
                  ),
                ],
              ),
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: protocolMinWidth * metrics.scale,
                  ),
                  child: _Cells(
                    cells: [
                      _Cell(
                        labels.protocol,
                        protocol == null
                            ? _MonoValue(none)
                            : ProtocolLine(
                              protocol: protocol!,
                              rawLink: rawLink,
                              transport: transport,
                              marksUnverifiedTls: true,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              _Cells(
                cells: [
                  _Cell(labels.downloaded, _MonoValue(downloaded)),
                  _Cell(labels.uploaded, _MonoValue(uploaded)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A value of the details grid, in the code face.
class _MonoValue extends StatelessWidget {
  const _MonoValue(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      text,
      maxLines: 1,
      style: tokens.typography.code.copyWith(color: tokens.colors.fg),
    );
  }
}

/// One value of the details grid under its label. A [copyable] cell ends its
/// label line in the F1 copy control, disabled while [copy] is null.
class _Cell {
  const _Cell(this.label, this.value, {this.copyable = false, this.copy});

  final String label;
  final Widget value;
  final VoidCallback? copy;
  final bool copyable;
}

class _Cells extends StatelessWidget {
  const _Cells({required this.cells});

  final List<_Cell> cells;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: metrics.spacingMd,
      children: [
        for (final cell in cells)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spacingXs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: metrics.spacingXs,
                children: [
                  Text(
                    cell.label,
                    maxLines: 1,
                    style: tokens.typography.labelS.copyWith(
                      color: tokens.colors.mutedFg,
                    ),
                  ),
                  if (cell.copyable)
                    GlitchButton.icon(
                      icon: tokens.icons.copy,
                      semanticLabel: context.t.accessibility.copy,
                      onPressed: cell.copy,
                      confirmsCopy: true,
                    ),
                ],
              ),
              cell.value,
            ],
          ),
      ],
    );
  }
}
