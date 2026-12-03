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
/// press are false while the phase is disconnecting.
@immutable
class ConnectLookState {
  const ConnectLookState({
    required this.phase,
    required this.layout,
    this.reconnecting = false,
    this.hovered = false,
    this.pressed = false,
    this.focus = ConnectFocus.none,
    this.hasRemote = false,
    this.animate = true,
    this.still = false,
    this.seed,
  });

  final ConnectionPhase phase;

  /// The session is connected and its link is lost (K9, *Reconnecting*): the
  /// look draws [drawnPhase], and a press still disconnects.
  final bool reconnecting;

  /// The phase the look draws: connecting while [reconnecting], else [phase].
  ConnectionPhase get drawnPhase =>
      reconnecting ? ConnectionPhase.connecting : phase;

  /// The look's own layout, resolved for the slot and the stage's scale.
  final ConnectLookLayout layout;
  final bool hovered;
  final bool pressed;
  final ConnectFocus focus;

  /// Whether `ConnectButton.remoteFocus` is attached, held or not.
  final bool hasRemote;

  /// `ConnectButton.animate`.
  final bool animate;

  /// `ConnectButton.still`: Reduce motion's variant, in which the look draws
  /// every state standing still and holds no ticker at rest (K40).
  final bool still;

  /// `ConnectButton.seed`.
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

  final Size art;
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
