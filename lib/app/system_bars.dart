// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/glitch_tokens.dart';

/// Draws under Android's system bars. Below Android 15 the window otherwise
/// ends above the navigation bar and the system paints it its own colour.
Future<void> drawUnderSystemBars() async {
  if (defaultTargetPlatform != TargetPlatform.android) return;
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
}

/// A transparent navigation bar over the app, its icons dark on a light
/// `surface` and light on a dark one. The status bar is left to the screens:
/// `GlitchPushedScreen` sets it.
class GlitchNavigationBar extends StatelessWidget {
  const GlitchNavigationBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final onDarkSurface =
        ThemeData.estimateBrightnessForColor(context.tokens.colors.surface) ==
        Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness:
            onDarkSurface ? Brightness.light : Brightness.dark,
      ),
      child: child,
    );
  }
}
