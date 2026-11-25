// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/country_names.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/badges/ping_badge.dart';
import '../../../../core/ui/badges/protocol_line.dart';
import '../../../../core/ui/country_flag.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_loader.dart';
import '../../../../core/ui/glyph_slot.dart';
import '../../../../core/ui/keyboard_focus.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_running_text.dart';
import '../../../../data/db/app_database.dart';
import '../../../../data/server_display_name.dart';
import '../../../../i18n/translations.g.dart';
import '../server_actions.dart';
import 'tv_focus_hub.dart';
import 'tv_long_ok_menu.dart';

/// What the list's rows and column do with the remote, handed in by the page
/// that owns the order of the D-pad.
class TvListActions {
  const TvListActions({
    required this.onKeyEvent,
    required this.onPickServer,
    required this.onPickAuto,
    required this.onToggleFavourite,
    required this.onPingServer,
    required this.onEnterCountry,
    required this.longOk,
    required this.onRename,
    required this.onShare,
    required this.onDelete,
    required this.onMenuChanged,
  });

  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final ValueChanged<SavedServer> onPickServer;
  final VoidCallback onPickAuto;
  final ValueChanged<SavedServer> onToggleFavourite;
  final ValueChanged<SavedServer> onPingServer;
  final ValueChanged<String> onEnterCountry;

  /// Tells a short OK from a held one on every row, which chooses on the
  /// release; the rows that carry options open them on a held one.
  final TvLongPress longOk;

  /// What the options of an own server do.
  final ValueChanged<SavedServer> onRename;
  final ValueChanged<SavedServer> onShare;
  final ValueChanged<SavedServer> onDelete;

  /// The options of the row or the tile at a spot opened, with the way to
  /// close them, or closed, with none.
  final void Function(TvSpot spot, VoidCallback? close) onMenuChanged;
}

/// A provider's servers of one country, by best ping like the list is.
@immutable
class TvCountry {
  const TvCountry({
    required this.code,
    required this.name,
    required this.servers,
  });

  /// The ISO code the flag is drawn from, lower case; empty for the servers
  /// that carry none.
  final String code;
  final String name;
  final List<SavedServer> servers;
}

/// Splits [servers], already by ping, into countries, the one that holds the
/// best ping first. Servers with no country stand last, under no head.
List<TvCountry> countriesOf(List<SavedServer> servers, Locale locale) {
  final byCode = <String, List<SavedServer>>{};
  for (final server in servers) {
    byCode
        .putIfAbsent(server.countryCode?.toLowerCase() ?? '', () => [])
        .add(server);
  }
  final named = [
    for (final entry in byCode.entries)
      if (entry.key.isNotEmpty)
        TvCountry(
          code: entry.key,
          name: countryName(entry.key, locale),
          servers: entry.value,
        ),
  ];
  final others = byCode[''];

  return [
    ...named,
    if (others != null) TvCountry(code: '', name: '', servers: others),
  ];
}

/// Where each head and row of the list stands, so the page can bring a row
/// into view before it takes the focus: a lazy list builds only what is on
/// screen, and a node of a row that is not built cannot take it.
class TvListLayout {
  TvListLayout({
    required this.countries,
    required this.scale,
    required double rowHeight,
  }) : _rowExtent = rowHeight + TvLayout.rowGap * scale,
       _headExtent = (TvLayout.countryHead + TvLayout.rowGap) * scale;

  final List<TvCountry> countries;
  final double scale;
  final double _rowExtent;
  final double _headExtent;

  double get rowExtent => _rowExtent;

  /// A row without the gap it carries below it.
  double get rowHeight => _rowExtent - TvLayout.rowGap * scale;

  double get headExtent => _headExtent;

  /// Whether a country has a head in the list: the codeless group has none.
  bool hasHead(TvCountry country) => country.code.isNotEmpty;

  /// Every server in the order the list draws them.
  List<SavedServer> get servers => [
    for (final country in countries) ...country.servers,
  ];

  double offsetOfCountry(String code) {
    var offset = 0.0;
    for (final country in countries) {
      if (country.code == code) return offset;
      offset += _groupExtent(country);
    }
    return 0;
  }

  double offsetOfServer(int serverId) {
    var offset = 0.0;
    for (final country in countries) {
      final index = country.servers.indexWhere((s) => s.id == serverId);
      if (index >= 0) {
        return offset + _headBlock(country) + index * _rowExtent;
      }
      offset += _groupExtent(country);
    }
    return 0;
  }

  String? countryOfServer(int serverId) {
    for (final country in countries) {
      if (country.servers.any((s) => s.id == serverId)) return country.code;
    }
    return null;
  }

  double _headBlock(TvCountry country) => hasHead(country) ? _headExtent : 0;

  double _groupExtent(TvCountry country) =>
      _headBlock(country) + country.servers.length * _rowExtent;

  double get totalExtent => [
    for (final country in countries) _groupExtent(country),
  ].fold(0.0, (sum, extent) => sum + extent);
}

/// A server row of K33, a K11 row at the desktop's 48: the flag, the name over
/// its protocol line (or its provider, in Favourites), two ghost icon buttons,
/// favourite and this server's own ping, and the ping at the row's end. A
/// resting row keeps their slots empty and shows only a favourite's filled star;
/// the row the D-pad is on shows both.
///
/// A server of the user's own ([own]) also opens its options, Rename, Share and
/// Delete, at the row on a long OK or the remote's Menu key: no ⋮ is drawn, and
/// the star and the ping the row carries are not repeated in the menu.
class TvServerRow extends StatefulWidget {
  const TvServerRow({
    required this.server,
    required this.hub,
    required this.actions,
    required this.selected,
    required this.live,
    required this.pinging,
    required this.pendingPing,
    required this.own,
    required this.lifted,
    required this.listHeld,
    this.providerName,
    super.key,
  });

  final SavedServer server;
  final TvFocusHub hub;
  final TvListActions actions;

  /// The choice in force.
  final bool selected;

  /// The node the tunnel runs through: a green dot and «Connected» in the
  /// second line's place.
  final bool live;

  /// This server's own ping is running.
  final bool pinging;

  /// A run over its provider is open and this server has no number yet. The
  /// row's own run shows its loader in the same place once the ping button's
  /// slot is shut.
  final bool pendingPing;

  /// Under a group of several providers' servers the owner is the second line.
  final String? providerName;

  /// A server the user pasted, whose options a long OK opens.
  final bool own;

  /// The row's options are open, or it is the row the focus is about to return
  /// to: the row stays lifted, and the ring is elsewhere (TV51, TV52).
  final bool lifted;

  /// The list holds the D-pad: every row keeps both button slots. Without it
  /// the ping button's slot goes and the star's stays; the ping, at the row's
  /// end, does not move.
  final bool listHeld;

  @override
  State<TvServerRow> createState() => _TvServerRowState();
}

class _TvServerRowState extends State<TvServerRow> {
  /// Not the hub: a step of the D-pad then notifies only the rows it moves
  /// between. The row is keyed by its server and the hub is the page's, so
  /// neither changes under it.
  late final Listenable _focus = Listenable.merge([
    widget.hub.node(TvSpot(TvZone.server, widget.server.id)),
    widget.hub.node(TvSpot(TvZone.favourite, widget.server.id)),
    widget.hub.node(TvSpot(TvZone.serverPing, widget.server.id)),
  ]);

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final server = widget.server;
    final providerName = widget.providerName;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final rowSpot = TvSpot(TvZone.server, server.id);
    final starSpot = TvSpot(TvZone.favourite, server.id);
    final pingSpot = TvSpot(TvZone.serverPing, server.id);
    final current = widget.hub.current;
    final here =
        widget.lifted ||
        current != null && current.onServerRow && current.key == server.id;
    final ringed = widget.hub.isCurrent(rowSpot);

    final rowFill =
        widget.selected
            ? colors.surface3
            : here
            ? colors.surface2
            : null;

    final subLine =
        widget.live
            ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: metrics.spacing2xs,
              children: [
                Container(
                  width: TvLayout.statusDot * metrics.scale,
                  height: TvLayout.statusDot * metrics.scale,
                  decoration: BoxDecoration(
                    color: colors.accentGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  translations.connectionInfo.state.connected,
                  maxLines: 1,
                  style: tokens.typography.bodyS.copyWith(
                    color: colors.accentGreenFg,
                  ),
                ),
              ],
            )
            : providerName != null
            ? Text(
              providerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
            )
            : ProtocolLine(
              protocol: server.protocol,
              rawLink: server.rawLink,
              transport: server.transport,
            );

    final favouriteLabel =
        server.favourite
            ? translations.accessibility.removeFavourite
            : translations.accessibility.addFavourite;
    final reduced = MediaQuery.disableAnimationsOf(context);

    Widget buildRow(
      BuildContext context,
      KeyEventResult Function(KeyEvent event) onKeyEvent,
    ) => Row(
      children: [
        Expanded(
          child: Focus(
            focusNode: widget.hub.node(rowSpot),
            onKeyEvent: (_, event) => onKeyEvent(event),
            child: Row(
              spacing: metrics.spacingSm,
              children: [
                CountryFlag.row(countryCode: server.countryCode),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: metrics.spacing2xs,
                    children: [
                      TvRunningText(
                        serverDisplayName(server),
                        running: here && !widget.lifted,
                        style: tokens.typography.rowTitle.copyWith(
                          color: colors.fg,
                        ),
                      ),
                      subLine,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: metrics.spacingSm),
        _RowButton(
          show: here || server.favourite,
          child: TvKeyRelay(
            onKeyEvent: (event) => widget.actions.onKeyEvent(starSpot, event),
            child: GlitchButton.toggle(
              on: server.favourite,
              onIcon: tokens.icons.favourite,
              offIcon: tokens.icons.favouriteOutline,
              lit: here,
              semanticLabel: favouriteLabel,
              focusNode: widget.hub.node(starSpot),
              onPressed: () => widget.actions.onToggleFavourite(server),
            ),
          ),
        ),
        _PingButtonSlot(
          open: widget.listHeld,
          duration: reduced ? Duration.zero : TvLayout.foldDuration,
          child: _RowButton(
            show: here || widget.pinging,
            child: TvKeyRelay(
              onKeyEvent: (event) => widget.actions.onKeyEvent(pingSpot, event),
              child: GlitchButton.icon(
                icon: tokens.icons.measurePing,
                semanticLabel: translations.accessibility.pingServer,
                focusNode: widget.hub.node(pingSpot),
                loading: widget.pinging,
                onPressed: () => widget.actions.onPingServer(server),
              ),
            ),
          ),
        ),
        SizedBox(width: metrics.spacingSm),
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: TvLayout.pingWidth * metrics.scale,
          ),
          child:
              widget.pendingPing || (widget.pinging && !widget.listHeld)
                  ? Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      height: PingBadge.loaderHeight * metrics.scale,
                      child: GlitchLoader(
                        bars: 3,
                        height: PingBadge.loaderHeight * metrics.scale,
                      ),
                    ),
                  )
                  : Align(
                    alignment: Alignment.centerRight,
                    child: PingBadge(milliseconds: server.lastPingMs),
                  ),
        ),
        SizedBox(width: metrics.spacingSm - metrics.spacingXs),
      ],
    );

    return Semantics(
      container: true,
      selected: widget.selected,
      child: GlitchFocusRing.above(
        visible: ringed,
        radius: TvLayout.rowRadius * metrics.scale,
        child: Container(
          height: metrics.listRowTall,
          // The options' panel stands on the content's end, 8 from the row's:
          // the ping keeps its 12 through the gap after it.
          padding: EdgeInsets.only(
            left: metrics.spacingSm,
            right: metrics.spacingXs,
          ),
          decoration: BoxDecoration(
            color: rowFill,
            borderRadius: BorderRadius.circular(
              TvLayout.rowRadius * metrics.scale,
            ),
          ),
          child: TvLongOkMenu(
            spot: rowSpot,
            hub: widget.hub,
            longOk: widget.actions.longOk,
            onShort: () => widget.actions.onPickServer(server),
            onKeyEvent: widget.actions.onKeyEvent,
            onMenuChanged: widget.actions.onMenuChanged,
            items:
                widget.own
                    ? ownServerMenu(
                      context,
                      onRename: () => widget.actions.onRename(server),
                      onShare: () => widget.actions.onShare(server),
                      onDelete: () => widget.actions.onDelete(server),
                    )
                    : null,
            builder: buildRow,
          ),
        ),
      ),
    );
  }
}

/// A button's slot in a row: always as wide as the button, so the ping beside
/// it stays where it is, with the button in it only while it is shown.
///
/// The button stays in the tree, hidden, while the row is at rest: the D-pad
/// reaches it by node, and a node that is not built cannot take the focus.
class _RowButton extends StatelessWidget {
  const _RowButton({required this.show, required this.child});

  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return SizedBox(
      width: metrics.iconButton,
      height: metrics.iconButton,
      child: Opacity(opacity: show ? 1 : 0, child: child),
    );
  }
}

/// The ping button's slot, which opens and shuts with the list's hold of the
/// D-pad on the column's fold curve: the name gives up the width it takes, and
/// the ping, at the row's end, stays where it is.
///
/// The button stays in the tree while the slot is shut, as [_RowButton] says;
/// its ring is cut only while the slot is moving.
class _PingButtonSlot extends StatelessWidget {
  const _PingButtonSlot({
    required this.open,
    required this.duration,
    required this.child,
  });

  final bool open;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final full = metrics.spacingXs + metrics.iconButton;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: open ? 1 : 0),
      duration: duration,
      curve: TvLayout.foldCurve,
      builder:
          (context, openness, child) => SizedBox(
            width: full * openness,
            child: ClipRect(
              clipBehavior: openness == 1 ? Clip.none : Clip.hardEdge,
              child: OverflowBox(
                alignment: Alignment.centerRight,
                minWidth: 0,
                maxWidth: full,
                child: child,
              ),
            ),
          ),
      child: Padding(
        padding: EdgeInsets.only(left: metrics.spacingXs),
        child: child,
      ),
    );
  }
}

/// Auto of the open provider, as K11's: `vpn_lock` in the flag's slot, «Auto»
/// over the strategy and the pool it runs across, and the ping; it has no
/// button slots, since Auto is not a favourite, so its ping stands where the
/// rows' pings do. Pinned under the head across the whole width.
class TvAutoRow extends StatelessWidget {
  const TvAutoRow({
    required this.hub,
    required this.caption,
    required this.pingMilliseconds,
    required this.selected,
    required this.longOk,
    required this.onKeyEvent,
    required this.onPick,
    super.key,
  });

  static const spot = TvSpot(TvZone.auto);

  final TvFocusHub hub;
  final String caption;
  final int? pingMilliseconds;
  final bool selected;

  /// Tells a short OK from a held one: Auto chooses on the release.
  final TvLongPress longOk;
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final focused = hub.isCurrent(spot);

    return TvFocusFrame(
      node: hub.node(spot),
      ringed: focused,
      radius: TvLayout.rowRadius * metrics.scale,
      onKeyEvent: (event) {
        final result = longOk.handle(event, onShort: onPick);
        if (result == KeyEventResult.handled) return result;
        return onKeyEvent(spot, event);
      },
      child: Container(
        height: metrics.listRowTall,
        padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
        decoration: BoxDecoration(
          color:
              selected
                  ? colors.surface3
                  : focused
                  ? colors.surface2
                  : null,
          borderRadius: BorderRadius.circular(
            TvLayout.rowRadius * metrics.scale,
          ),
        ),
        child: Row(
          spacing: metrics.spacingSm,
          children: [
            SizedBox(
              width: CountryFlag.rowWidth * metrics.scale,
              child: Center(
                child: GlyphSlot(
                  icon: tokens.icons.vpnLock,
                  size: TvLayout.rowGlyph,
                  color: colors.fg,
                ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: metrics.spacing2xs,
                children: [
                  Text(
                    context.t.serverSelection.auto.title,
                    maxLines: 1,
                    style: tokens.typography.rowTitle.copyWith(
                      color: colors.fg,
                    ),
                  ),
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.bodyS.copyWith(
                      color: colors.mutedFg,
                    ),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: TvLayout.pingWidth * metrics.scale,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: PingBadge(milliseconds: pingMilliseconds),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The countries column: a flag and a name, readable from a sofa. The country
/// in view is `surface3` with its name in `fg`; the one the D-pad is on is
/// `surface2` with the ring. While the D-pad is in the servers it folds to its
/// flags, and the rows take the width it gives up.
class TvCountryColumn extends StatelessWidget {
  const TvCountryColumn({
    required this.countries,
    required this.inView,
    required this.firstCode,
    required this.folded,
    required this.hub,
    required this.onKeyEvent,
    required this.onEnter,
    required this.controller,
    super.key,
  });

  final List<TvCountry> countries;

  /// The country the list shows, or null while none is chosen, when
  /// [firstCode] stands in.
  final ValueListenable<String?> inView;
  final String? firstCode;
  final bool folded;
  final TvFocusHub hub;
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final ValueChanged<String> onEnter;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final room = TvLayout.focusRoom * scale;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final width =
        (folded ? TvLayout.countryFolded : TvLayout.countryWidth) * scale;
    final named = [
      for (final country in countries)
        if (country.code.isNotEmpty) country,
    ];

    return AnimatedContainer(
      duration: reduced ? Duration.zero : TvLayout.foldDuration,
      curve: TvLayout.foldCurve,
      width: width,
      child: TvFocusRoom(
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: 0,
            maxWidth: TvLayout.countryWidth * scale + 2 * room,
            child: SizedBox(
              width: TvLayout.countryWidth * scale + 2 * room,
              child: SingleChildScrollView(
                controller: controller,
                padding: EdgeInsets.all(room),
                child: Column(
                  spacing: TvLayout.countryGap * scale,
                  children: [
                    for (final country in named)
                      _CountryItem(
                        key: ValueKey(country.code),
                        country: country,
                        inView: inView,
                        firstCode: firstCode,
                        folded: folded,
                        hub: hub,
                        onKeyEvent: onKeyEvent,
                        onEnter: onEnter,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountryItem extends StatefulWidget {
  const _CountryItem({
    required this.country,
    required this.inView,
    required this.firstCode,
    required this.folded,
    required this.hub,
    required this.onKeyEvent,
    required this.onEnter,
    super.key,
  });

  final TvCountry country;
  final ValueListenable<String?> inView;
  final String? firstCode;
  final bool folded;
  final TvFocusHub hub;
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final ValueChanged<String> onEnter;

  @override
  State<_CountryItem> createState() => _CountryItemState();
}

class _CountryItemState extends State<_CountryItem> {
  // The item is keyed by its country and the hub and `inView` are the page's,
  // so none of them changes under it.
  late final _spot = TvSpot(TvZone.country, widget.country.code);
  late final _node = widget.hub.node(_spot);
  var _drawnInView = false;

  bool get _inView =>
      (widget.inView.value ?? widget.firstCode) == widget.country.code;

  @override
  void initState() {
    super.initState();
    _node.addListener(_rebuild);
    widget.inView.addListener(_onInViewChanged);
  }

  @override
  void dispose() {
    _node.removeListener(_rebuild);
    widget.inView.removeListener(_onInViewChanged);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _onInViewChanged() {
    if (mounted && _inView != _drawnInView) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final country = widget.country;
    final focused = widget.hub.isCurrent(_spot);
    final inView = _drawnInView = _inView;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final reduced = MediaQuery.disableAnimationsOf(context);

    return TvFocusFrame(
      node: _node,
      ringed: focused,
      radius: metrics.roundControl,
      onKeyEvent: (event) {
        if (isTvSelect(event)) {
          widget.onEnter(country.code);
          return KeyEventResult.handled;
        }
        return widget.onKeyEvent(_spot, event);
      },
      child: Container(
        height: TvLayout.countryRow * metrics.scale,
        padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
        decoration: BoxDecoration(
          color:
              focused
                  ? colors.surface2
                  : inView
                  ? colors.surface3
                  : null,
          borderRadius: BorderRadius.circular(metrics.roundControl),
        ),
        child: Row(
          spacing: metrics.spacingXs,
          children: [
            CountryFlag.row(countryCode: country.code),
            Expanded(
              child: AnimatedOpacity(
                duration: reduced ? Duration.zero : TvLayout.foldFade,
                opacity: widget.folded ? 0 : 1,
                child: Text(
                  country.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: tokens.typography.body.copyWith(
                    color: focused || inView ? colors.fg : colors.strongMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A country's quiet head inside the list: its name in the overline role and
/// its count. It takes no focus; the head of the country in view holds at the
/// top while its rows move under it.
class TvCountryHead extends StatelessWidget {
  const TvCountryHead({required this.country, super.key});

  final TvCountry country;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final style = tokens.typography.overline.copyWith(
      color: tokens.colors.mutedFg,
    );

    return Container(
      color: tokens.colors.bg,
      padding: EdgeInsets.only(
        left: metrics.spacingSm,
        right: metrics.spacingSm,
        bottom: TvLayout.rowGap * metrics.scale,
      ),
      alignment: Alignment.bottomLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingXs,
        children: [
          Text(country.name.toUpperCase(), maxLines: 1, style: style),
          Text(
            '${country.servers.length}',
            maxLines: 1,
            style: tokens.typography.codeS.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeadDelegate extends SliverPersistentHeaderDelegate {
  const _HeadDelegate({required this.extent, required this.country});

  final double extent;
  final TvCountry country;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => TvCountryHead(country: country);

  @override
  bool shouldRebuild(_HeadDelegate oldDelegate) =>
      oldDelegate.country != country || oldDelegate.extent != extent;
}

/// The servers, each country under its head. The list scrolls under a pinned
/// head, so the country in view is always named at the top.
class TvServerList extends StatelessWidget {
  const TvServerList({
    required this.layout,
    required this.controller,
    required this.rowBuilder,
    super.key,
  });

  final TvListLayout layout;
  final ScrollController controller;
  final Widget Function(BuildContext context, SavedServer server) rowBuilder;

  @override
  Widget build(BuildContext context) {
    final room = TvLayout.focusRoom * layout.scale;
    // The list's last row carries no gap below it: it ends on the area's foot,
    // as the pages draw it.
    final lastIndex = layout.countries.length - 1;

    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(room),
          sliver: SliverMainAxisGroup(
            slivers: [
              for (final (groupIndex, country) in layout.countries.indexed)
                SliverMainAxisGroup(
                  slivers: [
                    if (layout.hasHead(country))
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _HeadDelegate(
                          extent: layout.headExtent,
                          country: country,
                        ),
                      ),
                    SliverFixedExtentList(
                      itemExtent: layout.rowExtent,
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: EdgeInsets.only(
                            bottom: TvLayout.rowGap * layout.scale,
                          ),
                          child: rowBuilder(context, country.servers[index]),
                        ),
                        childCount:
                            country.servers.length -
                            (groupIndex == lastIndex ? 1 : 0),
                      ),
                    ),
                    if (groupIndex == lastIndex)
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: layout.rowHeight,
                          child: rowBuilder(context, country.servers.last),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
