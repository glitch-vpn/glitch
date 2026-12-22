// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.PersistableBundle
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Copies a text marked as sensitive, which Android 13 and later leaves out of the copy's preview. */
class SecretClipboard(private val context: Context) {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            val text = call.arguments as? String
            if (call.method != "copy" || text == null) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val clip = ClipData.newPlainText(null, text)
            clip.description.extras = PersistableBundle().apply {
                putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
            }
            context.getSystemService(ClipboardManager::class.java).setPrimaryClip(clip)
            result.success(null)
        }
    }

    companion object {
        /** `secretClipboardChannel` in `lib/core/utils/platform_channels.dart`. */
        const val CHANNEL = "io.github.glitchvpn/secret_clipboard"
    }
}
