// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

/// F1's focus ring, as `GlitchFocusRing` draws it around a control and inside
/// one: a box with a [GlitchFocusRing.width] border in `accent-blue`. Only
/// [within] is searched, the whole tree when it is left out.
Finder focusRing({Finder? within, ThemeVariant variant = ThemeVariant.dark}) {
  final blue = GlitchColors.of(variant).accentBlue;
  final ring = find.byWidgetPredicate((widget) {
    if (widget is! DecoratedBox) return false;
    final decoration = widget.decoration;
    if (decoration is! BoxDecoration) return false;
    final border = decoration.border;
    return border != null &&
        border.top.color == blue &&
        border.top.width == GlitchFocusRing.width;
  });

  return within == null ? ring : find.descendant(of: within, matching: ring);
}
