// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';

/// Whether the last input was the keyboard's, which is the only time a focus
/// ring is drawn: `:focus-visible`.
///
/// A navigation or activation key turns it on; the next pointer or touch down
/// turns it off. Flutter's own `FocusManager.highlightMode` keeps `traditional`
/// after a mouse click, so it cannot tell a click from a Tab.
class GlitchFocusVisibility extends ChangeNotifier {
  GlitchFocusVisibility._();

  static final instance = GlitchFocusVisibility._();

  /// The keys Flutter's default shortcuts move focus or activate a control
  /// with.
  static final _navigationKeys = {
    LogicalKeyboardKey.tab,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.gameButtonA,
  };

  bool _visible = false;

  bool get visible => _visible;

  /// A remote has no pointer to turn the ring off, so the television's focus
  /// is drawn from the start, before its first key.
  void showAlways() => _set(true);

  bool onKey(KeyEvent event) {
    if (event is! KeyUpEvent && _navigationKeys.contains(event.logicalKey)) {
      _set(true);
    }
    return false;
  }

  void onPointer(PointerEvent event) {
    if (event is PointerDownEvent) _set(false);
  }

  void _set(bool value) {
    if (_visible == value) return;
    _visible = value;
    notifyListeners();
  }

  @visibleForTesting
  void reset() => _set(false);
}

/// Tells its builder whether a descendant holds focus while the keyboard was
/// the last input, which is when the F1 ring is drawn: a click or a finger
/// shows no ring, and neither does focus that moved by itself after one.
///
/// The widget requests no focus of its own; the control inside it stays the
/// one in the traversal order.
///
/// A control that holds other controls, a row with a menu button in it, sets
/// [ownFocusOnly]: its ring then follows its own focus node alone, and the
/// button inside draws a ring of its own while the row draws none.
class GlitchKeyboardFocus extends StatefulWidget {
  const GlitchKeyboardFocus({
    required this.builder,
    this.ownFocusOnly = false,
    this.includeSemantics = true,
    super.key,
  });

  final Widget Function(BuildContext context, bool focused) builder;

  final bool ownFocusOnly;

  /// False where the widget only reads focus around a control that already has
  /// its own semantics, so no focusable node of its own is added over them.
  final bool includeSemantics;

  @override
  State<GlitchKeyboardFocus> createState() => _GlitchKeyboardFocusState();
}

class _GlitchKeyboardFocusState extends State<GlitchKeyboardFocus> {
  final _node = FocusNode(canRequestFocus: false, skipTraversal: true);
  bool _focused = false;

  // Each reader listens through callbacks of its own, so that a handler the
  // binding drops, as a test binding does between tests, never leaves another
  // reader without one.
  bool _onKey(KeyEvent event) => GlitchFocusVisibility.instance.onKey(event);

  void _onPointer(PointerEvent event) =>
      GlitchFocusVisibility.instance.onPointer(event);

  // Moving into a control nested inside changes the primary focus without
  // changing this node's own focus, so [ownFocusOnly] reads it here.
  void _onPrimaryFocusChange() {
    final holdsPrimaryFocus = _node.children.any(
      (child) => child.hasPrimaryFocus,
    );
    if (holdsPrimaryFocus != _focused) {
      setState(() => _focused = holdsPrimaryFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    if (widget.ownFocusOnly) {
      FocusManager.instance.addListener(_onPrimaryFocusChange);
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    FocusManager.instance.removeListener(_onPrimaryFocusChange);
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: GlitchFocusVisibility.instance,
    builder:
        (context, _) => Focus(
          focusNode: _node,
          includeSemantics: widget.includeSemantics,
          onFocusChange:
              widget.ownFocusOnly
                  ? null
                  : (focused) => setState(() => _focused = focused),
          child: widget.builder(
            context,
            _focused && GlitchFocusVisibility.instance.visible,
          ),
        ),
  );
}

/// Scrolls [target] into the viewport whichever side of it the target is on.
///
/// Traversal's own policy only scrolls one way: a stop that is already built
/// just past the far edge keeps the focus and stays off screen. A target
/// already in view is left where it is.
void bringScrollTargetIntoView(BuildContext target) {
  final object = target.findRenderObject();
  if (object == null || !object.attached) return;
  final viewport = RenderAbstractViewport.maybeOf(object);
  final position = Scrollable.maybeOf(target)?.position;
  if (viewport == null || position == null || !position.hasContentDimensions) {
    return;
  }
  final pixels = position.pixels;
  final min = position.minScrollExtent;
  final max = position.maxScrollExtent;
  final leading = viewport.getOffsetToReveal(object, 0).offset.clamp(min, max);
  final trailing = viewport.getOffsetToReveal(object, 1).offset.clamp(min, max);
  final showAtEnd = math.min(leading, trailing);
  final showAtStart = math.max(leading, trailing);
  if (pixels < showAtEnd - 1) {
    Scrollable.ensureVisible(
      target,
      alignment: leading <= trailing ? 0 : 1,
      alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
    );
  } else if (pixels > showAtStart + 1) {
    Scrollable.ensureVisible(
      target,
      alignment: leading >= trailing ? 0 : 1,
      alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
    );
  }
}

/// Scrolls the control Tab reaches into view when focus enters [child] from
/// outside it, or wraps round to its first control.
///
/// Flutter's traversal only scrolls a stop that lies past the end of the
/// viewport, so a stop above it would take focus with no ring on screen. Put
/// this around a scroll view whose controls the keyboard walks.
class GlitchRevealKeyboardFocus extends StatelessWidget {
  const GlitchRevealKeyboardFocus({required this.child, super.key});

  final Widget child;

  void _reveal(bool hasFocus) {
    if (!hasFocus || !GlitchFocusVisibility.instance.visible) return;
    final target = FocusManager.instance.primaryFocus?.context;
    if (target == null) return;
    bringScrollTargetIntoView(target);
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: _reveal,
    child: child,
  );
}

class _RingAboveNeighbours extends StatefulWidget {
  const _RingAboveNeighbours({
    required this.visible,
    required this.radius,
    required this.child,
  });

  final bool visible;
  final double radius;
  final Widget child;

  @override
  State<_RingAboveNeighbours> createState() => _RingAboveNeighboursState();
}

class _RingAboveNeighboursState extends State<_RingAboveNeighbours> {
  /// An entry rather than an `OverlayPortal`, whose overlay child always has a
  /// semantics node: the ring has nothing to read out, and its node would hang
  /// loose over a control with excluded semantics (`docs/map/app-ui.md`,
  /// *Widgets*).
  OverlayEntry? _ring;
  CapturedThemes? _themes;
  ScrollableState? _scrollable;
  final _link = LayerLink();

  /// The control's size as last laid out, which the ring in the overlay stands
  /// round: the overlay cannot read it from the tree the control is in.
  Size _size = Size.zero;

  /// Counts the control's resizes: a control that fills its scroll view
  /// changes size when the view's width does, which moves the clip.
  int _resizes = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scrollable = Scrollable.maybeOf(context);
    _syncRing();
  }

  @override
  void didUpdateWidget(_RingAboveNeighbours oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible ||
        oldWidget.radius != widget.radius) {
      _syncRing();
    }
  }

  @override
  void activate() {
    super.activate();
    _syncRing();
  }

  @override
  void deactivate() {
    _removeRing();
    super.deactivate();
  }

  // An overlay entry cannot be added or removed while the tree is building.
  void _syncRing() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _measure();
      if (!widget.visible) return _removeRing();
      final overlay = Overlay.of(context);
      _themes = InheritedTheme.capture(from: context, to: overlay.context);
      if (_ring case final ring?) return ring.markNeedsBuild();
      final ring = OverlayEntry(builder: _buildRing);
      _ring = ring;
      overlay.insert(ring);
    });
  }

  void _removeRing() {
    _ring
      ?..remove()
      ..dispose();
    _ring = null;
  }

  void _measure() {
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize && box.size != _size) {
      _size = box.size;
      _resizes++;
    }
  }

  Widget _buildRing(BuildContext overlayContext) {
    // The overlay drops an entry a frame after its control has left the tree.
    if (_ring == null) return const SizedBox.shrink();
    return _themes!.wrap(
      Builder(builder: (context) => _ringOver(context, overlayContext)),
    );
  }

  Widget _ringOver(BuildContext themed, BuildContext overlayContext) {
    final overflow = GlitchFocusRing.reach(themed.tokens.metrics);
    final target = context.findRenderObject();
    final viewport = _scrollable?.context.findRenderObject();

    return ClipRect(
      clipper:
          target is! RenderBox || viewport is! RenderBox
              ? null
              : _ViewportClipper(
                target: target,
                viewport: viewport,
                position: _scrollable!.position,
                overlayContext: overlayContext,
                reach: overflow,
                resizes: _resizes,
              ),
      child: Align(
        alignment: Alignment.topLeft,
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          offset: Offset(-overflow, -overflow),
          child: IgnorePointer(
            child: SizedBox(
              width: _size.width + 2 * overflow,
              height: _size.height + 2 * overflow,
              child: GlitchFocusRing(radius: widget.radius),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => CompositedTransformTarget(
    link: _link,
    child: NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        _syncRing();
        return true;
      },
      child: SizeChangedLayoutNotifier(child: widget.child),
    ),
  );
}

/// Cuts the ring, which is drawn in the overlay, to the viewport of the
/// scrollable its control sits in, widened at the sides by the ring's reach, so
/// it is never drawn below where the control is, nor above it except at a
/// list's start: nothing at all once the control has scrolled wholly out.
class _ViewportClipper extends CustomClipper<Rect> {
  _ViewportClipper({
    required this.target,
    required this.viewport,
    required this.position,
    required this.overlayContext,
    required this.reach,
    required this.resizes,
  }) : super(reclip: position);

  final RenderBox target;
  final RenderBox viewport;
  final ScrollPosition position;
  final BuildContext overlayContext;

  /// How far the ring may stand beyond the viewport's left and right edges, and
  /// its top edge at a list's start: a control as wide as its viewport has its
  /// ring's outer stroke there.
  final double reach;

  /// The control's resizes so far, which stand for the viewport's own: the
  /// clip is cut again when they change, not only when the scroll moves.
  final int resizes;

  @override
  Rect getClip(Size size) {
    final clipBox = overlayContext.findRenderObject();
    if (clipBox is! RenderBox ||
        !clipBox.attached ||
        !viewport.attached ||
        !target.attached) {
      return Offset.zero & size;
    }
    Rect inClip(RenderBox box) => MatrixUtils.transformRect(
      box.getTransformTo(clipBox),
      Offset.zero & box.size,
    );
    final view = inClip(viewport);
    final control = inClip(target);

    final atStart =
        position.axis == Axis.vertical &&
        position.pixels <= position.minScrollExtent;

    return control.overlaps(view)
        ? Rect.fromLTRB(
          view.left - reach,
          atStart ? view.top - reach : view.top,
          view.right + reach,
          view.bottom,
        )
        : Rect.zero;
  }

  @override
  bool shouldReclip(_ViewportClipper oldClipper) =>
      oldClipper.reach != reach ||
      oldClipper.target != target ||
      oldClipper.viewport != viewport ||
      oldClipper.position != position ||
      oldClipper.resizes != resizes ||
      oldClipper.overlayContext != overlayContext;
}

/// F1's focus ring: `--focus-width` of `focus` standing `--focus-offset` off a
/// control, which is none on the television.
///
/// A control the ring may overflow wraps itself in [around]. One whose
/// neighbours would paint over the overflow wraps itself in [above], which
/// draws the ring in the overlay where nothing covers it, cut to its scroll
/// view's viewport. A control clipped by its block draws `GlitchFocusRing.inside`
/// its own edge instead (F19's offset of −2). `GlitchMenuPanel` keeps a ring
/// layer of its own because its rows' ring stays inside the panel.
class GlitchFocusRing extends StatelessWidget {
  const GlitchFocusRing({required this.radius, this.round = false, super.key});

  /// How far the ring's outer edge stands from the control: the stage's
  /// `--focus-offset` clear, or `--focus-offset-round` where a [round] element
  /// keeps its own, then `--focus-width`.
  static double reach(GlitchMetrics metrics, {bool round = false}) =>
      (round ? metrics.focusOffsetRound : metrics.focusOffset) +
      metrics.focusWidth;

  /// [slivers] of a scrolling panel body made room for a control's ring: a
  /// [reach] spacer above and below and [reach] inset on each side. The scroll
  /// view clips to its box, so each container widens that box by [reach] on
  /// every side, taking the room from its own surroundings, and the content
  /// stays where the design puts it.
  static List<Widget> roomForSlivers(
    List<Widget> slivers,
    GlitchMetrics metrics,
  ) {
    final reach = GlitchFocusRing.reach(metrics);

    return [
      SliverToBoxAdapter(child: SizedBox(height: reach)),
      for (final sliver in slivers)
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: reach),
          sliver: sliver,
        ),
      SliverToBoxAdapter(child: SizedBox(height: reach)),
    ];
  }

  /// Draws [child] with the ring around it while [visible], at a [round]
  /// element's gap where the stage's `--focus-offset` is not wanted.
  static Widget around({
    required Widget child,
    required bool visible,
    required double radius,
    bool round = false,
  }) => Builder(
    builder: (context) {
      final overflow = reach(context.tokens.metrics, round: round);

      return Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          child,
          if (visible)
            Positioned(
              left: -overflow,
              top: -overflow,
              right: -overflow,
              bottom: -overflow,
              child: IgnorePointer(
                child: GlitchFocusRing(radius: radius, round: round),
              ),
            ),
        ],
      );
    },
  );

  /// Draws [child] with the ring in the overlay, over every neighbour: for a
  /// control whose neighbours are painted after it, such as the next
  /// row of a list, which would cover an outer ring that [around] draws as part
  /// of the list. The ring follows the control through scrolling and takes no
  /// room.
  static Widget above({
    required Widget child,
    required bool visible,
    required double radius,
  }) => _RingAboveNeighbours(visible: visible, radius: radius, child: child);

  /// Draws [child] with the ring inside its own edge while [visible], over the
  /// child, so it takes no room and no neighbour covers it.
  static Widget inside({
    required Widget child,
    required bool visible,
    BorderRadiusGeometry? borderRadius,
  }) => Builder(
    builder: (context) {
      final tokens = context.tokens;

      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border:
              visible
                  ? Border.all(
                    color: tokens.colors.focus,
                    width: tokens.metrics.focusWidth,
                  )
                  : null,
        ),
        child: child,
      );
    },
  );

  /// The control's own corner radius; a square control has none.
  final double radius;

  /// Whether the control is round and keeps `--focus-offset-round` rather than
  /// the stage's `--focus-offset`.
  final bool round;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final reach = GlitchFocusRing.reach(metrics, round: round);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius == 0 ? 0 : radius + reach),
        border: Border.all(
          color: tokens.colors.focus,
          width: metrics.focusWidth,
        ),
      ),
    );
  }
}
