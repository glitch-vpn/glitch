// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/choice_rows.dart';
import 'country_server_list.dart';
import 'country_strip.dart';
import 'held_server_order.dart';
import 'provider_servers.dart';

/// What stays over the servers of Home with Play while they scroll on the
/// phone (K42): the connection's state, and the provider's block, which is its
/// head, its search and the countries.
enum HeldHead {
  stateAndProvider,
  providerAlone,
  nothing;

  bool get holdsState => this == stateAndProvider;
  bool get holdsProvider => this != nothing;
}

/// The countries the strip over the open provider's servers names: none where
/// one country would stand alone.
List<CountryServers> stripCountries(CountryListLayout? layout) {
  final named = [
    for (final country in layout?.countries ?? const <CountryServers>[])
      if (country.code.isNotEmpty) country,
  ];
  return named.length > 1 ? named : const [];
}

/// Chooses what of the page's head stays over the servers, by the room left for
/// them: the state and the provider's block over four servers or more, the
/// block alone over three, and otherwise nothing.
///
/// At the top of the list every choice looks the same. Away from it the choice
/// is made again only when the room, the text, the interface's size, the
/// language or the open provider changes, and the list then keeps its place. A
/// line that comes into the head by itself is counted once the list is back at
/// its top.
mixin HeldPageHead<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, HeldServerOrder<T>, ProviderServersState<T> {
  /// Name the head's parts, whose heights the choice and the list's offsets are
  /// counted from.
  final stateKey = GlobalKey();
  final providerKey = GlobalKey();
  final autoKey = GlobalKey();
  final stripKey = GlobalKey();

  HeldHead _heldHead = HeldHead.stateAndProvider;
  HeldHead get heldHead => _heldHead;

  /// Where a pull to refresh brings its indicator out: under what stays.
  double _refreshEdge = 0;
  double get refreshEdge => _refreshEdge;

  Size? _page;
  _HeadRoom? _room;
  Object? _openId;
  bool _settling = false;

  /// The list as it was last settled, which a change of the room keeps the
  /// place of: its scroll, its offset, what stood before its rows, and their
  /// layout.
  ScrollPosition? _position;
  double _offset = 0;
  double _leading = 0;
  CountryListLayout? _layout;

  @override
  double get listLeadingExtent => _aboveProvider + _aboveRows;

  /// What scrolls away before the provider's block is at the top.
  double get _aboveProvider =>
      (_heldHead.holdsState ? 0 : _heightOf(stateKey)) +
      (_heldHead.holdsProvider ? 0 : _heightOf(providerKey));

  double get _aboveRows =>
      _heightOf(autoKey) + (_heldHead.holdsProvider ? 0 : _heightOf(stripKey));

  @override
  void initState() {
    super.initState();
    listScroll.addListener(_followOffset);
  }

  void _followOffset() {
    if (listScroll.positions.length != 1) return;
    _offset = listScroll.offset;
    if (_offset <= 0) settleHead();
  }

  void pageLaidOut(Size page) {
    _page = page;
    settleHead();
  }

  /// Looks at the head again once the frame is laid out.
  void settleHead() {
    if (_settling) return;
    _settling = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _settling = false;
      if (mounted) _settle();
    });
  }

  /// Searches the open provider, from the top of what is found.
  void searchProvider(String query) {
    if (listScroll.positions.length == 1 &&
        listScroll.offset > _aboveProvider) {
      listScroll.jumpTo(_aboveProvider);
    }
    search(query);
  }

  void _settle() {
    final page = _page;
    final model = this.model;
    if (page == null ||
        model == null ||
        listScroll.positions.length != 1 ||
        stateKey.currentContext == null) {
      return;
    }
    final position = listScroll.position;
    if (!position.hasContentDimensions) return;
    final room = _HeadRoom(
      page: Size(page.width, page.height + _keyboardOver(context)),
      textScaler: MediaQuery.textScalerOf(context),
      scale: context.tokens.metrics.scale,
      locale: Localizations.localeOf(context),
    );
    final openedAnother = _openId != null && _openId != model.openId;
    final roomChanged = !room.sameAs(_room);
    if (openedAnother || roomChanged || position.pixels <= 0) {
      final held = _heldIn(room.page.height, model.layout);
      final edge =
          held.holdsProvider
              ? _heightOf(stateKey) + _heightOf(providerKey)
              : 0.0;
      if (held != _heldHead || edge != _refreshEdge) {
        setState(() {
          _heldHead = held;
          _refreshEdge = edge;
        });
      }
    }

    final target =
        openedAnother
            ? math.min(position.pixels, _aboveProvider)
            : roomChanged && identical(position, _position)
            ? _keptOffset(model.layout)
            : position.pixels;
    if (target != position.pixels) {
      listScroll.jumpTo(
        target.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    }
    _room = room;
    _position = position;
    _openId = model.openId;
    _layout = model.layout;
    _leading = listLeadingExtent;
    _offset = position.pixels;
    followList();
  }

  /// The offset that shows, under what stays now, the row that stood under what
  /// stayed before.
  double _keptOffset(CountryListLayout? layout) {
    final before = _layout;
    final leading = listLeadingExtent;
    final covered = _offset - _leading;
    if (covered <= 0 || before == null || layout == null) {
      return math.min(_offset, leading);
    }
    return leading +
        (searchQuery.trim().isEmpty
            ? layout.offsetFrom(before, covered)
            : covered * layout.rowExtent / before.rowExtent);
  }

  HeldHead _heldIn(double room, CountryListLayout? layout) {
    final metrics = context.tokens.metrics;
    final gap = TvLayout.rowGap * metrics.scale;
    final row = serverRowExtent(context) + gap;
    final heading =
        layout != null && !layout.hasHead(layout.countries.first)
            ? 0.0
            : CountryHead.listHeightIn(context) + gap;
    // The page runs under the bar, to the top of whose pill the servers count.
    final bar = metrics.pillHeight + metrics.spacingXl;
    final provider =
        _heightOf(providerKey) +
        // A search takes the strip away, and brings it back as it ends.
        (stripCountries(layout).isEmpty
            ? 0
            : CountryStrip.barHeightIn(context));
    double needed(int servers) => heading + servers * row - gap + bar;

    if (room >= _heightOf(stateKey) + provider + needed(4)) {
      return HeldHead.stateAndProvider;
    }
    return room >= provider + needed(3)
        ? HeldHead.providerAlone
        : HeldHead.nothing;
  }
}

/// What the choice of [HeldHead] is made for.
class _HeadRoom {
  const _HeadRoom({
    required this.page,
    required this.textScaler,
    required this.scale,
    required this.locale,
  });

  /// The page as it is with no keyboard over it.
  final Size page;
  final TextScaler textScaler;
  final double scale;
  final Locale locale;

  bool sameAs(_HeadRoom? other) =>
      other != null &&
      // The keyboard's inset, taken off and put back, leaves a rounding error.
      (page.height - other.page.height).abs() < 1 &&
      (page.width - other.page.width).abs() < 1 &&
      textScaler == other.textScaler &&
      scale == other.scale &&
      locale == other.locale;
}

/// What the keyboard takes of the page's height. The scaffold hides its inset
/// from the page, so it is read off the view.
double _keyboardOver(BuildContext context) {
  final view = View.of(context);
  final bar = view.viewPadding.bottom;
  return math.max(0, view.viewInsets.bottom - bar) / view.devicePixelRatio;
}

/// The height the widget keyed [key] has been laid out at, or 0 before it is.
double _heightOf(GlobalKey key) {
  final box = key.currentContext?.findRenderObject();
  return box is RenderBox && box.hasSize ? box.size.height : 0;
}
