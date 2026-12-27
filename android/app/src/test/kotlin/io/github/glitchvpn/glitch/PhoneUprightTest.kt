// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.pm.ActivityInfo
import org.junit.Assert.assertEquals
import org.junit.Test

class PhoneUprightTest {
    @Test
    fun aPhoneStaysUpright() {
        for (width in listOf(320f, 411.4f, 479.9f)) {
            assertEquals(ActivityInfo.SCREEN_ORIENTATION_PORTRAIT, orientationFor(width, television = false))
        }
    }

    @Test
    fun aTabletTurns() {
        for (width in listOf(480f, 600f, 800f)) {
            assertEquals(ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED, orientationFor(width, television = false))
        }
    }

    @Test
    fun aTelevisionIsNeverHeldUpright() {
        assertEquals(ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED, orientationFor(360f, television = true))
    }
}
