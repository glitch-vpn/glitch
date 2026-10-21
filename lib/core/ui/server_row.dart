// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../data/sources/parsed_server.dart';
import '../theme/glitch_tokens.dart';
import 'badges/ping_badge.dart';
import 'glitch_options_menu.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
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

class ServerRow extends StatelessWidget {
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

  // The `label` role's line height.
  static const nameRowHeight = 20.0;
  static const nameRowHeightWithMenu = 24.0;
  static const badgeRowGap = 8.0;
  static const verticalPadding = 8.0;

  /// F2's rename stands where the name and the badges were.
  static const renameHeight =
      nameRowHeightWithMenu + badgeRowGap + ProtocolBadge.height;
  static const menuSize = 24.0;
  static const checkSize = 16.0;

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
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    final nameStyle = tokens.typography.label.copyWith(
      color: enabled ? colors.fg : colors.mutedFg,
    );

    final row = GlitchSurface(
      calm: colors.surface2,
      picked: selected,
      enabled: enabled && !editing,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
            border: Border.all(
              color: selected ? colors.accentGreen : colors.border,
              width: scale,
            ),
          ),
      child: Padding(
        // F5's card padding, 8 4 8 12.
        padding: EdgeInsets.fromLTRB(
          tokens.metrics.spacingSm,
          ServerRow.verticalPadding * scale,
          tokens.metrics.spacing2xs,
          ServerRow.verticalPadding * scale,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              // F2's rename takes the place of the name and the protocol, as
              // K11's rename does: the ping and the menu stay beside it, and
              // the row keeps its height.
              height:
                  (editing
                      ? ServerRow.renameHeight
                      : menuItems.isEmpty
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
                              onSubmitted: onRenamed ?? (_) {},
                              onCancelled: onRenameCancelled ?? () {},
                            )
                            : Text(
                              data.name,
                              overflow: TextOverflow.ellipsis,
                              style: nameStyle,
                            ),
                  ),
                  if (editing) ...[
                    SizedBox(width: tokens.metrics.spacingXs),
                    PingBadge(milliseconds: enabled ? data.pingMs : null),
                  ],
                  if (menuItems.isNotEmpty)
                    GlitchOptionsMenu(
                      items: menuItems,
                      size: ServerRow.menuSize,
                    ),
                  if (selected) ...[
                    SizedBox(width: tokens.metrics.spacingXs),
                    GlyphSlot(
                      icon: tokens.icons.check,
                      size: ServerRow.checkSize,
                      color: colors.accentGreen,
                    ),
                  ],
                ],
              ),
            ),
            if (!editing) ...[
              SizedBox(height: ServerRow.badgeRowGap * scale),
              SizedBox(
                height: ProtocolBadge.height * scale,
                child: Row(
                  children: [
                    PingBadge(milliseconds: enabled ? data.pingMs : null),
                    SizedBox(width: tokens.metrics.spacing2xs),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ProtocolBadge(
                          protocol: data.protocol,
                          transport: data.transport,
                          dimmed: !enabled,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );

    final reason = unsupportedReason;
    if (!enabled && reason != null) {
      return Tooltip(message: reason, child: row);
    }
    return row;
  }
}
