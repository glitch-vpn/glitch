// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/measure_line_width.dart';
import '../../../../core/ui/tv_running_text.dart';

/// The heading gives the open pool's name the full column above its facts.
class TvPaneHead extends StatelessWidget {
  const TvPaneHead({
    required this.name,
    required this.facts,
    this.running = false,
    super.key,
  });

  final String name;
  final List<Widget> facts;

  /// A long provider name can run while either of the pool actions has focus.
  final bool running;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final titleStyle = tokens.typography.title;
    final factLine = lineHeightOf(context, tokens.typography.bodyS);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacing2xs,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: metrics.control),
          child: Padding(
            padding: EdgeInsets.only(
              top: (metrics.control - lineHeightOf(context, titleStyle)) / 2,
            ),
            child: _HeadName(
              name,
              running: running,
              style: titleStyle.copyWith(color: tokens.colors.fg),
            ),
          ),
        ),
        // A fact that does not fit wraps to a line the clip hides, so what is
        // left out is the end of the line, as K4's bar shortens.
        ClipRect(
          child: SizedBox(
            height: factLine,
            child: Wrap(
              spacing: metrics.spacingLg,
              runSpacing: factLine,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: facts,
            ),
          ),
        ),
      ],
    );
  }
}

/// The head's name: two lines, and past them the second line is a running text
/// under a fixed first line, so it runs while [running] and is cut with an
/// ellipsis otherwise.
class _HeadName extends StatelessWidget {
  const _HeadName(this.name, {required this.running, required this.style});

  final String name;
  final bool running;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: name,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          locale: locale,
          textDirection: direction,
          textScaler: textScaler,
        )..layout(maxWidth: constraints.maxWidth);
        final lines = painter.computeLineMetrics();
        final firstLineEnd =
            painter
                .getLineBoundary(
                  painter.getPositionForOffset(
                    Offset(0, lines.first.height / 2),
                  ),
                )
                .end;
        painter.dispose();
        if (lines.length <= 2) {
          return Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name.substring(0, firstLineEnd).trimRight(),
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: style,
            ),
            TvRunningText(
              name.substring(firstLineEnd).trimLeft(),
              running: running,
              style: style,
            ),
          ],
        );
      },
    );
  }
}
