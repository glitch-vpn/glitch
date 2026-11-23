// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import 'keyboard_focus.dart';

/// The four arrows of a remote's D-pad.
enum TvDirection { up, down, left, right }

/// The arrow keys and the direction each moves the focus in.
final tvDirectionKeys = <LogicalKeyboardKey, TvDirection>{
  LogicalKeyboardKey.arrowUp: TvDirection.up,
  LogicalKeyboardKey.arrowDown: TvDirection.down,
  LogicalKeyboardKey.arrowLeft: TvDirection.left,
  LogicalKeyboardKey.arrowRight: TvDirection.right,
};

/// The direction a key event moves the focus in, or null for any other key or
/// for a key release. A held arrow repeats, so a long shelf runs under it.
TvDirection? tvDirectionOf(KeyEvent event) {
  if (event is KeyUpEvent) return null;
  return tvDirectionKeys[event.logicalKey];
}

/// The keys a remote's OK sends.
const tvSelectKeys = [
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.gameButtonA,
];

/// Whether the event is the remote's OK going down.
bool isTvSelect(KeyEvent event) =>
    event is KeyDownEvent && tvSelectKeys.contains(event.logicalKey);

/// The remote's Menu key. Android's `KEYCODE_MENU` (82) reaches Flutter as
/// `contextMenu`, by `kAndroidToLogicalKey`.
const tvMenuKey = LogicalKeyboardKey.contextMenu;

/// Reads OK as a short press or a long one, for an element that opens its
/// options on a long OK and chooses on a short one. A short OK acts on the
/// release, since a long one cannot be told from it going down; a long OK fires
/// once OK has been held for the long-press timeout, and the release that ends
/// it does nothing. The Menu key is a long OK at once.
///
/// One instance serves every element of a page: it holds the press in flight.
class TvLongPress {
  Timer? _timer;
  LogicalKeyboardKey? _held;
  bool _fired = false;

  /// What [event] did, as the element's key handler answers it; other keys are
  /// ignored. A release that did not begin on this element's press is taken
  /// and does nothing, so a focus that arrived with OK already down never
  /// chooses.
  KeyEventResult handle(
    KeyEvent event, {
    required VoidCallback onShort,
    required VoidCallback onLong,
  }) {
    final key = event.logicalKey;
    if (key == tvMenuKey) {
      if (event is KeyDownEvent) {
        cancel();
        onLong();
      }
      return KeyEventResult.handled;
    }
    if (!tvSelectKeys.contains(key)) return KeyEventResult.ignored;

    switch (event) {
      case KeyDownEvent():
        cancel();
        _held = key;
        _timer = Timer(kLongPressTimeout, () {
          _timer = null;
          _fired = true;
          onLong();
        });
      case KeyUpEvent() when _held == key:
        final long = _fired;
        cancel();
        if (!long) onShort();
      case KeyUpEvent() || KeyRepeatEvent():
        break;
    }
    return KeyEventResult.handled;
  }

  /// Forgets the press in flight.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    _held = null;
    _fired = false;
  }
}

/// Hands the keys that reach [child] to [onKeyEvent] and takes no focus of its
/// own: the D-pad's order lives in a `TvFocusHub`, and the keys of the button
/// under this widget are the hub's to route. Without a handler it is not there.
class TvKeyRelay extends StatelessWidget {
  const TvKeyRelay({required this.onKeyEvent, required this.child, super.key});

  final KeyEventResult Function(KeyEvent event)? onKeyEvent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final handler = onKeyEvent;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: handler == null ? null : (_, event) => handler(event),
      child: child,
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
    this.autofocus = false,
    this.onKeyEvent,
    super.key,
  });

  final FocusNode node;
  final Widget child;

  /// Draws the ring round [child].
  final bool ringed;

  /// The element's own corner radius, scaled.
  final double radius;

  /// Takes the focus when the route that holds it is built.
  final bool autofocus;

  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  Widget build(BuildContext context) {
    final handler = onKeyEvent;

    return Focus(
      focusNode: node,
      autofocus: autofocus,
      onKeyEvent: handler == null ? null : (_, event) => handler(event),
      child: GlitchFocusRing.above(
        visible: ringed,
        radius: radius,
        child: child,
      ),
    );
  }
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

/// ← and → step through [count] choices of a control that the row it is in
/// draws, [current] being the one in force: [onStep] gets the next index. → at
/// the last choice is taken and does nothing; ← at the first is not taken, so it
/// goes on to leave the row for the sections. Any other key is ignored.
KeyEventResult tvStepThrough(
  KeyEvent event, {
  required int current,
  required int count,
  required ValueChanged<int> onStep,
}) {
  final step = switch (tvDirectionOf(event)) {
    TvDirection.left => -1,
    TvDirection.right => 1,
    _ => 0,
  };
  if (step == 0) return KeyEventResult.ignored;
  final next = current + step;
  if (next < 0) return KeyEventResult.ignored;
  if (next < count) onStep(next);
  return KeyEventResult.handled;
}
