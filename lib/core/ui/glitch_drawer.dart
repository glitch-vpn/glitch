// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_container_header.dart';
import 'glitch_panel_body_budget.dart';
import 'keyboard_focus.dart';

/// F12, the panel of a drawer: a header, a body that fills the rest and scrolls
/// inside, and a footer for actions other than closing. The scrim, the width
/// and the motion belong to the route that shows it (`showGlitchDrawer`).
class GlitchDrawer extends StatefulWidget {
  const GlitchDrawer({
    required this.title,
    this.body,
    this.slivers,
    this.onBack,
    this.footer,
    this.focusesField = true,
    this.actions,
    this.scrollController,
    this.bodyKey,
    this.topLine = false,
    this.footLine = false,
    super.key,
  }) : assert(
         (body == null) != (slivers == null),
         'A drawer takes a body or slivers, not both',
       );

  /// The panel is fixed and never grows with the window.
  static const width = 536.0;
  static const headerHeight = 48.0;
  static const scrollbarThickness = 4.0;

  final String title;
  final Widget? body;

  /// A body that builds lazily, such as a long list: the slivers scroll as the
  /// panel's one scroll, in place of [body].
  final List<Widget>? slivers;

  /// See `GlitchPanelContent.actions`.
  final Widget? actions;

  /// Content that replaced the first puts a back arrow before the title; the
  /// drawer has no Cancel button.
  final VoidCallback? onBack;

  /// Actions other than closing. A stepper keeps its action at the bottom of
  /// its body instead.
  final Widget? footer;

  /// See `GlitchPanelContent.focusesField`.
  final bool focusesField;

  /// The body's scroll; null leaves the drawer's own.
  final ScrollController? scrollController;

  /// See `GlitchPanelContent.bodyKey`.
  final Object? bodyKey;

  /// The panel's line, on its left, goes on along the edge it shares with the
  /// window's chrome (K2): its top, under the header, and its foot, over the
  /// status bar.
  final bool topLine;
  final bool footLine;

  @override
  State<GlitchDrawer> createState() => _GlitchDrawerState();
}

class _GlitchDrawerState extends State<GlitchDrawer> {
  final _ownScroll = ScrollController();

  ScrollController get _scroll => widget.scrollController ?? _ownScroll;

  @override
  void dispose() {
    _ownScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final gutter = EdgeInsets.symmetric(horizontal: metrics.spacingMd);
    final ringReach = GlitchFocusRing.reach(metrics);
    final line = BorderSide(color: colors.border, width: metrics.scale);

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: widget.title,
      child: Material(
        color: colors.surface,
        // The edges are a ring painted over the panel, not a border that
        // would take 1 off the 536.
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(
              left: line,
              top: widget.topLine ? line : BorderSide.none,
              bottom: widget.footLine ? line : BorderSide.none,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              top: metrics.spacingSm,
              bottom: metrics.spacingSm + MediaQuery.paddingOf(context).bottom,
            ),
            child: FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: GlitchInitialFocus(
                focusesField: widget.focusesField,
                bodyKey: widget.bodyKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: gutter,
                      child: GlitchContainerHeader(
                        title: widget.title,
                        minHeight: GlitchDrawer.headerHeight,
                        showClose: true,
                        onBack: widget.onBack,
                        actions: widget.actions,
                      ),
                    ),
                    Expanded(
                      child: GlitchContainerBody(
                        child: ScrollbarTheme(
                          data: ScrollbarThemeData(
                            thickness: WidgetStatePropertyAll(
                              GlitchDrawer.scrollbarThickness * metrics.scale,
                            ),
                            thumbColor: WidgetStatePropertyAll(colors.surface3),
                            radius: Radius.circular(metrics.roundPill),
                            crossAxisMargin: metrics.spacing2xs,
                          ),
                          // The thumb runs in the panel's side padding, past the
                          // body's 504, so it never lies over a full-width row.
                          //
                          // The scroll view clips to its box, so the box is
                          // larger by the focus ring's reach on every side and
                          // the slivers inset by the same, which leaves the
                          // content where the design puts it
                          // (`GlitchFocusRing.roomForSlivers`). Above and below
                          // the box stands over the header's and footer's own
                          // padding, because this box has a fixed height; the
                          // sheet's, by content, takes the room from the gaps
                          // around it (`GlitchSheet`). The drawer draws no fade.
                          child: LayoutBuilder(
                            builder:
                                (
                                  context,
                                  area,
                                ) => GlitchPanelBodyBudget.fromConstraints(
                                  constraints: area,
                                  child: OverflowBox(
                                    minHeight: area.maxHeight + 2 * ringReach,
                                    maxHeight: area.maxHeight + 2 * ringReach,
                                    child: Scrollbar(
                                      controller: _scroll,
                                      child: Padding(
                                        padding: gutter.copyWith(
                                          left: gutter.left - ringReach,
                                          right: gutter.right - ringReach,
                                        ),
                                        // The desktop's scroll behaviour wraps
                                        // every scroll view in a bar of its own;
                                        // this panel draws the one.
                                        child: ScrollConfiguration(
                                          behavior: ScrollConfiguration.of(
                                            context,
                                          ).copyWith(scrollbars: false),
                                          child: CustomScrollView(
                                            key: ValueKey(widget.bodyKey),
                                            controller: _scroll,
                                            slivers:
                                                GlitchFocusRing.roomForSlivers(
                                                  widget.slivers ??
                                                      [
                                                        SliverToBoxAdapter(
                                                          child: widget.body,
                                                        ),
                                                      ],
                                                  metrics,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ),
                    if (widget.footer != null)
                      FocusTraversalOrder(
                        order: GlitchContainerFocusOrder.footer,
                        child: Padding(
                          padding: gutter.copyWith(top: metrics.spacingSm),
                          child: widget.footer,
                        ),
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
