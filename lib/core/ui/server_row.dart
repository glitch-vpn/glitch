import 'package:flutter/material.dart';

import '../../data/sources/parsed_server.dart';
import '../theme/glitch_tokens.dart';
import 'badges/ping_badge.dart';
import 'glitch_options_menu.dart';
import 'inline_name_field.dart';
import 'badges/protocol_badge.dart';
import 'country_flag.dart';

class ServerRowData {
  const ServerRowData({
    required this.name,
    required this.protocol,
    this.transport,
    this.countryCode,
    this.pingMs,
  });

  final String name;
  final ServerProtocol protocol;
  final String? transport;
  final String? countryCode;
  final int? pingMs;
}

class ServerRow extends StatefulWidget {
  const ServerRow({
    required this.data,
    this.selected = false,
    this.enabled = true,
    this.unsupportedReason,
    this.onTap,
    this.menuItems = const [],
    this.editing = false,
    this.onRenamed,
    this.onRenameCancelled,
    super.key,
  });

  static const nameRowHeight = 18.0;
  static const nameRowHeightWithMenu = 24.0;
  static const badgeRowGap = 8.0;
  static const nameLineHeight = nameRowHeight / 14;
  static const verticalPadding = 8.0;
  static const menuSize = 24.0;
  static const menuIconSize = 14.0;
  static const stateDuration = Duration(milliseconds: 140);

  /// The design leaves 10 between the flag and the name, which falls between
  /// `spacing-xs` and `spacing-sm` and has no token of its own.
  static const nameGap = 10.0;

  /// A menu makes the name row taller, which the design carries as a separate
  /// `user-server` component rather than a variant.
  static double heightFor({required bool withMenu}) =>
      (withMenu ? nameRowHeightWithMenu : nameRowHeight) +
      badgeRowGap +
      ProtocolBadge.height +
      verticalPadding * 2;

  final ServerRowData data;
  final bool selected;

  /// False when the pinned engine cannot carry this protocol. The design has no
  /// variant for it, so it is derived from tokens: muted text, dimmed flag and
  /// badge, no tap target.
  final bool enabled;
  final String? unsupportedReason;

  final VoidCallback? onTap;

  /// Only a pasted config can be renamed or deleted on its own, so the group
  /// that owns it decides whether the row carries a menu.
  final List<GlitchMenuItem> menuItems;

  final bool editing;
  final ValueChanged<String>? onRenamed;
  final VoidCallback? onRenameCancelled;

  @override
  State<ServerRow> createState() => _ServerRowState();
}

class _ServerRowState extends State<ServerRow> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final data = widget.data;
    final selected = widget.selected;
    final enabled = widget.enabled;
    final menuItems = widget.menuItems;
    final editing = widget.editing;

    final nameStyle = tokens.typography.header6.copyWith(
      fontWeight: FontWeight.w400,
      height: ServerRow.nameLineHeight,
      leadingDistribution: TextLeadingDistribution.even,
      color: enabled ? colors.fg : colors.mutedFg,
    );

    // The design draws calm and selected only, so hover and pressed are ours,
    // taken from the surface ladder the icon buttons already climb.
    final fill = switch ((_pressed, _hovered)) {
      (true, _) => colors.border,
      (_, true) => selected ? colors.border : colors.surface3,
      _ => selected ? colors.accentBgYellow : colors.surface2,
    };

    final row = AnimatedContainer(
      duration: ServerRow.stateDuration,
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(
        horizontal: tokens.metrics.spacingSm,
        vertical: ServerRow.verticalPadding * scale,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
        border: Border.all(
          color: selected ? colors.accentYellow : colors.border,
          width: scale,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height:
                (menuItems.isEmpty && !editing
                    ? ServerRow.nameRowHeight
                    : ServerRow.nameRowHeightWithMenu) *
                scale,
            child: Row(
              children: [
                CountryFlag(countryCode: data.countryCode, dimmed: !enabled),
                SizedBox(width: ServerRow.nameGap * scale),
                Expanded(
                  child:
                      editing
                          ? InlineNameField(
                            initialValue: data.name,
                            style: nameStyle.copyWith(height: null),
                            onSubmitted: widget.onRenamed ?? (_) {},
                            onCancelled: widget.onRenameCancelled ?? () {},
                          )
                          : Text(
                            data.name,
                            overflow: TextOverflow.ellipsis,
                            style: nameStyle,
                          ),
                ),
                if (menuItems.isNotEmpty && !editing)
                  GlitchOptionsMenu(
                    items: menuItems,
                    size: ServerRow.menuSize,
                    iconSize: ServerRow.menuIconSize,
                  ),
              ],
            ),
          ),
          SizedBox(height: ServerRow.badgeRowGap * scale),
          SizedBox(
            height: ProtocolBadge.height * scale,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PingBadge(milliseconds: enabled ? data.pingMs : null),
                Flexible(
                  child: ProtocolBadge(
                    protocol: data.protocol,
                    transport: data.transport,
                    dimmed: !enabled,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final material = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
      clipBehavior: Clip.antiAlias,
      child:
          enabled && !editing
              ? InkWell(
                onTap: widget.onTap,
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                onHighlightChanged: (value) => setState(() => _pressed = value),
                onHover: (value) => setState(() => _hovered = value),
                child: row,
              )
              : row,
    );

    final reason = widget.unsupportedReason;
    if (!enabled && reason != null) {
      return Tooltip(message: reason, child: material);
    }
    return material;
  }
}
