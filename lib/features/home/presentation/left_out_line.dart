// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/server_display_name.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/remote_controls.dart';
import '../../../data/db/app_database.dart';
import '../../../i18n/translations.g.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/table_column_layout.dart';
import 'table_columns.dart';

/// Where a left-out line stands: in the picker's list, in the Auto row's
/// columns, or in the advanced table, in the group head's.
enum LeftOutPlacement { list, table }

/// K10 and K12's line under the Auto row naming how many servers the pool's
/// engine leaves out, collapsed until tapped; opened, the servers by name with
/// their protocol. Nothing is drawn when [servers] is empty.
class LeftOutLine extends StatefulWidget {
  const LeftOutLine({
    required this.servers,
    this.placement = LeftOutPlacement.list,
    this.remote,
    this.focusNode,
    this.onKeyEvent,
    super.key,
  });

  static const height = 32.0;

  final List<SavedServer> servers;
  final LeftOutPlacement placement;

  /// Makes the line a stop for a remote: OK expands it, and every other key
  /// goes to [onKeyEvent]. Left out, the line answers a tap alone. [focusNode]
  /// is the node the caller keeps to move the D-pad here.
  final RemoteControls? remote;
  final FocusNode? focusNode;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  State<LeftOutLine> createState() => _LeftOutLineState();
}

class _LeftOutLineState extends State<LeftOutLine> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.servers.isEmpty) return const SizedBox.shrink();

    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final table = widget.placement == LeftOutPlacement.table;
    final icons = tokens.icons;

    final glyph = GlyphSlot(
      icon:
          table
              ? (_expanded ? icons.chevronDown : icons.expand)
              : (_expanded ? icons.chevronUp : icons.chevronDown),
      size: GlitchMetrics.chevronGlyphSize,
      box: ChoiceRow.trailingSlot,
      color: colors.mutedFg,
    );
    final label = context.t.serverSelection.auto.leftOut(
      n: widget.servers.length,
    );
    void toggle() => setState(() => _expanded = !_expanded);
    final count = Expanded(
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
      ),
    );

    Widget line(bool lifted) => Semantics(
      expanded: _expanded,
      child: GlitchSurface(
        calm:
            table
                ? colors.bg
                : lifted
                ? colors.surface2
                : colors.surface,
        onTap: toggle,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundCard),
            ),
        child: SizedBox(
          height: LeftOutLine.height * metrics.scale,
          child: Padding(
            padding: EdgeInsets.only(
              left: table ? 0 : metrics.spacingSm,
              right: table ? metrics.spacingMd : metrics.spacingSm,
            ),
            child: Row(
              spacing: table ? 0 : metrics.spacingSm,
              children:
                  table
                      ? [glyph, count]
                      : [
                        SizedBox(width: ChoiceRow.trailingSlot * metrics.scale),
                        count,
                        glyph,
                      ],
            ),
          ),
        ),
      ),
    );
    final remote = widget.remote;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (remote == null)
          line(false)
        else
          remote.stop(
            label: label,
            radius: null,
            focusNode: widget.focusNode,
            onSelect: toggle,
            onKeyEvent: widget.onKeyEvent,
            builder: line,
          ),
        if (_expanded)
          for (final server in widget.servers)
            _LeftOutServer(server: server, placement: widget.placement),
      ],
    );
  }
}

class _LeftOutServer extends StatelessWidget {
  const _LeftOutServer({required this.server, required this.placement});

  final SavedServer server;
  final LeftOutPlacement placement;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final table = placement == LeftOutPlacement.table;
    final columns = table ? TableColumnLayoutScope.of(context) : null;

    final name = Text(
      serverDisplayName(server),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.bodyS.copyWith(color: tokens.colors.strongMuted),
    );
    final tableName = Expanded(
      child: Row(
        spacing: metrics.spacingXs,
        children: [
          CountryFlag.row(countryCode: server.countryCode),
          Expanded(child: name),
        ],
      ),
    );
    final protocol =
        table
            ? ProtocolLine(
              protocol: server.protocol,
              rawLink: server.rawLink,
              transport: server.transport,
              compact: true,
            )
            : ProtocolLine.withLeading(
              protocol: server.protocol,
              rawLink: server.rawLink,
              transport: server.transport,
              leading: name,
              alignEnd: true,
            );

    return SizedBox(
      height: LeftOutLine.height * scale,
      child: Padding(
        padding:
            table
                ? TableColumns.linePadding(metrics)
                : EdgeInsets.symmetric(horizontal: metrics.spacingSm),
        child: Row(
          spacing: table ? TableColumns.gutter(metrics) : metrics.spacingSm,
          children:
              table
                  ? [
                    tableName,
                    SizedBox(
                      width: columns!.widthOf(ServersTableColumn.ping.name),
                    ),
                    SizedBox(
                      width: columns.widthOf(ServersTableColumn.protocol.name),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: protocol,
                      ),
                    ),
                    SizedBox(
                      width:
                          columns.widthOf(ServersTableColumn.updated.name) +
                          TableColumns.actionsCell(metrics),
                    ),
                  ]
                  : [
                    SizedBox(
                      width: ChoiceRow.trailingSlot * scale,
                      child: Center(
                        child: CountryFlag.row(countryCode: server.countryCode),
                      ),
                    ),
                    Expanded(child: protocol),
                    SizedBox(width: ChoiceRow.trailingSlot * scale),
                  ],
        ),
      ),
    );
  }
}
