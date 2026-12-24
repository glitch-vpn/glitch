// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.Intent

/**
 * Hands each link that opened the app to Dart once. Android starts an activity it makes anew with the
 * intent of its first start, so that intent's link counts only when somebody pressed it just now. A
 * link waits here until Dart asks for it, since the engine drops what is sent before Dart runs.
 */
class LinkHandover(private val sendToDart: (String) -> Unit) {
    /** The link Dart has not asked for yet; it goes into the activity's saved state. */
    var waiting: String? = null
        private set
    private var dartAsked = false

    /**
     * An activity starts with [launchLink] and [launchFlags] of its intent. [restored] says it is made
     * anew from a saved state, which held [savedLink].
     */
    fun activityStarted(launchLink: String?, launchFlags: Int, restored: Boolean, savedLink: String?) {
        val openedFromRecents = launchFlags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        waiting = when {
            restored -> savedLink
            openedFromRecents -> null
            else -> launchLink
        }
    }

    /** A link pressed while the activity exists, whether or not Dart runs yet. */
    fun linkPressed(link: String) {
        if (dartAsked) sendToDart(link) else waiting = link
    }

    /** Dart asks once it listens; every later link is sent to it. */
    fun takeWaiting(): String? {
        dartAsked = true
        return waiting.also { waiting = null }
    }
}
