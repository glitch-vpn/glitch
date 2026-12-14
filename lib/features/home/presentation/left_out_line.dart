// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/server_display_name.dart';
import '../../../core/layout/tv_layout.dart';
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
    this.pinnedRoom,
    super.key,
  });

  final List<SavedServer> servers;
  final LeftOutPlacement placement;
  final RemoteControls? remote;
  final FocusNode? focusNode;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  /// Holds the line at the top of the scroll while the section's rows pass
  /// under it, with this much room above and below the line for its focus
  /// ring, and the rows fading in under the room below. A remote that pages
  /// through the rows keeps its focus on the line, so the line stays in view.
  /// Left null, the line scrolls away with the rows.
  final double? pinnedRoom;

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
    final tokens = context.tokens;
    final extent = LeftOutLine.height * tokens.metrics.scale;
    final line = LeftOutLine(
      servers: servers,
      expanded: _expanded,
      onToggle: () => setState(() => _expanded = !_expanded),
      placement: widget.placement,
      remote: widget.remote,
      focusNode: widget.focusNode,
      onKeyEvent: widget.onKeyEvent,
    );
    return SliverMainAxisGroup(
      slivers: [
        if (widget.pinnedRoom case final room?)
          SliverPersistentHeader(
            pinned: true,
            delegate: _PinnedLineDelegate(
              room: room,
              extent: extent,
              fade: TvLayout.moreBelowFade * tokens.metrics.scale,
              background: tokens.colors.bg,
              line: line,
            ),
          )
        else
          SliverToBoxAdapter(child: line),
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

class _PinnedLineDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedLineDelegate({
    required this.room,
    required this.extent,
    required this.fade,
    required this.background,
    required this.line,
  });

  final double room;
  final double extent;
  final double fade;
  final Color background;
  final Widget line;

  @override
  double get minExtent => room + extent + room;

  @override
  double get maxExtent => room + extent + room;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: ColoredBox(
          color: background,
          child: Padding(padding: EdgeInsets.only(top: room), child: line),
        ),
      ),
      // Held at the top, the rows pass under it.
      if (shrinkOffset >= maxExtent)
        Positioned(
          left: 0,
          right: 0,
          top: maxExtent,
          height: fade,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [background, background.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ),
    ],
  );

  @override
  bool shouldRebuild(_PinnedLineDelegate oldDelegate) => true;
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
