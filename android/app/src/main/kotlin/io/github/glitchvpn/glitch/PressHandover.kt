// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.Intent

/**
 * Hands what each press outside opened the app with to Dart once: a link, or a notice of the shade.
 * Android starts an activity it makes anew with the intent of its first start, so what that intent
 * carries counts only when somebody pressed it just now. It waits here until Dart asks for it, since
 * the engine drops what is sent before Dart runs.
 */
class PressHandover<T : Any>(private val sendToDart: (T) -> Unit) {
    /** What Dart has not asked for yet; it goes into the activity's saved state. */
    var waiting: T? = null
        private set
    /** The first press that a later one took the place of before Dart asked. */
    private var overtaken: T? = null
    private var dartAsked = false

    /**
     * An activity starts with what its intent carries, [launch], and the intent's [launchFlags].
     * [restored] says it is made anew from a saved state, which held [saved].
     */
    fun activityStarted(launch: T?, launchFlags: Int, restored: Boolean, saved: T?) {
        val openedFromRecents = launchFlags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        waiting = when {
            restored -> saved
            openedFromRecents -> null
            else -> launch
        }
    }

    /** A press while the activity exists, whether or not Dart runs yet. */
    fun pressed(carried: T) {
        if (dartAsked) return sendToDart(carried)
        if (carried != waiting) overtaken = overtaken ?: waiting
        waiting = carried
    }

    /** Dart asks once it listens; what every later press carries is sent to it. */
    fun takeWaiting(): T? {
        dartAsked = true
        return waiting.also { waiting = null }
    }

    /** Sends [overtaken] once Dart has what [takeWaiting] gave it, so that it is answered too. */
    fun sendOvertaken() {
        overtaken?.let(sendToDart)
        overtaken = null
    }
}
