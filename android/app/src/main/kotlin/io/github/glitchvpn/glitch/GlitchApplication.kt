// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.Application

/**
 * Draws the tile and the shortcut as each process starts. A process that died could announce no phase,
 * so what it left in the shade and the launcher may still say on, and Android does not tell a tile it
 * restarts after a crash to listen.
 */
class GlitchApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        QuickActions.refresh(this)
    }
}
