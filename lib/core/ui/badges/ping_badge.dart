// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../theme/glitch_colors.dart';
import '../../theme/glitch_tokens.dart';

enum PingGrade {
  low,
  medium,
  high,
  unknown;

  /// The design names the grades but not their boundaries; these are ours.
  static const lowCeilingMs = 150;
  static const mediumCeilingMs = 500;

  static PingGrade forLatency(int? milliseconds) {
    if (milliseconds == null || milliseconds < 0) return unknown;
    if (milliseconds <= lowCeilingMs) return low;
    if (milliseconds <= mediumCeilingMs) return medium;
    return high;
  }
}

class PingBadge extends StatelessWidget {
  const PingBadge({required this.milliseconds, super.key});

  final int? milliseconds;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final grade = PingGrade.forLatency(milliseconds);
    final colors = tokens.colors;

    // A second copy of K8's ping colours beside [pingGradeColor], which draws
    // the worst grade and an unmeasured server in `danger` as K8 does.
    final color = switch (grade) {
      PingGrade.low => colors.accentGreen,
      PingGrade.medium => colors.accentYellow,
      PingGrade.high => colors.accentPink,
      PingGrade.unknown => colors.accentPink,
    };

    if (grade == PingGrade.unknown) {
      return Text('n/a', style: tokens.typography.codeS.copyWith(color: color));
    }

    return Text.rich(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      TextSpan(
        style: tokens.typography.codeS.copyWith(color: color),
        children: [
          TextSpan(text: '$milliseconds'),
          TextSpan(text: 'ms', style: TextStyle(color: colors.mutedFg)),
        ],
      ),
    );
  }
}

/// K8's ping colour. An unmeasured server reads as the worst grade, since
/// neither can be trusted to carry traffic. [PingBadge] holds a second copy.
Color pingGradeColor(GlitchColors colors, PingGrade grade) => switch (grade) {
  PingGrade.low => colors.accentGreen,
  PingGrade.medium => colors.accentYellow,
  PingGrade.high || PingGrade.unknown => colors.danger,
};
