// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../app/shell/bottom_bar.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_motion.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_hit_area.dart';
import '../../../core/ui/glitch_surface.dart';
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
  static const countries = NumericFocusOrder(0.25);
  static const backToTop = NumericFocusOrder(0.5);
  static const rows = NumericFocusOrder(1);
}

/// K42's Back to top over the foot of [child], a list of servers: a round
/// button that shows once the list has scrolled by more than its own height
/// and takes it back to its start. The list ends in a [BackToTopRoom].
class BackToTop extends ConsumerStatefulWidget {
  const BackToTop({
    required this.child,
    required this.bottom,
    this.onPressed,
    super.key,
  });

  final Widget child;

  /// How far over the foot of [child] the button stands.
  final double bottom;

  /// Runs before the list goes.
  final VoidCallback? onPressed;

  /// Over the foot of a panel that nothing covers.
  static double overPanel(GlitchMetrics metrics) => metrics.spacingMd;

  /// Over the pill of the bottom bar, [gap] clear of it.
  static double overBottomBar(GlitchMetrics metrics, {required double gap}) =>
      GlitchBottomBar.clearance * metrics.scale - metrics.spacingXl + gap;

  @override
  ConsumerState<BackToTop> createState() => _BackToTopState();
}

class _BackToTopState extends ConsumerState<BackToTop> {
  static const _run = Duration(milliseconds: 300);

  /// The longest way the list is seen to run, in its own heights: from
  /// further away it starts there, so hundreds of rows do not rush past.
  static const _longestRun = 3;

  final _list = FocusNode(canRequestFocus: false, skipTraversal: true);
  ScrollPosition? _position;
  bool _deep = false;

  /// The button holds the keyboard's focus until the list is at its top.
  bool _running = false;

  bool get _still =>
      ref.read(reduceMotionProvider) || MediaQuery.disableAnimationsOf(context);

  @override
  void dispose() {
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
    final deep = metrics.pixels > metrics.viewportDimension;
    if (deep == _deep) return false;
    _deep = deep;
    // A list that changes its length moves while it is being laid out.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
    return false;
  }

  Future<void> _goToTop() async {
    final position = _position;
    if (position == null) return;
    final byKeyboard = GlitchFocusVisibility.instance.visible;
    widget.onPressed?.call();
    final top = position.minScrollExtent;
    if (byKeyboard) setState(() => _running = true);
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
    if (byKeyboard && position.pixels <= top) {
      // The rows at the top are built by the frame that shows them.
      await SchedulerBinding.instance.endOfFrame;
      if (!mounted) return;
      _focusFirstLine();
    }
    if (_running) setState(() => _running = false);
  }

  void _focusFirstLine() {
    final stops = [
      for (final node in _list.traversalDescendants)
        if (node.context?.findAncestorWidgetOfExactType<EditableText>() == null)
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
    ref.watch(reduceMotionProvider);
    final shown = _deep || _running;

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
        Positioned(
          left: 0,
          right: 0,
          bottom: widget.bottom - _BackToTopButton.hitRoom(context),
          child: Center(
            heightFactor: 1,
            child: FocusTraversalOrder(
              order: ServerListFocusOrder.backToTop,
              child: AnimatedSwitcher(
                duration: _still ? Duration.zero : GlitchMotion.stateDuration,
                child:
                    shown
                        ? _BackToTopButton(
                          onPressed: () => unawaited(_goToTop()),
                        )
                        : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The room at a list's end that lets its last row be read whole above the
/// button standing [bottom] over the foot, and never less than [least]. A list
/// too short to ever show the button keeps [least].
class BackToTopRoom extends StatelessWidget {
  const BackToTopRoom({required this.bottom, this.least = 0, super.key});

  final double bottom;
  final double least;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final room = math.max(least, bottom + metrics.control + metrics.spacingXs);

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final deep =
            constraints.precedingScrollExtent + room >
            2 * constraints.viewportMainAxisExtent;
        return SliverToBoxAdapter(child: SizedBox(height: deep ? room : least));
      },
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
