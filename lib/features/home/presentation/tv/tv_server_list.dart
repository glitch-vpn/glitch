// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../../core/l10n/country_names.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/badges/ping_badge.dart';
import '../../../../core/ui/badges/protocol_line.dart';
import '../../../../core/ui/country_flag.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_loader.dart';
import '../../../../core/ui/glitch_options_menu.dart';
import '../../../../core/ui/glyph_slot.dart';
import '../../../../core/ui/keyboard_focus.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_running_text.dart';
import '../../../../data/db/app_database.dart';
import '../../../../data/server_display_name.dart';
import '../../../../i18n/translations.g.dart';
import '../server_actions.dart';
import 'tv_focus_hub.dart';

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
        return offset +
            (hasHead(country) ? _headExtent : 0) +
            index * _rowExtent;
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

  double _groupExtent(TvCountry country) =>
      (hasHead(country) ? _headExtent : 0) +
      country.servers.length * _rowExtent;

  double get totalExtent => [
    for (final country in countries) _groupExtent(country),
  ].fold(0.0, (sum, extent) => sum + extent);
}

/// A server row of K33, a K11 row at the desktop's 48: the flag, the name over
/// its protocol line (or its provider, in Favourites), the ping, and two ghost
/// icon buttons, favourite and this server's own ping. A resting row keeps their
/// slots empty and shows only a favourite's filled star; the row the D-pad is on
/// shows both.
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

  /// A run over its provider is open and this server has no number yet.
  final bool pendingPing;

  /// Under a group of several providers' servers the owner is the second line.
  final String? providerName;

  /// A server the user pasted, whose options a long OK opens.
  final bool own;

  /// The row's options are open, or it is the row the focus is about to return
  /// to: the row stays lifted, and the ring is elsewhere (TV51, TV52).
  final bool lifted;

  @override
  State<TvServerRow> createState() => _TvServerRowState();
}

class _TvServerRowState extends State<TvServerRow> {
  final _menu = GlitchMenuController();

  void _openOptions() {
    // A long OK that outlasted a move of the D-pad opens nothing.
    if (widget.hub.isCurrent(TvSpot(TvZone.server, widget.server.id))) {
      _menu.open(focusFirst: true);
    }
  }

  KeyEventResult _onRowKey(KeyEvent event) {
    final server = widget.server;
    final result = widget.actions.longOk.handle(
      event,
      onShort: () => widget.actions.onPickServer(server),
      onLong: widget.own ? _openOptions : null,
    );
    if (result == KeyEventResult.handled) return result;
    return widget.actions.onKeyEvent(TvSpot(TvZone.server, server.id), event);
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
    final onRow = widget.hub.isCurrent(rowSpot);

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

    final row = Row(
      spacing: metrics.spacingSm,
      children: [
        Expanded(
          child: Focus(
            focusNode: widget.hub.node(rowSpot),
            onKeyEvent: (_, event) => _onRowKey(event),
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
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: TvLayout.pingWidth * metrics.scale,
                  ),
                  child:
                      widget.pendingPing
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
              ],
            ),
          ),
        ),
        Row(
          spacing: metrics.spacingXs,
          children: [
            _RowButton(
              show: here || server.favourite,
              child: TvKeyRelay(
                onKeyEvent:
                    (event) => widget.actions.onKeyEvent(starSpot, event),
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
            _RowButton(
              show: here || widget.pinging,
              child: TvKeyRelay(
                onKeyEvent:
                    (event) => widget.actions.onKeyEvent(pingSpot, event),
                child: GlitchButton.icon(
                  icon: tokens.icons.measurePing,
                  semanticLabel: translations.accessibility.pingServer,
                  focusNode: widget.hub.node(pingSpot),
                  loading: widget.pinging,
                  onPressed: () => widget.actions.onPingServer(server),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Semantics(
      container: true,
      selected: widget.selected,
      child: GlitchFocusRing.around(
        visible: onRow,
        radius: TvLayout.rowRadius * metrics.scale,
        child: Container(
          height: metrics.listRowTall,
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
          child:
              widget.own
                  ? _ServerOptions(
                    controller: _menu,
                    server: server,
                    actions: widget.actions,
                    child: row,
                  )
                  : row,
        ),
      ),
    );
  }
}

/// F18 at a server of the user's own: Rename, Share and Delete, its right edge
/// on the row's buttons, above the row where under it would cross the
/// title-safe area (TV51). The row's own long OK opens it, through
/// [controller].
class _ServerOptions extends StatefulWidget {
  const _ServerOptions({
    required this.controller,
    required this.server,
    required this.actions,
    required this.child,
  });

  final GlitchMenuController controller;
  final SavedServer server;
  final TvListActions actions;
  final Widget child;

  @override
  State<_ServerOptions> createState() => _ServerOptionsState();
}

class _ServerOptionsState extends State<_ServerOptions> {
  bool _open = false;

  @override
  void dispose() {
    // A row that leaves under its open menu takes the menu with it, which then
    // reports no close of its own.
    if (_open) {
      final spot = TvSpot(TvZone.server, widget.server.id);
      final onMenuChanged = widget.actions.onMenuChanged;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => onMenuChanged(spot, null),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final server = widget.server;
    final actions = widget.actions;

    return GlitchRowMenu(
      controller: widget.controller,
      safeInset: TvLayout.safeArea,
      onOpenChanged: (open) {
        _open = open;
        actions.onMenuChanged(
          TvSpot(TvZone.server, server.id),
          open ? widget.controller.close : null,
        );
      },
      items: ownServerMenu(
        context,
        onRename: () => actions.onRename(server),
        onShare: () => actions.onShare(server),
        onDelete: () => actions.onDelete(server),
      ),
      child: widget.child,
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

/// Auto of the open provider, as K11's: `vpn_lock` in the flag's slot, «Auto»
/// over the strategy and the pool it runs across, and the ping; its button
/// slots stay empty, since Auto is not a favourite. Pinned under the head
/// across the whole width.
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
        padding: EdgeInsets.only(
          left: metrics.spacingSm,
          right: metrics.spacingXs,
        ),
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
            SizedBox(width: 2 * metrics.iconButton + metrics.spacingXs),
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
    required this.folded,
    required this.hub,
    required this.onKeyEvent,
    required this.onEnter,
    required this.controller,
    super.key,
  });

  final List<TvCountry> countries;
  final String? inView;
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
      curve: Curves.easeOutCubic,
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
                        country: country,
                        inView: inView == country.code,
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

class _CountryItem extends StatelessWidget {
  const _CountryItem({
    required this.country,
    required this.inView,
    required this.folded,
    required this.hub,
    required this.onKeyEvent,
    required this.onEnter,
  });

  final TvCountry country;
  final bool inView;
  final bool folded;
  final TvFocusHub hub;
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final ValueChanged<String> onEnter;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final spot = TvSpot(TvZone.country, country.code);
    final focused = hub.isCurrent(spot);

    return TvFocusFrame(
      node: hub.node(spot),
      ringed: focused,
      radius: metrics.roundControl,
      onKeyEvent: (event) {
        if (isTvSelect(event)) {
          onEnter(country.code);
          return KeyEventResult.handled;
        }
        return onKeyEvent(spot, event);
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
                opacity: folded ? 0 : 1,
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

    return CustomScrollView(
      controller: controller,
      scrollBehavior: const _NoScrollbar(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(room),
          sliver: SliverMainAxisGroup(
            slivers: [
              for (final country in layout.countries)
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
                        childCount: country.servers.length,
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

/// The list is moved by the D-pad alone: no scrollbar is drawn over its rows.
class _NoScrollbar extends ScrollBehavior {
  const _NoScrollbar();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
