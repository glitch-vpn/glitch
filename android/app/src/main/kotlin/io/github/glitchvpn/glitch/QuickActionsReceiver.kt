// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.glitch_vpn.core.GlitchVpnService

/**
 * Brings the tile and the shortcut to the tunnel's state when the plugin announces a change of its phase,
 * after whatever ended or began the session, with no interface alive; and after a restart of the device
 * and an update, when the shortcut may carry the word of the state before.
 */
class QuickActionsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        when (intent?.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            GlitchVpnService.ACTION_SESSION_PHASE -> QuickActions.refresh(context)
        }
    }
}
