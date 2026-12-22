// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_body_swaps.dart';
import 'glitch_container_header.dart';
import 'glitch_container_motion.dart';
import 'glitch_panel_body_budget.dart';
import 'glitch_refresh_indicator.dart';
import 'keyboard_focus.dart';
import 'pinned_edges_layout.dart';

/// The route's end of a swipe on the sheet's handle. The sheet reports the
/// finger; the route owns the panel's offset and decides whether it leaves.
class GlitchSheetDrag {
  const GlitchSheetDrag({
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
  });

  final GestureDragStartCallback onStart;
  final GestureDragUpdateCallback onUpdate;
  final GestureDragEndCallback onEnd;
}

class GlitchSheetDragScope extends InheritedWidget {
  const GlitchSheetDragScope({
    required this.drag,
    required super.child,
    super.key,
  });

  final GlitchSheetDrag drag;

  static GlitchSheetDrag? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlitchSheetDragScope>()?.drag;

  @override
  bool updateShouldNotify(GlitchSheetDragScope oldWidget) =>
      drag != oldWidget.drag;
}

/// F6, the panel of a sheet: a handle, a header, a body that scrolls under a
/// fade once it outgrows the sheet, and a footer pinned below it. The scrim, the
/// size limits and the motion belong to the route that shows it
/// (`showGlitchSheet`).
class GlitchSheet extends StatelessWidget {
  const GlitchSheet({
    required this.title,
    this.body,
    this.slivers,
    this.icon,
    this.iconColor,
    this.onBack,
    this.footer,
    this.showClose = false,
    this.bodyKey,
    this.focusesField = true,
    this.onRefresh,
    this.actions,
    this.scrollController,
    super.key,
  }) : assert(
         (body == null) != (slivers == null),
         'A sheet takes a body or slivers, not both',
       );

  /// The widest a sheet stands, which a wide touch window's column keeps to,
  /// so a sheet rising over the content lines up with it (K36).
  static const maxWidth = 500.0;
  static const handleWidth = 48.0;
  static const handleHeight = 4.0;
  static const handleOpacity = 0.8;
  static const headerHeight = 32.0;
  static const fadeHeight = 36.0;

  /// The most a footer takes of the height the keyboard leaves (F6); past it
  /// the footer scrolls.
  static const footerHeightShare = 0.4;

  final String title;
  final Widget? body;

  /// A body that builds lazily, such as a long list: the slivers scroll as the
  /// panel's one scroll, in place of [body].
  final List<Widget>? slivers;
  final IconData? icon;
  final Color? iconColor;

  /// Content that replaced the first, such as a provider's servers, puts a back
  /// arrow in the icon's place.
  final VoidCallback? onBack;

  /// Actions pinned under a scrolling body; a stepper keeps its own in [body].
  final Widget? footer;

  /// A phone has no ×: it closes by swipe, back or the scrim. A browser, a
  /// desktop and a phone UI running on a desktop always have one.
  final bool showClose;

  /// Changes when the content is another step: the old body fades out, the new
  /// fades in and the height eases between them.
  final Object? bodyKey;

  /// See `GlitchPanelContent.focusesField`.
  final bool focusesField;

  /// See `GlitchPanelContent.onRefresh`.
  final Future<void> Function()? onRefresh;

  /// See `GlitchPanelContent.scrollController`.
  final ScrollController? scrollController;

  /// See `GlitchPanelContent.actions`.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final ringReach = GlitchFocusRing.reach(metrics);
    final media = MediaQuery.of(context);
    final drag = GlitchSheetDragScope.maybeOf(context);

    final grabZone = Padding(
      padding: EdgeInsets.fromLTRB(
        metrics.spacingMd,
        metrics.spacingXs,
        metrics.spacingMd,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: handleWidth * metrics.scale,
              height: handleHeight * metrics.scale,
              decoration: BoxDecoration(
                color: colors.divider.withValues(alpha: handleOpacity),
                borderRadius: BorderRadius.circular(metrics.roundPill),
              ),
            ),
          ),
          SizedBox(height: metrics.spacingSm),
          GlitchContainerHeader(
            title: title,
            minHeight: headerHeight,
            showClose: showClose,
            icon: icon,
            iconColor: iconColor,
            onBack: onBack,
            actions: actions,
          ),
        ],
      ),
    );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        // The page's second ring layer, an inset `divider` line on the top
        // edge, sits under the `border` ring in the same place and so never
        // shows; only the ring is drawn.
        shape: _SheetOutline(
          radius: metrics.roundSheet,
          side: BorderSide(color: colors.border, width: metrics.scale),
        ),
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: GlitchInitialFocus(
            focusesField: focusesField,
            bodyKey: bodyKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: PinnedEdgesLayout(
                    footerMaxHeight:
                        (media.size.height - media.viewInsets.bottom) *
                        footerHeightShare,
                    header:
                        drag == null
                            ? grabZone
                            : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onVerticalDragStart: drag.onStart,
                              onVerticalDragUpdate: drag.onUpdate,
                              onVerticalDragEnd: drag.onEnd,
                              child: grabZone,
                            ),
                    body: GlitchContainerBody(
                      child: Padding(
                        // Ring room by `GlitchFocusRing.roomForSlivers`: the
                        // sheet's content height is its own, so the room
                        // comes out of the gaps around the body and the
                        // budget below; the drawer's box has a fixed height
                        // and overflows into its header's and footer's
                        // padding instead.
                        padding: EdgeInsets.fromLTRB(
                          metrics.spacingMd - ringReach,
                          metrics.spacingSm - ringReach,
                          metrics.spacingMd - ringReach,
                          0,
                        ),
                        child: LayoutBuilder(
                          builder:
                              (context, constraints) =>
                                  GlitchPanelBodyBudget.fromConstraints(
                                    // The ring room is not the body's to fill.
                                    constraints: constraints.deflate(
                                      EdgeInsets.symmetric(vertical: ringReach),
                                    ),
                                    child: _FadingBody(
                                      bodyKey: bodyKey,
                                      onRefresh: onRefresh,
                                      scrollController: scrollController,
                                      slivers: GlitchFocusRing.roomForSlivers(
                                        slivers ??
                                            [SliverToBoxAdapter(child: body)],
                                        metrics,
                                      ),
                                    ),
                                  ),
                        ),
                      ),
                    ),
                    footer:
                        footer == null
                            ? null
                            : FocusTraversalOrder(
                              order: GlitchContainerFocusOrder.footer,
                              child: Padding(
                                // The ring room of the footer's controls sits
                                // inside the scroll, which would clip it
                                // otherwise.
                                padding: EdgeInsets.fromLTRB(
                                  metrics.spacingMd - ringReach,
                                  metrics.spacingSm - 2 * ringReach,
                                  metrics.spacingMd - ringReach,
                                  0,
                                ),
                                child: _FooterScroll(child: footer!),
                              ),
                            ),
                  ),
                ),
                // The design's 16 below the content, less the ring room above
                // it, and the system's own inset under that: the panel runs to
                // the screen's edge.
                SizedBox(
                  height: metrics.spacingMd + media.padding.bottom - ringReach,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The panel's outline: rounded on top, with the ring along the top and the two
/// sides and none along the bottom, where the panel runs on under the system's
/// navigation bar.
class _SheetOutline extends OutlinedBorder {
  const _SheetOutline({required this.radius, required super.side});

  final double radius;

  RRect _rect(Rect rect) => RRect.fromRectAndCorners(
    rect,
    topLeft: Radius.circular(radius),
    topRight: Radius.circular(radius),
  );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rect(rect));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rect(rect).deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final inset = side.width / 2;
    final line = _rect(rect).deflate(inset);
    final path =
        Path()
          ..moveTo(line.left, line.bottom + inset)
          ..lineTo(line.left, line.top + line.tlRadiusY)
          ..arcToPoint(
            Offset(line.left + line.tlRadiusX, line.top),
            radius: Radius.circular(line.tlRadiusX),
          )
          ..lineTo(line.right - line.trRadiusX, line.top)
          ..arcToPoint(
            Offset(line.right, line.top + line.trRadiusY),
            radius: Radius.circular(line.trRadiusX),
          )
          ..lineTo(line.right, line.bottom + inset);
    canvas.drawPath(
      path,
      side.toPaint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side.width,
    );
  }

  @override
  OutlinedBorder copyWith({BorderSide? side}) =>
      _SheetOutline(radius: radius, side: side ?? this.side);

  @override
  ShapeBorder scale(double t) =>
      _SheetOutline(radius: radius * t, side: side.scale(t));
}

/// The footer, which scrolls under the body's fade once it outgrows the height
/// it is given.
class _FooterScroll extends StatelessWidget {
  const _FooterScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _FadeOverMore(
    child: GlitchRevealKeyboardFocus(
      child: SingleChildScrollView(
        primary: false,
        padding: EdgeInsets.all(GlitchFocusRing.reach(context.tokens.metrics)),
        child: child,
      ),
    ),
  );
}

/// A fade into `surface` over the bottom edge of the scrolling [child] while
/// more of its content lies below.
class _FadeOverMore extends StatefulWidget {
  const _FadeOverMore({required this.child});

  final Widget child;

  @override
  State<_FadeOverMore> createState() => _FadeOverMoreState();
}

class _FadeOverMoreState extends State<_FadeOverMore> {
  bool _moreBelow = false;

  /// What the last metrics said, which a rebuild waiting for the next frame
  /// reads rather than what the notification that scheduled it saw: several
  /// notifications arrive in one layout, and the last one is true.
  bool _latestMoreBelow = false;
  bool _syncScheduled = false;

  bool _track(ScrollMetrics metrics) {
    _latestMoreBelow = metrics.extentAfter > 1;
    if (_latestMoreBelow != _moreBelow && !_syncScheduled) {
      _syncScheduled = true;
      // A metrics notification arrives during layout, where a rebuild is not
      // allowed.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _syncScheduled = false;
        if (mounted && _moreBelow != _latestMoreBelow) {
          setState(() => _moreBelow = _latestMoreBelow);
        }
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final fade = GlitchSheet.fadeHeight * tokens.metrics.scale;
    final ringReach = GlitchFocusRing.reach(tokens.metrics);

    return Stack(
      fit: StackFit.passthrough,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (notification) => _track(notification.metrics),
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) => _track(notification.metrics),
            child: widget.child,
          ),
        ),
        if (_moreBelow)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            // The box ends the ring's reach below the content, so the fade
            // is solid over that room and then runs the design's height.
            height: fade + ringReach,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      colors.surface,
                      colors.surface,
                      colors.surface.withValues(alpha: 0),
                    ],
                    stops: [0, ringReach / (fade + ringReach), 1],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The body, scrolling inside the panel.
class _FadingBody extends StatelessWidget {
  const _FadingBody({
    required this.slivers,
    required this.bodyKey,
    required this.onRefresh,
    required this.scrollController,
  });

  final List<Widget> slivers;
  final Object? bodyKey;
  final Future<void> Function()? onRefresh;
  final ScrollController? scrollController;

  static Widget _eased({required bool reduced, required Widget child}) =>
      reduced
          ? child
          : AnimatedSize(
            duration: GlitchContainerMotion.step,
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: child,
          );

  @override
  Widget build(BuildContext context) {
    // Under reduced motion the height does not ease: the content fades and the
    // panel is its new size.
    final reduced = MediaQuery.disableAnimationsOf(context);
    final fadeDuration =
        reduced ? GlitchMotion.reducedDuration : GlitchContainerMotion.step;

    final onRefresh = this.onRefresh;
    final scrolling = CustomScrollView(
      controller: scrollController,
      primary: false,
      shrinkWrap: true,
      // A body that fits does not scroll, and a pull needs a drag to start.
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: slivers,
    );
    return _FadeOverMore(
      child: _eased(
        reduced: reduced,
        child: AnimatedSwitcher(
          duration: fadeDuration,
          switchInCurve: Curves.easeOut,
          transitionBuilder:
              (child, animation) => GlitchBodySwapReporter(
                animation: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
          layoutBuilder:
              (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, if (current != null) current],
              ),
          child: KeyedSubtree(
            key: ValueKey(bodyKey),
            child:
                onRefresh == null
                    ? scrolling
                    : GlitchRefreshIndicator(
                      onRefresh: onRefresh,
                      child: scrolling,
                    ),
          ),
        ),
      ),
    );
  }
}
