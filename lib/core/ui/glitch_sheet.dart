// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/glitch_effects.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_body_swaps.dart';
import 'glitch_container_header.dart';
import 'glitch_container_motion.dart';
import 'glitch_field.dart';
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
/// fade once it outgrows the sheet, and a footer pinned below it. On a short
/// sheet, whose body would keep less than [PinnedEdgesLayout.minimumBody], the
/// header scrolls away with the body and the handle alone stays. The scrim, the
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
    this.footerWhenShort,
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

  /// See `GlitchPanelContent.footerWhenShort`.
  final Widget? footerWhenShort;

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

  /// The body's scroll; null leaves the sheet's own.
  final ScrollController? scrollController;

  /// See `GlitchPanelContent.actions`.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final ringReach = GlitchFocusRing.reach(metrics);
    final footerRoom = _FooterScroll.roomIn(metrics);
    final media = MediaQuery.of(context);
    final drag = GlitchSheetDragScope.maybeOf(context);

    Widget draggable(Widget child) =>
        drag == null
            ? child
            : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragStart: drag.onStart,
              onVerticalDragUpdate: drag.onUpdate,
              onVerticalDragEnd: drag.onEnd,
              child: child,
            );

    final handle = Padding(
      padding: EdgeInsets.only(
        top: metrics.spacingXs,
        bottom: metrics.spacingSm - ringReach,
      ),
      child: Center(
        child: Container(
          width: handleWidth * metrics.scale,
          height: handleHeight * metrics.scale,
          decoration: BoxDecoration(
            color: colors.divider.withValues(alpha: handleOpacity),
            borderRadius: BorderRadius.circular(metrics.roundPill),
          ),
        ),
      ),
    );
    final header = GlitchContainerHeader(
      title: title,
      minHeight: headerHeight,
      showClose: showClose,
      icon: icon,
      iconColor: iconColor,
      onBack: onBack,
      actions: actions,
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
                draggable(handle),
                Flexible(
                  child: PinnedEdgesLayout(
                    footerMaxHeight:
                        (media.size.height - media.viewInsets.bottom) *
                        footerHeightShare,
                    footerScrollsWithHeader: footerWhenShort != null,
                    // The body stands between the gap under the header with
                    // its ring room and the ring room under it.
                    bodyMinHeight:
                        PinnedEdgesLayout.minimumBody * metrics.scale +
                        metrics.spacingSm +
                        ringReach,
                    header: draggable(
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          metrics.spacingMd,
                          ringReach,
                          metrics.spacingMd,
                          0,
                        ),
                        child: header,
                      ),
                    ),
                    body:
                        (context, {required headerScrolls}) => _SheetBody(
                          sheet: this,
                          header: headerScrolls ? header : null,
                        ),
                    footer:
                        footer == null
                            ? null
                            : FocusTraversalOrder(
                              order: GlitchContainerFocusOrder.footer,
                              child: Padding(
                                // The room round the footer's controls sits
                                // inside the scroll, which would clip what
                                // they draw past their edge otherwise.
                                padding: EdgeInsets.fromLTRB(
                                  metrics.spacingMd - footerRoom,
                                  metrics.spacingSm - ringReach - footerRoom,
                                  metrics.spacingMd - footerRoom,
                                  0,
                                ),
                                child: _FooterScroll(child: footer!),
                              ),
                            ),
                  ),
                ),
                // The design's 16 below the content, less the footer's room
                // above it, and the system's own inset under that: the panel
                // runs to the screen's edge.
                SizedBox(
                  height: metrics.spacingMd + media.padding.bottom - footerRoom,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The scroll of [sheet]'s content, which opens with [header] on a short sheet
/// and ends with the sheet's `footerWhenShort` there.
class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.sheet, required this.header});

  final GlitchSheet sheet;

  /// Null while the header is pinned.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final ringReach = GlitchFocusRing.reach(metrics);
    final scrolledFooter = header == null ? null : sheet.footerWhenShort;
    final bodyEndsSheet = sheet.footer == null || scrolledFooter != null;

    // The header's and the footer's places are kept while the two are pinned, so
    // the content between them keeps its state, and a field its focus, as the
    // keyboard rises.
    final slivers = GlitchFocusRing.roomForSlivers([
      _HeaderSliver(
        child:
            header == null
                ? null
                : Padding(
                  padding: EdgeInsets.only(bottom: metrics.spacingSm),
                  child: header,
                ),
      ),
      ...sheet.slivers ?? [SliverToBoxAdapter(child: sheet.body)],
      SliverToBoxAdapter(
        child:
            scrolledFooter == null
                ? null
                : Padding(
                  padding: EdgeInsets.only(top: metrics.spacingSm),
                  child: FocusTraversalOrder(
                    order: GlitchContainerFocusOrder.footer,
                    child: scrolledFooter,
                  ),
                ),
      ),
    ], metrics);

    return GlitchContainerBody(
      child: Padding(
        // Ring room by `GlitchFocusRing.roomForSlivers`: the sheet's content
        // height is its own, so the room comes out of the gaps around the body
        // and the budget below; the drawer's box has a fixed height and
        // overflows into its header's and footer's padding instead.
        padding: EdgeInsets.fromLTRB(
          metrics.spacingMd - ringReach,
          header == null ? metrics.spacingSm - ringReach : 0,
          metrics.spacingMd - ringReach,
          // The panel's bottom gap leaves out the footer's room, which is more
          // than the body's.
          bodyEndsSheet ? _FooterScroll.roomIn(metrics) - ringReach : 0,
        ),
        child: LayoutBuilder(
          builder:
              (context, constraints) => GlitchPanelBodyBudget.fromConstraints(
                // The ring room is not the body's to fill.
                constraints: constraints.deflate(
                  EdgeInsets.symmetric(vertical: ringReach),
                ),
                child: _FieldUnderHandle(
                  room: header == null ? null : constraints.maxHeight,
                  child: _FadingBody(
                    bodyKey: sheet.bodyKey,
                    onRefresh: sheet.onRefresh,
                    scrollController: sheet.scrollController,
                    // A short body would lose the one row in hand to the fade.
                    fades: header == null,
                    slivers: slivers,
                  ),
                ),
              ),
        ),
      ),
    );
  }
}

/// The place of a short sheet's header at the top of its scroll. When the header
/// is pinned again, the scroll moves back by the height it took here, so the
/// line that stood first in view still does.
class _HeaderSliver extends SingleChildRenderObjectWidget {
  const _HeaderSliver({required super.child});

  @override
  _RenderHeaderSliver createRenderObject(BuildContext context) =>
      _RenderHeaderSliver();
}

class _RenderHeaderSliver extends RenderSliverToBoxAdapter {
  double _extent = 0;

  @override
  void performLayout() {
    super.performLayout();
    final pastExtent = _extent;
    _extent = geometry!.scrollExtent;
    if (child != null || pastExtent == 0 || constraints.scrollOffset == 0) {
      return;
    }
    final scrolled =
        constraints.precedingScrollExtent + constraints.scrollOffset;
    geometry = SliverGeometry(
      scrollOffsetCorrection: -math.min(pastExtent, scrolled),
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

  /// What the footer's controls draw past their edge at most, the focus ring or
  /// the primary's hover.
  static double roomIn(GlitchMetrics metrics) => math.max(
    GlitchFocusRing.reach(metrics),
    GlitchEffects.buttonPrimaryHoveredReach * metrics.scale,
  );

  @override
  Widget build(BuildContext context) => GlitchFadeOverMore(
    child: GlitchRevealKeyboardFocus(
      child: SingleChildScrollView(
        primary: false,
        padding: EdgeInsets.all(roomIn(context.tokens.metrics)),
        child: child,
      ),
    ),
  );
}

/// A fade into [ground], `surface` when null, over the bottom edge of the
/// scrolling [child] while more of its content lies below and it is [shown].
class GlitchFadeOverMore extends StatefulWidget {
  const GlitchFadeOverMore({
    required this.child,
    this.shown = true,
    this.ground,
    this.clearsFocus = false,
    super.key,
  });

  final Widget child;
  final bool shown;
  final Color? ground;

  /// A control the keyboard reaches is scrolled clear of the fade, past the
  /// padding that would otherwise be all the fade covers.
  final bool clearsFocus;

  @override
  State<GlitchFadeOverMore> createState() => _GlitchFadeOverMoreState();
}

class _GlitchFadeOverMoreState extends State<GlitchFadeOverMore> {
  bool _moreBelow = false;

  /// What the last metrics said, which a rebuild waiting for the next frame
  /// reads rather than what the notification that scheduled it saw: several
  /// notifications arrive in one layout, and the last one is true.
  bool _latestMoreBelow = false;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    if (widget.clearsFocus) FocusManager.instance.addListener(_clearFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_clearFocus);
    super.dispose();
  }

  void _clearFocus() {
    // After the traversal's own scroll to the control.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !GlitchFocusVisibility.instance.visible) return;
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null ||
          focused.findAncestorStateOfType<_GlitchFadeOverMoreState>() != this) {
        return;
      }
      final control = focused.findRenderObject()!;
      final metrics = context.tokens.metrics;
      final covered =
          GlitchSheet.fadeHeight * metrics.scale +
          GlitchFocusRing.reach(metrics);
      final bounds = control.paintBounds;
      control.showOnScreen(
        rect: Rect.fromLTRB(
          bounds.left,
          bounds.top,
          bounds.right,
          bounds.bottom + covered,
        ),
      );
    });
  }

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
        if (_moreBelow && widget.shown)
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
                      widget.ground ?? colors.surface,
                      widget.ground ?? colors.surface,
                      (widget.ground ?? colors.surface).withValues(alpha: 0),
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
    required this.fades,
  });

  final List<Widget> slivers;
  final Object? bodyKey;
  final Future<void> Function()? onRefresh;
  final ScrollController? scrollController;
  final bool fades;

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
    return GlitchFadeOverMore(
      shown: fades,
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
          // A leaving body stands first in traversal order, where the
          // swapped-in body's first node is looked for, and a field in it
          // would raise the keyboard for as long as the fade lasts. It keeps
          // a focus it holds until it is gone.
          layoutBuilder:
              (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [
                  for (final child in [
                    ...previous,
                    if (current != null) current,
                  ])
                    ExcludeFocusTraversal(
                      key: child.key,
                      excluding: child != current,
                      child: child,
                    ),
                ],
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

/// Scrolls the field that holds the caret up to the handle of a short sheet,
/// which shows it whole with what stands under it: as the caret comes to it and
/// as the sheet gets shorter, never as the keyboard goes and gives room back.
/// [room] is the short sheet's scroll height, null while the header is pinned.
class _FieldUnderHandle extends StatefulWidget {
  const _FieldUnderHandle({required this.room, required this.child});

  final double? room;
  final Widget child;

  @override
  State<_FieldUnderHandle> createState() => _FieldUnderHandleState();
}

class _FieldUnderHandleState extends State<_FieldUnderHandle> {
  FocusNode? _revealed;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusMoved);
  }

  @override
  void didUpdateWidget(_FieldUnderHandle oldWidget) {
    super.didUpdateWidget(oldWidget);
    final room = widget.room;
    if (room != null && room < (oldWidget.room ?? double.infinity)) _reveal();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    super.dispose();
  }

  void _focusMoved() {
    if (FocusManager.instance.primaryFocus != _revealed) _reveal();
  }

  void _reveal() {
    _revealed = FocusManager.instance.primaryFocus;
    if (widget.room == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToField();
    });
  }

  void _scrollToField() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null ||
        focused.findAncestorWidgetOfExactType<EditableText>() == null ||
        focused.findAncestorStateOfType<_FieldUnderHandleState>() != this) {
      return;
    }
    // The box round the text, where the focus is in one.
    var field = focused;
    focused.visitAncestorElements((element) {
      if (element.widget is! GlitchField) return element != context;
      field = element;
      return false;
    });
    final target = field.findRenderObject()!;
    final position = Scrollable.of(field).position;
    final offset =
        RenderAbstractViewport.of(target).getOffsetToReveal(target, 0).offset -
        GlitchFocusRing.reach(context.tokens.metrics);
    unawaited(
      position.moveTo(
        offset.clamp(position.minScrollExtent, position.maxScrollExtent),
        duration:
            MediaQuery.disableAnimationsOf(context)
                ? null
                : GlitchContainerMotion.step,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
