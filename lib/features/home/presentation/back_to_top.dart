// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../app/shell/play_bar.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_motion.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_hit_area.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../i18n/translations.g.dart';

/// The order the keyboard takes a page's servers in, under one
/// `OrderedTraversalPolicy`: the way back to the top comes before the rows, so
/// it does not wait behind hundreds of them. The rows stay at 1, no later than
/// what an advanced window puts after its table: a stop there finds the last row
/// by comparing the two.
abstract final class ServerListFocusOrder {
  static const head = NumericFocusOrder(0);
  static const auto = NumericFocusOrder(0.1);
  static const countries = NumericFocusOrder(0.25);
  static const backToTop = NumericFocusOrder(0.5);

  /// The parts of a page's head that have scrolled out of sight, to which the
  /// focus takes the list back.
  static const headOutOfSight = NumericFocusOrder(0.6);
  static const autoOutOfSight = NumericFocusOrder(0.75);
  static const rows = NumericFocusOrder(1);

  /// The lines of a list, the first of which takes the focus at its top.
  static const lines = {auto, autoOutOfSight, rows};
}

/// K42's Back to top over the foot of [child], a list of servers: a round
/// button that shows once the list has scrolled by more than its own height
/// and takes it back to its start. The list ends in a [BackToTopRoom].
class BackToTop extends ConsumerStatefulWidget {
  const BackToTop({
    required this.child,
    required this.bottom,
    this.heldExtent,
    this.onPressed,
    super.key,
  });

  final Widget child;

  /// How far over the foot of [child] the button stands.
  final double bottom;

  /// How much of [child]'s top is held over its list now.
  final ValueGetter<double>? heldExtent;

  /// Runs before the list goes.
  final VoidCallback? onPressed;

  /// Over the foot of a panel that nothing covers.
  static double overPanel(GlitchMetrics metrics) => metrics.spacingMd;

  /// Over the pill of the bottom bar, [gap] clear of it, or as far over the
  /// page's foot while the keyboard has the bar away.
  static double overBottomBar(BuildContext context, {required double gap}) =>
      BottomBarPlayScope.pillTopOf(context) + gap;

  @override
  ConsumerState<BackToTop> createState() => _BackToTopState();
}

class _BackToTopState extends ConsumerState<BackToTop>
    with SingleTickerProviderStateMixin {
  static const _run = Duration(milliseconds: 300);

  /// The longest way the list is seen to run, in its own heights: from
  /// further away it starts there, so hundreds of rows do not rush past.
  static const _longestRun = 3;

  final _list = FocusNode(canRequestFocus: false, skipTraversal: true);
  late final AnimationController _fade;
  ScrollPosition? _position;
  bool _shown = false;

  /// The button holds the keyboard's focus until the list is at its top.
  bool _running = false;

  bool get _still =>
      ref.read(reduceMotionProvider) || MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      duration: GlitchMotion.stateDuration,
    );
  }

  /// The text's size and the bars of the system move what the button has to
  /// stand clear of.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _placeAfterLayout();
  }

  @override
  void didUpdateWidget(BackToTop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _placeAfterLayout();
  }

  void _placeAfterLayout() =>
      SchedulerBinding.instance.addPostFrameCallback((_) => _showWhereDeep());

  @override
  void dispose() {
    _fade.dispose();
    _list.dispose();
    super.dispose();
  }

  bool _onNotification(Notification notification) {
    final (metrics, scrollContext) = switch (notification) {
      ScrollUpdateNotification(depth: 0, :final metrics, :final context) => (
        metrics,
        context,
      ),
      ScrollMetricsNotification(depth: 0, :final metrics, :final context) => (
        metrics,
        context,
      ),
      _ => (null, null),
    };
    if (metrics == null ||
        scrollContext == null ||
        metrics.axis != Axis.vertical) {
      return false;
    }
    _position = Scrollable.maybeOf(scrollContext)?.position;
    // A list that changes its length moves while it is being laid out.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      _placeAfterLayout();
    } else {
      _showWhereDeep();
    }
    return false;
  }

  void _showWhereDeep() {
    final position = _position;
    if (!mounted || position == null || !position.hasContentDimensions) return;
    final deep = position.pixels > position.viewportDimension;
    final wanted = _running || deep;
    final shown = wanted && _hasRoom;
    if (shown == _shown) return;
    setState(() => _shown = shown);
    final covered = wanted && !shown;
    if (_still || covered) {
      _fade.value = shown ? 1 : 0;
    } else if (shown) {
      _fade.forward();
    } else {
      _fade.reverse();
    }
  }

  /// Whether all that takes the button's press stands under what is held over
  /// the list and lower on the screen than a toast reaches, which in a short
  /// window would cover it.
  bool get _hasRoom {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final top =
        box.size.height -
        widget.bottom -
        context.tokens.metrics.control -
        _BackToTopButton.hitRoom(context);
    return top >= (widget.heldExtent?.call() ?? 0) &&
        box.localToGlobal(Offset(0, top)).dy >= GlitchToast.lowestFoot(context);
  }

  Future<void> _goToTop() async {
    final position = _position;
    if (position == null) return;
    final origin = FocusManager.instance.primaryFocus;
    // Focus that stands outside the list is left there.
    final handsFocusOn =
        GlitchFocusVisibility.instance.visible ||
        MediaQuery.accessibleNavigationOf(context) ||
        (origin?.ancestors.contains(_list) ?? false);
    widget.onPressed?.call();
    final top = position.minScrollExtent;
    _running = handsFocusOn;
    if (_still) {
      position.jumpTo(top);
    } else {
      final longest = top + _longestRun * position.viewportDimension;
      if (position.pixels > longest) position.jumpTo(longest);
      await position.animateTo(
        top,
        duration: _run,
        curve: GlitchMotion.sharedCurve,
      );
    }
    if (!mounted) return;
    if (handsFocusOn && position.pixels <= top) {
      // The rows at the top are built by the frame that shows them.
      await SchedulerBinding.instance.endOfFrame;
      if (!mounted) return;
      if (!_focusMovedFrom(origin)) _focusFirstLine();
    }
    _running = false;
    _showWhereDeep();
  }

  /// Whether the person took the focus to another control. A row that held it
  /// and has left the list leaves it with no control.
  static bool _focusMovedFrom(FocusNode? origin) {
    final focused = FocusManager.instance.primaryFocus;
    return focused != origin && focused is! FocusScopeNode && focused != null;
  }

  /// The list's own first line, not the head of a page that scrolls with it.
  void _focusFirstLine() {
    final stops = [
      for (final node in _list.traversalDescendants)
        if (node.context case final context?
            when ServerListFocusOrder.lines.contains(
              FocusTraversalOrder.maybeOf(context),
            ))
          node,
    ];
    if (stops.isEmpty) return;
    ReadingOrderTraversalPolicy()
        .sortDescendants(stops, stops.first)
        .first
        .requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: FocusTraversalOrder(
            order: ServerListFocusOrder.rows,
            child: Focus(
              focusNode: _list,
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              child: NotificationListener<Notification>(
                onNotification: _onNotification,
                child: widget.child,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: FocusTraversalOrder(
            order: ServerListFocusOrder.backToTop,
            child: LayoutBuilder(builder: _placed),
          ),
        ),
      ],
    );
  }

  /// The button in its place, or nothing where the list is too short to hold
  /// the whole of it.
  Widget _placed(BuildContext context, BoxConstraints constraints) {
    final pressed =
        context.tokens.metrics.control + 2 * _BackToTopButton.hitRoom(context);
    final foot = widget.bottom - _BackToTopButton.hitRoom(context);
    if (foot + pressed > constraints.maxHeight) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: foot),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: _ScrollsListBelow(
          position: () => _position,
          child: AnimatedBuilder(
            animation: _fade,
            builder:
                (context, button) =>
                    _fade.isDismissed ? const SizedBox.shrink() : button!,
            // One going away is only seen.
            child: IgnorePointer(
              ignoring: !_shown,
              child: ExcludeFocus(
                excluding: !_shown,
                child: ExcludeSemantics(
                  excluding: !_shown,
                  child: FadeTransition(
                    opacity: _fade,
                    child: _BackToTopButton(
                      onPressed: () => unawaited(_goToTop()),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hands the wheel and a finger's drag over [child] to the list under it, which
/// a control standing over the list would keep from it.
class _ScrollsListBelow extends StatefulWidget {
  const _ScrollsListBelow({required this.position, required this.child});

  final ScrollPosition? Function() position;
  final Widget child;

  @override
  State<_ScrollsListBelow> createState() => _ScrollsListBelowState();
}

class _ScrollsListBelowState extends State<_ScrollsListBelow> {
  ScrollHoldController? _hold;
  Drag? _drag;

  @override
  void dispose() {
    _letGo();
    super.dispose();
  }

  void _letGo() {
    _hold?.cancel();
    _drag?.cancel();
  }

  void _onSignal(PointerSignalEvent event) {
    switch (event) {
      case PointerScrollEvent(:final scrollDelta):
        GestureBinding.instance.pointerSignalResolver.register(
          event,
          (_) => widget.position()?.pointerScroll(scrollDelta.dy),
        );
      case PointerScrollInertiaCancelEvent():
        widget.position()?.pointerScroll(0);
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerSignal: _onSignal,
    child: GestureDetector(
      supportedDevices: ScrollConfiguration.of(context).dragDevices,
      excludeFromSemantics: true,
      onVerticalDragDown:
          (_) => _hold = widget.position()?.hold(() => _hold = null),
      onVerticalDragStart:
          (details) =>
              _drag = widget.position()?.drag(details, () => _drag = null),
      onVerticalDragUpdate: (details) => _drag?.update(details),
      onVerticalDragEnd: (details) => _drag?.end(details),
      onVerticalDragCancel: _letGo,
      child: widget.child,
    ),
  );
}

/// The room at a list's end that lets its last row be read whole above the
/// button standing [bottom] over the foot, and never less than [least]. A list
/// that with [least] is too short to ever show the button keeps [least].
class BackToTopRoom extends StatelessWidget {
  const BackToTopRoom({required this.bottom, this.least = 0, super.key});

  final double bottom;
  final double least;

  /// The room after [listed] of a scroll [viewport] high.
  double extentAfter(
    double listed, {
    required double viewport,
    required GlitchMetrics metrics,
  }) =>
      listed + least > 2 * viewport
          ? math.max(least, bottom + metrics.control + metrics.spacingXs)
          : least;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return SliverLayoutBuilder(
      builder:
          (context, constraints) => SliverToBoxAdapter(
            child: SizedBox(
              height: extentAfter(
                constraints.precedingScrollExtent,
                viewport: constraints.viewportMainAxisExtent,
                metrics: metrics,
              ),
            ),
          ),
    );
  }
}

/// The circle, in the bottom bar's look: it stands over the page as the bar
/// does. On a touch shell it is pressed over more than it draws.
class _BackToTopButton extends StatelessWidget {
  const _BackToTopButton({required this.onPressed});

  static const _glyph = 16.0;

  final VoidCallback onPressed;

  /// What the press takes beyond the circle, on each side.
  static double hitRoom(BuildContext context) {
    final metrics = context.tokens.metrics;
    return math.max(0, (metrics.iconButtonHit - metrics.control) / 2);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final label = context.t.accessibility.backToTop;

    return Padding(
      // A parent drops the touches outside its own box.
      padding: EdgeInsets.all(hitRoom(context)),
      child: GlitchHitArea(
        minimum: metrics.iconButtonHit,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: GlitchSurface(
            calm: colors.bg,
            hovered: colors.surface2,
            pressed: colors.surface3,
            semanticLabel: label,
            onTap: onPressed,
            focus: GlitchSurfaceFocus.outside,
            decoration:
                (fill, state) => BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(metrics.control / 2),
                  border: Border.all(
                    color:
                        state == GlitchSurfaceState.calm
                            ? colors.border
                            : colors.divider,
                    width: metrics.scale,
                  ),
                  boxShadow: [tokens.effects.navigationPill],
                ),
            child: SizedBox.square(
              // The ring stands inside the circle.
              dimension: metrics.control - 2 * metrics.scale,
              child: Center(
                child: GlyphSlot(
                  icon: tokens.icons.backToTop,
                  size: _glyph,
                  color: colors.fg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
