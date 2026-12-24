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
import 'tv_more_below.dart';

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

/// The D-pad stops under [region], in the order they are drawn.
///
/// A stop is attached where it mounted, which is not where it stands. The
/// walk follows each stop's place on screen, so a row between two others is
/// the stop between them.
List<FocusNode> focusStopsInDrawOrder(FocusNode region) {
  final attached = region.traversalDescendants.toList();
  final order = <FocusNode, int>{
    for (var index = 0; index < attached.length; index++)
      attached[index]: index,
  };
  attached.sort((a, b) {
    final byTop = _leadingEdge(a).dy.compareTo(_leadingEdge(b).dy);
    if (byTop != 0) return byTop;
    final byLeft = _leadingEdge(a).dx.compareTo(_leadingEdge(b).dx);
    if (byLeft != 0) return byLeft;
    return order[a]!.compareTo(order[b]!);
  });
  return attached;
}

/// Two controls that stand side by side in a column the D-pad walks up and
/// down: ← and → go between them, and ↑ and ↓ pass the two as one stop, landing
/// on the second, which is the main answer of a pair.
class TvSideways extends StatelessWidget {
  const TvSideways({required this.child, super.key});

  final Widget child;

  static TvSideways? _around(FocusNode node) =>
      node.context?.findAncestorWidgetOfExactType<TvSideways>();

  /// Whether [a] and [b] are one pair's, and it stands on one line.
  static bool holdsBoth(FocusNode a, FocusNode b) {
    final pair = _around(a);
    return pair != null &&
        identical(pair, _around(b)) &&
        _leadingEdge(a).dy == _leadingEdge(b).dy;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (node, event) {
      final step = switch (tvDirectionOf(event)) {
        TvDirection.left => -1,
        TvDirection.right => 1,
        TvDirection.up || TvDirection.down || null => 0,
      };
      if (step == 0) return KeyEventResult.ignored;
      // Within the pair: past its ends lie places sideways never reaches, the
      // band's among them.
      final stops = focusStopsInDrawOrder(node);
      final next = stops.indexOf(FocusManager.instance.primaryFocus!) + step;
      if (next >= 0 && next < stops.length) stops[next].requestFocus();
      return KeyEventResult.handled;
    },
    child: child,
  );
}

/// The nearest ancestor that owns a D-pad walk: it takes no focus itself and
/// is skipped, and the stops under it are what ↑ and ↓ move between.
FocusNode? focusWalkRegion(FocusNode node) {
  for (final ancestor in node.ancestors) {
    if (ancestor.skipTraversal && !ancestor.canRequestFocus) return ancestor;
  }
  return null;
}

Offset _leadingEdge(FocusNode node) {
  final object = node.context?.findRenderObject();
  if (object is! RenderBox || !object.attached || !object.hasSize) {
    return const Offset(double.infinity, double.infinity);
  }
  return object.localToGlobal(Offset.zero);
}

/// The remote's Menu key. Android's `KEYCODE_MENU` (82) reaches Flutter as
/// `contextMenu`, by `kAndroidToLogicalKey`.
const tvMenuKey = LogicalKeyboardKey.contextMenu;

/// Reads OK as a short press or a long one, as Android's views read the D-pad
/// centre: an element chooses on the release, since a long OK cannot be told
/// from it going down; where it has a long action, that fires once OK has been
/// held for the long-press timeout and the release that ends it chooses
/// nothing. The Menu key is a long OK at once. An element with no long action
/// chooses on the release however long OK was held.
///
/// One instance serves every element of a page: it holds the press in flight,
/// so the page [cancel]s it when the focus moves, and the release that follows
/// chooses nothing.
class TvLongPress {
  Timer? _timer;
  LogicalKeyboardKey? _held;
  bool _fired = false;

  /// What [event] did, as the element's key handler answers it; other keys are
  /// ignored. A release with no press in flight is taken and does nothing, so
  /// a focus that arrived with OK already down never chooses. [onLong] is null
  /// for an element with no long action, which ignores the Menu key.
  KeyEventResult handle(
    KeyEvent event, {
    required VoidCallback onShort,
    VoidCallback? onLong,
  }) {
    final key = event.logicalKey;
    if (key == tvMenuKey) {
      if (onLong == null) return KeyEventResult.ignored;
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
        if (onLong != null) {
          _timer = Timer(kLongPressTimeout, () {
            _timer = null;
            _fired = true;
            onLong();
          });
        }
      case KeyUpEvent() when _held == key:
        final wasLong = _fired;
        cancel();
        if (!wasLong) onShort();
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

/// ↑ and ↓ scroll [scroll], the block the D-pad holds, by half its height; ↑
/// at its top is not taken, so it goes on to the way back. Any other key is
/// ignored.
KeyEventResult tvScrollOnArrows(
  BuildContext context,
  ScrollController scroll,
  KeyEvent event,
) {
  final direction = tvDirectionOf(event);
  if (direction != TvDirection.up && direction != TvDirection.down) {
    return KeyEventResult.ignored;
  }
  if (!scroll.hasClients) return KeyEventResult.ignored;
  final position = scroll.position;
  final up = direction == TvDirection.up;
  if (up && position.pixels <= position.minScrollExtent) {
    return KeyEventResult.ignored;
  }
  final step = position.viewportDimension / 2;
  final target = (position.pixels + (up ? -step : step)).clamp(
    position.minScrollExtent,
    position.maxScrollExtent,
  );
  if (MediaQuery.disableAnimationsOf(context)) {
    scroll.jumpTo(target);
  } else {
    scroll.animateTo(
      target,
      duration: TvLayout.focusScroll,
      curve: TvLayout.focusScrollCurve,
    );
  }
  return KeyEventResult.handled;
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

  /// Takes the focus when the route that holds it is built, or once that
  /// route is back on top where something else covered it: Flutter's own
  /// autofocus would take the D-pad from the screen over it.
  final bool autofocus;

  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  Widget build(BuildContext context) {
    final handler = onKeyEvent;

    return Focus(
      focusNode: node,
      autofocus: autofocus && (ModalRoute.isCurrentOf(context) ?? true),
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
/// where the design puts it while the ring of a tile grown to
/// [TvLayout.tileFocusScale] is never cut by the viewport (K32's `FOCUS_ROOM`).
///
/// [TvFocusRoom.fading] also ends that box in K33's `MoreBelow`, which is where
/// a list in a focus room has its fade: the pages put it at the bottom of this
/// padded box, where the content is clipped, and a fade outside it leaves a
/// band of content showing under it. A card that clips its own content carries
/// the fade inside the card instead (the licence text's `TvMoreBelow` over the
/// card's ground), and Home's one fade stands over the whole page.
///
/// A row reached in a list under the fade keeps `fade + focusRoom` clear of the
/// box's foot: a scroll view that fills this box ends at the foot, so its rows
/// get `clearBelow` of both, while one padded inside the box by the room already
/// ends a room above the foot and gets the fade alone.
class TvFocusRoom extends StatelessWidget {
  const TvFocusRoom({required this.child, super.key})
    : fades = false,
      scroll = null;

  /// [child] with a fade over its foot while [scroll] has more below; a null
  /// [scroll] keeps the fade always there.
  const TvFocusRoom.fading({required this.child, this.scroll, super.key})
    : fades = true;

  final Widget child;
  final bool fades;
  final ScrollController? scroll;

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
              child:
                  fades
                      ? Stack(
                        fit: StackFit.expand,
                        children: [child, TvMoreBelow(scroll: scroll)],
                      )
                      : child,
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
