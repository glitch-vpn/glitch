// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/animation.dart';

/// F1's state transition: 200ms ease, for a button's fill, shadow and label.
abstract final class GlitchMotion {
  static const buttonStateDuration = Duration(milliseconds: 200);
  static const buttonStateCurve = Curves.ease;
}
