// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.pm.ActivityInfo
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class PhoneUprightTest {
    private val upright = ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
    private val asTheSystemSays = ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED

    @Test
    fun aPhoneStaysUprightHoweverItsDisplayIsMeasured() {
        // 411 by 914 dp.
        assertEquals(upright, orientationFor(1080, 2400, 2.625f, television = false))
        assertEquals(upright, orientationFor(2400, 1080, 2.625f, television = false))
        // 479 dp and a fraction.
        assertEquals(upright, orientationFor(1079, 2400, 2.25f, television = false))
    }

    @Test
    fun aTabletTurns() {
        // 480 dp: the pixels of the phones above at a lower density.
        assertEquals(asTheSystemSays, orientationFor(1080, 2400, 2.25f, television = false))
        assertEquals(asTheSystemSays, orientationFor(2560, 1600, 2f, television = false))
    }

    @Test
    fun aTelevisionIsNeverHeldUpright() {
        assertEquals(asTheSystemSays, orientationFor(1280, 720, 2f, television = true))
    }

    // No activity runs in a JVM test, so what it calls and measures is read off its source.
    private val activity = File("src/main/kotlin/io/github/glitchvpn/glitch/MainActivity.kt").readText()

    private fun bodyOf(function: String): String =
        activity.substringAfter("fun $function(").substringBefore("\n    }")

    @Test
    fun theActivityAsksAtItsStartAndWhenTheDisplayChanges() {
        assertTrue("holdUpright()" in bodyOf("onCreate"))
        assertTrue("holdUpright()" in bodyOf("onConfigurationChanged"))
    }

    @Test
    fun theWholeDisplayIsMeasuredNotASplitWindow() {
        val measure = bodyOf("holdUpright")
        assertTrue("maximumWindowMetrics" in measure)
        assertTrue("getRealSize" in measure)
        assertFalse("currentWindowMetrics" in measure)
        assertFalse("smallestScreenWidthDp" in measure)
    }
}
