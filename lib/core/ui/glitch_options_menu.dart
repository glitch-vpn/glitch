// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_interaction.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'selectable_button_semantics.dart';
import 'keyboard_focus.dart';
import 'measure_line_width.dart';
import 'overlay_back.dart';
import 'row_order_hold.dart';

/// One entry of an F18 menu.
class GlitchMenuItem {
  const GlitchMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.danger = false,
    this.checked,
  });

  final String label;
  final VoidCallback onSelected;
  final IconData? icon;

  /// A destructive entry is always the last one, and it opens a dialog rather
  /// than acting.
  final bool danger;

  /// The current choice of a menu that picks one of several: a trailing check.
  final bool? checked;
}

/// F18's panel on its own, hugging its items between [minWidth] and
/// [maxWidth], or up to the screen's gutters at an enlarged text size. The ⋮ menu places it under its anchor; a field's suggestions and
/// a chip's menu place it under themselves.
///
/// The panel draws its rows' keyboard ring itself: a row's neighbours paint
/// after it, so a ring drawn by the row would lose the edge they cover.
class GlitchMenuPanel extends StatefulWidget {
  const GlitchMenuPanel({
    required this.children,
    this.width,
    this.visibleRows,
    super.key,
  });

  static const minWidth = 160.0;
  static const maxWidth = 280.0;

  final List<Widget> children;

  /// The width of the control the panel hangs from, taken instead of hugging
  /// its items, and never under [minWidth].
  final double? width;

  /// The height, in one-line rows, at which the panel scrolls inside; null grows
  /// with its items.
  final int? visibleRows;

  @override
  State<GlitchMenuPanel> createState() => _GlitchMenuPanelState();
}

class _GlitchMenuPanelState extends State<GlitchMenuPanel> {
  final _focusedRow = LayerLink();

  /// The focused row's height, which a label on two lines makes taller.
  final _focusedRowHeight = ValueNotifier<double?>(null);

  @override
  void dispose() {
    _focusedRowHeight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundCard);
    final padding = tokens.metrics.spacing2xs;
    final reach = GlitchFocusRing.reach(tokens.metrics);

    return Material(
      color: colors.surface2,
      borderRadius: radius,
      // The border lies under the focus ring, which reaches it on every shell.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: colors.border, width: scale),
        ),
        child: ConstrainedBox(
          constraints:
              widget.width == null
                  ? BoxConstraints(
                    minWidth: GlitchMenuPanel.minWidth * scale,
                    maxWidth:
                        isTextEnlarged(context, tokens.typography.label)
                            ? double.infinity
                            : GlitchMenuPanel.maxWidth * scale,
                  )
                  : BoxConstraints.tightFor(
                    width: math.max(
                      widget.width!,
                      GlitchMenuPanel.minWidth * scale,
                    ),
                  ),
          child: IntrinsicWidth(
            child: _FocusedRow(
              link: _focusedRow,
              height: _focusedRowHeight,
              child: Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.all(padding),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight:
                            widget.visibleRows == null
                                ? double.infinity
                                : widget.visibleRows! * tokens.metrics.menuItem,
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: widget.children,
                        ),
                      ),
                    ),
                  ),
                  // Outside the scroll view's clip, over every row.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final ringWidth =
                              constraints.maxWidth - 2 * padding + 2 * reach;
                          return ValueListenableBuilder(
                            valueListenable: _focusedRowHeight,
                            builder: (context, height, _) {
                              final ringHeight =
                                  (height ?? tokens.metrics.menuItem) +
                                  2 * reach;
                              return CompositedTransformFollower(
                                link: _focusedRow,
                                showWhenUnlinked: false,
                                offset: Offset(-reach, -reach),
                                child: OverflowBox(
                                  alignment: Alignment.topLeft,
                                  minWidth: ringWidth,
                                  maxWidth: ringWidth,
                                  minHeight: ringHeight,
                                  maxHeight: ringHeight,
                                  child: GlitchFocusRing(
                                    radius: tokens.metrics.roundControl,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hands the panel's ring layer to the row that holds the keyboard's focus.
class _FocusedRow extends InheritedWidget {
  const _FocusedRow({
    required this.link,
    required this.height,
    required super.child,
  });

  final LayerLink link;
  final ValueNotifier<double?> height;

  @override
  bool updateShouldNotify(_FocusedRow oldWidget) => link != oldWidget.link;
}

/// F18's item: an icon, the label and, for the current choice, a trailing
/// check.
class GlitchMenuRow extends StatefulWidget {
  const GlitchMenuRow({
    required this.label,
    required this.onTap,
    this.icon,
    this.reserveIconSlot = false,
    this.danger = false,
    this.checked,
    this.autofocus = false,
    super.key,
  });

  static const iconSize = 16.0;

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  /// Held by the menu for every row when any of them carries a glyph, so the
  /// labels line up.
  final bool reserveIconSlot;
  final bool danger;
  final bool? checked;
  final bool autofocus;

  @override
  State<GlitchMenuRow> createState() => _GlitchMenuRowState();
}

class _GlitchMenuRowState extends State<GlitchMenuRow> {
  /// Where the row's ring target stands while it holds no focus; the panel's
  /// link has room for one target at a time.
  final _idleLink = LayerLink();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final tone = widget.danger ? colors.dangerFg : colors.fg;
    final glyph = widget.icon;
    final gap = tokens.metrics.spacingSm;
    final labelStyle = tokens.typography.label.copyWith(color: tone);
    // Enlarged text takes a second line, where the design's one-line budget no
    // longer holds the label.
    final wraps = isTextEnlarged(context, labelStyle);
    final panel = context.dependOnInheritedWidgetOfExactType<_FocusedRow>();
    assert(panel != null, 'a menu row belongs in a GlitchMenuPanel');

    final row = GlitchKeyboardFocus(
      builder: (context, focused) {
        if (focused) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) panel!.height.value = this.context.size!.height;
          });
        }
        return CompositedTransformTarget(
          link: focused ? panel!.link : _idleLink,
          child: GlitchSurface(
            calm: colors.surface2,
            onTap: widget.onTap,
            autofocus: widget.autofocus,
            focus: GlitchSurfaceFocus.none,
            decoration:
                (fill, _) => BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(
                    tokens.metrics.roundControl,
                  ),
                ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: tokens.metrics.menuItem),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: gap,
                  vertical: wraps ? tokens.metrics.spacing2xs : 0,
                ),
                child: Row(
                  children: [
                    if (glyph != null || widget.reserveIconSlot) ...[
                      if (glyph != null)
                        GlyphSlot(
                          icon: glyph,
                          size: GlitchMenuRow.iconSize,
                          color: tone,
                        )
                      else
                        SizedBox.square(
                          dimension: GlitchMenuRow.iconSize * scale,
                        ),
                      SizedBox(width: gap),
                    ],
                    Expanded(
                      child: Text(
                        widget.label,
                        maxLines: wraps ? 2 : 1,
                        softWrap: wraps,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
                    ),
                    if (widget.checked == true) ...[
                      SizedBox(width: gap),
                      GlyphSlot(
                        icon: tokens.icons.check,
                        size: GlitchMenuRow.iconSize,
                        color: colors.accentGreenFg,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    return Semantics(button: true, checked: widget.checked, child: row);
  }
}

/// F18, the ⋮ menu: the `more_vert` anchor and its panel, shared by the server
/// row, the balancer row and the group header.
class GlitchOptionsMenu extends StatelessWidget {
  const GlitchOptionsMenu({
    required this.items,
    this.size = triggerSize,
    this.iconSize = triggerIconSize,
    this.controller,
    this.onOpenChanged,
    this.endAligned = false,
    super.key,
  });

  static const triggerSize = 32.0;
  static const triggerIconSize = 16.0;

  final List<GlitchMenuItem> items;
  final double size;
  final double iconSize;

  /// Opens the panel from outside the ⋮, as a right click on the row does.
  final GlitchMenuController? controller;
  final ValueChanged<bool>? onOpenChanged;

  /// The panel's right edge lands on the ⋮'s, as it does when [controller]
  /// opens it.
  final bool endAligned;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return GlitchMenuAnchor(
      controller: controller,
      onOpenChanged: onOpenChanged,
      endAligned: endAligned,
      panelBuilder: _panelBuilder(items),
      triggerBuilder:
          (context, open, toggle) => GlitchKeyboardFocus(
            builder:
                (context, focused) => GlitchFocusRing.above(
                  visible: focused,
                  radius: size * scale / 2,
                  child: SizedBox(
                    width: size * scale,
                    height: size * scale,
                    child: SelectableButtonSemantics(
                      label: context.t.accessibility.moreOptions,
                      selected: open,
                      onTap: toggle,
                      child: Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: toggle,
                          mouseCursor: glitchClickCursor,
                          // The ring is the focus feedback, not Material's
                          // overlay.
                          overlayColor: const WidgetStatePropertyAll(
                            Colors.transparent,
                          ),
                          splashFactory: NoSplash.splashFactory,
                          child: Center(
                            child: GlyphSlot(
                              icon: tokens.icons.more,
                              size: iconSize,
                              color:
                                  open
                                      ? tokens.colors.mutedFg
                                      : tokens.colors.fg,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ),
    );
  }
}

Widget Function(BuildContext, GlitchMenuHandle) _panelBuilder(
  List<GlitchMenuItem> items,
) =>
    (context, handle) => _Menu(
      items: items,
      onChosen: (item) => handle.choose(item.onSelected),
      focusFirst: handle.opensByKeyboard,
    );

/// F18's panel anchored on a row with no ⋮, opened through [controller].
class GlitchRowMenu extends StatelessWidget {
  const GlitchRowMenu({
    required this.items,
    required this.controller,
    required this.child,
    this.onOpenChanged,
    this.safeInset = EdgeInsets.zero,
    super.key,
  });

  final List<GlitchMenuItem> items;
  final GlitchMenuController controller;
  final Widget child;
  final ValueChanged<bool>? onOpenChanged;

  /// Room the panel keeps clear of the overlay's edges beside what the system
  /// bars cover: the television's title-safe area.
  final EdgeInsets safeInset;

  @override
  Widget build(BuildContext context) => GlitchMenuAnchor(
    controller: controller,
    onOpenChanged: onOpenChanged,
    safeInset: safeInset,
    panelBuilder: _panelBuilder(items),
    triggerBuilder: (context, open, toggle) => child,
  );
}

/// What an anchored panel is built with.
class GlitchMenuHandle {
  const GlitchMenuHandle({
    required this.anchor,
    required this.opensByKeyboard,
    required this.choose,
  });

  /// The trigger's box in the overlay's coordinates.
  final Rect anchor;
  final bool opensByKeyboard;

  /// Closes the panel and runs [action] once: the hide takes 100 ms, in which
  /// a second tap would reach the same item again. With `afterClose` the
  /// action waits until the panel is gone, for a choice that moves what stands
  /// under the pointer.
  final void Function(VoidCallback action, {bool afterClose}) choose;
}

/// Opens the panel of the [GlitchMenuAnchor] it is given to, from code: a
/// context menu is the same panel under the same trigger.
class GlitchMenuController {
  _GlitchMenuAnchorState? _anchor;

  bool get isAttached => _anchor != null;

  /// Opens the panel with its right edge on the trigger's, or with its left
  /// edge on it for [endAligned] false. [focusFirst] puts the focus on its
  /// first item, as a key does: a remote's long OK opens it with no key the
  /// anchor could read as the activation.
  void open({bool focusFirst = false, bool endAligned = true}) =>
      _anchor?._open(endAligned: endAligned, focusFirst: focusFirst);
}

/// A trigger and the F18 panel it opens: placed 4 under the trigger, or above
/// it when there is no room below, revealed from the trigger's corner and
/// closed by a choice, a tap outside, Esc or the system's Back. The ⋮ menu and the select are
/// both this.
class GlitchMenuAnchor extends StatefulWidget {
  const GlitchMenuAnchor({
    required this.triggerBuilder,
    required this.panelBuilder,
    this.controller,
    this.onOpenChanged,
    this.endAligned = false,
    this.safeInset = EdgeInsets.zero,
    super.key,
  });

  static const screenMargin = 8.0;
  static const appearDuration = Duration(milliseconds: 150);
  static const hideDuration = Duration(milliseconds: 100);

  /// The panel opens at this fraction of its size and grows to full.
  static const appearScale = 0.96;

  /// [toggle] opens the panel, or closes it while it is open.
  final Widget Function(BuildContext context, bool open, VoidCallback toggle)
  triggerBuilder;
  final Widget Function(BuildContext context, GlitchMenuHandle handle)
  panelBuilder;
  final GlitchMenuController? controller;

  /// Told when the panel opens and again when it has closed.
  final ValueChanged<bool>? onOpenChanged;

  /// The panel's right edge on the trigger's, though it would fit from the left.
  final bool endAligned;

  /// Room the panel keeps clear of the overlay's edges beside what the system
  /// bars cover.
  final EdgeInsets safeInset;

  @override
  State<GlitchMenuAnchor> createState() => _GlitchMenuAnchorState();
}

class _GlitchMenuAnchorState extends State<GlitchMenuAnchor>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _menuScope = FocusScopeNode(debugLabel: 'menu');

  /// Sits over the trigger so closing can put the focus back on its button.
  final _trigger = FocusNode(skipTraversal: true, canRequestFocus: false);

  late final _back = OverlayBack(_close);

  late final AnimationController _controller;
  late final CurvedAnimation _reveal;

  /// A mouse click leaves the focus highlight in keyboard mode on a desktop, so
  /// the way the anchor was activated is read from the keys held when it was.
  static final _activationKeys = <LogicalKeyboardKey>[
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  ];

  Rect _anchor = Rect.zero;
  bool _opensByKeyboard = false;
  bool _closing = false;
  bool _endAligned = false;

  @override
  void initState() {
    super.initState();
    widget.controller?._anchor = this;
    _controller = AnimationController(
      vsync: this,
      duration: GlitchMenuAnchor.appearDuration,
      reverseDuration: GlitchMenuAnchor.hideDuration,
    );
    _reveal = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
  }

  @override
  void didUpdateWidget(GlitchMenuAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller?._anchor = null;
    widget.controller?._anchor = this;
  }

  @override
  void dispose() {
    widget.controller?._anchor = null;
    _back.release();
    RowOrderHold.instance.release(this);
    _reveal.dispose();
    _controller.dispose();
    _menuScope.dispose();
    _trigger.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (!_portal.isShowing || _closing) return;
    _closing = true;
    _back.release();
    _returnToTrigger();
    // A muted ticker never advances, so there is nothing to wait for.
    if (TickerMode.valuesOf(context).enabled) {
      await _controller.reverse();
    } else {
      _controller.value = 0;
    }
    _closing = false;
    if (!mounted) return;
    _portal.hide();
    setState(() {});
    RowOrderHold.instance.release(this);
    widget.onOpenChanged?.call(false);
  }

  void _choose(VoidCallback action, {bool afterClose = false}) {
    if (_closing || !_portal.isShowing) return;
    final closed = _close();
    if (afterClose) {
      closed
          .then((_) => WidgetsBinding.instance.endOfFrame)
          .then((_) => action());
    } else {
      action();
    }
  }

  void _open({bool endAligned = false, bool focusFirst = false}) {
    if (_portal.isShowing) return;
    final trigger = context.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (trigger == null || overlay == null) return;

    _anchor =
        trigger.localToGlobal(Offset.zero, ancestor: overlay) & trigger.size;
    _opensByKeyboard =
        focusFirst ||
        _activationKeys.any(HardwareKeyboard.instance.isLogicalKeyPressed);
    _endAligned = endAligned || widget.endAligned;
    _portal.show();
    _back.hold(context);
    if (TickerMode.valuesOf(context).enabled) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
    setState(() {});
    RowOrderHold.instance.hold(this);
    widget.onOpenChanged?.call(true);
    _holdFocus();
  }

  /// Keys reach the panel whichever way it opened. A scope that already holds
  /// the focus ignores a new one's autofocus, so a Tab and then a click would
  /// leave the page behind the panel in the focus and Esc would miss it.
  void _holdFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_portal.isShowing || _closing) return;
      _menuScope.requestFocus();
    });
  }

  /// The trigger's own button, under the focus node that only marks it.
  FocusNode? _triggerButton() {
    FocusNode? found;
    void visit(FocusNode node) {
      if (found != null) return;
      if (node != _trigger &&
          node.canRequestFocus &&
          !node.skipTraversal &&
          node.context != null) {
        found = node;
        return;
      }
      for (final child in node.children) {
        visit(child);
      }
    }

    visit(_trigger);
    return found;
  }

  void _returnToTrigger() => _triggerButton()?.requestFocus();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final open = _portal.isShowing;

    final portal = OverlayPortal(
      controller: _portal,
      overlayChildBuilder:
          (overlayContext) => CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _close,
            },
            child: FocusScope(
              node: _menuScope,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Semantics(
                      container: true,
                      label: overlayContext.t.accessibility.close,
                      onTap: _close,
                      onDismiss: _close,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: _close,
                      ),
                    ),
                  ),
                  CustomSingleChildLayout(
                    delegate: _MenuLayout(
                      anchor: _anchor,
                      margin: GlitchMenuAnchor.screenMargin * scale,
                      gap: tokens.metrics.spacing2xs,
                      endAligned: _endAligned,
                      safeArea: _largest(
                        MediaQuery.viewPaddingOf(overlayContext),
                        widget.safeInset,
                      ),
                    ),
                    child: _Reveal(
                      animation: _reveal,
                      anchor: _anchor,
                      child: widget.panelBuilder(
                        overlayContext,
                        GlitchMenuHandle(
                          anchor: _anchor,
                          opensByKeyboard: _opensByKeyboard,
                          choose: _choose,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      child: Focus(
        focusNode: _trigger,
        canRequestFocus: false,
        skipTraversal: true,
        child: widget.triggerBuilder(context, open, open ? _close : _open),
      ),
    );
    // The menu's overlay keeps its own anchor when the enclosing route closes.
    return Semantics(container: true, child: portal);
  }
}

EdgeInsets _largest(EdgeInsets a, EdgeInsets b) => EdgeInsets.fromLTRB(
  math.max(a.left, b.left),
  math.max(a.top, b.top),
  math.max(a.right, b.right),
  math.max(a.bottom, b.bottom),
);

/// The panel opens 4 under its anchor with their left edges flush. With no room
/// below it opens upward, 4 above; where it would cross the container's right
/// edge, its right edge lands on the anchor's. The panel stays inside the safe
/// area, [margin] clear of the system bars; clamping into it is the fallback for
/// a panel larger than the space on either side.
class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout({
    required this.anchor,
    required this.margin,
    required this.gap,
    required this.endAligned,
    required this.safeArea,
  });

  final Rect anchor;
  final double margin;
  final double gap;

  /// The panel's right edge on the anchor's, though it would fit from the left.
  final bool endAligned;

  /// What the system bars cover of the overlay.
  final EdgeInsets safeArea;

  Rect _bounds(Size size) => Rect.fromLTRB(
    safeArea.left + margin,
    safeArea.top + margin,
    size.width - safeArea.right - margin,
    size.height - safeArea.bottom - margin,
  );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final bounds = _bounds(constraints.biggest);
    final below = bounds.bottom - anchor.bottom - gap;
    final above = anchor.top - gap - bounds.top;

    return BoxConstraints.loose(
      Size(bounds.width, below < above ? above : below),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final bounds = _bounds(size);
    return Offset(_left(bounds, childSize), _top(bounds, childSize));
  }

  double _top(Rect bounds, Size childSize) {
    final below = anchor.bottom + gap;
    if (below + childSize.height <= bounds.bottom) return below;
    final above = anchor.top - gap - childSize.height;
    if (above >= bounds.top) return above;
    return _clamp(above, bounds.top, bounds.bottom - childSize.height);
  }

  double _left(Rect bounds, Size childSize) {
    if (!endAligned && anchor.left + childSize.width <= bounds.right) {
      return anchor.left;
    }
    final alignedRight = anchor.right - childSize.width;
    if (alignedRight >= bounds.left) return alignedRight;
    return _clamp(alignedRight, bounds.left, bounds.right - childSize.width);
  }

  double _clamp(double value, double lower, double upper) =>
      upper <= lower ? lower : value.clamp(lower, upper);

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      oldDelegate.anchor != anchor ||
      oldDelegate.margin != margin ||
      oldDelegate.gap != gap ||
      oldDelegate.endAligned != endAligned ||
      oldDelegate.safeArea != safeArea;
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.items,
    required this.onChosen,
    required this.focusFirst,
  });

  final List<GlitchMenuItem> items;
  final ValueChanged<GlitchMenuItem> onChosen;

  /// A menu opened from the keyboard starts on its first item; one opened with
  /// a pointer shows no ring until an arrow key asks for one.
  final bool focusFirst;

  @override
  Widget build(BuildContext context) {
    final reserveIconSlot = items.any((item) => item.icon != null);

    return GlitchMenuPanel(
      children: [
        for (final (index, item) in items.indexed)
          GlitchMenuRow(
            label: item.label,
            icon: item.icon,
            reserveIconSlot: reserveIconSlot,
            danger: item.danger,
            checked: item.checked,
            autofocus: focusFirst && index == 0,
            onTap: () => onChosen(item),
          ),
      ],
    );
  }
}

/// Plays the panel's appear and hide: opacity throughout, and on the way in a
/// scale from [GlitchMenuAnchor.appearScale] about the corner nearest the
/// anchor. Where that corner is follows from where layout put the panel, which
/// only paint knows.
class _Reveal extends SingleChildRenderObjectWidget {
  const _Reveal({
    required this.animation,
    required this.anchor,
    required super.child,
  });

  final Animation<double> animation;
  final Rect anchor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReveal(animation: animation, anchor: anchor);

  @override
  void updateRenderObject(BuildContext context, _RenderReveal renderObject) {
    renderObject
      ..animation = animation
      ..anchor = anchor;
  }
}

class _RenderReveal extends RenderProxyBox {
  _RenderReveal({required Animation<double> animation, required Rect anchor})
    : _animation = animation,
      _anchor = anchor;

  Animation<double> _animation;
  Rect _anchor;

  set animation(Animation<double> value) {
    if (value == _animation) return;
    if (attached) _animation.removeListener(markNeedsPaint);
    _animation = value;
    if (attached) _animation.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  set anchor(Rect value) {
    if (value == _anchor) return;
    _anchor = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _animation.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _animation.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _animation.value < 1;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    final progress = _animation.value;
    if (progress >= 1) {
      layer = null;
      context.paintChild(child, offset);
      return;
    }

    final appearing = _animation.status != AnimationStatus.reverse;
    final scale =
        appearing
            ? GlitchMenuAnchor.appearScale +
                (1 - GlitchMenuAnchor.appearScale) * progress
            : 1.0;
    final placed = (parentData! as BoxParentData).offset;
    final below = placed.dy >= _anchor.bottom - 0.5;
    final flushLeft = (placed.dx - _anchor.left).abs() < 0.5;
    final pivot = Offset(flushLeft ? 0 : size.width, below ? 0 : size.height);
    final transform =
        Matrix4.identity()
          ..translateByDouble(pivot.dx, pivot.dy, 0, 1)
          ..scaleByDouble(scale, scale, 1, 1)
          ..translateByDouble(-pivot.dx, -pivot.dy, 0, 1);

    layer = context.pushOpacity(offset, (255 * progress).round(), (
      opacityContext,
      opacityOffset,
    ) {
      opacityContext.pushTransform(
        needsCompositing,
        opacityOffset,
        transform,
        super.paint,
      );
    }, oldLayer: layer as OpacityLayer?);
  }
}
