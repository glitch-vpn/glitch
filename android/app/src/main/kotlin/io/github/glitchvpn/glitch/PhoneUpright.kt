// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.pm.ActivityInfo
import kotlin.math.min

/**
 * The smallest width of a tablet's screen, in dp. `ShellMode.tabletMinimum.height` in
 * `lib/core/layout/shell_mode.dart` is the same number.
 */
private const val TABLET_SMALLEST_WIDTH_DP = 480

/**
 * The orientation the app asks Android for: a phone keeps it upright however the phone is held, a
 * tablet, an unfolded foldable among them, and a television turn it as the system says. In split
 * screen and in a freeform window Android shapes the window whatever is asked.
 */
fun orientationFor(displayWidth: Int, displayHeight: Int, density: Float, television: Boolean): Int =
    if (!television && min(displayWidth, displayHeight) / density < TABLET_SMALLEST_WIDTH_DP) {
        ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
    } else {
        ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
    }
