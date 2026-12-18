// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'app_icons.dart';
import 'glitch_interaction.dart';
import 'glitch_focus_group.dart';
import 'glitch_surface.dart';
import 'glitch_toggle.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';
import 'measure_line_width.dart';

/// The trailing glyph of a [GlitchSettingsRow]; no chevron points left.
enum GlitchRowTrail {
  /// › opens a screen of its own.
  link,

  /// ⌄ a row that expands in place.
  collapsed,

  /// ⌃ the same row, expanded.
  expanded,

  /// ↗ opens the browser.
  external,
}

/// F19's block: the rows of one settings section in one `surface` block, a
/// fill and no ring (one cue per container). Rows are divided by a `border`
/// line inset by the rows' own padding, not by a gap.
///
/// [GlitchSettingsGroup.unclipped] clips nothing, so the ring of a row under a
/// remote's D-pad stands over the block's edge, and the dividers do not step
/// aside for it: the rows own their focus and fill.
class GlitchSettingsGroup extends StatelessWidget {
  const GlitchSettingsGroup({required this.children, this.ring, super.key})
    : unclipped = false,
      fill = null;

  const GlitchSettingsGroup.unclipped({
    required this.children,
    this.fill,
    super.key,
  }) : ring = null,
       unclipped = true;

  final List<Widget> children;

  /// What the block stands on, `surface` when null; only an unclipped block
  /// takes another.
  final Color? fill;

  final bool unclipped;

  /// A ring only where the block carries a tone, such as a warning's; none
  /// when null.
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundCard);

    if (unclipped) {
      return DecoratedBox(
        decoration: _unclippedBlock(tokens, radius, fill),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, row) in children.indexed)
              _DividedRow(divided: index > 0, stepsAside: false, child: row),
          ],
        ),
      );
    }

    return GlitchFocusGroup(
      child: _BlockFill(
        borderRadius: radius,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border:
                ring == null ? null : Border.all(color: ring!, width: scale),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, row) in children.indexed)
                _DividedRow(divided: index > 0, child: row),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _unclippedBlock(
  GlitchTokens tokens,
  BorderRadius radius, [
  Color? fill,
]) => BoxDecoration(color: fill ?? tokens.colors.surface, borderRadius: radius);

/// F19's block fill: `surface` under a transparent Material, clipped to
/// [borderRadius].
class _BlockFill extends StatelessWidget {
  const _BlockFill({required this.borderRadius, required this.child});

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(color: context.tokens.colors.surface, child: child),
    ),
  );
}

/// One row of a block, with the `border` line over its top edge when it is not
/// the block's first.
class _DividedRow extends StatelessWidget {
  const _DividedRow({
    required this.divided,
    required this.child,
    this.stepsAside = true,
  });

  final bool divided;
  final Widget child;

  final bool stepsAside;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    Widget stacked(bool ringed) => Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (divided && !ringed)
          Positioned(
            left: tokens.metrics.spacingSm,
            right: 0,
            top: 0,
            height: tokens.metrics.scale,
            child: ColoredBox(color: tokens.colors.border),
          ),
      ],
    );

    if (!stepsAside) return stacked(false);

    // The divider lies over the row's top edge, where the row's own ring is
    // drawn: it gives way while the ring shows.
    return GlitchKeyboardFocus(
      includeSemantics: false,
      builder: (context, ringed) => stacked(ringed),
    );
  }
}

/// F19's block as a sliver, for a list long enough that only the rows in view
/// should be built: the same fill, radius and dividers as
/// [GlitchSettingsGroup], the radius cut on the first row's top and the last's
/// bottom. The [GlitchSettingsGroupSliver.unclipped] one is
/// [GlitchSettingsGroup.unclipped]'s: one decorated block with no cut at all.
class GlitchSettingsGroupSliver extends StatelessWidget {
  const GlitchSettingsGroupSliver({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
  }) : unclipped = false;

  const GlitchSettingsGroupSliver.unclipped({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
  }) : unclipped = true;

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool unclipped;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final round = Radius.circular(tokens.metrics.roundCard);

    if (unclipped) {
      return DecoratedSliver(
        decoration: _unclippedBlock(tokens, BorderRadius.all(round), null),
        sliver: SliverList.builder(
          itemCount: itemCount,
          itemBuilder:
              (context, index) => _DividedRow(
                divided: index > 0,
                stepsAside: false,
                child: itemBuilder(context, index),
              ),
        ),
      );
    }

    return GlitchFocusGroup(
      child: SliverList.builder(
        itemCount: itemCount,
        itemBuilder:
            (context, index) => _BlockFill(
              borderRadius: BorderRadius.vertical(
                top: index == 0 ? round : Radius.zero,
                bottom: index == itemCount - 1 ? round : Radius.zero,
              ),
              child: _DividedRow(
                divided: index > 0,
                child: itemBuilder(context, index),
              ),
            ),
      ),
    );
  }
}

/// A row of [GlitchSettingsGroup]: an icon, the label over its description,
/// then at the right a [control] or the [trail] glyph. The label, the [value]
/// and the description wrap and are never cut; the chosen [value] is the
/// second line under the label, not a column at the right.
/// The control moves below the texts if it leaves too little width for a word
/// of the label.
///
/// [child] is a large control — theme swatches, the scale, Mimic's tiles — and
/// makes the row a tall one of the same block, never a card of its own.
///
/// A row that navigates or acts takes [onTap] and answers hover and press; a
/// toggle row toggles on the whole row, so it takes one too. A row with no
/// [onTap] has no hover.
///
/// A row stands at least `--control` + 8 tall, 48 on the phone and 40 on the
/// desktop, and `--control` + 16 with a second line; it grows by a line for each
/// line its text wraps to, the padding above and below staying as it is.
class GlitchSettingsRow extends StatelessWidget {
  const GlitchSettingsRow({
    required this.label,
    this.icon,
    this.description,
    this.descriptionColor,
    this.value,
    this.detail,
    this.address = false,
    this.control,
    this.excludeLabelSemantics = false,
    this.trail,
    this.onTap,
    this.focusNode,
    this.danger = false,
    this.enabled = true,
    this.child,
    this.childBleeds = false,
    this.fill,
    this.spotlight,
    super.key,
  }) : assert(
         value == null || detail == null,
         'a row has a value string or a line of its own, not both',
       );

  static const iconSize = 16.0;
  static const trailSize = 12.0;
  static const tallLabelHeight = 24.0;

  /// The title's 20, 4 and the second line's 16.
  static const twoLineHeight = 40.0;

  final String label;
  final IconData? icon;
  final String? description;

  /// A note's own colour, such as `danger`; `muted-fg` otherwise.
  final Color? descriptionColor;
  final String? value;

  /// A second line of its own making, where [value]'s one string cannot say it:
  /// a device's address and MAC side by side. Stands where [value] does.
  final Widget? detail;

  /// The [value] is an address: `code-s`, wrapping at its tokens' reach and
  /// never cut.
  final bool address;
  final Widget? control;

  /// The control already exposes the row's title as its name.
  final bool excludeLabelSemantics;
  final GlitchRowTrail? trail;
  final VoidCallback? onTap;

  /// The node a caller moves onto this row, so a key reaches [onTap].
  final FocusNode? focusNode;

  /// Paints the icon and the label `danger`: the block's last row, which opens
  /// a dialog.
  final bool danger;
  final bool enabled;
  final Widget? child;

  /// The [child] spans the block's whole width instead of standing inside the
  /// row's padding, for a child whose own rows carry that padding.
  final bool childBleeds;

  /// The row's own fill, for a row of a block that draws the fill itself and
  /// lets a ring out: the block's `surface` at rest, one step up under the
  /// television's D-pad. The pointer's rungs stay put.
  final Color? fill;

  /// A fill over the calm rung and under the text, painted at once. The
  /// pointer's rungs stay the surface's own, so a press or a hover shows them
  /// and a found row (F19) can fade this without the surface fading it again.
  final Color? spotlight;

  /// Half of what a described row has over its two lines, so the row's own
  /// height is the padding plus the text: 8 on the phone and 4 on the desktop.
  static double _verticalPadding(GlitchMetrics metrics) =>
      (metrics.listRowTall - twoLineHeight * metrics.scale) / 2;

  IconData _trailGlyph(AppIcons icons) => switch (trail!) {
    GlitchRowTrail.link => icons.expand,
    GlitchRowTrail.collapsed => icons.chevronDown,
    GlitchRowTrail.expanded => icons.chevronUp,
    GlitchRowTrail.external => icons.externalLink,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final inset = tokens.metrics.spacingSm;
    final tone = danger ? colors.dangerFg : colors.fg;
    final tall = child != null;

    final titleStyle = tokens.typography.rowTitle.copyWith(color: tone);
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          excluding: excludeLabelSemantics,
          child: Text(label, style: titleStyle),
        ),
        if (value case final text?) ...[
          SizedBox(height: tokens.metrics.spacing2xs),
          Text(
            text,
            style: (address ? tokens.typography.codeS : tokens.typography.bodyS)
                .copyWith(color: colors.mutedFg),
          ),
        ],
        if (detail case final line?) ...[
          SizedBox(height: tokens.metrics.spacing2xs),
          line,
        ],
        if (description case final note?) ...[
          SizedBox(height: tokens.metrics.spacing2xs),
          Text(
            note,
            style: tokens.typography.bodyS.copyWith(
              color: descriptionColor ?? colors.mutedFg,
            ),
          ),
        ],
      ],
    );
    final leading =
        icon == null
            ? const SizedBox.shrink()
            : Padding(
              padding: EdgeInsetsDirectional.only(end: inset),
              child: GlyphSlot(icon: icon!, size: iconSize, color: tone),
            );
    final trailing =
        trail == null
            ? const SizedBox.shrink()
            : Padding(
              padding: EdgeInsetsDirectional.only(start: inset),
              child: GlyphSlot(
                icon: _trailGlyph(tokens.icons),
                size: trailSize,
                color: colors.mutedFg,
              ),
            );
    final control = this.control;
    final line =
        control == null
            ? Row(children: [leading, Expanded(child: texts), trailing])
            : _SettingsControlLine(
              minimumTitleWidth: measureUnbrokenWidth(
                context,
                label,
                titleStyle,
              ),
              gap: inset,
              textDirection: Directionality.of(context),
              children: [
                leading,
                texts,
                enabled && onTap != null
                    ? _ControlUnderRowRing(child: control)
                    : control,
                trailing,
              ],
            );

    final content =
        tall
            ? Padding(
              padding: EdgeInsets.symmetric(vertical: inset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: inset),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: tallLabelHeight * scale,
                      ),
                      child: line,
                    ),
                  ),
                  SizedBox(height: inset),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: childBleeds ? 0 : inset,
                    ),
                    child: child!,
                  ),
                ],
              ),
            )
            : ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    description == null && value == null && detail == null
                        ? tokens.metrics.listRow
                        : tokens.metrics.listRowTall,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: inset,
                  vertical: _verticalPadding(tokens.metrics),
                ),
                child: Align(alignment: Alignment.centerLeft, child: line),
              ),
            );

    final spotlight = this.spotlight;
    final switched = switch (this.control) {
      GlitchRowToggle(:final value) => value,
      GlitchToggle(:final value) => value,
      _ => null,
    };
    final row = Opacity(
      opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
      child: GlitchSurface(
        calm: fill ?? colors.surface,
        hovered: fill,
        pressed: fill,
        onTap: enabled ? onTap : null,
        focusNode: enabled ? focusNode : null,
        decoration: (fill, _) => BoxDecoration(color: fill),
        child:
            spotlight == null
                ? content
                : Builder(
                  builder: (context) {
                    final interaction = GlitchInteraction.of(context);
                    final cover = !interaction.hovered && !interaction.pressed;
                    return Stack(
                      children: [
                        if (cover)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ColoredBox(color: spotlight),
                            ),
                          ),
                        content,
                      ],
                    );
                  },
                ),
      ),
    );
    if (switched == null) return row;
    return Semantics(
      toggled: switched,
      enabled: enabled && onTap != null,
      label: label,
      hint: description,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: row,
    );
  }
}

/// A settings row's line with a control: the glyph, the texts, the control and
/// the trail, in that order. The control is measured here, since its width is
/// its own, and takes a line under the texts where it would leave the title
/// less than [minimumTitleWidth].
class _SettingsControlLine extends MultiChildRenderObjectWidget {
  const _SettingsControlLine({
    required this.minimumTitleWidth,
    required this.gap,
    required this.textDirection,
    required super.children,
  });

  final double minimumTitleWidth;
  final double gap;
  final TextDirection textDirection;

  @override
  _RenderSettingsControlLine createRenderObject(BuildContext context) =>
      _RenderSettingsControlLine(minimumTitleWidth, gap, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSettingsControlLine renderObject,
  ) => renderObject.configure(minimumTitleWidth, gap, textDirection);
}

class _SettingsLineParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSettingsControlLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SettingsLineParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SettingsLineParentData> {
  _RenderSettingsControlLine(
    this._minimumTitleWidth,
    this._gap,
    this._textDirection,
  );

  double _minimumTitleWidth;
  double _gap;
  TextDirection _textDirection;

  void configure(
    double minimumTitleWidth,
    double gap,
    TextDirection direction,
  ) {
    if (_minimumTitleWidth == minimumTitleWidth &&
        _gap == gap &&
        _textDirection == direction) {
      return;
    }
    _minimumTitleWidth = minimumTitleWidth;
    _gap = gap;
    _textDirection = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SettingsLineParentData) {
      child.parentData = _SettingsLineParentData();
    }
  }

  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layout, {
    required bool place,
  }) {
    final leading = firstChild!;
    final texts = childAfter(leading)!;
    final control = childAfter(texts)!;
    final trailing = lastChild!;
    final width = constraints.maxWidth;
    final loose = constraints.loosen();
    final leadingSize = layout(leading, loose);
    final controlSize = layout(control, loose);
    final trailingSize = layout(trailing, loose);
    final headingWidth = width - leadingSize.width - trailingSize.width;
    final inlineWidth = headingWidth - _gap - controlSize.width;
    final below = inlineWidth < _minimumTitleWidth;
    final textsSize = layout(
      texts,
      loose.tighten(width: math.max(0, below ? headingWidth : inlineWidth)),
    );
    final headingHeight = math.max(
      textsSize.height,
      math.max(leadingSize.height, trailingSize.height),
    );
    final height = constraints.constrainHeight(
      below
          ? headingHeight + _gap + controlSize.height
          : math.max(headingHeight, controlSize.height),
    );
    if (place) {
      void position(RenderBox child, double start, double top) {
        final left =
            _textDirection == TextDirection.ltr
                ? start
                : width - start - child.size.width;
        (child.parentData! as _SettingsLineParentData).offset = Offset(
          left,
          top,
        );
      }

      final lineHeight = below ? headingHeight : height;
      position(leading, 0, (lineHeight - leadingSize.height) / 2);
      position(texts, leadingSize.width, (lineHeight - textsSize.height) / 2);
      position(
        trailing,
        width - trailingSize.width,
        (lineHeight - trailingSize.height) / 2,
      );
      position(
        control,
        width - controlSize.width - (below ? 0 : trailingSize.width),
        below ? headingHeight + _gap : (height - controlSize.height) / 2,
      );
    }
    return Size(width, height);
  }

  @override
  void performLayout() =>
      size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, place: false);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The row draws the keyboard's ring whenever it can be tapped, with or
/// without a focus node of its own. The control keeps the row's hover and
/// press and stays unfocused, so it does not draw a second ring.
class _ControlUnderRowRing extends StatelessWidget {
  const _ControlUnderRowRing({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final interaction = GlitchInteraction.of(context);
    return GlitchInteractionScope(
      interaction: GlitchInteraction(
        hovered: interaction.hovered,
        pressed: interaction.pressed,
      ),
      child: child,
    );
  }
}

/// F19's value row: a fact read off a thing, such as an address or a link. The
/// icon-button [actions] stand at the right end of the label line, over the
/// value, which takes the row's whole width: that line is as tall as an icon-btn
/// with the label centred on it, and the row's top padding is `spacing-xs`. A
/// [control] row holds a control across its width in place of a fact,
/// `spacing-xs` under the label.
class GlitchSettingsValueRow extends StatelessWidget {
  const GlitchSettingsValueRow({
    required this.label,
    required this.child,
    this.actions = const [],
    this.control = false,
    this.excludeLabelSemantics = false,
    super.key,
  });

  final String label;
  final Widget child;
  final List<Widget> actions;
  final bool control;

  /// The control already exposes the row's title as its name.
  final bool excludeLabelSemantics;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    final hasActions = actions.isNotEmpty;
    final labelText = ExcludeSemantics(
      excluding: excludeLabelSemantics,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tokens.typography.labelS.copyWith(color: tokens.colors.mutedFg),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        metrics.spacingSm,
        hasActions ? metrics.spacingXs : metrics.spacingSm,
        metrics.spacingSm,
        metrics.spacingSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: control ? metrics.spacingXs : metrics.spacing2xs,
        children: [
          if (hasActions)
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: metrics.iconButton),
              child: Row(
                spacing: metrics.spacingXs,
                children: [Expanded(child: labelText), ...actions],
              ),
            )
          else
            labelText,
          child,
        ],
      ),
    );
  }
}
