// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.Intent
import io.flutter.BuildConfig

/**
 * What the app answers of the [intent] that opened it: the action, its link, the notice tapped and the wish to
 * see Home. The activity keeps this one in the intent's place, so that a release starts the same whoever opens
 * it. The other builds take the switches of Flutter's tools from the extras.
 */
internal fun answeredIntent(intent: Intent): Intent {
    if (!BuildConfig.RELEASE) return intent
    val answered = Intent(intent.action, intent.data).setFlags(intent.flags)
    // Extras that do not read bring neither: the app opens as from the launcher.
    val (noticeId, showHome) = readOrNull {
        intent.getIntExtra(Notices.EXTRA_NOTICE_ID, 0) to
            intent.getBooleanExtra(QuickActions.EXTRA_SHOW_HOME, false)
    } ?: return answered
    return answered
        .putExtra(Notices.EXTRA_NOTICE_ID, noticeId)
        .putExtra(QuickActions.EXTRA_SHOW_HOME, showHome)
}

/** What [read] makes of a parcel another app filled, or null where it fails, in whatever way it does. */
internal fun <T : Any> readOrNull(read: () -> T): T? =
    try {
        read()
    } catch (unreadable: Throwable) {
        null
    }

/** The same number is `maximumIncomingLinkLength` in `incoming_link.dart`, which refuses a longer link. */
internal const val MAXIMUM_LINK_LENGTH = 64 * 1024

/** What of a [waiting] link goes into the activity's saved state. */
internal fun linkToSave(waiting: String?): String? = waiting?.takeIf { it.length <= MAXIMUM_LINK_LENGTH }
