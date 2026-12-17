// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../theme/glitch_tokens.dart';

/// Whether a search of [minimumSearch] (in design pixels) still fits on a line
/// of [maxWidth] beside a lead of [leadWidth] and, where there is one, a
/// trailing group of [trailingWidth], a gap apart. A toolbar that answers no
/// gives the search a line of its own.
bool searchFitsBeside(
  BuildContext context, {
  required double maxWidth,
  required double leadWidth,
  required double minimumSearch,
  double? trailingWidth,
}) {
  final metrics = context.tokens.metrics;
  final gap = metrics.spacingSm;
  final trailingRoom = trailingWidth == null ? 0 : gap + trailingWidth;
  return leadWidth + gap + minimumSearch * metrics.scale + trailingRoom <=
      maxWidth;
}
