// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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

/// K32's focus: the F1 ring at the stage's `--focus-width`, always outside the
/// element, two clear of it. A D-pad has no pointer, so the ring shows whenever
/// the element holds focus, not only after a key.
///
/// The element lifts its own fill one step; this widget draws only the ring.
/// [focused] comes from the caller, which knows which of its elements holds
/// the focus: a row whose buttons hold it is lifted but only the button rings.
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

  /// The distance between the element and the ring, F1's 2.
  static const clear = 2.0;

  final FocusNode node;
  final Widget child;

  /// Draws the ring round [child].
  final bool ringed;

  /// The element's own corner radius, unscaled.
  final double radius;

  final FocusOnKeyEventCallback? onKeyEvent;
  final bool canRequestFocus;

  /// How far the ring's outer edge stands from the element.
  static double reach(BuildContext context) {
    final metrics = context.tokens.metrics;
    return clear * metrics.scale + metrics.focusWidth;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final reach = TvFocusFrame.reach(context);

    return Focus(
      focusNode: node,
      onKeyEvent: onKeyEvent,
      canRequestFocus: canRequestFocus,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (ringed)
            Positioned(
              left: -reach,
              top: -reach,
              right: -reach,
              bottom: -reach,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      radius * metrics.scale + reach,
                    ),
                    border: Border.all(
                      color: tokens.colors.accentBlueFg,
                      width: metrics.focusWidth,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
