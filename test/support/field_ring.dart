// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

/// The opacity of the focus ring the one [GlitchField] on screen draws: 1
/// while it shows, 0 while it is hidden.
double fieldRingOpacity(WidgetTester tester) =>
    tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.descendant(
              of: find.byType(GlitchField),
              matching: find.byType(GlitchFocusRing),
            ),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
