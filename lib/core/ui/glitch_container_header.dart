// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glyph_slot.dart';

/// Where Tab starts in a sheet and a drawer: the first field of the body, else
/// its main button, then the footer, and the header's buttons last.
abstract final class GlitchContainerFocusOrder {
  static const body = NumericFocusOrder(0);
  static const footer = NumericFocusOrder(1);
  static const header = NumericFocusOrder(2);
}

/// The row a sheet and a drawer share: a back arrow or an icon, the title in
/// up to two lines, and the close button. The title never truncates; the
/// copy is written to the container's budget.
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

  static const titleLines = 2;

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
            Expanded(
              child: Text(
                title,
                maxLines: titleLines,
                overflow: TextOverflow.clip,
                style: tokens.typography.title.copyWith(color: colors.fg),
              ),
            ),
            if (actions case final actions?) ...[
              SizedBox(width: tokens.metrics.spacingXs),
              actions,
            ],
            if (showClose) ...[
              SizedBox(width: tokens.metrics.spacingXs),
              GlitchButton.icon(
                icon: tokens.icons.close,
                semanticLabel: context.t.accessibility.close,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Puts focus inside a container once it is up: on the first thing the content
/// offers in its traversal order, which is a field before a button, and on a
/// node of its own where there is nothing to focus, so Esc still reaches the
/// route. Content that asks for focus itself, with `autofocus`, keeps it.
class GlitchInitialFocus extends StatefulWidget {
  const GlitchInitialFocus({
    required this.child,
    this.focusesField = true,
    super.key,
  });

  final Widget child;

  /// See `GlitchPanelContent.focusesField`; focus rests on the node of the
  /// container's own, which keeps Esc reaching the route.
  final bool focusesField;

  @override
  State<GlitchInitialFocus> createState() => _GlitchInitialFocusState();
}

class _GlitchInitialFocusState extends State<GlitchInitialFocus> {
  final _fallback = FocusNode(skipTraversal: true);
  bool _refocusScheduled = false;

  @override
  void initState() {
    super.initState();
    // Content that asks for focus does so in the first frame's post-frame
    // pass, so this looks one frame later.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _focus())
        ..scheduleFrame();
    });
    FocusManager.instance.addListener(_refocusWhenAbandoned);
  }

  /// Content that swaps itself out takes its focused widget with it, and focus
  /// falls to the route's scope, above the node that hears Esc. Focus rests
  /// on this container's own node once the frame has settled, if this
  /// container's scope holds focus with nothing inside it focused.
  void _refocusWhenAbandoned() {
    if (_refocusScheduled || !mounted) return;
    _refocusScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _refocusScheduled = false;
        if (!mounted) return;
        final scope = FocusScope.of(context);
        if (scope.hasFocus && scope.focusedChild == null) {
          _fallback.requestFocus();
        }
      })
      ..scheduleFrame();
  }

  void _focus() {
    if (!mounted) return;
    final scope = FocusScope.of(context);
    if (scope.focusedChild != null) return;

    if (!widget.focusesField) {
      _fallback.requestFocus();
      return;
    }

    final first = FocusTraversalGroup.of(context).findFirstFocus(scope);
    (first == null || first == scope ? _fallback : first).requestFocus();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_refocusWhenAbandoned);
    _fallback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _fallback, child: widget.child);
}
