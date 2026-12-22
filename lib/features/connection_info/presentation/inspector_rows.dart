// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_table_head_label.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_table_head.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/text_row_extent.dart';
import '../../../core/ui/route_target_line.dart';
import '../../../core/ui/table_column_layout.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/vpn/session_records.dart';
import '../../../i18n/translations.g.dart';
import '../application/inspector_controller.dart';
import '../application/inspector_recording.dart';
import 'info_toolbar.dart';

/// K24's columns, by the id their widths are stored under. Time and network
/// hold their content's width. Host, source, inbound and outbound are the
/// user's to resize; the rule takes the rest while the engine reports one, and
/// without it the host does. The [compact] table of the simple window leaves
/// source and inbound to the record's details.
class InspectorColumns {
  const InspectorColumns._();

  static const time = 'time';
  static const network = 'network';
  static const host = 'host';
  static const source = 'source';
  static const inbound = 'inbound';
  static const outbound = 'outbound';
  static const rule = 'rule';

  static const _timeWidth = 88.0;
  static const _networkWidth = 32.0;
  static const _hostWidth = 152.0;
  static const _compactHostWidth = 168.0;
  static const _sourceWidth = 136.0;
  static const _inboundWidth = 64.0;
  static const _outboundWidth = 160.0;
  static const _flexibleMinimum = 120.0;
  static const _outboundMinimum = 80.0;

  static List<TableColumn> of({required bool compact, required bool hasRule}) {
    return [
      const TableColumn.fixed(id: time, width: _timeWidth),
      const TableColumn.fixed(id: network, width: _networkWidth),
      if (hasRule)
        TableColumn(
          id: host,
          defaultWidth: compact ? _compactHostWidth : _hostWidth,
          minimumWidth: _flexibleMinimum,
          giveWayRank: 0,
        )
      else
        const TableColumn.rest(id: host, minimumWidth: _flexibleMinimum),
      if (!compact) ...const [
        TableColumn(
          id: source,
          defaultWidth: _sourceWidth,
          minimumWidth: _flexibleMinimum,
          giveWayRank: 0,
        ),
        TableColumn(
          id: inbound,
          defaultWidth: _inboundWidth,
          minimumWidth: _inboundWidth,
          giveWayRank: 1,
        ),
      ],
      const TableColumn(
        id: outbound,
        defaultWidth: _outboundWidth,
        minimumWidth: _outboundMinimum,
        giveWayRank: 1,
      ),
      if (hasRule)
        const TableColumn.rest(id: rule, minimumWidth: _flexibleMinimum),
    ];
  }

  /// What a row's width holds besides the columns: its padding and the gaps.
  static double reservedWidth(GlitchMetrics metrics, int columnCount) =>
      2 * recordRowPadding(metrics) + (columnCount - 1) * metrics.spacingXs;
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

/// K24's table head: the columns' captions in `overline` over a `border` line,
/// with K5's handle on the edge of each column the user can resize.
class InspectorTableHead extends StatelessWidget {
  const InspectorTableHead({this.resizable = true, super.key});

  final bool resizable;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final translations = context.t;
    Widget caption(String text) => GlitchTableHeadLabel(text);

    return GlitchTableHead(
      gap: metrics.spacingXs,
      padding: EdgeInsets.symmetric(horizontal: recordRowPadding(metrics)),
      resizable: resizable,
      captions: {
        InspectorColumns.time: caption(translations.record.time),
        InspectorColumns.network: caption(translations.inspector.networkHead),
        InspectorColumns.host: caption(translations.inspector.hostHead),
        InspectorColumns.source: caption(translations.record.source),
        InspectorColumns.inbound: caption(translations.record.inbound),
        InspectorColumns.outbound: caption(translations.record.outbound),
        InspectorColumns.rule: caption(translations.record.rule),
      },
    );
  }
}

/// A connection in K24's table: 32, [recordRowPadding], radius 12, code-s on
/// one line. The time and network are `muted-fg`, the host `strong-muted`, the
/// source, inbound and rule `fg`.
class InspectorRow extends StatelessWidget {
  const InspectorRow({
    required this.record,
    required this.selected,
    this.onTap,
    this.lifted = false,
    super.key,
  });

  static const height = 32.0;

  static const textLines = 1;

  static RowText rowText(BuildContext context) => (
    lines: textLines,
    style: context.tokens.typography.codeS,
  );

  final InspectorRecord record;
  final bool selected;

  /// Null on the television, whose rows open nothing.
  final VoidCallback? onTap;

  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final event = record.event;
    final code = InspectorRow.rowText(context).style;
    final layout = TableColumnLayoutScope.of(context);

    Widget cell(String text, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: code.copyWith(color: color),
    );

    Widget cellOf(String id) => switch (id) {
      InspectorColumns.time => cell(
        formatTimeWithMilliseconds(event.at.toLocal()),
        colors.mutedFg,
      ),
      InspectorColumns.network => cell(event.network, colors.mutedFg),
      InspectorColumns.host => cell(hostAndPort(event), colors.strongMuted),
      InspectorColumns.source => cell(event.src, colors.fg),
      InspectorColumns.inbound => cell(event.inbound, colors.fg),
      InspectorColumns.outbound => InspectorOutbound(record: record),
      InspectorColumns.rule => cell(event.rule, colors.fg),
      _ => throw ArgumentError.value(id, 'id', 'not an Inspector column'),
    };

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
        height: textRowExtent(
          context: context,
          designHeight: height * metrics.scale,
          style: code,
          lines: textLines,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: recordRowPadding(metrics)),
          child: Row(
            spacing: metrics.spacingXs,
            children: [
              for (final column in layout.columns)
                layout.cell(column.id, cellOf(column.id)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The phone's connection: 48, padding 8 12, radius 12, two code-s lines. The
/// host with its port in `fg` over the time, the network and the outbound; the
/// target's name gives way first.
class TouchInspectorRow extends StatelessWidget {
  const TouchInspectorRow({
    required this.record,
    required this.selected,
    required this.onTap,
    super.key,
  });

  static const height = 48.0;

  static const textLines = 2;

  static RowText rowText(BuildContext context) => (
    lines: textLines,
    style: context.tokens.typography.codeS,
  );

  final InspectorRecord record;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final event = record.event;
    final style = TouchInspectorRow.rowText(context).style;
    final lineHeight = lineHeightOf(context, style);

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
        height: textRowExtent(
          context: context,
          designHeight: height * metrics.scale,
          style: style,
          lines: textLines,
        ),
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
                height: lineHeight,
                child: Text(
                  hostAndPort(event),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: colors.fg),
                ),
              ),
              SizedBox(
                height: lineHeight,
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
