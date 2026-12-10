// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/// Why the previous process ended, and the boot count stored while a tunnel was up.
/// The same channel name is `processChannel` in `process_end.dart`.
internal object ProcessEnd {
    private const val CHANNEL = "io.github.glitchvpn/process"
    private const val PREFS = "process_end"
    private const val BOOT_COUNT = "boot_count"

    fun register(messenger: BinaryMessenger, context: Context) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "rememberBoot" -> {
                    rememberBoot(context)
                    result.success(null)
                }
                "read" -> result.success(read(context))
                else -> result.notImplemented()
            }
        }
    }

    private fun rememberBoot(context: Context) {
        val boot = Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, -1)
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putInt(BOOT_COUNT, boot)
            .commit()
    }

    private fun read(context: Context): Map<String, Any?> {
        val current = Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, -1)
        val recorded = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getInt(BOOT_COUNT, -1)
        val facts = mutableMapOf<String, Any?>(
            "currentBootCount" to bootOrAbsent(current),
            "recordedBootCount" to bootOrAbsent(recorded),
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val exits = manager.getHistoricalProcessExitReasons(context.packageName, 0, 16)
            val main = exits.firstOrNull { it.processName == context.packageName }
            facts["available"] = true
            facts["reason"] = main?.reason
        } else {
            facts["available"] = false
            facts["reason"] = null
        }
        return facts
    }

    private fun bootOrAbsent(value: Int): Int? = if (value < 0) null else value
}
