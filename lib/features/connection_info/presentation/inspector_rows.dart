// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_table_head_label.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/route_target_line.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/vpn/session_records.dart';
import '../../../i18n/translations.g.dart';
import '../application/inspector_controller.dart';

/// K24's column widths for one table width. The time, network, inbound and
/// outbound columns are fixed; host and source take what is left down to 120
/// each; the rule, only while the engine reports one, keeps at least 120 and
/// takes the rest. Without a rule host and source share its width, 3 : 2.
class InspectorColumns {
  const InspectorColumns._({
    required this.host,
    required this.source,
    required this.hasRule,
  });

  static const time = 88.0;
  static const network = 32.0;
  static const inbound = 64.0;
  static const outbound = 128.0;

  static const _hostMaximum = 152.0;
  static const _sourceMaximum = 136.0;
  static const _flexibleMinimum = 120.0;

  final double host;
  final double source;
  final bool hasRule;

  /// [available] is the width inside a row's padding, in design pixels.
  factory InspectorColumns.within(double available, {required bool hasRule}) {
    final columns = hasRule ? 7 : 6;
    final fixed = time + network + inbound + outbound + (columns - 1) * _gap;
    final rest = math.max(0.0, available - fixed);
    if (!hasRule) {
      return InspectorColumns._(
        host: rest * 3 / 5,
        source: rest * 2 / 5,
        hasRule: false,
      );
    }
    final wanted = _hostMaximum + _sourceMaximum;
    final forHostAndSource = math.max(
      2 * _flexibleMinimum,
      math.min(wanted, rest - _flexibleMinimum),
    );
    final share = forHostAndSource / wanted;
    return InspectorColumns._(
      host: math.max(_flexibleMinimum, _hostMaximum * share),
      source: math.max(_flexibleMinimum, _sourceMaximum * share),
      hasRule: true,
    );
  }

  static const _gap = 8.0;

  /// The cells of a line, in order, 8 apart: [cells] has one entry per column.
  Widget line(
    BuildContext context, {
    required Widget time,
    required Widget network,
    required Widget host,
    required Widget source,
    required Widget inbound,
    required Widget outbound,
    Widget? rule,
  }) {
    final metrics = context.tokens.metrics;
    final scale = metrics.scale;
    Widget fixed(double width, Widget child) =>
        SizedBox(width: width * scale, child: child);

    return Row(
      spacing: metrics.spacingXs,
      children: [
        fixed(InspectorColumns.time, time),
        fixed(InspectorColumns.network, network),
        fixed(this.host, host),
        fixed(this.source, source),
        fixed(InspectorColumns.inbound, inbound),
        fixed(InspectorColumns.outbound, outbound),
        if (hasRule) Expanded(child: rule ?? const SizedBox.shrink()),
      ],
    );
  }
}

/// A connection's address as the core writes it: an IPv6 host in brackets.
String hostAndPort(VpnConnEvent event) =>
    event.host.contains(':')
        ? '[${event.host}]:${event.port}'
        : '${event.host}:${event.port}';

/// The core's tag in its K16 colour: proxy `accent-green`, direct `accent-blue`,
/// block and a rejected connection `accent-pink`. The core's own plumbing has no
/// outbound's colour and is `strong-muted`.
Color outcomeColor(BuildContext context, RouteOutcome outcome) {
  final colors = context.tokens.colors;
  return switch (outcome) {
    ProxyOutcome() => colors.accentGreenFg,
    DirectOutcome() => colors.accentBlueFg,
    BlockOutcome() => colors.accentPinkFg,
    NamedTargetOutcome() => colors.fg,
    InternalOutcome() => colors.strongMuted,
  };
}

/// Where a connection went: the core's tag in its outcome colour, or, for a
/// named server, group or chain, the target's name in `fg` with its glyph.
/// [dense] is a table cell's one clipped line; without it the outbound is K25's
/// field, a chain whole.
class InspectorOutbound extends ConsumerWidget {
  const InspectorOutbound({required this.record, this.dense = true, super.key});

  final InspectorRecord record;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outcome = record.outcome;
    if (outcome is NamedTargetOutcome) {
      final target = ref.watch(
        inspectorTargetsProvider.select(
          (targets) => targets.of(outcome.coreId),
        ),
      );
      // The id of what a rule named that is no longer stored: a server that is
      // gone, drawn as one.
      final line = RouteTargetLine(
        dense: dense,
        target:
            target ?? RouteTarget.server(serverId: null, name: outcome.coreId),
      );
      if (!dense) return line;
      return ClipRect(
        child: Align(alignment: Alignment.centerLeft, child: line),
      );
    }
    final typography = context.tokens.typography;
    return Text(
      record.event.outbound,
      maxLines: dense ? 1 : null,
      overflow: dense ? TextOverflow.ellipsis : null,
      style: (dense ? typography.codeS : typography.code).copyWith(
        color: outcomeColor(context, outcome),
      ),
    );
  }
}

/// K24's table head: 24, the rows' own padding, `overline` captions in
/// `muted-fg` over a `border` line.
class InspectorTableHead extends StatelessWidget {
  const InspectorTableHead({required this.columns, super.key});

  static const height = 24.0;

  final InspectorColumns columns;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    Widget caption(String text) => GlitchTableHeadLabel(text);

    return SizedBox(
      height: height * metrics.scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: tokens.colors.border,
              width: metrics.scale,
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
          child: columns.line(
            context,
            time: caption(translations.record.time),
            network: caption(translations.inspector.networkHead),
            host: caption(translations.inspector.hostHead),
            source: caption(translations.record.source),
            inbound: caption(translations.record.inbound),
            outbound: caption(translations.record.outbound),
            rule: caption(translations.record.rule),
          ),
        ),
      ),
    );
  }
}

/// A connection in K24's table: 32, padding 0 16, radius 12, code-s on one
/// line. The time and network are `muted-fg`, the host `strong-muted`, the
/// source, inbound and rule `fg`.
class InspectorRow extends StatelessWidget {
  const InspectorRow({
    required this.record,
    required this.columns,
    required this.selected,
    this.onTap,
    this.lifted = false,
    super.key,
  });

  static const height = 32.0;

  final InspectorRecord record;
  final InspectorColumns columns;
  final bool selected;

  /// Null on the television, whose rows open nothing.
  final VoidCallback? onTap;

  /// The remote's focus, which takes the `surface2` fill.
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final event = record.event;

    Widget cell(String text, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.codeS.copyWith(color: color),
    );

    return GlitchSurface(
      calm: lifted ? colors.surface2 : colors.bg,
      hovered: colors.surface,
      pressed: colors.surface2,
      selected: selected,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundCard),
          ),
      child: SizedBox(
        height: height * metrics.scale,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
          child: columns.line(
            context,
            time: cell(
              formatTimeWithMilliseconds(event.at.toLocal()),
              colors.mutedFg,
            ),
            network: cell(event.network, colors.mutedFg),
            host: cell(hostAndPort(event), colors.strongMuted),
            source: cell(event.src, colors.fg),
            inbound: cell(event.inbound, colors.fg),
            outbound: InspectorOutbound(record: record),
            rule: cell(event.rule, colors.fg),
          ),
        ),
      ),
    );
  }
}

/// The phone's connection: 48, padding 8 12, radius 12, two code-s lines. The
/// host with its port in `fg` over the time, the network and the outbound; the
/// target's name gives way first.
class PhoneInspectorRow extends StatelessWidget {
  const PhoneInspectorRow({
    required this.record,
    required this.selected,
    required this.onTap,
    super.key,
  });

  static const height = 48.0;

  final InspectorRecord record;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final event = record.event;
    final style = tokens.typography.codeS;

    return GlitchSurface(
      calm: colors.bg,
      hovered: colors.surface,
      pressed: colors.surface2,
      selected: selected,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundCard),
          ),
      child: SizedBox(
        height: height * metrics.scale,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: metrics.spacingSm,
            vertical: metrics.spacingXs,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 16 * metrics.scale,
                child: Text(
                  hostAndPort(event),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: colors.fg),
                ),
              ),
              SizedBox(
                height: 16 * metrics.scale,
                child: Row(
                  spacing: metrics.spacingXs,
                  children: [
                    Text(
                      formatTimeWithMilliseconds(event.at.toLocal()),
                      maxLines: 1,
                      style: style.copyWith(color: colors.mutedFg),
                    ),
                    Text(
                      event.network,
                      maxLines: 1,
                      style: style.copyWith(color: colors.mutedFg),
                    ),
                    Flexible(child: InspectorOutbound(record: record)),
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
