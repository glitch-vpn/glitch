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
  }) : _leadingHugs = false;

  /// [leading] is as wide as its label and [trailing] takes the rest, so the
  /// eye lands on the main answer (K7, step 3.1).
  const GlitchButtonPair.hugging({
    required this.leading,
    required this.trailing,
    super.key,
  }) : _leadingHugs = true;

  final bool _leadingHugs;
  final Widget leading;

  /// The main answer of the two.
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return _PairLayout(
      leading: leading,
      trailing: trailing,
      leadingHugs: _leadingHugs,
      besideGap: metrics.spacingSm,
      stackedGap: _leadingHugs ? metrics.spacingSm : metrics.spacingXs,
    );
  }
}

class _PairLayout
    extends
        SlottedMultiChildRenderObjectWidget<GlitchButtonPairSlot, RenderBox> {
  const _PairLayout({
    required this.leading,
    required this.trailing,
    required this.leadingHugs,
    required this.besideGap,
    required this.stackedGap,
  });

  final Widget leading;
  final Widget trailing;
  final bool leadingHugs;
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
      _RenderPair(leadingHugs, besideGap, stackedGap);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPair renderObject,
  ) => renderObject.configure(
    leadingHugs: leadingHugs,
    besideGap: besideGap,
    stackedGap: stackedGap,
  );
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
  _RenderPair(this._leadingHugs, this._besideGap, this._stackedGap);

  bool _leadingHugs;
  double _besideGap;
  double _stackedGap;

  bool get stacked => _stacked;
  bool _stacked = false;

  void configure({
    required bool leadingHugs,
    required double besideGap,
    required double stackedGap,
  }) {
    if (leadingHugs == _leadingHugs &&
        besideGap == _besideGap &&
        stackedGap == _stackedGap) {
      return;
    }
    _leadingHugs = leadingHugs;
    _besideGap = besideGap;
    _stackedGap = stackedGap;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final leading = childForSlot(GlitchButtonPairSlot.leading)!;
    final trailing = childForSlot(GlitchButtonPairSlot.trailing)!;
    final width = constraints.maxWidth;
    final room = width - _besideGap;
    final leadingNeeds = leading.getMaxIntrinsicWidth(double.infinity);
    final leadingWidth = _leadingHugs ? leadingNeeds : room / 2;
    final trailingWidth = room - leadingWidth;
    _stacked =
        leadingNeeds > leadingWidth ||
        trailing.getMaxIntrinsicWidth(double.infinity) > trailingWidth;

    leading.layout(
      BoxConstraints.tightFor(width: stacked ? width : leadingWidth),
      parentUsesSize: true,
    );
    trailing.layout(
      BoxConstraints.tightFor(width: stacked ? width : trailingWidth),
      parentUsesSize: true,
    );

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
      Offset(leadingWidth + _besideGap, (height - trailing.size.height) / 2),
    );
    size = constraints.constrain(Size(width, height));
  }
}
