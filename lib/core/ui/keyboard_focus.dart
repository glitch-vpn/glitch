// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_tokens.dart';

/// Tells its builder whether a descendant holds the keyboard's focus, which is
/// when the F1 ring is drawn: a finger shows no ring.
///
/// The widget requests no focus of its own; the control inside it stays the
/// one in the traversal order.
class GlitchKeyboardFocus extends StatefulWidget {
  const GlitchKeyboardFocus({required this.builder, super.key});

  final Widget Function(BuildContext context, bool focused) builder;

  @override
  State<GlitchKeyboardFocus> createState() => _GlitchKeyboardFocusState();
}

class _GlitchKeyboardFocusState extends State<GlitchKeyboardFocus> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode _) => setState(() {});

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: widget.builder(
      context,
      _focused &&
          FocusManager.instance.highlightMode == FocusHighlightMode.traditional,
    ),
  );
}

/// F1's focus ring: [width] of `accent-blue` standing [offset] off a control.
///
/// A control the ring may overflow wraps itself in [around]. One whose
/// neighbours would paint over the overflow draws a ring of its own, sized to
/// the control plus [reach], where nothing covers it. A control clipped by its
/// block draws [innerRing] inside its own edge instead (F19's offset of −2).
class GlitchFocusRing extends StatelessWidget {
  const GlitchFocusRing({required this.radius, super.key});

  static const width = 2.0;
  static const offset = 2.0;

  /// How far the ring's outer edge stands from the control.
  static double reach(double scale) => (offset + width) * scale;

  /// Draws [child] with the ring around it while [visible].
  static Widget around({
    required Widget child,
    required bool visible,
    required double radius,
    required double scale,
  }) {
    final overflow = reach(scale);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (visible)
          Positioned(
            left: -overflow,
            top: -overflow,
            right: -overflow,
            bottom: -overflow,
            child: IgnorePointer(child: GlitchFocusRing(radius: radius)),
          ),
      ],
    );
  }

  /// The ring inside a control's own edge.
  static Border innerRing(GlitchColors colors, double scale) =>
      Border.all(color: colors.accentBlue, width: width * scale);

  /// The control's own corner radius; a square control has none.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(
          radius == 0 ? 0 : radius + reach(scale),
        ),
        border: Border.all(
          color: tokens.colors.accentBlue,
          width: width * scale,
        ),
      ),
    );
  }
}
