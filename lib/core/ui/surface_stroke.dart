// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';

import '../theme/glitch_colors.dart';
import 'glitch_surface.dart';

Color surfaceStroke(GlitchColors colors, GlitchSurfaceState state) =>
    state == GlitchSurfaceState.pressed ? colors.mutedFg : colors.border;
