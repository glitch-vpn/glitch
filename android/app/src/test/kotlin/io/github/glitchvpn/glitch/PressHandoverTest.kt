// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.Intent
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class PressHandoverTest {
    private val sent = mutableListOf<String>()

    private fun started(
        link: String?,
        flags: Int = Intent.FLAG_ACTIVITY_NEW_TASK,
        restoredFrom: PressHandover<String>? = null,
    ) = PressHandover<String> { sent += it }.apply {
        activityStarted(link, flags, restored = restoredFrom != null, saved = restoredFrom?.waiting)
    }

    @Test
    fun aLinkThatStartedTheAppIsTakenOnce() {
        val activity = started(LINK)
        assertEquals(LINK, activity.takeWaiting())
        assertNull(activity.takeWaiting())
    }

    @Test
    fun aTakenLinkIsNotOfferedByTheActivityMadeAnew() {
        val first = started(LINK).apply { takeWaiting() }
        val second = started(LINK, restoredFrom = first)
        assertNull(second.takeWaiting())
        assertNull(started(LINK, restoredFrom = second).takeWaiting())
        assertEquals(emptyList<String>(), sent)
    }

    @Test
    fun aClosedAppOpenedFromRecentsOffersNoLink() {
        started(LINK).takeWaiting()
        val flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY
        assertNull(started(LINK, flags).takeWaiting())
    }

    @Test
    fun theSameLinkPressedAfterAndroidEndedTheAppIsOfferedAgain() {
        val first = started(LINK).apply { takeWaiting() }
        val second = started(LINK, restoredFrom = first)
        second.pressed(LINK)
        assertEquals(LINK, second.takeWaiting())
        assertEquals(emptyList<String>(), sent)
    }

    @Test
    fun theSameLinkPressedWhileTheAppRunsIsSentAgain() {
        val activity = started(LINK).apply { takeWaiting() }
        activity.pressed(LINK)
        activity.pressed(LINK)
        assertEquals(listOf(LINK, LINK), sent)
        assertNull(started(LINK, restoredFrom = activity).takeWaiting())
    }

    @Test
    fun aLinkPressedBeforeDartListensWaitsForIt() {
        val activity = started(null)
        activity.pressed(LINK)
        assertEquals(emptyList<String>(), sent)
        assertEquals(LINK, activity.takeWaiting())
    }

    @Test
    fun theFirstLinkOfSeveralBeforeDartListensFollowsTheLast() {
        val activity = started(LINK)
        listOf(LINK, "glitch://second", "glitch://third").forEach(activity::pressed)
        assertEquals("glitch://third", activity.takeWaiting())
        assertEquals(emptyList<String>(), sent)
        activity.sendOvertaken()
        activity.sendOvertaken()
        assertEquals(listOf(LINK), sent)
    }

    @Test
    fun aLinkPressedTwiceBeforeDartListensComesOnce() {
        val activity = started(LINK)
        activity.pressed(LINK)
        assertEquals(LINK, activity.takeWaiting())
        activity.sendOvertaken()
        assertEquals(emptyList<String>(), sent)
    }

    @Test
    fun aLinkDartHadNoTimeToTakeOutlivesTheActivity() {
        val pressedAtStart = started(LINK)
        assertEquals(LINK, started(LINK, restoredFrom = pressedAtStart).takeWaiting())
        val pressedLater = started(null).apply { pressed(LINK) }
        assertEquals(LINK, started(null, restoredFrom = pressedLater).takeWaiting())
    }

    private companion object {
        const val LINK = "glitch://import/aHR0cHM6Ly9zdWIuZXhhbXBsZS5pbnZhbGlk"
    }
}
