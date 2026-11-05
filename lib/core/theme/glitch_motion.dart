// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/animation.dart';

/// A control's state transition (F1, F3's hover): a fill, a shadow, a ring and
/// a label.
abstract final class GlitchMotion {
  static const stateDuration = Duration(milliseconds: 200);
  static const stateCurve = Curves.ease;

  /// With reduced motion every shift and scale becomes an opacity change of
  /// this length (F11, F14, F16, F17).
  static const reducedDuration = Duration(milliseconds: 150);

  /// The curve of F14's drawer, F16's press and F17's flow.
  static const sharedCurve = Cubic(0.32, 0.72, 0, 1);

  /// The damped spring of F16 and F17, ζ 0.6 and ω 16.
  static const spring = SpringDescription(
    mass: 1,
    stiffness: 256,
    damping: 19.2,
  );
}
