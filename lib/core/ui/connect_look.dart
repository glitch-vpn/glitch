// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../data/live_session.dart' show ConnectionPhase;

/// Who holds the focus on the Connect control.
enum ConnectFocus {
  none,

  /// A keyboard's Tab, drawn only while the keyboard is in use.
  keyboard,

  /// A remote's D-pad, drawn whenever the node has focus, key or not (K32).
  remote,
}

/// What `ConnectButton` tells its look about the moment being drawn. Hover and
/// press are false while the phase is busy.
@immutable
class ConnectLookState {
  const ConnectLookState({
    required this.phase,
    required this.layout,
    this.hovered = false,
    this.pressed = false,
    this.focus = ConnectFocus.none,
    this.hasRemote = false,
    this.animate = true,
    this.seed,
  });

  final ConnectionPhase phase;

  /// The look's own layout, resolved for the slot and the stage's scale.
  final ConnectLookLayout layout;
  final bool hovered;
  final bool pressed;
  final ConnectFocus focus;

  /// Whether a remote's focus node is attached, held or not.
  final bool hasRemote;

  /// False holds every motion still, for a picture of the state.
  final bool animate;

  /// Pins the look's own randomness, for a picture that repeats.
  final int? seed;

  bool get focused => focus != ConnectFocus.none;
}

/// Where a look stands, in logical pixels, already scaled.
@immutable
class ConnectLookLayout {
  const ConnectLookLayout({
    required this.art,
    required this.verticalPadding,
    this.focusRingRadius,
  });

  /// The picture's box.
  final Size art;

  /// The room over and under the picture.
  final double verticalPadding;

  /// The radius of F1's focus ring round the picture; null where the look draws
  /// its own focus mark.
  final double? focusRingRadius;
}

/// What Connect on Home wears; draws, and behaviour is `ConnectButton`'s
/// (`docs/map/app-ui.md`, *Connect and its looks*).
abstract class ConnectLook {
  const ConnectLook();

  /// The layout in a slot [slotWidth] wide at the stage's [scale].
  ConnectLookLayout layout({required double slotWidth, required double scale});

  /// The shape of the control's hit and ink area; null is the padded box.
  ShapeBorder? get hitShape => null;

  /// The picture for [state], filling the layout's art box. A look that
  /// animates returns a stateful widget holding its controllers.
  Widget build(BuildContext context, ConnectLookState state);
}
