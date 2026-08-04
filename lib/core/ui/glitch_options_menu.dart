import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

class GlitchMenuItem {
  const GlitchMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.danger = false,
    this.dividerAbove = false,
    this.selected = false,
  });

  final String label;
  final VoidCallback onSelected;
  final IconData? icon;

  /// Destructive entries carry `danger` on both the icon and the label, and the
  /// design separates them with a rule rather than grouping them.
  final bool danger;
  final bool dividerAbove;
  final bool selected;
}

/// The `more_vert` trigger and its popover, shared by the server row, the
/// balancer row and the group header — the design draws one menu at three
/// trigger sizes, not three menus.
class GlitchOptionsMenu extends StatefulWidget {
  const GlitchOptionsMenu({
    required this.items,
    this.size = triggerSize,
    this.iconSize = triggerIconSize,
    super.key,
  });

  static const triggerSize = 40.0;
  static const triggerIconSize = 18.0;
  static const menuWidth = 106.0;
  static const itemHeight = 34.0;
  static const itemIconSize = 14.0;
  static const itemGap = 12.0;
  static const itemHorizontalPadding = 16.0;
  static const itemVerticalPadding = 8.0;
  static const screenMargin = 8.0;

  final List<GlitchMenuItem> items;
  final double size;
  final double iconSize;

  @override
  State<GlitchOptionsMenu> createState() => _GlitchOptionsMenuState();
}

class _GlitchOptionsMenuState extends State<GlitchOptionsMenu> {
  final _controller = OverlayPortalController();
  Rect _anchor = Rect.zero;

  void _close() {
    _controller.hide();
    setState(() {});
  }

  void _open() {
    final trigger = context.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (trigger == null || overlay == null) return;

    _anchor =
        trigger.localToGlobal(Offset.zero, ancestor: overlay) & trigger.size;
    _controller.show();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final open = _controller.isShowing;

    return OverlayPortal(
      controller: _controller,
      overlayChildBuilder:
          (overlayContext) => Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _close,
                ),
              ),
              CustomSingleChildLayout(
                delegate: _MenuLayout(
                  anchor: _anchor,
                  margin: GlitchOptionsMenu.screenMargin * scale,
                ),
                child: _Menu(items: widget.items, onSelected: _close),
              ),
            ],
          ),
      child: SizedBox(
        width: widget.size * scale,
        height: widget.size * scale,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: open ? _close : _open,
            child: Icon(
              tokens.icons.more,
              size: tokens.metrics.icon(widget.iconSize),
              color: open ? tokens.colors.border : tokens.colors.fg,
            ),
          ),
        ),
      ),
    );
  }
}

/// The design hangs the menu below the trigger with their right edges flush.
/// Both axes flip to the opposite edge when that side has no room, and clamping
/// into the window is only the fallback for a menu larger than the space left on
/// either side.
class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout({required this.anchor, required this.margin});

  final Rect anchor;
  final double margin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final below = constraints.maxHeight - anchor.bottom - margin;
    final above = anchor.top - margin;

    return BoxConstraints.loose(
      Size(constraints.maxWidth - margin * 2, below < above ? above : below),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Offset(_left(size, childSize), _top(size, childSize));

  double _top(Size size, Size childSize) {
    if (anchor.bottom + childSize.height <= size.height - margin) {
      return anchor.bottom;
    }
    final flipped = anchor.top - childSize.height;
    if (flipped >= margin) return flipped;
    return _clamp(flipped, size.height, childSize.height);
  }

  double _left(Size size, Size childSize) {
    final alignedRight = anchor.right - childSize.width;
    if (alignedRight >= margin) return alignedRight;
    if (anchor.left + childSize.width <= size.width - margin) {
      return anchor.left;
    }
    return _clamp(alignedRight, size.width, childSize.width);
  }

  double _clamp(double value, double extent, double childExtent) {
    final upper = extent - childExtent - margin;
    if (upper <= margin) return margin;
    return value.clamp(margin, upper);
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      oldDelegate.anchor != anchor || oldDelegate.margin != margin;
}

class _Menu extends StatelessWidget {
  const _Menu({required this.items, required this.onSelected});

  final List<GlitchMenuItem> items;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Material(
      color: colors.surface2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
        side: BorderSide(color: colors.accentBlue.withAlpha(100), width: scale),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
          boxShadow: [tokens.effects.floatingOptions],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: GlitchOptionsMenu.menuWidth * scale,
          ),
          child: IntrinsicWidth(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final item in items) ...[
                    if (item.dividerAbove && item != items.first)
                      Container(height: scale, color: colors.divider),
                    _Item(
                      item: item,
                      onSelected: onSelected,
                      showIconSlot: items.any((entry) => entry.icon != null),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.onSelected,
    required this.showIconSlot,
  });

  final GlitchMenuItem item;
  final VoidCallback onSelected;

  /// Reserved for the whole menu at once, so labels line up in a menu where
  /// only some entries carry a glyph. The balancer's menu has none at all and
  /// marks its choice with a fill instead.
  final bool showIconSlot;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final color = item.danger ? colors.danger : colors.fg;
    final slot = GlitchOptionsMenu.itemIconSize * scale;
    final glyph = tokens.metrics.icon(GlitchOptionsMenu.itemIconSize);

    return Material(
      color: item.selected ? colors.accentBgGreen : colors.surface2,
      child: InkWell(
        onTap: () {
          onSelected();
          item.onSelected();
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: GlitchOptionsMenu.itemHorizontalPadding * scale,
            vertical: GlitchOptionsMenu.itemVerticalPadding * scale,
          ),
          child: SizedBox(
            height: GlitchOptionsMenu.itemHeight * scale,
            child: Row(
              children: [
                if (showIconSlot) ...[
                  SizedBox(
                    width: slot,
                    height: slot,
                    // The slot is the box the design draws and it is what the
                    // label lines up beside; the glyph needs its own larger em
                    // box, and squeezing that into the slot pushes the ink off
                    // centre instead of letting it overflow evenly.
                    child:
                        item.icon == null
                            ? null
                            : OverflowBox(
                              minWidth: glyph,
                              maxWidth: glyph,
                              minHeight: glyph,
                              maxHeight: glyph,
                              child: Icon(item.icon, size: glyph, color: color),
                            ),
                  ),
                  SizedBox(width: GlitchOptionsMenu.itemGap * scale),
                ],
                Text(
                  item.label,
                  style: tokens.typography.labelSm.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
