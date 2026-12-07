// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/list_row_extent.dart';

/// A list of one-height rows, oldest at the top and newest at the bottom, built
/// lazily. It opens at the end and follows new rows while the view is at the
/// end; scrolled up, the rows the view shows stay where they are, also when the
/// oldest ones drop off the top. While the focus is on one of its rows the view
/// holds the same way, so the row under the D-pad does not slide out and take
/// the focus with it; once the focus leaves, a list that was following follows
/// again.
class FollowingList<T> extends StatefulWidget {
  const FollowingList({
    required this.items,
    required this.rowHeight,
    required this.rowBuilder,
    this.textLines = 0,
    this.lineStyle,
    this.bottomInset = 0,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final List<T> items;

  /// A row's height at text ×1.0, in design pixels.
  final double rowHeight;

  /// How many lines of [lineStyle] the row draws. The extent grows by what
  /// those lines grow under the text scale; zero keeps [rowHeight].
  final int textLines;

  /// The style of the row's text lines. Null while [textLines] is zero.
  final TextStyle? lineStyle;
  final Widget Function(BuildContext context, int index, T item) rowBuilder;
  final double bottomInset;
  final EdgeInsets padding;

  @override
  State<FollowingList<T>> createState() => _FollowingListState<T>();
}

class _FollowingListState<T> extends State<FollowingList<T>> {
  final _scroll = ScrollController();
  bool _following = true;
  bool _focusInside = false;
  bool _followedBeforeFocus = true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_trackFollowing);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToNewest());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _jumpToNewest() {
    if (_scroll.hasClients) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    }
  }

  void _trackFollowing() {
    final position = _scroll.position;
    _following =
        !_focusInside && position.pixels >= position.maxScrollExtent - 1;
  }

  void _trackFocus(bool hasFocus) {
    if (hasFocus == _focusInside) return;
    _focusInside = hasFocus;
    if (hasFocus) {
      _followedBeforeFocus = _following;
      _following = false;
      return;
    }
    final position = _scroll.hasClients ? _scroll.position : null;
    _following =
        _followedBeforeFocus ||
        (position != null && position.pixels >= position.maxScrollExtent - 1);
    if (_following) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToNewest());
    }
  }

  @override
  void didUpdateWidget(FollowingList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final items = widget.items;
    if (_following) {
      if (items.length != oldWidget.items.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToNewest());
      }
      return;
    }
    final dropped = _droppedFromTop(oldWidget.items, items);
    if (dropped > 0 && _scroll.hasClients) {
      // Corrected in this layout, so a drag or a fling that is under way
      // carries on: a jump would end it.
      final position = _scroll.position;
      final extent = _extent();
      position.correctBy(-math.min(dropped * extent, position.pixels));
    }
  }

  /// How many of the old rows left the top of the list: where the new first
  /// row stood in the old one, when the rows after it still follow the old
  /// list's. Zero when the list was replaced, narrowed or widened.
  int _droppedFromTop(List<T> before, List<T> after) {
    if (before.isEmpty ||
        after.isEmpty ||
        identical(before.first, after.first)) {
      return 0;
    }
    final index = before.indexWhere((item) => identical(item, after.first));
    if (index < 0) return 0;
    final overlap = math.min(after.length, before.length - index);
    for (var offset = 1; offset < overlap; offset++) {
      if (!identical(after[offset], before[index + offset])) return 0;
    }
    return index;
  }

  /// The row's extent: [FollowingList.rowHeight] at the interface scale, plus
  /// what its text lines grow by under the context's text scale.
  double _extent() {
    final designHeight = widget.rowHeight * context.tokens.metrics.scale;
    final style = widget.lineStyle;
    final lines = widget.textLines;
    if (style == null || lines == 0) return designHeight;
    return listRowExtent(
      designHeight: designHeight,
      textScaler: MediaQuery.textScalerOf(context),
      style: style,
      lines: lines,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _trackFocus,
      child: ListView.builder(
        controller: _scroll,
        itemExtent: _extent(),
        itemCount: items.length,
        padding: widget.padding + EdgeInsets.only(bottom: widget.bottomInset),
        itemBuilder:
            (context, index) => widget.rowBuilder(context, index, items[index]),
      ),
    );
  }
}
