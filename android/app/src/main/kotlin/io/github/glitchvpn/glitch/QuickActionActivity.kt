// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.Activity
import android.os.Bundle

/**
 * What the launcher's shortcut starts: a launcher can only start an activity, so this one acts and
 * finishes at once, with no window. It is not exported, so the launcher alone reaches it.
 */
class QuickActionActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        QuickActions.runShortcut(this, intent.getBooleanExtra(QuickActions.EXTRA_CONNECT, false))
        finish()
    }
}
