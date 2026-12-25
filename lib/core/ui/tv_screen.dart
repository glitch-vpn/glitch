// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'own_route.dart';
import 'tv_focus.dart';
import 'tv_lazy_list.dart';

/// Opens [builder]'s screen over the page that opened it, with no transition: a
/// remote has no gesture to follow, and the screen the D-pad is on must be
/// there at once. Back, or the band's way back, pops it, and the focus returns
/// to what opened it.
Future<T?> pushTvScreen<T>(BuildContext context, WidgetBuilder builder) =>
    Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        pageBuilder: (context, _, _) => builder(context),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );

/// K32's screen opened from a page: no navigation; a band that keeps the page's
/// places, the way back where the logo stood, the title where the navigation
/// stood and the screen's [actions] at the end, and under it [child] in the
/// main column.
///
/// The screen opens with the focus on its content, which says so with
/// `autofocus`, or on an action of the band that does. ↑ from the content's first element goes to the way back, ↓
/// from the way back to the content; → walks the band's way back and actions
/// and ← walks back, and neither leaves the band, so the default traversal
/// never wanders into it. The order inside the content is by position in the
/// tree, not by geometry. That order is for the fixed stops: a lazy list is
/// one stop of it, whose rows a `TvLazyWalk` walks, since a row ahead of the
/// focus may not be built.
class TvScreen extends StatefulWidget {
  const TvScreen({
    required this.backLabel,
    required this.title,
    required this.child,
    this.actions = const [],
    this.main = true,
    this.backFocusNode,
    this.lead,
    super.key,
  });

  /// The short name of the page Back leads to.
  final String backLabel;

  /// What stands where the way back does, for a first screen with no page
  /// below it (the first run's logo): the band's stops are then its [actions]
  /// alone, and ↑ from the content goes to the first of them.
  final Widget? lead;
  final String title;
  final Widget child;
  final List<Widget> actions;

  /// Whether [child] stands in the main column; false spans the safe area, as
  /// the band does, for a table that needs the width.
  final bool main;

  /// The node of the way back, for a screen whose own order of the D-pad must
  /// send it there; the screen makes its own without one.
  final FocusNode? backFocusNode;

  @override
  State<TvScreen> createState() => _TvScreenState();
}

class _TvScreenState extends State<TvScreen> {
  late final _back =
      widget.backFocusNode ?? FocusNode(debugLabel: 'tv screen back');
  final _band = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
    debugLabel: 'tv screen band',
  );
  final _content = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
    debugLabel: 'tv screen content',
  );
  bool _firstFocusPlaced = false;

  @override
  void dispose() {
    if (widget.backFocusNode == null) _back.dispose();
    _band.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The screen opens with the focus on its content: on what the content asked
    // for with `autofocus` (an action of the band may ask too), else on its
    // first element, else on the way back. An `autofocus` is applied by a
    // callback of this same frame, so the fallback waits for it to have run.
    // A screen built under another waits until it is on top.
    if (_firstFocusPlaced || !(ModalRoute.isCurrentOf(context) ?? true)) return;
    _firstFocusPlaced = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scheduleMicrotask(() {
        if (!mounted || _content.hasFocus || _band.hasFocus) return;
        final first = _stops.firstOrNull;
        if (first == null) {
          _focusBand();
        } else {
          _focusStop(first);
        }
      });
    });
  }

  /// The content's elements in the order the tree lays them out. A lazy list
  /// attaches a row's focus node when it is built, which is not where the row
  /// stands in the list, and a row built ahead of the screen has no position to
  /// measure, so neither the nodes' own order nor their geometry is the list's.
  /// The rows of one `TvLazyWalk` count as one stop, standing where the first
  /// row built does.
  List<FocusNode> get _stops {
    final walks = <TvLazyWalk>{};
    return [
      for (final node in _inTreeOrder(_content))
        if (node is! TvLazyRowNode || walks.add(node.walk)) node,
    ];
  }

  /// Where [node] stands in [stops]: a row of a lazy list stands at its walk's
  /// stop.
  static int _stopIndexOf(List<FocusNode> stops, FocusNode node) =>
      stops.indexWhere(
        (stop) =>
            stop == node ||
            (stop is TvLazyRowNode &&
                node is TvLazyRowNode &&
                stop.walk == node.walk),
      );

  /// The band's first stop: the way back, or with a [TvScreen.lead] the first
  /// action.
  void _focusBand() {
    if (widget.lead == null) {
      _back.requestFocus();
    } else {
      _inTreeOrder(_band).firstOrNull?.requestFocus();
    }
  }

  /// The stop the D-pad lands on when it comes to [index] of [stops]: of two
  /// side by side, the second.
  static FocusNode _landing(List<FocusNode> stops, int index) {
    var last = index;
    while (last < stops.length - 1 &&
        TvSideways.holdsBoth(stops[index], stops[last + 1])) {
      last++;
    }
    return stops[last];
  }

  /// Moves the focus to [stop]; into a lazy list, to the row it enters at.
  static void _focusStop(FocusNode stop) {
    if (stop is TvLazyRowNode) {
      if (!stop.walk.enter()) stop.requestFocus();
    } else {
      stop.requestFocus();
    }
  }

  static List<FocusNode> _inTreeOrder(FocusNode region) {
    final byElement = {
      for (final node in region.traversalDescendants)
        if (node.context case final Element element) element: node,
    };
    final ordered = <FocusNode>[];
    void visit(Element element) {
      if (byElement[element] case final node?) ordered.add(node);
      element.visitChildren(visit);
    }

    (region.context as Element?)?.visitChildren(visit);
    return ordered;
  }

  KeyEventResult _onContentKey(FocusNode node, KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    final stops = _stops;
    final index = _stopIndexOf(stops, FocusManager.instance.primaryFocus!);
    if (index < 0) return KeyEventResult.handled;
    bool isBeside(FocusNode stop) => TvSideways.holdsBoth(stops[index], stop);
    switch (direction) {
      case TvDirection.up:
        final above = stops.take(index).toList().reversed;
        if (above.where((stop) => !isBeside(stop)).firstOrNull
            case final stop?) {
          _focusStop(stop);
        } else {
          _focusBand();
        }
      case TvDirection.down:
        final below = stops.indexWhere((stop) => !isBeside(stop), index + 1);
        if (below >= 0) _focusStop(_landing(stops, below));
      case TvDirection.left || TvDirection.right:
        break;
    }
    return KeyEventResult.handled;
  }

  KeyEventResult _onBandKey(FocusNode node, KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    final stops = _inTreeOrder(_band);
    final index = stops.indexOf(FocusManager.instance.primaryFocus!);
    switch (direction) {
      case TvDirection.down:
        final stops = _stops;
        if (stops.isNotEmpty) _focusStop(_landing(stops, 0));
      case TvDirection.left when index > 0:
        stops[index - 1].requestFocus();
      case TvDirection.right when index >= 0 && index < stops.length - 1:
        stops[index + 1].requestFocus();
      case TvDirection.up || TvDirection.left || TvDirection.right:
        break;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Scaffold(
      backgroundColor: tokens.colors.bg,
      body: Padding(
        padding: TvLayout.safeArea,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TvLayout.bandGap * scale,
          children: [
            SizedBox(
              height: TvLayout.band * scale,
              child: Focus(
                focusNode: _band,
                onKeyEvent: _onBandKey,
                child: Row(
                  spacing: TvLayout.gutter * scale,
                  children: [
                    SizedBox(
                      width: TvLayout.leadWidth * scale,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child:
                            widget.lead ??
                            GlitchButton.secondary(
                              label: widget.backLabel,
                              icon: tokens.icons.back,
                              focusNode: _back,
                              onPressed: () => askOwnRouteToClose(context),
                            ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.display.copyWith(
                          color: tokens.colors.fg,
                        ),
                      ),
                    ),
                    ...widget.actions,
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: widget.main ? TvLayout.mainStart * scale : 0,
                ),
                child: Focus(
                  focusNode: _content,
                  onKeyEvent: _onContentKey,
                  child: widget.child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
