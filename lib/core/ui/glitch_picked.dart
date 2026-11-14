// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';

import '../theme/glitch_colors.dart';

/// The picked green of a control that is one choice of a set: a segment, a
/// filter chip, the Automatic chip, a chosen rule type. A selected row is never
/// this; it takes a neutral fill. The pages' `PICKED`.
///
/// A component look, not a token: `PICKED` combines three colour tokens for one
/// state of one kind of control.
class GlitchPicked {
  GlitchPicked(GlitchColors colors)
    : fill = colors.accentBgGreen,
      ring = colors.accentGreenFg,
      text = colors.accentGreenFg;

  final Color fill;
  final Color ring;
  final Color text;
}
