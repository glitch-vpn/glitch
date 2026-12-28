// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/tables.dart' show ConnectionMode;
import '../../data/live_session.dart';
import '../../data/ping_runs.dart';
import '../../i18n/translations.g.dart';
import '../l10n/proxy_session.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'badges/ping_badge.dart';
import 'badges/server_ping_badge.dart';
import 'badges/protocol_line.dart';
import 'country_flag.dart';
import 'glitch_button.dart';
import 'glitch_loader.dart';
import 'glitch_options_menu.dart';
import 'glitch_radio.dart';
import 'remote_controls.dart';
import 'glitch_surface.dart';
import 'server_row_actions.dart';
import 'glyph_slot.dart';
import 'inline_name_field.dart';
import 'text_row_extent.dart';
import '../../data/sources/parsed_server.dart';
import '../l10n/provider_fact_text.dart';
import 'subscription_tones.dart';
import 'control_semantics.dart';

/// A choice row in K10 and K11. The container it sits in is `surface`, so
/// the pointer's tint is one rung up; the picked row is the neutral `surface3`
/// fill. There is no ring: a row carries one cue.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    required this.children,
    this.selected = false,
    this.held = false,
    this.lifted = false,
    this.onPage = false,
    this.enabled = true,
    this.onTap,
    this.onSecondaryTap,
    this.onLongPress,
    this.semanticLabel,
    super.key,
  }) : _singleLine = false;

  const ChoiceRow.singleLine({
    required this.children,
    this.selected = false,
    this.onPage = false,
    this.onTap,
    this.semanticLabel,
    super.key,
  }) : held = false,
       lifted = false,
       enabled = true,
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

  /// The row stands on the page's `bg` rather than in a container's `surface`
  /// (the tablet's list): at rest it has no fill, under a pointer `surface2`
  /// and pressed `surface3`.
  final bool onPage;

  /// False for a row that cannot be picked. It keeps its [onTap], since the
  /// surface names a row for a screen reader only where it has one.
  final bool enabled;
  final bool _singleLine;
  final VoidCallback? onTap;
  final VoidCallback? onSecondaryTap;
  final VoidCallback? onLongPress;

  /// The button name for a row that keeps its own controls reachable.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    final surface = GlitchSurface(
      enabled: enabled,
      calm:
          onPage
              ? colors.bg
              : lifted
              ? colors.surface2
              : colors.surface,
      hovered: onPage ? colors.surface2 : null,
      pressed: onPage ? colors.surface3 : null,
      selected: selected,
      held: held,
      onTap: onTap,
      onSecondaryTap: onSecondaryTap,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundCard),
          ),
      // The height stays unbounded, so a line sizes to its text. A bounded
      // maximum would let a trailing badge grow into it and the row would
      // fill its parent.
      child: UnconstrainedBox(
        constrainedAxis: Axis.horizontal,
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: _singleLine ? metrics.listRow : metrics.listRowTall,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              metrics.spacingSm,
              0,
              onPage ? metrics.spacingXs : metrics.spacingSm,
              0,
            ),
            child: Row(spacing: metrics.spacingSm, children: children),
          ),
        ),
      ),
    );

    return Opacity(
      opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
      child: surface,
    );
  }
}

/// One choice of several as a two-line row: its radio alone marks the one
/// picked. With a [remote] the row is a stop for it.
class RadioChoiceRow extends StatelessWidget {
  const RadioChoiceRow({
    required this.name,
    required this.subtitle,
    required this.picked,
    required this.onPicked,
    this.remote,
    super.key,
  }) : _factText = null;

  RadioChoiceRow.provider({
    required this.name,
    required ProviderFactWords fact,
    required this.picked,
    required this.onPicked,
    this.remote,
    super.key,
  }) : subtitle = ProviderFactCaption(fact: fact),
       _factText = fact.text;

  final String name;
  final String? _factText;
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
          value: _factText,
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

    return ControlSemantics(
      oneOfGroup: true,
      checked: picked,
      label: name,
      value: _factText,
      onTap: onPicked,
      child: row(),
    );
  }
}

/// One choice of several as a one-line row: the F3 radio alone marks the one in
/// force, and the row has no fill of its own.
class RadioChoiceItem extends StatelessWidget {
  const RadioChoiceItem({
    required this.name,
    required this.picked,
    required this.onPicked,
    super.key,
  });

  final String name;
  final bool picked;
  final VoidCallback onPicked;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ControlSemantics(
      oneOfGroup: true,
      checked: picked,
      label: name,
      onTap: onPicked,
      child: ChoiceRow.singleLine(
        onTap: onPicked,
        children: [
          GlitchRadio(value: picked),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.label.copyWith(color: tokens.colors.fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// A label over a second line, filling what the row's ends leave.
class ChoiceTwoLines extends StatelessWidget {
  const ChoiceTwoLines({
    required this.title,
    required this.subtitle,
    this.titleEnd,
    this.speakTitle = true,
    super.key,
  });

  final String title;
  final Widget subtitle;
  final Widget? titleEnd;

  /// False where the row that holds these lines already says [title].
  final bool speakTitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final titleEnd = this.titleEnd;

    return Expanded(
      child: Column(
        // The row's box already sets the minimum, so the lines take only
        // the height they need.
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.metrics.spacing2xs,
        children: [
          if (titleEnd == null)
            ChoiceTitle(title: title, spoken: speakTitle)
          else
            Row(
              spacing: tokens.metrics.spacingSm,
              children: [
                Expanded(child: ChoiceTitle(title: title, spoken: speakTitle)),
                titleEnd,
              ],
            ),
          subtitle,
        ],
      ),
    );
  }
}

class ChoiceTitle extends StatelessWidget {
  const ChoiceTitle({required this.title, this.spoken = true, super.key});

  final String title;

  /// False where a parent already says [title], so the line stays on screen
  /// and out of the tree.
  final bool spoken;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
    );
    return spoken ? text : ExcludeSemantics(child: text);
  }
}

class ChoiceCaption extends StatelessWidget {
  const ChoiceCaption({
    required this.text,
    this.color,
    this.maxLines = 1,
    super.key,
  });

  final String text;
  final Color? color;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.bodyS.copyWith(
        color: color ?? tokens.colors.mutedFg,
      ),
    );
  }
}

/// K10's fact about a provider under its name, in its tone. A count to the end
/// takes a second line in a list too narrow for it, its number with its unit.
class ProviderFactCaption extends StatelessWidget {
  const ProviderFactCaption({required this.fact, super.key});

  final ProviderFactWords fact;

  @override
  Widget build(BuildContext context) => ChoiceCaption(
    text: fact.text,
    color: deadlineToneColor(context.tokens.colors, fact.tone),
    maxLines: fact.wraps ? 2 : 1,
  );
}

/// A Favourites row's second line: the provider the server comes from, then
/// its protocol line, so the row reads as a provider's does with the provider
/// added. A short line shrinks the provider to its ellipsis; the protocol line
/// keeps its own width.
class ProviderProtocolLine extends StatelessWidget {
  const ProviderProtocolLine({
    required this.provider,
    required this.protocol,
    this.rawLink,
    this.transport,
    super.key,
  });

  final String provider;
  final ServerProtocol protocol;
  final String? rawLink;
  final String? transport;

  @override
  Widget build(BuildContext context) => ProtocolLine.withLeading(
    protocol: protocol,
    rawLink: rawLink,
    transport: transport,
    leading: ChoiceCaption(text: provider),
  );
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
    this.selected = false,
    this.renaming = false,
    this.onRenamed,
    this.onRenameCancelled,
    super.key,
  });

  final String name;
  final Widget fact;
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
          ChoiceTwoLines(title: name, subtitle: fact),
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
    this.onPage = false,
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

  /// The row stands on the page ([ChoiceRow.onPage]).
  final bool onPage;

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
      onPage: onPage,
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
/// ping, and the chevron that opens them.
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

/// The pending choice uses a hollow dot so it cannot be mistaken for the
/// confirmed server.
class SwitchingMark extends StatelessWidget {
  const SwitchingMark({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final dot = ConnectedMark.dotSize * scale;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacing2xs,
      children: [
        Container(
          width: dot,
          height: dot,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.accentGreenFg),
          ),
        ),
        Text(
          context.t.home.status.switching,
          maxLines: 1,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      ],
    );
  }
}

/// The node the session runs through, in the second line of its row: a green
/// dot and «Connected», or the mode's word in a proxy mode, which promises no
/// protection (K42).
class ConnectedMark extends ConsumerWidget {
  const ConnectedMark({super.key});

  static const dotSize = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final mode = ref.watch(statusModeProvider);
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacing2xs,
      children: [
        Container(
          width: dotSize * scale,
          height: dotSize * scale,
          decoration: BoxDecoration(
            color: colors.accentGreen,
            shape: BoxShape.circle,
          ),
        ),
        Text(
          mode == ConnectionMode.vpn
              ? translations.connectionInfo.state.connected
              : proxyModeWord(translations, mode),
          maxLines: 1,
          style: tokens.typography.bodyS.copyWith(color: colors.accentGreenFg),
        ),
      ],
    );
  }
}

/// How a [ServerChoiceRow] ends.
enum ServerRowEnd {
  /// The phone's and the tablet's row: the star alone, or the star and the
  /// ping button where `onPing` is given. The row's options open by a long
  /// press.
  touch,

  /// The desktop's row: `ServerRowActions`, the star and the ⋮ that show while
  /// the row is lit; the options also open by a right click.
  actions,

  /// The row of a list under a pointer (K42's Home): `PointerServerRowContent`, the
  /// star and the ping button, with no ⋮ and no long press; the
  /// options open by a right click. It takes `favourite` and `onPing`.
  pointer,
}

/// Height of one server in a list. The title and the protocol line each grow
/// with the text scale, and at ×1.0 the extent is the tall row.
double serverRowExtent(BuildContext context) {
  final tokens = context.tokens;
  final titleExtent = textRowExtent(
    context: context,
    designHeight: tokens.metrics.listRowTall,
    style: tokens.typography.rowTitle,
    lines: 1,
  );
  return textRowExtent(
    context: context,
    designHeight: titleExtent,
    style: tokens.typography.codeS,
    lines: 1,
  );
}

/// K11's server: the flag, the name over its protocol line, the ping and, in
/// Home's choice, the favourite's star. A phone row has no ⋮: its options
/// ([menuItems]) open by a long press on the row. A desktop row ends in
/// `ServerRowActions`, the star and the ⋮ that show while the row is lit, and
/// opens the same options by a right click; [end] says which ending the row has.
class ServerChoiceRow extends ConsumerStatefulWidget {
  const ServerChoiceRow({
    required this.name,
    required this.protocol,
    required this.rawLink,
    required this.serverId,
    required this.pingMilliseconds,
    required this.onTap,
    this.transport,
    this.countryCode,
    this.provider,
    this.favourite,
    this.end = ServerRowEnd.touch,
    this.heldUnstarred = false,
    this.menuItems = const [],
    this.pinging = false,
    this.connected = false,
    this.switching = false,
    this.unavailable,
    this.onPing,
    this.onPage = false,
    this.selected = false,
    this.renaming = false,
    this.onRenamed,
    this.onRenameCancelled,
    super.key,
  }) : assert(
         end != ServerRowEnd.pointer || (favourite != null && onPing != null),
         'A pointer row ends in the star and the ping button',
       );

  final String name;
  final ServerProtocol protocol;
  final String rawLink;
  final String? transport;
  final String? countryCode;

  /// The provider's name before the protocol line, in Favourites.
  final String? provider;

  /// The star's position and what a press does; null where the row has no star.
  final ({bool on, VoidCallback onToggle})? favourite;

  final ServerRowEnd end;

  /// The row is a favourite kept after its star was removed: the desktop's
  /// actions cell shows the outline at rest.
  final bool heldUnstarred;
  final List<GlitchMenuItem> menuItems;

  /// The server's own ping runs: the loader holds the ping's slot, or the
  /// ping button's where [onPing] puts one on the row.
  final bool pinging;

  /// The tunnel runs through this server: a green dot and «Connected» take the
  /// protocol line's place.
  final bool connected;

  /// Takes the protocol or provider line's place until the choice settles.
  final bool switching;

  /// Why the server cannot be picked, in the protocol line's place.
  final String? unavailable;

  /// What the star and the ping button take at the end of a touch row, so
  /// Auto's ping above them stands where the servers' do.
  static double touchActionsWidth(GlitchMetrics metrics) =>
      2 * metrics.iconButton + metrics.spacingMd;

  /// The touch row's own ping button, after the star (the tablet, K36).
  final VoidCallback? onPing;

  /// The row stands on the page, not in a container ([ChoiceRow.onPage]).
  final bool onPage;
  final int serverId;
  final int? pingMilliseconds;
  final VoidCallback onTap;
  final bool selected;
  final bool renaming;
  final ValueChanged<String>? onRenamed;
  final VoidCallback? onRenameCancelled;

  @override
  ConsumerState<ServerChoiceRow> createState() => _ServerChoiceRowState();
}

class _ServerChoiceRowState extends ConsumerState<ServerChoiceRow> {
  final _menu = GlitchMenuController();
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    debugPingRowBuild?.call(widget.serverId);
    final pending = ref.watch(
      pingRunsProvider.select((view) => view.awaits(widget.serverId)),
    );
    final tokens = context.tokens;
    final favourite = widget.favourite;
    final hasMenu = widget.menuItems.isNotEmpty && !widget.renaming;
    final desktop = widget.end != ServerRowEnd.touch;

    final onPing = widget.onPing;
    final unavailable = widget.unavailable;
    Widget textBlock(Widget ping) => ChoiceTwoLines(
      title: widget.name,
      speakTitle: false,
      titleEnd: ping,
      subtitle: switch (widget.provider) {
        _ when unavailable != null => ChoiceCaption(text: unavailable),
        _ when widget.switching => const SwitchingMark(),
        _ when widget.connected => const ConnectedMark(),
        final provider? => ProviderProtocolLine(
          provider: provider,
          protocol: widget.protocol,
          rawLink: widget.rawLink,
          transport: widget.transport,
        ),
        null => ProtocolLine(
          protocol: widget.protocol,
          rawLink: widget.rawLink,
          transport: widget.transport,
        ),
      },
    );

    final row = ChoiceRow(
      selected: widget.selected,
      held: _menuOpen,
      onPage: widget.onPage,
      enabled: unavailable == null,
      semanticLabel: widget.renaming ? null : widget.name,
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
          if (widget.end == ServerRowEnd.pointer)
            Expanded(
              child: PointerServerRowContent(
                titleAndProtocol: textBlock,
                favourite: favourite!.on,
                onToggleFavourite: favourite.onToggle,
                onPing: onPing!,
                serverId: widget.serverId,
                pingMilliseconds: widget.pingMilliseconds,
                pinging: widget.pinging,
                pendingPing: pending,
              ),
            )
          else ...[
            textBlock(
              pending || (widget.pinging && onPing == null)
                  ? GlitchLoader(
                    bars: 3,
                    height: PingBadge.loaderHeight * tokens.metrics.scale,
                  )
                  : ServerPingBadge(
                    serverId: widget.serverId,
                    storedMilliseconds: widget.pingMilliseconds,
                  ),
            ),
            if (favourite != null && desktop)
              ServerRowActions(
                favourite: favourite.on,
                outlineAtRest: widget.heldUnstarred,
                menuItems: widget.menuItems,
                menu: _menu,
                onToggleFavourite: favourite.onToggle,
              )
            else if (favourite != null && onPing != null)
              Row(
                spacing: tokens.metrics.spacingMd,
                children: [
                  FavouriteToggle(
                    on: favourite.on,
                    onPressed: favourite.onToggle,
                  ),
                  GlitchButton.icon(
                    icon: tokens.icons.measurePing,
                    semanticLabel:
                        context.t.serverSelection.serverMenu.checkPing,
                    mutedGlyph: true,
                    loading: widget.pinging,
                    onPressed: onPing,
                  ),
                ],
              )
            else if (favourite != null)
              FavouriteToggle(on: favourite.on, onPressed: favourite.onToggle)
            else
              ChoiceRow.emptyTrailingSlot(tokens.metrics.scale),
          ],
        ],
      ],
    );

    if (!hasMenu || widget.end == ServerRowEnd.actions) return row;
    return GlitchRowMenu(
      items: widget.menuItems,
      controller: _menu,
      onOpenChanged: (open) => setState(() => _menuOpen = open),
      child: row,
    );
  }
}
