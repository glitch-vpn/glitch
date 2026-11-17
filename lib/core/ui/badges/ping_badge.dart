// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../i18n/translations.g.dart';
import '../../theme/glitch_colors.dart';
import '../../theme/glitch_tokens.dart';

enum PingGrade {
  low,
  medium,
  high,
  unknown;

  /// K8's boundaries: green up to 150, yellow up to 500, `danger` above.
  static const lowCeilingMs = 150;
  static const mediumCeilingMs = 500;

  static PingGrade forLatency(int? milliseconds) {
    if (milliseconds == null || milliseconds < 0) return unknown;
    if (milliseconds <= lowCeilingMs) return low;
    if (milliseconds <= mediumCeilingMs) return medium;
    return high;
  }
}

/// K8's ping: the number in its grade's colour and the unit in `muted-fg`, or
/// `n/a` in `danger` for a server that was not measured.
class PingBadge extends StatelessWidget {
  /// The height of the loader that stands in a ping's place while it is measured.
  static const loaderHeight = 12.0;

  const PingBadge({
    required this.milliseconds,
    this.showUnit = true,
    super.key,
  });

  final int? milliseconds;

  /// The servers table heads its column with the unit, so its cells are the
  /// number alone.
  final bool showUnit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.ping;
    final grade = PingGrade.forLatency(milliseconds);
    final style = tokens.typography.codeS.copyWith(
      color: pingGradeColor(colors, grade),
    );

    if (grade == PingGrade.unknown) {
      return Text(labels.unavailable, maxLines: 1, style: style);
    }

    return Text.rich(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      TextSpan(
        style: style,
        children: [
          TextSpan(text: '$milliseconds'),
          if (showUnit)
            TextSpan(
              text: labels.unit,
              style: TextStyle(color: colors.mutedFg),
            ),
        ],
      ),
    );
  }
}

/// K8's ping colour. An unmeasured server reads as the worst grade, since
/// neither can be trusted to carry traffic.
Color pingGradeColor(GlitchColors colors, PingGrade grade) => switch (grade) {
  PingGrade.low => colors.accentGreenFg,
  PingGrade.medium => colors.warningFg,
  PingGrade.high || PingGrade.unknown => colors.dangerFg,
};
