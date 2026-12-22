// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show KeyDownEvent;

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_checkbox.dart';
import 'glitch_settings_group.dart';
import 'glitch_toggle.dart' show switchValueOf;
import 'keyboard_focus.dart' show GlitchFocusRing;
import 'tv_focus.dart';
import 'tv_lazy_list.dart';

/// Scrolls the element the D-pad has just reached into view, by the least that
/// shows it with its ring: a ring is cut at the edge of a viewport, and a remote
/// has no pointer to scroll for it. [clearBelow] keeps that much of the viewport
/// under the element free as well, for a fade the list ends in.
void ensureTvFocusVisible(BuildContext context, {double clearBelow = 0}) {
  final box = context.findRenderObject();
  if (box is! RenderBox ||
      !box.hasSize ||
      Scrollable.maybeOf(context) == null) {
    return;
  }
  final reach = GlitchFocusRing.reach(context.tokens.metrics);
  box.showOnScreen(
    rect: Rect.fromLTRB(
      -reach,
      -reach,
      box.size.width + reach,
      box.size.height + reach + clearBelow,
    ),
    duration:
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : TvLayout.focusScroll,
    curve: TvLayout.focusScrollCurve,
  );
}

/// Scrolls [state]'s element into view once the frame that gave [node] focus
/// has been laid out, if [node] still has focus and the element is mounted. With
/// [revealWith], that element's box is the one shown.
void _revealOnceLaidOut(
  State state,
  FocusNode node, {
  double clearBelow = 0,
  GlobalKey? revealWith,
}) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!state.mounted || !node.hasFocus) return;
    final target = revealWith?.currentContext ?? state.context;
    ensureTvFocusVisible(target, clearBelow: clearBelow);
  });
}

/// Scrolls [child] into view, as [ensureTvFocusVisible] does, whenever the focus
/// arrives inside it: for a control of its own, such as a button, which is not
/// a `TvFocusBox` and so does not bring itself into view. It takes no focus.
///
/// [revealWith] names a larger element, such as the block the control stands
/// in, which comes into view with it: a control that sits low in its block
/// would otherwise leave the block's title and top edge under a pinned head.
class TvRevealOnFocus extends StatefulWidget {
  const TvRevealOnFocus({required this.child, this.revealWith, super.key});

  final Widget child;
  final GlobalKey? revealWith;

  @override
  State<TvRevealOnFocus> createState() => _TvRevealOnFocusState();
}

class _TvRevealOnFocusState extends State<TvRevealOnFocus> {
  final _focus = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
    debugLabel: 'tv reveal on focus',
  );

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _onFocusChange(bool hasFocus) {
    if (hasFocus) {
      _revealOnceLaidOut(this, _focus, revealWith: widget.revealWith);
    }
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
    onFocusChange: _onFocusChange,
    child: widget.child,
  );
}

/// An element the D-pad can stand on (K35): F1's ring round it, drawn outside
/// and over whatever edge is there, and [builder] told whether it holds the
/// focus so it can lift its own fill. OK runs [onSelect]; any other key goes to
/// [onKeyEvent] first, so an element whose control takes ← and → keeps them.
///
/// It is one focus node: what [builder] draws is for the eye, and the remote
/// does not stand on a control inside it.
class TvFocusBox extends StatefulWidget {
  const TvFocusBox({
    required this.radius,
    required this.builder,
    this.label,
    this.enabled = true,
    this.autofocus = false,
    this.selected = false,
    this.toggled,
    this.checked,
    this.clearBelow = 0,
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

  /// The element is the one a screen reader hears as chosen, such as the
  /// section shown.
  final bool selected;

  /// Set when the element is a switch: what is drawn inside it is not read.
  final bool? toggled;

  /// Set when the element is a checkbox.
  final bool? checked;

  /// How much of its scroll view the element keeps free under it once it is
  /// reached, such as the height of the fade a list ends in.
  final double clearBelow;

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
    // A node the caller made is named for the element that wears it.
    _node.debugLabel ??= widget.label;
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
    // A row that stops being a stop while the D-pad stands on it hands the
    // focus to the stop above, still inside the section's walk. The move is
    // applied after this build. Clearing canRequestFocus before that unfocuses
    // to the root and replaces the move.
    if (oldWidget.enabled && !widget.enabled && _node.hasPrimaryFocus) {
      _handFocusToStopAbove();
      final node = _node;
      scheduleMicrotask(() {
        if (!mounted || node != _node) return;
        node.canRequestFocus = widget.enabled;
      });
    } else {
      _node.canRequestFocus = widget.enabled;
    }
  }

  void _handFocusToStopAbove() {
    final region = focusWalkRegion(_node);
    if (region == null) return;
    final stops = focusStopsInDrawOrder(region);
    final index = stops.indexOf(_node);
    if (index > 0) stops[index - 1].requestFocus();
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
      _revealOnceLaidOut(this, _node, clearBelow: widget.clearBelow);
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
      button:
          widget.onSelect != null &&
          widget.toggled == null &&
          widget.checked == null,
      toggled: widget.toggled,
      checked: widget.checked,
      focusable: widget.enabled,
      selected: widget.selected,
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

/// A section's list (K35): the rows straight on the page, `spacing-2xs` apart,
/// with no block round them and no caption between them. A [TvSettingsRow] in it
/// has a fill only while the D-pad stands on it.
class TvList extends StatelessWidget {
  const TvList({required this.children, super.key});

  final List<Widget> children;

  /// Whether [context] stands in a [TvList]: its rows are the Settings list's,
  /// plain and answering → as OK (K35).
  static bool contains(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_TvListScope>() != null;

  @override
  Widget build(BuildContext context) => _TvListScope(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacing2xs,
      children: children,
    ),
  );
}

class _TvListScope extends InheritedWidget {
  const _TvListScope({required super.child});

  @override
  bool updateShouldNotify(_TvListScope oldWidget) => false;
}

/// A row of [GlitchSettingsGroup] the D-pad can stand on: the hover fill, rounded to
/// the block's radius, and the ring outside it over the block's edge. A row in a
/// [TvList] has no block under it, so it has no fill at rest.
class TvSettingsRow extends StatelessWidget {
  const TvSettingsRow({
    required this.label,
    this.icon,
    this.value,
    this.description,
    this.descriptionColor,
    this.detail,
    this.control,
    this.trail,
    this.address = false,
    this.enabled = true,
    this.focusable = true,
    this.autofocus = false,
    this.clearBelow = 0,
    this.focusNode,
    this.semanticLabel,
    this.onSelect,
    this.onKeyEvent,
    super.key,
  }) : walk = null,
       itemKey = null;

  /// A row of a lazy list that [walk] walks (`TvLazyRow`), told apart by
  /// [itemKey], the identity of what it shows.
  TvSettingsRow.lazy({
    required this.label,
    required TvLazyWalk this.walk,
    required Object this.itemKey,
    this.icon,
    this.value,
    this.trail,
    this.onSelect,
  }) : description = null,
       descriptionColor = null,
       detail = null,
       control = null,
       address = false,
       enabled = true,
       focusable = true,
       autofocus = false,
       clearBelow = 0,
       focusNode = null,
       semanticLabel = null,
       onKeyEvent = null,
       super(key: ValueKey(itemKey));

  final String label;

  /// The walk of the lazy list the row stands in, if it is one of its rows.
  final TvLazyWalk? walk;
  final Object? itemKey;

  /// What a screen reader says where the row draws no label of its own.
  final String? semanticLabel;
  final IconData? icon;
  final String? value;
  final String? description;
  final Color? descriptionColor;

  /// A second line of the row's own drawing, in place of [value].
  final Widget? detail;
  final Widget? control;
  final GlitchRowTrail? trail;
  final bool address;
  final bool enabled;

  /// A row that is only read, such as a permission already granted, is not a
  /// D-pad stop (TV159).
  final bool focusable;
  final bool autofocus;
  final double clearBelow;
  final FocusNode? focusNode;
  final VoidCallback? onSelect;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = tokens.metrics.roundCard;
    final inList = TvList.contains(context);
    final idleFill = inList ? Colors.transparent : tokens.colors.surface;
    Widget content(BuildContext context, bool focused) => ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: GlitchSettingsRow(
        icon: icon,
        label: label,
        value: value,
        description: description,
        descriptionColor: descriptionColor,
        detail: detail,
        address: address,
        control: control,
        trail: trail,
        enabled: enabled,
        fill: focused ? tokens.colors.surface2 : idleFill,
      ),
    );

    if (walk case final walk?) {
      return TvLazyRow(
        walk: walk,
        itemKey: itemKey!,
        label: semanticLabel ?? label,
        radius: radius,
        clearBelow: TvLayout.lazyClearBelow * tokens.metrics.scale,
        onSelect: onSelect,
        onKeyEvent: inList ? _rightOpens : null,
        builder: content,
      );
    }
    return TvFocusBox(
      label: semanticLabel ?? label,
      radius: radius,
      enabled: enabled && focusable,
      autofocus: autofocus,
      clearBelow: clearBelow,
      focusNode: focusNode,
      toggled: switchValueOf(control),
      checked: switch (control) {
        GlitchCheckbox(:final value) => value,
        _ => null,
      },
      onSelect: onSelect,
      onKeyEvent: (event) {
        final handled = onKeyEvent?.call(event) ?? KeyEventResult.ignored;
        if (handled == KeyEventResult.handled) return handled;
        return inList ? _rightOpens(event) : KeyEventResult.ignored;
      },
      builder: content,
    );
  }

  /// → on a row of the Settings list with › acts as OK, as it does in Google
  /// TV's settings (K35).
  KeyEventResult _rightOpens(KeyEvent event) {
    final open = onSelect;
    if (trail != GlitchRowTrail.link ||
        open == null ||
        tvDirectionOf(event) != TvDirection.right) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) open();
    return KeyEventResult.handled;
  }
}
