// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/keyboard_focus.dart';

/// The corners of K2's content panel: rounded where two of the shell's parts
/// meet, the top left and, with a status bar under it ([footed]), the bottom
/// left.
BorderRadius contentPanelCorners(double radius, {required bool footed}) =>
    BorderRadius.only(
      topLeft: Radius.circular(radius),
      bottomLeft: footed ? Radius.circular(radius) : Radius.zero,
    );

/// K2: the desktop content as a `bg` panel on the shell's `surface`, its
/// [corners] round. Where a list of the panel goes on past one of the shell's
/// parts, it fades into `bg` there: under the header once it is scrolled, and
/// over the status bar ([footed]) while there is more below. The fade stands
/// aside while a keyboard's focus ring is under it.
class ContentPanel extends StatelessWidget {
  const ContentPanel({
    required this.corners,
    required this.footed,
    required this.child,
    super.key,
  });

  /// The fade's height, in design pixels.
  static const fadeHeight = 36.0;

  final BorderRadius corners;
  final bool footed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    // The panel takes the whole of its place, so its corners stand at the
    // chrome, while a page shorter than it keeps its own height, centred.
    return SizedBox.expand(
      child: ColoredBox(
        color: colors.surface,
        child: ClipRRect(
          borderRadius: corners,
          child: ColoredBox(
            color: colors.bg,
            child: _PanelArea(
              child: ScrollConfiguration(
                behavior: _FadingScrollBehavior(
                  base: ScrollConfiguration.of(context),
                  footed: footed,
                  color: colors.bg,
                  height: fadeHeight * tokens.metrics.scale,
                  ringReach: GlitchFocusRing.reach(tokens.metrics),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [Flexible(child: child)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [base], with the panel's edge fades over every vertical scroll view that is
/// not inside another one.
class _FadingScrollBehavior extends ScrollBehavior {
  const _FadingScrollBehavior({
    required this.base,
    required this.footed,
    required this.color,
    required this.height,
    required this.ringReach,
  });

  final ScrollBehavior base;
  final bool footed;
  final Color color;
  final double height;
  final double ringReach;

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final indicator = base.buildOverscrollIndicator(context, child, details);
    final controller = details.controller;
    if (controller == null ||
        axisDirectionToAxis(details.direction) != Axis.vertical ||
        Scrollable.maybeOf(context, axis: Axis.vertical) != null) {
      return indicator;
    }
    return _ScrollEdgeFade(
      controller: controller,
      scrollableContext: context,
      footed: footed,
      color: color,
      height: height,
      ringReach: ringReach,
      child: indicator,
    );
  }

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => base.buildScrollbar(context, child, details);

  @override
  TargetPlatform getPlatform(BuildContext context) => base.getPlatform(context);

  @override
  Set<PointerDeviceKind> get dragDevices => base.dragDevices;

  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      base.getMultitouchDragStrategy(context);

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers => base.pointerAxisModifiers;

  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      base.velocityTrackerBuilder(context);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      base.getScrollPhysics(context);

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => base.getKeyboardDismissBehavior(context);

  @override
  bool shouldNotify(_FadingScrollBehavior oldDelegate) =>
      footed != oldDelegate.footed ||
      color != oldDelegate.color ||
      height != oldDelegate.height ||
      ringReach != oldDelegate.ringReach ||
      base.runtimeType != oldDelegate.base.runtimeType ||
      base.shouldNotify(oldDelegate.base);
}

/// Marks the box a scroll view's edges are measured against.
class _PanelArea extends SingleChildRenderObjectWidget {
  const _PanelArea({required super.child});

  @override
  _RenderPanelArea createRenderObject(BuildContext context) =>
      _RenderPanelArea();
}

class _RenderPanelArea extends RenderProxyBox {}

class _ScrollEdgeFade extends SingleChildRenderObjectWidget {
  const _ScrollEdgeFade({
    required this.controller,
    required this.scrollableContext,
    required this.footed,
    required this.color,
    required this.height,
    required this.ringReach,
    required super.child,
  });

  final ScrollController controller;

  /// The scroll view's own context, which tells its position from the others a
  /// shared controller holds.
  final BuildContext scrollableContext;
  final bool footed;
  final Color color;
  final double height;
  final double ringReach;

  @override
  _RenderScrollEdgeFade createRenderObject(BuildContext context) =>
      _RenderScrollEdgeFade(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScrollEdgeFade renderObject,
  ) => renderObject.fade = this;
}

/// Paints the fades from the scroll position as it is at paint time, after the
/// layout: they are right in the first frame and in the frame of a scroll, and
/// a still page runs nothing.
class _RenderScrollEdgeFade extends RenderProxyBox {
  _RenderScrollEdgeFade(this._fade);

  _ScrollEdgeFade _fade;

  set fade(_ScrollEdgeFade value) {
    if (value.controller != _fade.controller && attached) {
      _fade.controller.removeListener(markNeedsPaint);
      value.controller.addListener(markNeedsPaint);
    }
    _fade = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _fade.controller.addListener(markNeedsPaint);
    FocusManager.instance.addListener(markNeedsPaint);
    GlitchFocusVisibility.instance.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _fade.controller.removeListener(markNeedsPaint);
    FocusManager.instance.removeListener(markNeedsPaint);
    GlitchFocusVisibility.instance.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);

    var ancestor = parent;
    while (ancestor != null && ancestor is! _RenderPanelArea) {
      ancestor = ancestor.parent;
    }
    final position =
        _fade.controller.positions
            .where(
              (each) => each.context.storageContext == _fade.scrollableContext,
            )
            .firstOrNull;
    if (ancestor is! _RenderPanelArea ||
        position == null ||
        !position.hasContentDimensions) {
      return;
    }

    final area = MatrixUtils.transformRect(
      getTransformTo(ancestor),
      Offset.zero & size,
    );
    final ring = _focusRing();
    // Half a pixel absorbs the rounding of a layout and a scroll that stop at
    // an edge.
    if (area.top <= 0.5 && position.extentBefore > 0.5) {
      _paintFade(context.canvas, offset, ring, atFoot: false);
    }
    if (_fade.footed &&
        area.bottom >= ancestor.size.height - 0.5 &&
        position.extentAfter > 0.5) {
      _paintFade(context.canvas, offset, ring, atFoot: true);
    }
  }

  /// Where the keyboard's focus ring stands in this scroll view, if it does.
  Rect? _focusRing() {
    final focus = FocusManager.instance.primaryFocus;
    if (!GlitchFocusVisibility.instance.visible ||
        focus == null ||
        focus is FocusScopeNode) {
      return null;
    }
    final target = focus.context?.findRenderObject();
    var ancestor = target?.parent;
    while (ancestor != null && ancestor != this) {
      ancestor = ancestor.parent;
    }
    if (ancestor == null) return null;

    return MatrixUtils.transformRect(
      target!.getTransformTo(this),
      target.paintBounds,
    ).inflate(_fade.ringReach);
  }

  void _paintFade(
    Canvas canvas,
    Offset offset,
    Rect? ring, {
    required bool atFoot,
  }) {
    final band =
        Offset(0, atFoot ? size.height - _fade.height : 0) &
        Size(size.width, _fade.height);
    if (ring != null && ring.overlaps(band)) return;

    final rect = band.shift(offset);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: atFoot ? Alignment.topCenter : Alignment.bottomCenter,
          end: atFoot ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [_fade.color.withValues(alpha: 0), _fade.color],
        ).createShader(rect),
    );
  }
}
