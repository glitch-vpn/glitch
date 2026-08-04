import 'package:flutter/material.dart';

import '../../core/theme/glitch_tokens.dart';
import '../../i18n/translations.g.dart';
import 'connect_action_button.dart';
import 'shell_destination.dart';

class GlitchBottomBar extends StatelessWidget {
  const GlitchBottomBar({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    this.connectAction,
    this.onConnectPressed,
    super.key,
  });

  static const pillHeight = 56.0;
  static const pillPadding = 8.0;

  /// The bar floats over the body, so a scrolling body has to end this far
  /// above the bottom: the pill plus its `spacing-xl` margin above and below.
  static const clearance = 120.0;

  static const itemHeight = 40.0;
  static const itemGap = 12.0;
  static const itemHorizontalPadding = 12.0;
  static const itemIconGap = 6.0;
  static const iconSize = 24.0;
  static const stateDuration = Duration(milliseconds: 140);

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final ConnectAction? connectAction;
  final VoidCallback? onConnectPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.metrics.spacingMd,
        vertical: tokens.metrics.spacingXl,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: pillHeight * scale,
            padding: EdgeInsets.all(pillPadding * scale),
            decoration: BoxDecoration(
              color: colors.bg,
              borderRadius: BorderRadius.circular(tokens.metrics.roundXl),
              border: Border.all(color: colors.border, width: scale),
              boxShadow: [tokens.effects.bottomBar],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final destination in destinations) ...[
                  if (destination != destinations.first)
                    SizedBox(width: itemGap * scale),
                  _BottomBarItem(
                    destination: destination,
                    selected: destination == selected,
                    onTap: () => onSelected(destination),
                  ),
                ],
              ],
            ),
          ),
          if (connectAction != null) ...[
            SizedBox(width: itemGap * scale),
            ConnectActionButton(
              action: connectAction!,
              onPressed: onConnectPressed,
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomBarItem extends StatefulWidget {
  const _BottomBarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_BottomBarItem> createState() => _BottomBarItemState();
}

class _BottomBarItemState extends State<_BottomBarItem> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    final selected = widget.selected;
    final radius = BorderRadius.circular(tokens.metrics.roundLg);
    final slot = GlitchBottomBar.iconSize * scale;
    final glyph = tokens.metrics.icon(GlitchBottomBar.iconSize);

    // The accent pill is where you are, so it holds through hover and press:
    // the design draws no interactive state for this bar at all, and walking
    // the selected destination down the surface ladder reads as deselection.
    final (fill, content) = switch ((selected, _pressed, _hovered)) {
      (true, _, _) => (colors.accentBlue, colors.bg),
      (_, true, _) => (colors.surface2, colors.fg),
      (_, _, true) => (colors.surface, colors.fg),
      _ => (colors.bg, colors.fg),
    };

    return AnimatedContainer(
      duration: GlitchBottomBar.stateDuration,
      curve: Curves.easeOut,
      decoration: BoxDecoration(color: fill, borderRadius: radius),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          onHighlightChanged: (value) => setState(() => _pressed = value),
          onHover: (value) => setState(() => _hovered = value),
          child: SizedBox(
            height: GlitchBottomBar.itemHeight * scale,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: GlitchBottomBar.itemHorizontalPadding * scale,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: slot,
                    height: slot,
                    child: OverflowBox(
                      minWidth: glyph,
                      maxWidth: glyph,
                      minHeight: glyph,
                      maxHeight: glyph,
                      child: Icon(
                        widget.destination.icon(tokens.icons),
                        size: glyph,
                        color: content,
                      ),
                    ),
                  ),
                  if (selected) ...[
                    SizedBox(width: GlitchBottomBar.itemIconGap * scale),
                    Text(
                      widget.destination.label(context.t),
                      style: tokens.typography.plainXs.copyWith(
                        color: content,
                        height: 1,
                      ),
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
