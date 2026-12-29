// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.Application

/**
 * Applies the launcher identity before a headless start can post. Redraws the tile and shortcut
 * because a crashed process can leave them showing a connection that has ended.
 */
class GlitchApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        LauncherDisguise(this).refresh()
    }
}
