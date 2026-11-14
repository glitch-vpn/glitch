// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui';

import '../format/deadline.dart';
import '../format/subscription_usage.dart';
import '../theme/glitch_colors.dart';

/// The colour a deadline's tone is drawn in.
Color deadlineToneColor(GlitchColors colors, DeadlineTone tone) =>
    switch (tone) {
      DeadlineTone.calm => colors.mutedFg,
      DeadlineTone.warning => colors.warningFg,
      DeadlineTone.danger => colors.dangerFg,
    };

/// The colour of a traffic bar at the rung its allowance is on.
Color usageToneColor(GlitchColors colors, UsageTone tone) => switch (tone) {
  UsageTone.spent => colors.danger,
  UsageTone.nearlySpent => colors.accentYellow,
  UsageTone.calm => colors.accentGreen,
};

/// The colour of a traffic bar's figures at the same rung; [calm] replaces the
/// bar's green where the figures stay quiet until the allowance runs low.
Color usageFiguresColor(GlitchColors colors, UsageTone tone, {Color? calm}) =>
    switch (tone) {
      UsageTone.spent => colors.dangerFg,
      UsageTone.nearlySpent => colors.warningFg,
      UsageTone.calm => calm ?? colors.accentGreenFg,
    };
