// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_settings_group.dart';
import 'keyboard_focus.dart' show GlitchFocusRing;
import 'tv_focus.dart';

/// Scrolls the element the D-pad has just reached into view, by the least that
/// shows it with its ring: a ring is cut at the edge of a viewport, and a remote
/// has no pointer to scroll for it.
void ensureTvFocusVisible(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox ||
      !box.hasSize ||
      Scrollable.maybeOf(context) == null) {
    return;
  }
  final reach = GlitchFocusRing.reach(context.tokens.metrics);
  box.showOnScreen(
    rect: (Offset.zero & box.size).inflate(reach),
    duration:
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : TvLayout.focusScroll,
    curve: TvLayout.focusScrollCurve,
  );
}

/// The block of K35's rows, F19's `surface` fill and radius with no clip, so
/// the ring of the row under the D-pad stands over the block's edge instead of
/// being cut by it. Rows are divided by a `border` line inset by their own
/// padding.
class TvSettingsGroup extends StatelessWidget {
  const TvSettingsGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: tvBlockDecoration(context),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in children.indexed)
          TvDividedRow(divided: index > 0, child: row),
      ],
    ),
  );
}

/// The block's fill and corners.
BoxDecoration tvBlockDecoration(BuildContext context) {
  final tokens = context.tokens;

  return BoxDecoration(
    color: tokens.colors.surface,
    borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
  );
}

/// [TvSettingsGroup] for a list long enough that only the rows in view should be
/// built: the same fill and lines behind a lazy list.
class TvSettingsGroupSliver extends StatelessWidget {
  const TvSettingsGroupSliver({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => DecoratedSliver(
    decoration: tvBlockDecoration(context),
    sliver: SliverList.builder(
      itemCount: itemCount,
      itemBuilder:
          (context, index) => TvDividedRow(
            divided: index > 0,
            child: itemBuilder(context, index),
          ),
    ),
  );
}

/// A row with the `border` line over its top edge when it is not the block's
/// first, drawn over the row so it adds no height.
class TvDividedRow extends StatelessWidget {
  const TvDividedRow({required this.divided, required this.child, super.key});

  final bool divided;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (divided)
          Positioned(
            left: tokens.metrics.spacingSm,
            right: 0,
            top: 0,
            height: tokens.metrics.scale,
            child: ColoredBox(color: tokens.colors.border),
          ),
      ],
    );
  }
}

/// An element the D-pad can stand on (K35): F1's ring round it, drawn outside
/// and over whatever edge is there, and [builder] told whether it holds the
/// focus so it can lift its own fill. OK runs [onSelect]; any other key goes to
/// [onKeyEvent] first, so an element whose control takes ← and → keeps them.
///
/// It is one focus node: what [builder] draws is for the eye, and the remote
/// never stands on a control inside it.
class TvFocusBox extends StatefulWidget {
  const TvFocusBox({
    required this.radius,
    required this.builder,
    this.label,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.onSelect,
    this.onKeyEvent,
    super.key,
  });

  /// The element's own corner radius, scaled.
  final double radius;
  final Widget Function(BuildContext context, bool focused) builder;

  /// What a screen reader says.
  final String? label;
  final bool enabled;
  final bool autofocus;

  /// The node the page keeps to move the D-pad here; the element makes its own
  /// without one.
  final FocusNode? focusNode;

  final VoidCallback? onSelect;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  State<TvFocusBox> createState() => _TvFocusBoxState();
}

class _TvFocusBoxState extends State<TvFocusBox> {
  FocusNode? _own;

  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: widget.label));

  @override
  void initState() {
    super.initState();
    _node
      ..addListener(_onFocusChange)
      ..canRequestFocus = widget.enabled;
  }

  @override
  void didUpdateWidget(TvFocusBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _own)?.removeListener(_onFocusChange);
      _node.addListener(_onFocusChange);
    }
    // A disabled element is no stop: the D-pad walks past it.
    _node.canRequestFocus = widget.enabled;
  }

  @override
  void dispose() {
    _node.removeListener(_onFocusChange);
    _own?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!mounted) return;
    setState(() {});
    if (_node.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _node.hasFocus) ensureTvFocusVisible(context);
      });
    }
  }

  KeyEventResult _onKeyEvent(KeyEvent event) {
    if (!widget.enabled) return KeyEventResult.ignored;
    final handled = widget.onKeyEvent?.call(event) ?? KeyEventResult.ignored;
    if (handled == KeyEventResult.handled) return handled;
    if (isTvSelect(event) && widget.onSelect != null) {
      widget.onSelect!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final focused = _node.hasFocus && widget.enabled;

    return Semantics(
      container: true,
      button: widget.onSelect != null,
      focusable: widget.enabled,
      focused: focused,
      enabled: widget.enabled,
      label: widget.label,
      onTap: widget.onSelect,
      child: ExcludeSemantics(
        child: TvFocusFrame(
          node: _node,
          ringed: focused,
          radius: widget.radius,
          autofocus: widget.autofocus,
          onKeyEvent: _onKeyEvent,
          child: ExcludeFocus(child: widget.builder(context, focused)),
        ),
      ),
    );
  }
}

/// A row of [TvSettingsGroup] the D-pad can stand on: the hover fill, rounded to
/// the block's radius, and the ring outside it over the block's edge.
class TvSettingsRow extends StatelessWidget {
  const TvSettingsRow({
    required this.label,
    this.icon,
    this.value,
    this.description,
    this.control,
    this.trail,
    this.address = false,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.semanticLabel,
    this.onSelect,
    this.onKeyEvent,
    super.key,
  });

  final String label;

  /// What a screen reader says where the row draws no label of its own.
  final String? semanticLabel;
  final IconData? icon;
  final String? value;
  final String? description;
  final Widget? control;
  final GlitchRowTrail? trail;
  final bool address;
  final bool enabled;
  final bool autofocus;
  final FocusNode? focusNode;
  final VoidCallback? onSelect;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = tokens.metrics.roundCard;

    return TvFocusBox(
      label: semanticLabel ?? label,
      radius: radius,
      enabled: enabled,
      autofocus: autofocus,
      focusNode: focusNode,
      onSelect: onSelect,
      onKeyEvent: onKeyEvent,
      builder:
          (context, focused) => ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: GlitchSettingsRow(
              icon: icon,
              label: label,
              value: value,
              description: description,
              address: address,
              control: control,
              trail: trail,
              enabled: enabled,
              fill: focused ? tokens.colors.surface2 : tokens.colors.surface,
            ),
          ),
    );
  }
}
