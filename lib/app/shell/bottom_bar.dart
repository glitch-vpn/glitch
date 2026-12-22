// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/theme/glitch_colors.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_surface.dart';
import '../../core/ui/glyph_slot.dart';
import '../../core/ui/selectable_button_semantics.dart';
import '../../i18n/translations.g.dart';
import 'bottom_bar_motion.dart';
import 'shell_destination.dart';

/// F17: the floating bottom navigation. The accent indicator is one shape the
/// bar draws itself; the tabs are an icon row beneath it and a copy of that row
/// in `bg` above it, clipped to the indicator, so an icon changes colour
/// exactly where the indicator passes.
class GlitchBottomBar extends StatefulWidget {
  const GlitchBottomBar({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    this.inline = false,
    super.key,
  });

  /// The bar floats over the body, so a scrolling body has to end this far
  /// above the bottom: the pill plus its `spacing-xl` margin above and below.
  static const clearance = 120.0;

  /// The bar's measures for [destinations] at the current scale and language.
  static BottomBarGeometry geometryOf(
    BuildContext context,
    List<ShellDestination> destinations,
  ) {
    final tokens = context.tokens;
    final labels = [
      for (final destination in destinations)
        _labelWidth(
          destination.label(context.t),
          tokens.typography.labelS,
          Directionality.of(context),
        ),
    ];
    return BottomBarGeometry(labelWidths: labels, metrics: tokens.metrics);
  }

  // The bar paints its labels with the same unscaled TextPainter, so what it
  // measures is what it draws.
  static double _labelWidth(
    String text,
    TextStyle style,
    TextDirection direction,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;

  /// The bar stands in a row of its own, such as the tablet's band, and keeps
  /// no margin around its pill.
  final bool inline;

  @override
  State<GlitchBottomBar> createState() => _GlitchBottomBarState();
}

class _GlitchBottomBarState extends State<GlitchBottomBar>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  BottomBarPass? _pass;
  double _seconds = 0;

  // A pass starts when the build that began it is drawn, but the ticker's
  // clock starts in that build: a first frame that runs long would otherwise
  // be spent before the drop is seen. The first tick is the pass's zero.
  Duration? _firstTick;

  int get _selectedIndex => widget.destinations.indexOf(widget.selected);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void didUpdateWidget(GlitchBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected == oldWidget.selected) return;

    final geometry = _geometry(context);
    final from = _frame(
      geometry,
      oldWidget.destinations.indexOf(oldWidget.selected),
    );
    _pass = BottomBarPass(
      geometry: geometry,
      from: from,
      source: oldWidget.destinations.indexOf(oldWidget.selected),
      target: _selectedIndex,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
    );
    _seconds = 0;
    _firstTick = null;
    if (_ticker.isActive) _ticker.stop();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final pass = _pass;
    if (pass == null) return;
    final origin = _firstTick ??= elapsed;
    final seconds =
        (elapsed - origin).inMicroseconds / Duration.microsecondsPerSecond;
    if (seconds >= pass.duration) {
      _ticker.stop();
      setState(() => _pass = null);
      return;
    }
    setState(() => _seconds = seconds);
  }

  BottomBarGeometry _geometry(BuildContext context) =>
      GlitchBottomBar.geometryOf(context, widget.destinations);

  BottomBarFrame _frame(BottomBarGeometry geometry, int tab) =>
      _pass?.at(_seconds) ?? BottomBarFrame.rest(geometry, tab);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final geometry = _pass?.geometry ?? _geometry(context);
    final frame = _frame(geometry, _selectedIndex);
    final lefts = geometry.lefts(frame.widths);

    return Padding(
      padding:
          widget.inline
              ? EdgeInsets.zero
              : EdgeInsets.symmetric(
                horizontal: tokens.metrics.spacingMd,
                vertical: tokens.metrics.spacingXl,
              ),
      child: Center(
        child: SizedBox(
          width: geometry.barWidth(frame.widths),
          height: geometry.barHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.bg,
                    borderRadius: BorderRadius.circular(
                      tokens.metrics.roundPill,
                    ),
                    border: Border.all(color: colors.border, width: scale),
                    boxShadow: [tokens.effects.navigationPill],
                  ),
                ),
              ),
              Positioned(
                left: geometry.padding,
                top: (geometry.barHeight - geometry.itemHeight) / 2,
                child: Row(
                  children: [
                    for (
                      var tab = 0;
                      tab < widget.destinations.length;
                      tab++
                    ) ...[
                      if (tab > 0) SizedBox(width: geometry.gap),
                      _BottomBarItem(
                        destination: widget.destinations[tab],
                        selected: widget.destinations[tab] == widget.selected,
                        width: frame.widths[tab],
                        height: geometry.itemHeight,
                        onTap:
                            () => widget.onSelected(widget.destinations[tab]),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: BottomBarIndicatorPainter(
                      frame: frame,
                      lefts: lefts,
                      geometry: geometry,
                      colors: colors,
                      icons: [
                        for (final destination in widget.destinations)
                          destination.icon(tokens.icons),
                      ],
                      labels: [
                        for (final destination in widget.destinations)
                          destination.label(context.t),
                      ],
                      labelStyle: tokens.typography.labelS,
                      glyphSize: tokens.metrics.icon(
                        BottomBarGeometry.iconSize,
                      ),
                      textDirection: Directionality.of(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tab's touch target and its icon in `fg`. The selected tab's fill never
/// moves — the indicator is where you are, and the design draws no interactive
/// state on it; the others climb the surface ladder under the pointer, beneath
/// the indicator that travels over them.
class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.destination,
    required this.selected,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool selected;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final clear = colors.bg.withValues(alpha: 0);

    return SelectableButtonSemantics(
      label: destination.label(context.t),
      selected: selected,
      onTap: onTap,
      child: GlitchSurface(
        calm: clear,
        hovered: selected ? clear : colors.surface,
        pressed: selected ? clear : colors.surface2,
        // The indicator is accent blue, so the ring stands off it.
        focus: GlitchSurfaceFocus.outside,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(tokens.metrics.roundPill),
            ),
        child: SizedBox(
          width: width,
          height: height,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: tokens.metrics.spacingSm),
              child: GlyphSlot(
                icon: destination.icon(tokens.icons),
                size: BottomBarGeometry.iconSize,
                color: colors.fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The indicator, then the tabs again in `bg` inside it: each pill is filled
/// `accent-blue` and the icons and labels are redrawn over it, clipped to the
/// pill and to their own tab.
class BottomBarIndicatorPainter extends CustomPainter {
  const BottomBarIndicatorPainter({
    required this.frame,
    required this.lefts,
    required this.geometry,
    required this.colors,
    required this.icons,
    required this.labels,
    required this.labelStyle,
    required this.glyphSize,
    required this.textDirection,
  });

  final BottomBarFrame frame;
  final List<double> lefts;
  final BottomBarGeometry geometry;
  final GlitchColors colors;
  final List<IconData> icons;
  final List<String> labels;
  final TextStyle labelStyle;
  final double glyphSize;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final bounds = Offset.zero & size;

    for (final pill in frame.pills) {
      if (pill.opacity <= 0) continue;
      final shape = RRect.fromLTRBR(
        pill.left,
        centerY - pill.height / 2,
        pill.right,
        centerY + pill.height / 2,
        Radius.circular(pill.height / 2),
      );

      if (pill.opacity < 1) {
        canvas.saveLayer(
          bounds,
          Paint()..color = Color.fromRGBO(0, 0, 0, pill.opacity),
        );
      }
      canvas.drawRRect(shape, Paint()..color = colors.accentBlueFg);
      canvas.save();
      canvas.clipRRect(shape);
      for (var tab = 0; tab < icons.length; tab++) {
        _paintTab(canvas, tab, centerY);
      }
      canvas.restore();
      if (pill.opacity < 1) canvas.restore();
    }
  }

  void _paintTab(Canvas canvas, int tab, double centerY) {
    final scale = geometry.scale;
    final left = lefts[tab];
    final width = frame.widths[tab];
    final inset = geometry.itemPadding;
    final slot = BottomBarGeometry.iconSize * scale;

    canvas.save();
    canvas.clipRRect(
      RRect.fromLTRBR(
        left,
        centerY - geometry.itemHeight / 2,
        left + width,
        centerY + geometry.itemHeight / 2,
        Radius.circular(geometry.itemHeight / 2),
      ),
    );

    final icon = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icons[tab].codePoint),
        style: TextStyle(
          inherit: false,
          color: colors.bg,
          fontSize: glyphSize,
          fontFamily: icons[tab].fontFamily,
          package: icons[tab].fontPackage,
          height: 1,
          leadingDistribution: TextLeadingDistribution.even,
        ),
      ),
      textDirection: textDirection,
    )..layout();
    icon.paint(
      canvas,
      Offset(
        left + inset + slot / 2 - icon.width / 2,
        centerY - icon.height / 2,
      ),
    );

    final opacity = frame.labelOpacities[tab];
    if (opacity > 0) {
      final label = TextPainter(
        text: TextSpan(
          text: labels[tab],
          style: labelStyle.copyWith(
            color: colors.bg.withValues(alpha: opacity),
          ),
        ),
        textDirection: textDirection,
        maxLines: 1,
      )..layout();
      label.paint(
        canvas,
        Offset(
          left + inset + slot + geometry.iconLabelGap,
          centerY - label.height / 2,
        ),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BottomBarIndicatorPainter oldDelegate) =>
      oldDelegate.frame != frame ||
      oldDelegate.colors != colors ||
      oldDelegate.labels != labels;
}
