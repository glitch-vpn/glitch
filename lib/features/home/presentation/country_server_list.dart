// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/l10n/country_names.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/text_row_extent.dart';
import '../../../data/db/app_database.dart';

/// A provider's servers of one country, by best ping like the list is.
@immutable
class CountryServers {
  const CountryServers({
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
List<CountryServers> countriesOf(List<SavedServer> servers, Locale locale) {
  final byCode = <String, List<SavedServer>>{};
  for (final server in servers) {
    byCode
        .putIfAbsent(server.countryCode?.toLowerCase() ?? '', () => [])
        .add(server);
  }
  final named = [
    for (final entry in byCode.entries)
      if (entry.key.isNotEmpty)
        CountryServers(
          code: entry.key,
          name: countryName(entry.key, locale),
          servers: entry.value,
        ),
  ];
  final others = byCode[''];

  return [
    ...named,
    if (others != null) CountryServers(code: '', name: '', servers: others),
  ];
}

/// Whether [servers] stand in more than one country, so that there are
/// countries to tell apart.
bool spanCountries(List<SavedServer> servers) =>
    {
      for (final server in servers)
        if (server.countryCode case final code? when code.isNotEmpty)
          code.toLowerCase(),
    }.length >
    1;

/// Where each head and row of the list stands, so the page can bring a row
/// into view before it takes the focus: a lazy list builds only what is on
/// screen, and a node of a row that is not built cannot take it.
class CountryListLayout {
  CountryListLayout({
    required this.countries,
    required this.scale,
    required double rowHeight,
    required double headHeight,
  }) : _rowExtent = rowHeight + TvLayout.rowGap * scale,
       _headExtent = headHeight + TvLayout.rowGap * scale;

  final List<CountryServers> countries;
  final double scale;
  final double _rowExtent;
  final double _headExtent;

  double get rowExtent => _rowExtent;

  /// A row without the gap it carries below it.
  double get rowHeight => _rowExtent - TvLayout.rowGap * scale;

  double get headExtent => _headExtent;

  /// Whether a country has a head in the list: the codeless group has none.
  bool hasHead(CountryServers country) => country.code.isNotEmpty;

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

  /// The country at [offset], or null before the first head.
  String? countryAt(double offset) {
    String? found;
    var start = 0.0;
    for (final country in countries) {
      if (start > offset) break;
      if (hasHead(country)) found = country.code;
      start += _groupExtent(country);
    }
    return found;
  }

  /// This list with [found] alone, under no head.
  CountryListLayout searched(List<SavedServer> found) => CountryListLayout(
    countries: [CountryServers(code: '', name: '', servers: found)],
    scale: scale,
    rowHeight: rowHeight,
    headHeight: _headExtent - TvLayout.rowGap * scale,
  );

  /// Every server with the offset of its row.
  Iterable<(SavedServer, double)> get _placed sync* {
    var start = 0.0;
    for (final country in countries) {
      var top = start + _headBlock(country);
      for (final server in country.servers) {
        yield (server, top);
        top += _rowExtent;
      }
      start += _groupExtent(country);
    }
  }

  /// The offset at which this list shows the server that [before] showed first
  /// at [offset], in the same place. Where the server is gone the next one that
  /// is not stands for it, or the last one above where none is left below; where
  /// all are gone, [offset] is kept.
  double offsetFrom(CountryListLayout before, double offset) {
    final tops = {for (final (server, top) in _placed) server.id: top};
    (int, double)? kept;
    for (final (server, top) in before._placed) {
      if (!tops.containsKey(server.id)) continue;
      kept = (server.id, top);
      if (top + before.rowHeight > offset) break;
    }
    return kept == null
        ? offset
        : _placedAs(before, tops[kept.$1]!, offset - kept.$2);
  }

  /// The offset [past] a row's top of [before], from a row at [top] here.
  double _placedAs(CountryListLayout before, double top, double past) =>
      top +
      past *
          (past < 0
              ? _headExtent / before._headExtent
              : _rowExtent / before._rowExtent);

  double _headBlock(CountryServers country) =>
      hasHead(country) ? _headExtent : 0;

  double _groupExtent(CountryServers country) =>
      _headBlock(country) + country.servers.length * _rowExtent;

  /// The height the list is drawn at: its last row carries no gap below it.
  double get drawnExtent => totalExtent - TvLayout.rowGap * scale;

  double get totalExtent => [
    for (final country in countries) _groupExtent(country),
  ].fold(0.0, (sum, extent) => sum + extent);
}

/// A country's quiet head inside the list: its name in the overline role and
/// its count. It takes no focus; the head of the country in view holds at the
/// top while its rows move under it.
class CountryHead extends StatelessWidget {
  const CountryHead({required this.country, this.background, super.key});

  final CountryServers country;

  /// The height a head takes at the context's text scale: the taller of its
  /// two lines and the room under them. A list that knows it need not build
  /// the heads between a jump and its target.
  static double heightIn(BuildContext context) {
    final tokens = context.tokens;
    final line = math.max(
      lineHeightOf(context, tokens.typography.overline),
      lineHeightOf(context, tokens.typography.codeS),
    );
    return line + TvLayout.rowGap * tokens.metrics.scale;
  }

  /// The height of a head inside the list, without the gap under it, at the
  /// context's text scale.
  static double listHeightIn(BuildContext context) {
    final tokens = context.tokens;
    return textRowExtent(
      context: context,
      designHeight: TvLayout.countryHead * tokens.metrics.scale,
      style: tokens.typography.overline,
      lines: 1,
    );
  }

  /// The ground the head stands on: the page's `bg`, or a sheet's own fill.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final style = tokens.typography.overline.copyWith(
      color: tokens.colors.mutedFg,
    );

    return Container(
      color: background ?? tokens.colors.bg,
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
          Flexible(
            child: Text(
              country.name.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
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
  final CountryServers country;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => CountryHead(country: country);

  @override
  bool shouldRebuild(_HeadDelegate oldDelegate) =>
      oldDelegate.country != country || oldDelegate.extent != extent;
}

/// The servers, each country under its head. The list scrolls under a pinned
/// head, so the country in view is always named at the top.
class CountryServerList extends StatelessWidget {
  const CountryServerList({
    required this.layout,
    required this.controller,
    required this.rowBuilder,
    this.room,
    this.trailing = const [],
    this.physics,
    this.keysReachEveryRow = false,
    super.key,
  });

  final CountryListLayout layout;
  final ScrollController controller;

  /// How the list answers a drag; the tablet's stays pullable while it fits, for
  /// a pull to refresh.
  final ScrollPhysics? physics;

  /// The padding all round the list, where it is not the television's room for
  /// a focus ring: the tablet has no ring and asks for none.
  final double? room;

  /// What stands in the same scroll after the last row.
  final List<Widget> trailing;

  /// See [CountryServerSlivers.keysReachEveryRow].
  final bool keysReachEveryRow;

  final Widget Function(BuildContext context, SavedServer server) rowBuilder;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    controller: controller,
    physics: physics,
    slivers: [
      CountryServerSlivers(
        layout: layout,
        rowBuilder: rowBuilder,
        padding: EdgeInsets.all(room ?? TvLayout.focusRoom * layout.scale),
        keysReachEveryRow: keysReachEveryRow,
      ),
      ...trailing,
    ],
  );
}

/// The countries of a [CountryServerList] for a scroll that holds more than
/// them: the phone's page is one scroll from its head to its foot.
class CountryServerSlivers extends StatelessWidget {
  const CountryServerSlivers({
    required this.layout,
    required this.rowBuilder,
    required this.padding,
    this.pinnedHeads = true,
    this.keysReachEveryRow = false,
    super.key,
  });

  final CountryListLayout layout;
  final EdgeInsets padding;

  /// The head of the country in view holds at the top. A list under a strip of
  /// its own lets them go with the rows.
  final bool pinnedHeads;

  /// Tab and the arrows scroll to a row that is not built and take the focus
  /// there, as in every long list of servers ([GlitchLazySliver]). The
  /// television's list takes its D-pad from the page and leaves this off.
  final bool keysReachEveryRow;

  final Widget Function(BuildContext context, SavedServer server) rowBuilder;

  /// A country's rows, but for the list's very last, which carries no gap and
  /// stands apart.
  Widget _rows(CountryServers country, {required bool last}) {
    final count = country.servers.length - (last ? 1 : 0);
    Widget row(BuildContext context, int index) => Padding(
      padding: EdgeInsets.only(bottom: TvLayout.rowGap * layout.scale),
      child: rowBuilder(context, country.servers[index]),
    );
    if (keysReachEveryRow) {
      return GlitchLazySliver(
        itemCount: count,
        gap: 0,
        itemExtent: layout.rowExtent,
        itemBuilder: row,
      );
    }
    return SliverFixedExtentList(
      itemExtent: layout.rowExtent,
      delegate: SliverChildBuilderDelegate(row, childCount: count),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The list's last row carries no gap below it: it ends on the area's foot,
    // as the pages draw it.
    final lastIndex = layout.countries.length - 1;

    return SliverPadding(
      padding: padding,
      sliver: SliverMainAxisGroup(
        slivers: [
          for (final (groupIndex, country) in layout.countries.indexed)
            SliverMainAxisGroup(
              slivers: [
                if (layout.hasHead(country))
                  SliverPersistentHeader(
                    pinned: pinnedHeads,
                    delegate: _HeadDelegate(
                      extent: layout.headExtent,
                      country: country,
                    ),
                  ),
                _rows(country, last: groupIndex == lastIndex),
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
    );
  }
}
