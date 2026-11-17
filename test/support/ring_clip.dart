// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

/// The rect the overlay ring of a control in a scroll view is cut to, in screen
/// space.
Rect ringClip(WidgetTester tester) {
  final clipped =
      find
          .ancestor(
            of: find.byType(GlitchFocusRing),
            matching: find.byType(ClipRect),
          )
          .first;
  return tester
      .widget<ClipRect>(clipped)
      .clipper!
      .getClip(tester.getSize(clipped));
}
