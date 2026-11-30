// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/glitch_tokens.dart';

/// A transparent status bar over a header drawn in `surface`, its icons light
/// on a dark `surface` and dark on a light one.
class GlitchStatusBar extends StatelessWidget {
  const GlitchStatusBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final onDarkSurface =
        ThemeData.estimateBrightnessForColor(context.tokens.colors.surface) ==
        Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            onDarkSurface ? Brightness.light : Brightness.dark,
        statusBarBrightness: onDarkSurface ? Brightness.dark : Brightness.light,
      ),
      child: child,
    );
  }
}
