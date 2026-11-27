// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'badges/ping_badge.dart';
import 'badges/protocol_line.dart';
import 'country_flag.dart';
import 'glitch_loader.dart';
import 'glitch_options_menu.dart';
import 'glitch_radio.dart';
import 'remote_controls.dart';
import 'glitch_surface.dart';
import 'server_row_actions.dart';
import 'glyph_slot.dart';
import 'inline_name_field.dart';
import '../../data/sources/parsed_server.dart';

/// A choice row in K10 and K11. The container it sits in is `surface`, so
/// the pointer's tint is one rung up; the picked row is the neutral `surface3`
/// fill. There is no ring: a row carries one cue.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    required this.children,
    this.selected = false,
    this.held = false,
    this.lifted = false,
    this.onTap,
    this.onSecondaryTap,
    this.onLongPress,
    super.key,
  }) : _singleLine = false;

  const ChoiceRow.singleLine({
    required this.children,
    this.selected = false,
    this.onTap,
    super.key,
  }) : held = false,
       lifted = false,
       onSecondaryTap = null,
       onLongPress = null,
       _singleLine = true;

  /// Every row ends in a 32 slot after the ping, so the pings of Auto, the
  /// providers and the servers share one right edge.
  static const trailingSlot = 32.0;

  /// The slot a row leaves empty where it has no ⋮, star or chevron; the phone's
  /// star stands in a box as wide (`GlitchMetrics.iconButton`, 32 on touch).
  static Widget emptyTrailingSlot(double scale) =>
      SizedBox.square(dimension: trailingSlot * scale);
  final List<Widget> children;
  final bool selected;

  /// The row's context menu is open.
  final bool held;

  /// The remote's focus, which takes the pointer's one-rung-up fill.
  final bool lifted;
  final bool _singleLine;
  final VoidCallback? onTap;
  final VoidCallback? onSecondaryTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return GlitchSurface(
      calm: lifted ? colors.surface2 : colors.surface,
      selected: selected,
      held: held,
      onTap: onTap,
      onSecondaryTap: onSecondaryTap,
      onLongPress: onLongPress,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundCard),
          ),
      child: SizedBox(
        height: _singleLine ? metrics.listRow : metrics.listRowTall,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
          child: Row(spacing: metrics.spacingSm, children: children),
        ),
      ),
    );
  }
}

/// One choice of several as a two-line row: its radio alone marks the one
/// picked. With a [remote] the row is a stop for it. Nothing inside the row
/// reads for a screen reader: [name] and the pick stand for it.
class RadioChoiceRow extends StatelessWidget {
  const RadioChoiceRow({
    required this.name,
    required this.subtitle,
    required this.picked,
    required this.onPicked,
    this.remote,
    super.key,
  });

  final String name;
  final Widget subtitle;
  final bool picked;
  final VoidCallback onPicked;
  final RemoteControls? remote;

  @override
  Widget build(BuildContext context) {
    Widget row({bool lifted = false}) => ChoiceRow(
      lifted: lifted,
      onTap: onPicked,
      children: [
        GlitchRadio(value: picked),
        ChoiceTwoLines(title: name, subtitle: subtitle),
      ],
    );

    if (remote case final remote?) {
      // One node reads the name, the pick and the group, as on the phone: the
      // target's own node takes the label, so the pick is merged into it.
      return MergeSemantics(
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          checked: picked,
          child: remote.stop(
            label: name,
            radius: context.tokens.metrics.roundCard,
            autofocus: picked,
            onSelect: onPicked,
            builder: (focused) => row(lifted: focused),
          ),
        ),
      );
    }

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: picked,
      label: name,
      child: ExcludeSemantics(child: row()),
    );
  }
}

/// A label over a second line, filling what the row's ends leave.
class ChoiceTwoLines extends StatelessWidget {
  const ChoiceTwoLines({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final Widget subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.metrics.spacing2xs,
        children: [ChoiceTitle(title: title), subtitle],
      ),
    );
  }
}

class ChoiceTitle extends StatelessWidget {
  const ChoiceTitle({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
    );
  }
}

class ChoiceCaption extends StatelessWidget {
  const ChoiceCaption({required this.text, this.color, super.key});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.bodyS.copyWith(
        color: color ?? tokens.colors.mutedFg,
      ),
    );
  }
}

/// The ⋮ of a row, or an empty slot where the row has nothing to offer, so the
/// columns beside it stay where they are.
class MenuSlot extends StatelessWidget {
  const MenuSlot({required this.items, super.key});

  final List<GlitchMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    if (items.isEmpty) {
      return ChoiceRow.emptyTrailingSlot(scale);
    }
    return GlitchOptionsMenu(items: items);
  }
}

/// The rename field in the place of a row's text, focused; the row keeps its
/// height.
class _Rename extends StatelessWidget {
  const _Rename({
    required this.name,
    required this.onRenamed,
    required this.onCancelled,
  });

  final String name;
  final ValueChanged<String> onRenamed;
  final VoidCallback onCancelled;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InlineNameField(
      initialValue: name,
      onSubmitted: onRenamed,
      onCancelled: onCancelled,
    ),
  );
}

/// K10's provider: the ⋮ at the left, the name over the one fact worth
/// knowing, the provider's best ping, and the chevron that opens its servers.
class ProviderChoiceRow extends StatelessWidget {
  const ProviderChoiceRow({
    required this.name,
    required this.fact,
    required this.pingMilliseconds,
    required this.menuItems,
    required this.onOpen,
    this.factColor,
    this.selected = false,
    this.renaming = false,
    this.onRenamed,
    this.onRenameCancelled,
    super.key,
  });

  final String name;
  final String fact;
  final Color? factColor;
  final int? pingMilliseconds;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onOpen;
  final bool selected;
  final bool renaming;
  final ValueChanged<String>? onRenamed;
  final VoidCallback? onRenameCancelled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ChoiceRow(
      selected: selected,
      onTap: renaming ? null : onOpen,
      children: [
        MenuSlot(items: menuItems),
        if (renaming)
          _Rename(
            name: name,
            onRenamed: onRenamed ?? (_) {},
            onCancelled: onRenameCancelled ?? () {},
          )
        else
          ChoiceTwoLines(
            title: name,
            subtitle: ChoiceCaption(text: fact, color: factColor),
          ),
        PingBadge(milliseconds: pingMilliseconds),
        GlyphSlot(
          icon: tokens.icons.expand,
          size: GlitchMetrics.chevronGlyphSize,
          box: ChoiceRow.trailingSlot,
          color: tokens.colors.fg,
        ),
      ],
    );
  }
}

/// K39 aligns Auto's glyph and ping with the surrounding choice rows.
class AutoChoiceRow extends StatelessWidget {
  const AutoChoiceRow({
    required this.title,
    required this.pingMilliseconds,
    required this.onTap,
    this.selected = false,
    this.leadWidth = CountryFlag.rowWidth,
    this.trailingWidth,
    super.key,
  });

  // Also `SelectServerButton.balancingMarkSize`.
  static const leadGlyphSize = 16.0;

  final String title;
  final int? pingMilliseconds;
  final VoidCallback onTap;
  final bool selected;

  /// The width of the column the glyph is centred in.
  final double leadWidth;

  /// The width the servers under this row give their actions, where it is not
  /// the ⋮ slot's, so the pings stand at one right edge.
  final double? trailingWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ChoiceRow.singleLine(
      selected: selected,
      onTap: onTap,
      children: [
        GlyphSlot(
          icon: tokens.icons.vpnLock,
          size: leadGlyphSize,
          box: leadWidth,
          color: tokens.colors.fg,
        ),
        Expanded(child: ChoiceTitle(title: title)),
        PingBadge(milliseconds: pingMilliseconds),
        if (trailingWidth case final width?)
          SizedBox(width: width)
        else
          const MenuSlot(items: []),
      ],
    );
  }
}

/// K10's Favourites: `star` centred in the lead column, the count and the best
/// ping, and the chevron that opens them. With none it holds its place and
/// takes no press.
class FavouritesChoiceRow extends StatelessWidget {
  const FavouritesChoiceRow({
    required this.title,
    required this.caption,
    required this.pingMilliseconds,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final String title;
  final String caption;
  final int? pingMilliseconds;

  /// Whether Favourites' Auto, or a server picked from the favourites, is the
  /// choice.
  final bool selected;

  /// Null while there is nothing to open.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return ChoiceRow(
      selected: selected,
      onTap: onTap,
      children: [
        GlyphSlot(
          icon: tokens.icons.favourite,
          size: AutoChoiceRow.leadGlyphSize,
          box: ChoiceRow.trailingSlot,
          color: tokens.colors.fg,
        ),
        ChoiceTwoLines(title: title, subtitle: ChoiceCaption(text: caption)),
        if (onTap != null) ...[
          PingBadge(milliseconds: pingMilliseconds),
          GlyphSlot(
            icon: tokens.icons.expand,
            size: GlitchMetrics.chevronGlyphSize,
            box: ChoiceRow.trailingSlot,
            color: tokens.colors.fg,
          ),
        ] else
          ChoiceRow.emptyTrailingSlot(scale),
      ],
    );
  }
}

/// K11's server: the flag, the name over its protocol line, the ping and, in
/// Home's choice, the favourite's star. A phone row has no ⋮: its options
/// ([menuItems]) open by a long press on the row. A desktop row ends in
/// `ServerRowActions`, the star and the ⋮ that show while the row is lit, and
/// opens the same options by a right click.
class ServerChoiceRow extends StatefulWidget {
  const ServerChoiceRow({
    required this.name,
    required this.protocol,
    required this.rawLink,
    required this.pingMilliseconds,
    required this.onTap,
    this.transport,
    this.countryCode,
    this.provider,
    this.favourite,
    this.desktop = false,
    this.heldUnstarred = false,
    this.menuItems = const [],
    this.pinging = false,
    this.selected = false,
    this.renaming = false,
    this.onRenamed,
    this.onRenameCancelled,
    super.key,
  });

  final String name;
  final ServerProtocol protocol;
  final String rawLink;
  final String? transport;
  final String? countryCode;

  /// The provider's name in the protocol line's place, in Favourites.
  final String? provider;

  /// The star's position and what a press does; null where the row has no star.
  final ({bool on, VoidCallback onToggle})? favourite;

  /// The desktop's row, which ends in the actions cell, rather than the
  /// phone's, which has the star alone.
  final bool desktop;

  /// The row is a favourite kept after its star was removed: the desktop's
  /// actions cell shows the outline at rest.
  final bool heldUnstarred;
  final List<GlitchMenuItem> menuItems;

  /// The server's own ping runs: the loader holds the ping's slot.
  final bool pinging;
  final int? pingMilliseconds;
  final VoidCallback onTap;
  final bool selected;
  final bool renaming;
  final ValueChanged<String>? onRenamed;
  final VoidCallback? onRenameCancelled;

  @override
  State<ServerChoiceRow> createState() => _ServerChoiceRowState();
}

class _ServerChoiceRowState extends State<ServerChoiceRow> {
  final _menu = GlitchMenuController();
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final favourite = widget.favourite;
    final hasMenu = widget.menuItems.isNotEmpty && !widget.renaming;
    final desktop = widget.desktop;

    final row = ChoiceRow(
      selected: widget.selected,
      held: _menuOpen,
      onTap: widget.renaming ? null : widget.onTap,
      onSecondaryTap: hasMenu ? _menu.open : null,
      onLongPress: hasMenu && !desktop ? _menu.open : null,
      children: [
        CountryFlag.row(countryCode: widget.countryCode),
        if (widget.renaming)
          _Rename(
            name: widget.name,
            onRenamed: widget.onRenamed ?? (_) {},
            onCancelled: widget.onRenameCancelled ?? () {},
          )
        else ...[
          ChoiceTwoLines(
            title: widget.name,
            subtitle: switch (widget.provider) {
              final provider? => ChoiceCaption(text: provider),
              null => ProtocolLine(
                protocol: widget.protocol,
                rawLink: widget.rawLink,
                transport: widget.transport,
              ),
            },
          ),
          if (widget.pinging)
            GlitchLoader(
              bars: 3,
              height: PingBadge.loaderHeight * tokens.metrics.scale,
            )
          else
            PingBadge(milliseconds: widget.pingMilliseconds),
          if (favourite != null && desktop)
            ServerRowActions(
              favourite: favourite.on,
              outlineAtRest: widget.heldUnstarred,
              menuItems: widget.menuItems,
              menu: _menu,
              onToggleFavourite: favourite.onToggle,
            )
          else if (favourite != null)
            FavouriteToggle(on: favourite.on, onPressed: favourite.onToggle)
          else
            ChoiceRow.emptyTrailingSlot(tokens.metrics.scale),
        ],
      ],
    );

    if (!hasMenu || desktop) return row;
    return GlitchRowMenu(
      items: widget.menuItems,
      controller: _menu,
      onOpenChanged: (open) => setState(() => _menuOpen = open),
      child: row,
    );
  }
}
