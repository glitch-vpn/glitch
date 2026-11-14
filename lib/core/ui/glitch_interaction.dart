// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// The cursor of every control a click acts on: the pointer, and the arrow once
/// the control is disabled. Material's own default is the arrow on desktop, so
/// each `InkWell` the app builds names this instead.
const WidgetStateMouseCursor glitchClickCursor =
    WidgetStateMouseCursor.clickable;

/// What the pointer and the keyboard are doing to the control above a widget.
///
/// A presentational control (the toggle, the checkbox) draws its own hover,
/// press and focus but carries no gesture; the row or tap target around it
/// owns the gesture and publishes this for it to read.
@immutable
class GlitchInteraction {
  const GlitchInteraction({
    this.hovered = false,
    this.pressed = false,
    this.focused = false,
  });

  static const calm = GlitchInteraction();

  /// The nearest surface or tap target's state, or [calm] outside one.
  static GlitchInteraction of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<GlitchInteractionScope>()
          ?.interaction ??
      calm;

  final bool hovered;
  final bool pressed;
  final bool focused;

  @override
  bool operator ==(Object other) =>
      other is GlitchInteraction &&
      other.hovered == hovered &&
      other.pressed == pressed &&
      other.focused == focused;

  @override
  int get hashCode => Object.hash(hovered, pressed, focused);
}

/// Publishes a [GlitchInteraction] to the controls drawn inside a surface or a
/// tap target.
class GlitchInteractionScope extends InheritedWidget {
  const GlitchInteractionScope({
    required this.interaction,
    required super.child,
    super.key,
  });

  final GlitchInteraction interaction;

  @override
  bool updateShouldNotify(GlitchInteractionScope oldWidget) =>
      interaction != oldWidget.interaction;
}
