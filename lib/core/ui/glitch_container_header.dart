// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glyph_slot.dart';
import 'measure_line_width.dart';
import 'own_route.dart';

/// Where Tab starts in a sheet and a drawer: the first field of the body, else
/// its main button, then the footer, and the header's buttons last.
abstract final class GlitchContainerFocusOrder {
  static const body = NumericFocusOrder(0);
  static const footer = NumericFocusOrder(1);
  static const header = NumericFocusOrder(2);
}

/// The body of a sheet or a drawer, first in its traversal order. A body
/// swapped in while the container stays up takes its initial focus only inside
/// this, never on the footer's actions, since a key still held on the footer's
/// button would then press the button that replaced it.
class GlitchContainerBody extends StatelessWidget {
  const GlitchContainerBody({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bodyNode =
        context.getInheritedWidgetOfExactType<_BodyFocusNode>()?.node;
    return FocusTraversalOrder(
      order: GlitchContainerFocusOrder.body,
      child:
          bodyNode == null
              ? child
              : Focus(
                focusNode: bodyNode,
                includeSemantics: false,
                child: child,
              ),
    );
  }
}

/// Names [focusNode] as the node a container's [GlitchInitialFocus] focuses
/// first, ahead of the first one in traversal order: a field that sits below a
/// link in the layout and is still where the person starts.
class GlitchInitialFocusTarget extends StatefulWidget {
  const GlitchInitialFocusTarget({
    required this.focusNode,
    required this.child,
    super.key,
  });

  final FocusNode focusNode;
  final Widget child;

  @override
  State<GlitchInitialFocusTarget> createState() =>
      _GlitchInitialFocusTargetState();
}

class _GlitchInitialFocusTargetState extends State<GlitchInitialFocusTarget> {
  _InitialFocusScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope?.unregister(widget.focusNode);
    // A form may stand outside any container, where there is nothing to name.
    _scope =
        context.getInheritedWidgetOfExactType<_InitialFocusScope>()
          ?..register(widget.focusNode);
  }

  @override
  void didUpdateWidget(GlitchInitialFocusTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode == widget.focusNode) return;
    _scope?.unregister(oldWidget.focusNode);
    _scope?.register(widget.focusNode);
  }

  @override
  void dispose() {
    _scope?.unregister(widget.focusNode);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _InitialFocusScope extends InheritedWidget {
  const _InitialFocusScope({
    required this.register,
    required this.unregister,
    required super.child,
  });

  final ValueChanged<FocusNode> register;
  final ValueChanged<FocusNode> unregister;

  @override
  bool updateShouldNotify(_InitialFocusScope oldWidget) => false;
}

class _BodyFocusNode extends InheritedWidget {
  const _BodyFocusNode({required this.node, required super.child});

  final FocusNode node;

  @override
  bool updateShouldNotify(_BodyFocusNode oldWidget) => node != oldWidget.node;
}

/// Tells the container's content that a link from outside has it held: its
/// focus cannot be placed until the hold ends, and is placed then.
class GlitchInputHeldScope extends InheritedWidget {
  const GlitchInputHeldScope({
    required this.held,
    required super.child,
    super.key,
  });

  final bool held;

  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlitchInputHeldScope>()?.held;

  @override
  bool updateShouldNotify(GlitchInputHeldScope oldWidget) =>
      held != oldWidget.held;
}

/// The title of a sheet, a drawer or a dialog, written to two lines at the
/// ordinary text size; a larger one takes the lines it needs.
class GlitchContainerTitle extends StatelessWidget {
  const GlitchContainerTitle(this.title, {super.key});

  static const _lines = 2;

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = tokens.typography.title.copyWith(color: tokens.colors.fg);
    return Text(
      title,
      maxLines: isTextEnlarged(context, style) ? null : _lines,
      overflow: TextOverflow.clip,
      style: style,
    );
  }
}

/// The row a sheet and a drawer share: a back arrow or an icon, the title in
/// up to two lines, and the close button. The title never truncates: the copy
/// is written to the container's budget, and at a large text size it takes the
/// lines it needs.
class GlitchContainerHeader extends StatelessWidget {
  const GlitchContainerHeader({
    required this.title,
    required this.minHeight,
    required this.showClose,
    this.icon,
    this.iconColor,
    this.onBack,
    this.actions,
    super.key,
  });

  final String title;

  final double minHeight;
  final bool showClose;

  /// A sheet's own glyph, coloured by meaning. A back arrow takes its place.
  final IconData? icon;
  final Color? iconColor;

  /// Present while the container shows content that replaced the first.
  final VoidCallback? onBack;

  /// The content's own icon buttons, between the title and the close button.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return FocusTraversalOrder(
      order: GlitchContainerFocusOrder.header,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: minHeight * tokens.metrics.scale,
        ),
        child: Row(
          children: [
            if (onBack != null) ...[
              GlitchButton.icon(
                icon: tokens.icons.back,
                semanticLabel: context.t.accessibility.back,
                onPressed: onBack,
              ),
              SizedBox(width: tokens.metrics.spacingXs),
            ] else if (icon != null) ...[
              GlyphSlot(
                icon: icon!,
                size: GlitchButton.iconSize,
                box: tokens.metrics.iconButton / tokens.metrics.scale,
                color: iconColor ?? colors.fg,
              ),
              SizedBox(width: tokens.metrics.spacingXs),
            ],
            Expanded(child: GlitchContainerTitle(title)),
            if (actions case final actions?) ...[
              SizedBox(width: tokens.metrics.spacingXs),
              actions,
            ],
            if (showClose) ...[
              SizedBox(width: tokens.metrics.spacingXs),
              GlitchButton.icon(
                icon: tokens.icons.close,
                semanticLabel: context.t.accessibility.close,
                onPressed: () => askOwnRouteToClose(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Puts focus inside a container once it is up: on the node the content names
/// with [GlitchInitialFocusTarget], else the first thing it offers in its
/// traversal order, which is a field before a button, and on a
/// node of its own where there is nothing to focus, so Esc still reaches the
/// route. Content that asks for focus itself, with `autofocus`, keeps it.
///
/// A body swapped in while the container stays up ([bodyKey] changes) is
/// focused the same way once the focus the old body held is free, which for a
/// body that fades out is when it has gone, and only on a node of the body
/// ([GlitchContainerBody]): where it offers none, the focus stays on this
/// container's own node. A container held by a link from outside
/// ([GlitchInputHeldScope]) cannot take focus, so it places it the same way
/// when the hold ends.
class GlitchInitialFocus extends StatefulWidget {
  const GlitchInitialFocus({
    required this.child,
    this.focusesField = true,
    this.bodyKey,
    super.key,
  });

  final Widget child;

  /// See `GlitchPanelContent.bodyKey`.
  final Object? bodyKey;

  /// See `GlitchPanelContent.focusesField`; focus rests on the node of the
  /// container's own, which keeps Esc reaching the route.
  final bool focusesField;

  @override
  State<GlitchInitialFocus> createState() => _GlitchInitialFocusState();
}

class _GlitchInitialFocusState extends State<GlitchInitialFocus> {
  final _fallback = FocusNode(skipTraversal: true);
  final _body = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
    debugLabel: 'container body',
  );
  bool _refocusScheduled = false;
  bool _wasHeld = false;

  /// The node this container last put the focus on, which a swap may move.
  FocusNode? _placed;

  FocusNode? _target;

  /// A body was swapped in and the focus may still be with the one it replaced.
  bool _swapAwaitsFocus = false;

  @override
  void initState() {
    super.initState();
    _afterContentSettles(_focus);
    FocusManager.instance.addListener(_refocusWhenAbandoned);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final held = GlitchInputHeldScope.maybeOf(context) ?? false;
    if (_wasHeld && !held) _afterContentSettles(_focusAfterHold);
    _wasHeld = held;
  }

  @override
  void didUpdateWidget(GlitchInitialFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bodyKey == oldWidget.bodyKey) return;
    _swapAwaitsFocus = true;
    _afterContentSettles(_focusSwappedBody);
  }

  /// Content that asks for focus does so in the first frame's post-frame
  /// pass, so [action] runs one frame later.
  void _afterContentSettles(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => action())
        ..scheduleFrame();
    });
  }

  /// Only a focus this container placed itself is moved at once; a focus the
  /// person put elsewhere stays until the old body lets go of it.
  void _focusSwappedBody() {
    if (!mounted) return;
    final held = FocusScope.of(context).focusedChild;
    if (held == null || held == _placed) _focusFirst(bodyOnly: true);
  }

  /// The hold has ended, and nothing took the focus while content could not.
  void _focusAfterHold() {
    if (!mounted) return;
    if (FocusScope.of(context).focusedChild != null) return;
    _focusFirst(bodyOnly: true);
  }

  /// Content that swaps itself out takes its focused widget with it, and focus
  /// falls to the route's scope, above the node that hears Esc. Once the frame
  /// has settled, if this container's scope holds focus with nothing inside it
  /// focused, focus goes to the swapped-in body's first node when a swap is
  /// waiting for it, and otherwise to this container's own node.
  void _refocusWhenAbandoned() {
    if (_refocusScheduled || !mounted) return;
    _refocusScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _refocusScheduled = false;
        if (!mounted) return;
        final scope = FocusScope.of(context);
        if (scope.hasFocus && scope.focusedChild == null) {
          if (_swapAwaitsFocus) {
            _swapAwaitsFocus = false;
            _focusFirst(bodyOnly: true);
          } else {
            _place(_fallback);
          }
        }
      })
      ..scheduleFrame();
  }

  void _focus() {
    if (!mounted) return;
    final scope = FocusScope.of(context);
    if (scope.focusedChild != null) return;
    _focusFirst();
  }

  /// With [bodyOnly], a first node outside the body falls back to this
  /// container's own.
  void _focusFirst({bool bodyOnly = false}) {
    final scope = FocusScope.of(context);
    if (!widget.focusesField) {
      _place(_fallback);
      return;
    }

    final target = _target;
    final first =
        target != null && target.canRequestFocus && target.context != null
            ? target
            : FocusTraversalGroup.of(
              context,
            ).findFirstFocus(scope, ignoreCurrentFocus: true);
    final inBody = !bodyOnly || _isInBody(first);
    _place(first == null || first == scope || !inBody ? _fallback : first);
  }

  /// A short sheet scrolls its header and its footer in the body, where they
  /// keep the order they have outside it.
  bool _isInBody(FocusNode? node) {
    if (node == null || !node.ancestors.contains(_body)) return false;
    return switch (FocusTraversalOrder.maybeOf(node.context!)) {
      GlitchContainerFocusOrder.header ||
      GlitchContainerFocusOrder.footer => false,
      _ => true,
    };
  }

  void _place(FocusNode node) {
    _placed = node..requestFocus();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_refocusWhenAbandoned);
    _fallback.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _InitialFocusScope(
    register: (node) => _target = node,
    unregister: (node) {
      if (_target == node) _target = null;
    },
    child: _BodyFocusNode(
      node: _body,
      child: Focus(focusNode: _fallback, child: widget.child),
    ),
  );
}
