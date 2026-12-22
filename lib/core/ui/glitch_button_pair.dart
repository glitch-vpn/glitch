// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/glitch_tokens.dart';
import 'placed_slots.dart';

enum GlitchButtonPairSlot { leading, trailing }

/// Two block buttons side by side in equal halves, `spacing-sm` apart. Where
/// the label of either does not fit its half on one line they stand one above
/// the other, `spacing-xs` apart, with [trailing] on top (F1, «A label that
/// does not fit»).
class GlitchButtonPair extends StatelessWidget {
  const GlitchButtonPair({
    required this.leading,
    required this.trailing,
    super.key,
  });

  final Widget leading;

  /// The main answer of the two.
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return _PairLayout(
      leading: leading,
      trailing: trailing,
      besideGap: metrics.spacingSm,
      stackedGap: metrics.spacingXs,
    );
  }
}

class _PairLayout
    extends
        SlottedMultiChildRenderObjectWidget<GlitchButtonPairSlot, RenderBox> {
  const _PairLayout({
    required this.leading,
    required this.trailing,
    required this.besideGap,
    required this.stackedGap,
  });

  final Widget leading;
  final Widget trailing;
  final double besideGap;
  final double stackedGap;

  @override
  Iterable<GlitchButtonPairSlot> get slots => GlitchButtonPairSlot.values;

  @override
  Widget? childForSlot(GlitchButtonPairSlot slot) => switch (slot) {
    GlitchButtonPairSlot.leading => leading,
    GlitchButtonPairSlot.trailing => trailing,
  };

  @override
  _PairElement createElement() => _PairElement(this);

  @override
  _RenderPair createRenderObject(BuildContext context) =>
      _RenderPair(besideGap, stackedGap);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPair renderObject,
  ) => renderObject.setGaps(beside: besideGap, stacked: stackedGap);
}

/// Visits the buttons in their order on screen, which is the order a remote's
/// D-pad walks a `TvScreen` in.
class _PairElement
    extends SlottedRenderObjectElement<GlitchButtonPairSlot, RenderBox> {
  _PairElement(_PairLayout super.widget);

  @override
  void visitChildren(ElementVisitor visitor) {
    final buttons = <Element>[];
    super.visitChildren(buttons.add);
    final stacked = (renderObject as _RenderPair).stacked;
    (stacked ? buttons.reversed : buttons).forEach(visitor);
  }
}

class _RenderPair extends RenderBox
    with
        SlottedContainerRenderObjectMixin<GlitchButtonPairSlot, RenderBox>,
        PlacedSlots<GlitchButtonPairSlot> {
  _RenderPair(this._besideGap, this._stackedGap);

  double _besideGap;
  double _stackedGap;

  bool get stacked => _stacked;
  bool _stacked = false;

  void setGaps({required double beside, required double stacked}) {
    if (beside == _besideGap && stacked == _stackedGap) return;
    _besideGap = beside;
    _stackedGap = stacked;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final leading = childForSlot(GlitchButtonPairSlot.leading)!;
    final trailing = childForSlot(GlitchButtonPairSlot.trailing)!;
    final width = constraints.maxWidth;
    final half = (width - _besideGap) / 2;
    _stacked = [
      leading,
      trailing,
    ].any((button) => button.getMaxIntrinsicWidth(double.infinity) > half);

    final slotConstraints = BoxConstraints.tightFor(
      width: stacked ? width : half,
    );
    leading.layout(slotConstraints, parentUsesSize: true);
    trailing.layout(slotConstraints, parentUsesSize: true);

    if (stacked) {
      final under = trailing.size.height + _stackedGap;
      place(trailing, Offset.zero);
      place(leading, Offset(0, under));
      size = constraints.constrain(Size(width, under + leading.size.height));
      return;
    }
    final height = math.max(leading.size.height, trailing.size.height);
    place(leading, Offset(0, (height - leading.size.height) / 2));
    place(
      trailing,
      Offset(half + _besideGap, (height - trailing.size.height) / 2),
    );
    size = constraints.constrain(Size(width, height));
  }
}
