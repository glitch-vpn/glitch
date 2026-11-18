// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'tv_focus.dart';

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
/// tree, not by geometry, so a lazy list loses no row.
class TvScreen extends StatefulWidget {
  const TvScreen({
    required this.backLabel,
    required this.title,
    required this.child,
    this.actions = const [],
    this.main = true,
    super.key,
  });

  /// The short name of the page Back leads to.
  final String backLabel;
  final String title;
  final Widget child;
  final List<Widget> actions;

  /// Whether [child] stands in the main column; false spans the safe area, as
  /// the band does, for a table that needs the width.
  final bool main;

  @override
  State<TvScreen> createState() => _TvScreenState();
}

class _TvScreenState extends State<TvScreen> {
  final _back = FocusNode(debugLabel: 'tv screen back');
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

  @override
  void dispose() {
    _back.dispose();
    _band.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // The screen opens with the focus on its content: on what the content asked
    // for with `autofocus` (an action of the band may ask too), else on its
    // first element, else on the way back. An `autofocus` is applied by a
    // callback of this same frame, so the fallback waits for it to have run.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scheduleMicrotask(() {
        if (!mounted || _content.hasFocus || _band.hasFocus) return;
        (_stops.firstOrNull ?? _back).requestFocus();
      });
    });
  }

  /// The content's elements in the order the tree lays them out. A lazy list
  /// attaches a row's focus node when it is built, which is not where the row
  /// stands in the list, and a row built ahead of the screen has no position to
  /// measure, so neither the nodes' own order nor their geometry is the list's.
  List<FocusNode> get _stops => _inTreeOrder(_content);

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

  /// A text field holds the focus, and ← and → move its caret.
  bool get _typingInTextField =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>() !=
      null;

  KeyEventResult _onContentKey(FocusNode node, KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    if ((direction == TvDirection.left || direction == TvDirection.right) &&
        _typingInTextField) {
      return KeyEventResult.ignored;
    }
    final stops = _stops;
    final index = stops.indexOf(FocusManager.instance.primaryFocus!);
    switch (direction) {
      case TvDirection.up when index > 0:
        stops[index - 1].requestFocus();
      case TvDirection.up when index == 0:
        _back.requestFocus();
      case TvDirection.down when index >= 0 && index < stops.length - 1:
        stops[index + 1].requestFocus();
      case TvDirection.up ||
          TvDirection.down ||
          TvDirection.left ||
          TvDirection.right:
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
        _stops.firstOrNull?.requestFocus();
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
        padding: const EdgeInsets.symmetric(
          horizontal: TvLayout.safeHorizontal,
          vertical: TvLayout.safeVertical,
        ),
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
                        child: GlitchButton.secondary(
                          label: widget.backLabel,
                          icon: tokens.icons.back,
                          focusNode: _back,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 1,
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
