// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'measure_line_width.dart';

/// F5's warning in the content: `accent-bg-yellow` with a ring and a
/// `warning` icon in `warning-mark`, before a few words of `body-s` in
/// `warning-fg`.
class GlitchContentWarning extends StatelessWidget {
  const GlitchContentWarning({
    required this.text,
    this.detail,
    this.onTap,
    super.key,
  });

  final String text;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final yellow = tokens.colors.warningMark;

    final radius = BorderRadius.circular(metrics.roundCard);
    final style = tokens.typography.bodyS.copyWith(
      color: tokens.colors.warningFg,
    );
    final message = Text(text, style: style);
    const warningSize = 16.0;
    const chevronSize = GlitchMetrics.chevronGlyphSize;
    Widget row(Widget body, {bool compact = false, Widget? trail}) => Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        compact ? metrics.spacingXs : metrics.spacingSm,
        metrics.spacingSm,
        compact ? metrics.spacing2xs : metrics.spacingSm,
        metrics.spacingSm,
      ),
      child: Row(
        spacing: compact ? metrics.spacing2xs : metrics.spacingXs,
        children: [
          GlyphSlot(
            icon: tokens.icons.warning,
            size: warningSize,
            color: yellow,
          ),
          Expanded(child: body),
          if (trail != null) trail,
        ],
      ),
    );

    final content = switch (detail) {
      null => row(message),
      final words => LayoutBuilder(
        builder: (context, constraints) {
          // Pay for the chevron out of the gaps if it would wrap the warning.
          final width =
              constraints.maxWidth -
              2 * metrics.spacingSm -
              warningSize * metrics.scale -
              metrics.spacingXs;
          final end = measureLastLineWidth(context, text, style, width);
          final space = width - end - metrics.spacingXs;
          final opens = onTap != null;
          final compact =
              opens &&
              measureLineWidth(context, text, style) +
                      metrics.spacingXs +
                      chevronSize * metrics.scale >
                  width;
          final trail =
              opens
                  ? GlyphSlot(
                    icon: tokens.icons.expand,
                    size: chevronSize,
                    color: tokens.colors.mutedFg,
                  )
                  : null;
          if (!opens && space < measureLineWidth(context, '…', style)) {
            return row(message, compact: true, trail: Text('…', style: style));
          }
          return row(
            Stack(
              children: [
                message,
                PositionedDirectional(
                  start:
                      end + (compact ? metrics.spacing2xs : metrics.spacingXs),
                  end: 0,
                  bottom: 0,
                  child: Text(
                    words,
                    style: style,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            compact: compact,
            trail: trail,
          );
        },
      ),
    };
    final fill = tokens.colors.accentBgYellow;
    BoxDecoration decoration(Color color) =>
        BoxDecoration(color: color, borderRadius: radius);
    return Semantics(
      container: true,
      button: onTap == null ? null : true,
      child:
          onTap == null
              ? DecoratedBox(
                decoration: decoration(fill).copyWith(
                  border: Border.all(color: yellow, width: metrics.scale),
                ),
                child: content,
              )
              : GlitchSurface(
                calm: fill,
                hovered: tokens.colors.surface2,
                pressed: tokens.colors.surface3,
                onTap: onTap,
                ring: yellow,
                decoration: (color, _) => decoration(color),
                child: content,
              ),
    );
  }
}
