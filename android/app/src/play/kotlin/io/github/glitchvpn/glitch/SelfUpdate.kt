// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.Activity
import io.flutter.plugin.common.BinaryMessenger

/** Google Play builds never self-update; the self-update channel is absent there. */
object SelfUpdate {
    fun register(activity: Activity, messenger: BinaryMessenger): AutoCloseable = AutoCloseable {}
}
