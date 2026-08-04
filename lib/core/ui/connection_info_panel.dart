import 'package:flutter/material.dart';

import '../../data/sources/parsed_server.dart';
import '../theme/glitch_tokens.dart';
import 'badges/protocol_badge.dart';
import 'country_flag.dart';
import 'glyph_slot.dart';

sealed class ConnectionInfoEntry {
  const ConnectionInfoEntry(this.label);

  final String label;
}

class ConnectionInfoValue extends ConnectionInfoEntry {
  const ConnectionInfoValue(super.label, this.value);

  final String value;
}

/// The design reads a server's name as prose and everything else in the panel
/// as a machine value, so this one carries Tektur where [ConnectionInfoValue]
/// carries the mono face.
class ConnectionInfoName extends ConnectionInfoEntry {
  const ConnectionInfoName(super.label, this.value);

  final String value;
}

class ConnectionInfoCountry extends ConnectionInfoEntry {
  const ConnectionInfoCountry(super.label, this.value, this.countryCode);

  final String value;
  final String? countryCode;
}

class ConnectionInfoProtocol extends ConnectionInfoEntry {
  const ConnectionInfoProtocol(super.label, this.protocol, this.transport);

  final ServerProtocol protocol;
  final String? transport;
}

/// The header states the connection itself rather than captioning the panel, and
/// it is the whole tap target. The design gives hover and pressed their own
/// container fills, so they are painted on the card instead of layered as an ink
/// overlay, which would tint the header twice.
///
/// Rows alternate between two surfaces instead of being separated by rules.
class ConnectionInfoPanel extends StatefulWidget {
  const ConnectionInfoPanel({
    required this.status,
    required this.entries,
    required this.emptyMessage,
    required this.expanded,
    required this.onToggle,
    super.key,
  });

  static const headerHeight = 32.0;
  static const iconBox = 32.0;
  static const chevronBox = 32.0;
  static const stateDuration = Duration(milliseconds: 140);
  static const iconSize = 16.0;
  static const rowHeight = 16.0;
  static const rowGap = 8.0;

  /// The design leaves 10 between the header and the rows, which falls between
  /// `spacing-xs` and `spacing-sm` and has no token of its own.
  static const bodyGap = 10.0;

  /// The same 10, between a row's label and its value.
  static const valueGap = 10.0;

  final String status;
  final List<ConnectionInfoEntry> entries;

  /// Drawn in place of the rows when nothing is selected — a panel that is
  /// always on screen needs a state for having nothing to report.
  final String emptyMessage;

  final bool expanded;
  final VoidCallback onToggle;

  @override
  State<ConnectionInfoPanel> createState() => _ConnectionInfoPanelState();
}

class _ConnectionInfoPanelState extends State<ConnectionInfoPanel> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    final fill = switch ((_pressed, _hovered)) {
      (true, _) => colors.surface3,
      (_, true) => colors.surface2,
      _ => colors.surface,
    };

    return AnimatedContainer(
      duration: ConnectionInfoPanel.stateDuration,
      curve: Curves.easeOut,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
        border: Border.all(color: colors.border, width: scale),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.all(tokens.metrics.spacingSm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                status: widget.status,
                expanded: widget.expanded,
                onToggle: widget.onToggle,
                onHover: (value) => setState(() => _hovered = value),
                onHighlight: (value) => setState(() => _pressed = value),
              ),
              if (widget.expanded) ...[
                SizedBox(height: ConnectionInfoPanel.bodyGap * scale),
                _Body(
                  entries: widget.entries,
                  emptyMessage: widget.emptyMessage,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.status,
    required this.expanded,
    required this.onToggle,
    required this.onHover,
    required this.onHighlight,
  });

  final String status;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<bool> onHover;
  final ValueChanged<bool> onHighlight;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return InkWell(
      onTap: onToggle,
      onHover: onHover,
      onHighlightChanged: onHighlight,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      child: SizedBox(
        height: ConnectionInfoPanel.headerHeight * scale,
        child: Row(
          children: [
            GlyphSlot(
              icon: tokens.icons.info,
              size: ConnectionInfoPanel.iconSize,
              box: ConnectionInfoPanel.iconBox,
              color: colors.fg,
            ),
            Expanded(
              child: Text(
                status,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.header6.copyWith(color: colors.fg),
              ),
            ),
            GlyphSlot(
              icon: expanded ? tokens.icons.chevronDown : tokens.icons.collapse,
              size: ConnectionInfoPanel.iconSize,
              box: ConnectionInfoPanel.chevronBox,
              color: colors.fg,
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.entries, required this.emptyMessage});

  final List<ConnectionInfoEntry> entries;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    if (entries.isEmpty) {
      return Text(
        emptyMessage,
        textAlign: TextAlign.center,
        style: tokens.typography.labelSm.copyWith(color: tokens.colors.mutedFg),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, entry) in entries.indexed) ...[
          if (index > 0)
            SizedBox(height: ConnectionInfoPanel.rowGap * tokens.metrics.scale),
          _Row(entry: entry, striped: index.isOdd),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.striped});

  final ConnectionInfoEntry entry;
  final bool striped;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    final label = Text(
      entry.label,
      style: tokens.typography.labelXs.copyWith(color: colors.mutedFg),
    );

    final gap = ConnectionInfoPanel.valueGap * scale;

    final value = switch (entry) {
      ConnectionInfoValue(:final value) => _MonoValue(value),
      ConnectionInfoName(:final value) => Text(
        value,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.right,
        style: tokens.typography.labelXs.copyWith(color: colors.fg),
      ),
      ConnectionInfoCountry(:final value, :final countryCode) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: _MonoValue(value)),
          SizedBox(width: gap),
          CountryFlag(countryCode: countryCode),
        ],
      ),
      ConnectionInfoProtocol(:final protocol, :final transport) =>
        ProtocolBadge(protocol: protocol, transport: transport),
    };

    return Container(
      constraints: BoxConstraints(
        minHeight: ConnectionInfoPanel.rowHeight * scale,
      ),
      padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
      color: striped ? colors.surface3 : colors.surface2,
      child: Row(
        children: [
          label,
          SizedBox(width: gap),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: value),
          ),
        ],
      ),
    );
  }
}

class _MonoValue extends StatelessWidget {
  const _MonoValue(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      value,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      style: tokens.typography.codeXs.copyWith(color: tokens.colors.fg),
    );
  }
}
