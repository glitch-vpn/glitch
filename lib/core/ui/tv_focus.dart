// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';

/// The four arrows of a remote's D-pad.
enum TvDirection { up, down, left, right }

/// The direction a key event moves the focus in, or null for any other key or
/// for a key release. A held arrow repeats, so a long shelf runs under it.
TvDirection? tvDirectionOf(KeyEvent event) {
  if (event is KeyUpEvent) return null;
  final key = event.logicalKey;
  if (key == LogicalKeyboardKey.arrowUp) return TvDirection.up;
  if (key == LogicalKeyboardKey.arrowDown) return TvDirection.down;
  if (key == LogicalKeyboardKey.arrowLeft) return TvDirection.left;
  if (key == LogicalKeyboardKey.arrowRight) return TvDirection.right;
  return null;
}

/// Whether the event is the remote's OK going down.
bool isTvSelect(KeyEvent event) {
  if (event is! KeyDownEvent) return false;
  final key = event.logicalKey;
  return key == LogicalKeyboardKey.select ||
      key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.numpadEnter ||
      key == LogicalKeyboardKey.gameButtonA;
}

/// K32's ring: the F1 ring at the stage's `--focus-width`, always outside the
/// element, two clear of it, and as thick as the television widens it to.
class TvFocusRing extends StatelessWidget {
  const TvFocusRing({required this.radius, super.key});

  /// The distance between the element and the ring, F1's 2.
  static const clear = 2.0;

  /// The element's own corner radius, unscaled.
  final double radius;

  /// How far the ring's outer edge stands from the element.
  static double reach(BuildContext context) {
    final metrics = context.tokens.metrics;
    return clear * metrics.scale + metrics.focusWidth;
  }

  /// Draws [child] with the ring round it while [visible].
  static Widget around({
    required Widget child,
    required bool visible,
    required double radius,
  }) => Builder(
    builder: (context) {
      final reach = TvFocusRing.reach(context);

      return Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (visible)
            Positioned(
              left: -reach,
              top: -reach,
              right: -reach,
              bottom: -reach,
              child: IgnorePointer(child: TvFocusRing(radius: radius)),
            ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(
          radius * metrics.scale + reach(context),
        ),
        border: Border.all(
          color: tokens.colors.accentBlueFg,
          width: metrics.focusWidth,
        ),
      ),
    );
  }
}

/// A focus node with the ring of K32 round [child] while [ringed]. A D-pad has
/// no pointer, so the ring shows whenever the element holds the focus, not
/// only after a key.
///
/// The element lifts its own fill one step; this widget draws only the ring.
/// [ringed] comes from the caller, which knows which of its elements holds the
/// focus: a row whose buttons hold it is lifted but only the button rings.
class TvFocusFrame extends StatelessWidget {
  const TvFocusFrame({
    required this.node,
    required this.child,
    this.ringed = false,
    this.radius = 0,
    this.onKeyEvent,
    this.canRequestFocus = true,
    super.key,
  });

  final FocusNode node;
  final Widget child;

  /// Draws the ring round [child].
  final bool ringed;

  /// The element's own corner radius, unscaled.
  final double radius;

  final FocusOnKeyEventCallback? onKeyEvent;
  final bool canRequestFocus;

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: node,
    onKeyEvent: onKeyEvent,
    canRequestFocus: canRequestFocus,
    child: TvFocusRing.around(visible: ringed, radius: radius, child: child),
  );
}

/// Room for the ring of what stands at the edge of a scrolling block: the child
/// is laid out in a box [room] larger on every side and shifted back by it, so
/// a scroll view that pads its content by the same [room] keeps the content
/// where the design puts it while a ring 2 clear and 3 thick is never cut by
/// the viewport (K32's `FOCUS_ROOM`).
class TvFocusRoom extends StatelessWidget {
  const TvFocusRoom({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    final reach = TvLayout.focusRoom * scale;

    return LayoutBuilder(
      builder:
          (context, constraints) => OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: constraints.maxWidth + 2 * reach,
            maxWidth: constraints.maxWidth + 2 * reach,
            minHeight: constraints.maxHeight + 2 * reach,
            maxHeight: constraints.maxHeight + 2 * reach,
            child: Transform.translate(
              offset: Offset(-reach, -reach),
              child: child,
            ),
          ),
    );
  }
}
