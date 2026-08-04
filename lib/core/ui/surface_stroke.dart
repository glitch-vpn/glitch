import 'package:flutter/painting.dart';

import '../theme/glitch_colors.dart';
import 'glitch_surface.dart';

Color surfaceStroke(GlitchColors colors, GlitchSurfaceState state) =>
    state == GlitchSurfaceState.pressed ? colors.mutedFg : colors.border;
