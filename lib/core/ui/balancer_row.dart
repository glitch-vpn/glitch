import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_options_menu.dart';
import 'glyph_slot.dart';

/// Selecting this row means "connect through the whole group and let the engine
/// balance across it", which is why it sits above the servers and excludes them.
///
/// The design draws calm and selected only, so hover and pressed follow the
/// ladder `icon-btn` climbs, and a selected row keeps its accent border through
/// all of them.
class BalancerRow extends StatefulWidget {
  const BalancerRow({
    required this.label,
    this.selected = false,
    this.onTap,
    this.menuItems = const [],
    super.key,
  });

  static const height = 48.0;
  static const iconSize = 18.0;
  static const menuSize = 32.0;
  static const stateDuration = Duration(milliseconds: 140);

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final List<GlitchMenuItem> menuItems;

  @override
  State<BalancerRow> createState() => _BalancerRowState();
}

class _BalancerRowState extends State<BalancerRow> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final selected = widget.selected;

    final (fill, stroke) = switch ((_pressed, _hovered)) {
      (true, _) => (
        colors.border,
        selected ? colors.accentYellow : colors.mutedFg,
      ),
      (_, true) => (
        selected ? colors.border : colors.surface3,
        selected ? colors.accentYellow : colors.border,
      ),
      _ => (
        selected ? colors.accentBgYellow : colors.surface2,
        selected ? colors.accentYellow : colors.border,
      ),
    };

    final radius = BorderRadius.circular(tokens.metrics.roundSm);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        // The fills below are the whole of the feedback, so Material's
        // translucent overlay would only wash them out.
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        onHighlightChanged: (value) => setState(() => _pressed = value),
        onHover: (value) => setState(() => _hovered = value),
        child: SizedBox(
          height: BalancerRow.height * scale,
          child: AnimatedContainer(
            duration: BalancerRow.stateDuration,
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: radius,
              border: Border.all(color: stroke, width: scale),
            ),
            padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
            child: Row(
              children: [
                GlyphSlot(
                  icon: tokens.icons.vpnLock,
                  size: BalancerRow.iconSize,
                  color: colors.fg,
                ),
                SizedBox(width: tokens.metrics.spacingXs),
                Expanded(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.labelSm.copyWith(color: colors.fg),
                  ),
                ),
                if (widget.menuItems.isNotEmpty)
                  GlitchOptionsMenu(
                    items: widget.menuItems,
                    size: BalancerRow.menuSize,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
