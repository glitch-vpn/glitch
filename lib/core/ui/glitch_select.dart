// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'surface_stroke.dart';

/// A generic dropdown select: a bordered pill trigger over a [MenuAnchor] menu.
/// [MenuAnchor] owns the anchoring, the tap-out barrier, the scroll and its own
/// [Material], so the panel fits itself to the screen instead of running off its
/// bottom edge. The caller hands it a value, the labelled options and a change
/// callback; the widget holds no state of its own beyond the open menu.
class GlitchSelect<T> extends StatefulWidget {
  const GlitchSelect({
    required this.value,
    required this.options,
    required this.onChanged,
    this.triggerMinWidth = defaultTriggerMinWidth,
    this.triggerHorizontalPadding,
    this.itemHoveredFill,
    super.key,
  });

  /// The trigger's floor width; the menu matches the laid-out trigger width so
  /// its body is never narrower than the control it drops from.
  static const defaultTriggerMinWidth = 127.0;
  static const fieldHeight = 42.0;
  static const chevronSize = 8.0;

  /// The design draws the list at full height, which walks a long list off the
  /// screen bottom; the opened body caps at this many rows — measured against
  /// [_GlitchSelectItem.rowHeight], the real laid-out row — and scrolls the rest.
  static const maxVisibleItems = 3.5;

  final T value;
  final List<({T value, String label})> options;
  final ValueChanged<T> onChanged;

  /// The trigger's minimum width — the routing rule-type select is narrower than
  /// the DNS default.
  final double triggerMinWidth;

  /// The trigger's horizontal inner padding; null → `spacing-sm`.
  final double? triggerHorizontalPadding;

  /// The unselected item's hover and pressed fill; null → `surface`. Routing's
  /// rule-type select overrides it to `accent-bg-blue` per its item design.
  final Color? itemHoveredFill;

  @override
  State<GlitchSelect<T>> createState() => _GlitchSelectState<T>();
}

class _GlitchSelectState<T> extends State<GlitchSelect<T>> {
  final _menuController = MenuController();
  final _triggerKey = GlobalKey();

  /// The opened menu is sized to the trigger; measured off the laid-out trigger
  /// on open.
  double? _menuWidth;

  void _toggle() {
    if (_menuController.isOpen) {
      _menuController.close();
      return;
    }
    final box = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    setState(() => _menuWidth = box?.size.width);
    _menuController.open();
  }

  void _select(T value) {
    _menuController.close();
    widget.onChanged(value);
  }

  String _labelFor(T value) =>
      widget.options.firstWhere((option) => option.value == value).label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final radius = Radius.circular(tokens.metrics.roundXs);
    final width = _menuWidth ?? widget.triggerMinWidth * scale;

    return MenuAnchor(
      controller: _menuController,
      // Pull the menu up onto the trigger's bottom edge so the two accent-blue
      // borders read as one continuous outline rather than a hairline seam.
      alignmentOffset: Offset(0, -scale),
      clipBehavior: Clip.antiAlias,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.bg),
        elevation: const WidgetStatePropertyAll(0),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        // Every item sits flush to the accent-blue border, each carrying its own
        // divider, so the panel keeps no padding of its own.
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        minimumSize: WidgetStatePropertyAll(Size(width, 0)),
        maximumSize: WidgetStatePropertyAll(
          Size(
            double.infinity,
            _GlitchSelectItem.rowHeight * GlitchSelect.maxVisibleItems * scale,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(tokens.metrics.roundSm),
            ),
            side: BorderSide(color: colors.accentBlue, width: scale),
          ),
        ),
      ),
      menuChildren: [
        for (final (index, option) in widget.options.indexed)
          SizedBox(
            width: width,
            child: _GlitchSelectItem(
              label: option.label,
              selected: option.value == widget.value,
              hoveredFill: widget.itemHoveredFill ?? colors.surface,
              showDivider: index < widget.options.length - 1,
              onTap: () => _select(option.value),
            ),
          ),
      ],
      builder: (context, controller, _) {
        final open = controller.isOpen;
        return GlitchSurface(
          key: _triggerKey,
          calm: colors.bg,
          onTap: _toggle,
          decoration:
              (fill, state) => BoxDecoration(
                color: fill,
                borderRadius:
                    open
                        ? BorderRadius.vertical(top: radius)
                        : BorderRadius.all(radius),
                border: Border.all(
                  color:
                      open ? colors.accentBlue : surfaceStroke(colors, state),
                  width: scale,
                ),
              ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: widget.triggerMinWidth * scale,
              minHeight: GlitchSelect.fieldHeight * scale,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal:
                    widget.triggerHorizontalPadding ??
                    tokens.metrics.spacingSm,
                vertical: tokens.metrics.spacingSm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _labelFor(widget.value),
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.labelSm.copyWith(
                        color: colors.fg,
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.metrics.spacingLg),
                  GlyphSlot(
                    icon: tokens.icons.chevronDown,
                    size: GlitchSelect.chevronSize,
                    color: colors.fg,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GlitchSelectItem extends StatelessWidget {
  const _GlitchSelectItem({
    required this.label,
    required this.selected,
    required this.hoveredFill,
    required this.showDivider,
    required this.onTap,
  });

  static const minHeight = 32.0;

  /// The height the item actually lays out to: its `spacing-sm` padding and the
  /// `labelSm` line box carry it past the [minHeight] floor, and the divider
  /// adds a pixel. This is what the menu's row cap measures against, so it tracks
  /// the real row rather than the design's minimum.
  static const rowHeight = 46.0;

  final String label;
  final bool selected;
  final Color hoveredFill;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      // The fills sit off the surface ladder: selection is `accent-bg-green`,
      // and the unselected hover is the caller's [hoveredFill] — `surface` for
      // the domain-strategy item (2724:24165), `accent-bg-blue` for routing's.
      calm: selected ? colors.accentBgGreen : colors.bg,
      hovered: selected ? colors.accentBgGreen : hoveredFill,
      pressed: selected ? colors.accentBgGreen : hoveredFill,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            border: Border(
              bottom: BorderSide(
                color: showDivider ? colors.divider : Colors.transparent,
                width: scale,
              ),
            ),
          ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: _GlitchSelectItem.minHeight * scale,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.metrics.spacingMd,
            vertical: tokens.metrics.spacingSm,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: tokens.typography.labelSm.copyWith(color: colors.fg),
            ),
          ),
        ),
      ),
    );
  }
}
