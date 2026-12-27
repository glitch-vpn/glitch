// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/selectable_button_semantics.dart';
import '../../../core/ui/text_row_extent.dart';
import 'country_on_its_way.dart';
import 'country_server_list.dart';
import 'shelf_tiles.dart' show ShelfFade;

/// K42's countries strip: the countries column turned on its side for a
/// phone's column. Each country is a tab, its flag and name; the one in view is
/// `surface3` and `fg`, the others `surface` and `strong-muted`. A tap scrolls
/// the list to the country, and the strip brings the marked tab into view. It
/// runs across the screen's width, the cut tab saying there is more, with a
/// fade at its right edge and, once scrolled, at its left.
class CountryStrip extends ConsumerStatefulWidget {
  const CountryStrip({
    required this.countries,
    required this.inView,
    required this.firstCode,
    required this.onTap,
    super.key,
  });

  static const tabHeight = 32.0;

  static double heightIn(BuildContext context) {
    final tokens = context.tokens;
    return textRowExtent(
      context: context,
      designHeight: tabHeight * tokens.metrics.scale,
      style: tokens.typography.body,
      lines: 1,
    );
  }

  /// The strip with the room over and under its tabs, where it stands between
  /// the search and the servers.
  static double barHeightIn(BuildContext context) =>
      heightIn(context) + 2 * context.tokens.metrics.spacing2xs;

  final List<CountryServers> countries;

  /// The country the list shows, or null while none is chosen, when
  /// [firstCode] stands in.
  final ValueListenable<String?> inView;
  final String? firstCode;
  final ValueChanged<String> onTap;

  @override
  ConsumerState<CountryStrip> createState() => _CountryStripState();
}

class _CountryStripState extends ConsumerState<CountryStrip> {
  final _scroll = ScrollController();
  final _keys = <String, GlobalKey>{};
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_followScroll);
    widget.inView.addListener(_bringMarkedIntoView);
  }

  @override
  void didUpdateWidget(CountryStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.inView == widget.inView) return;
    oldWidget.inView.removeListener(_bringMarkedIntoView);
    widget.inView.addListener(_bringMarkedIntoView);
  }

  @override
  void dispose() {
    widget.inView.removeListener(_bringMarkedIntoView);
    _scroll.dispose();
    super.dispose();
  }

  void _followScroll() {
    final scrolled = _scroll.hasClients && _scroll.offset > 0;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  void _bringMarkedIntoView() {
    final code = widget.inView.value ?? widget.firstCode;
    if (!_scroll.hasClients) return;
    final marked = _keys[code]?.currentContext?.findRenderObject();
    final reduced =
        ref.read(reduceMotionProvider) ||
        MediaQuery.disableAnimationsOf(context);
    if (marked == null) {
      // A strip scrolled far has not built its first tab, whose place is known.
      if (code != widget.countries.first.code) return;
      if (reduced) {
        _scroll.jumpTo(0);
      } else {
        unawaited(
          _scroll.animateTo(
            0,
            duration: TvLayout.focusScroll,
            curve: TvLayout.focusScrollCurve,
          ),
        );
      }
      return;
    }
    // The strip's own scroll alone: the page that holds the strip scrolls
    // under a finger, and an ancestor-wide ensureVisible would pull it back.
    unawaited(
      _scroll.position.ensureVisible(
        marked,
        alignment: 0.5,
        duration: reduced ? Duration.zero : TvLayout.focusScroll,
        curve: TvLayout.focusScrollCurve,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return SizedBox(
      height: CountryStrip.heightIn(context),
      child: Stack(
        children: [
          ListenableBuilder(
            listenable: widget.inView,
            builder:
                (context, _) => ListView.separated(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
                  itemCount: widget.countries.length,
                  separatorBuilder:
                      (context, _) => SizedBox(width: metrics.spacingXs),
                  itemBuilder: (context, index) {
                    final country = widget.countries[index];
                    return CountryOnItsWay(
                      key: _keys.putIfAbsent(country.code, GlobalKey.new),
                      countries: widget.countries,
                      child: _CountryTab(
                        country: country,
                        inView:
                            (widget.inView.value ?? widget.firstCode) ==
                            country.code,
                        onTap: () => widget.onTap(country.code),
                      ),
                    );
                  },
                ),
          ),
          ShelfFade(color: tokens.colors.bg, left: true, shown: _scrolled),
          ShelfFade(color: tokens.colors.bg, left: false),
        ],
      ),
    );
  }
}

class _CountryTab extends StatelessWidget {
  const _CountryTab({
    required this.country,
    required this.inView,
    required this.onTap,
  });

  final CountryServers country;
  final bool inView;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return SelectableButtonSemantics(
      label: country.name,
      selected: inView,
      onTap: onTap,
      child: GlitchSurface(
        calm: colors.surface,
        selected: inView,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundControl),
            ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacingXs,
            children: [
              CountryFlag.row(countryCode: country.code),
              Text(
                country.name,
                maxLines: 1,
                softWrap: false,
                style: tokens.typography.body.copyWith(
                  color: inView ? colors.fg : colors.strongMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
