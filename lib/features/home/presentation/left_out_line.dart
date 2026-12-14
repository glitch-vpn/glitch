// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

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
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/table_column_layout.dart';
import 'table_columns.dart';

/// Where a left-out line stands: in the picker's list, in the Auto row's
/// columns, or in the advanced table, in the group head's.
enum LeftOutPlacement { list, table }

/// K10 and K12's line under the Auto row naming how many servers the pool's
/// engine leaves out, collapsed until tapped; opened, the servers by name with
/// their protocol. Nothing is drawn when [servers] is empty.
class LeftOutLine extends StatelessWidget {
  const LeftOutLine({
    required this.servers,
    required this.expanded,
    required this.onToggle,
    this.placement = LeftOutPlacement.list,
    this.remote,
    this.focusNode,
    this.onKeyEvent,
    super.key,
  });

  static const height = 32.0;

  final List<SavedServer> servers;
  final bool expanded;
  final VoidCallback onToggle;
  final LeftOutPlacement placement;

  /// Makes the line a stop for a remote: OK expands it, and every other key
  /// goes to [onKeyEvent]. Left out, the line answers a tap alone. [focusNode]
  /// is the node the caller keeps to move the D-pad here.
  final RemoteControls? remote;
  final FocusNode? focusNode;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  Widget build(BuildContext context) {
    if (servers.isEmpty) return const SizedBox.shrink();

    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final table = placement == LeftOutPlacement.table;
    final icons = tokens.icons;

    final glyph = GlyphSlot(
      icon:
          table
              ? (expanded ? icons.chevronDown : icons.expand)
              : (expanded ? icons.chevronUp : icons.chevronDown),
      size: GlitchMetrics.chevronGlyphSize,
      box: ChoiceRow.trailingSlot,
      color: colors.mutedFg,
    );
    final label = context.t.serverSelection.auto.leftOut(n: servers.length);
    void toggle() => onToggle();
    final count = Expanded(
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
      ),
    );

    Widget line(bool lifted) => Semantics(
      expanded: expanded,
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
    final remote = this.remote;

    if (remote == null) return line(false);
    return remote.stop(
      label: label,
      radius: null,
      focusNode: focusNode,
      onSelect: toggle,
      onKeyEvent: onKeyEvent,
      builder: line,
    );
  }
}

/// The left-out line and, while it is open, its servers, in the scroll view
/// that hosts this sliver. Opening it stays with this sliver, so scrolling the
/// line away does not fold the servers.
class LeftOutSliver extends StatefulWidget {
  const LeftOutSliver({
    required this.servers,
    this.placement = LeftOutPlacement.list,
    this.remote,
    this.focusNode,
    this.onKeyEvent,
    super.key,
  });

  final List<SavedServer> servers;
  final LeftOutPlacement placement;
  final RemoteControls? remote;
  final FocusNode? focusNode;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  State<LeftOutSliver> createState() => _LeftOutSliverState();
}

class _LeftOutSliverState extends State<LeftOutSliver> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final servers = widget.servers;
    if (servers.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    final extent = LeftOutLine.height * context.tokens.metrics.scale;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: LeftOutLine(
            servers: servers,
            expanded: _expanded,
            onToggle: () => setState(() => _expanded = !_expanded),
            placement: widget.placement,
            remote: widget.remote,
            focusNode: widget.focusNode,
            onKeyEvent: widget.onKeyEvent,
          ),
        ),
        if (_expanded)
          GlitchLazySliver(
            itemCount: servers.length,
            gap: 0,
            itemExtent: extent,
            itemFocusable: (_) => false,
            itemKey: (index) => ValueKey(servers[index].id),
            itemBuilder:
                (context, index) => LeftOutServerRow(
                  key: ValueKey(servers[index].id),
                  server: servers[index],
                  placement: widget.placement,
                ),
          ),
      ],
    );
  }
}

/// The left-out line where the parent is a box, not a sliver. Opened, the
/// servers are the same lazy list, in a viewport as tall as they are until
/// that would be taller than half of [paneHeight], so the list the pane holds
/// below keeps the rest.
class LeftOutBlock extends StatefulWidget {
  const LeftOutBlock({
    required this.servers,
    required this.paneHeight,
    this.placement = LeftOutPlacement.list,
    this.remote,
    this.focusNode,
    this.onKeyEvent,
    super.key,
  });

  final List<SavedServer> servers;

  /// The height of the pane this block and the list under it share.
  final double paneHeight;
  final LeftOutPlacement placement;
  final RemoteControls? remote;
  final FocusNode? focusNode;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  State<LeftOutBlock> createState() => _LeftOutBlockState();
}

class _LeftOutBlockState extends State<LeftOutBlock> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final servers = widget.servers;
    final extent = LeftOutLine.height * context.tokens.metrics.scale;
    final full = servers.length * extent;
    final height = math.min(full, widget.paneHeight / 2);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LeftOutLine(
          servers: servers,
          expanded: _expanded,
          onToggle: () => setState(() => _expanded = !_expanded),
          placement: widget.placement,
          remote: widget.remote,
          focusNode: widget.focusNode,
          onKeyEvent: widget.onKeyEvent,
        ),
        if (_expanded && servers.isNotEmpty)
          SizedBox(
            height: height,
            child: CustomScrollView(
              physics:
                  height == full ? const NeverScrollableScrollPhysics() : null,
              slivers: [
                GlitchLazySliver(
                  itemCount: servers.length,
                  gap: 0,
                  itemExtent: extent,
                  itemFocusable: (_) => false,
                  itemKey: (index) => ValueKey(servers[index].id),
                  itemBuilder:
                      (context, index) => LeftOutServerRow(
                        key: ValueKey(servers[index].id),
                        server: servers[index],
                        placement: widget.placement,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class LeftOutServerRow extends StatelessWidget {
  const LeftOutServerRow({
    required this.server,
    required this.placement,
    super.key,
  });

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
