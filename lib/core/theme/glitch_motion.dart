// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/animation.dart';

/// A control's state transition (F1, F3's hover): a fill, a shadow, a ring and
/// a label.
abstract final class GlitchMotion {
  static const stateDuration = Duration(milliseconds: 200);
  static const stateCurve = Curves.ease;
}
