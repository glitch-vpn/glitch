// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.process_end

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Every engine registers this plugin, including one the activity does not
// configure. The boot count and the process id stored here are what a later
// launch matches against that process's exit. A takeover is stored until a
// tunnel starts or the interface shows it. The same channel name is
// `processEndChannel` in `process_end.dart`.
class ProcessEndPlugin : FlutterPlugin {
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        val appContext = binding.applicationContext
        channel.setMethodCallHandler { call, result -> onCall(call, result, appContext) }
        this.channel = channel
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result, context: Context) {
        when (call.method) {
            "rememberBoot" -> {
                rememberBoot(context)
                result.success(null)
            }
            "read" -> result.success(read(context))
            "noteTaken" -> {
                noteTaken(context)
                result.success(null)
            }
            "forgetTaken" -> {
                forgetTaken(context)
                result.success(null)
            }
            "takeTaken" -> result.success(takeTaken(context))
            else -> result.notImplemented()
        }
    }

    private fun rememberBoot(context: Context) {
        val boot = Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, -1)
        // apply() returns before the disk write. A connect must not wait on it.
        // A tunnel this app starts is not a takeover left to announce.
        preferences(context)
            .edit()
            .putInt(BOOT_COUNT, boot)
            .putInt(PROCESS_ID, Process.myPid())
            .putBoolean(TAKEN, false)
            .apply()
    }

    private fun read(context: Context): Map<String, Any?> {
        val stored = preferences(context)
        val currentBoot = Settings.Global.getInt(
            context.contentResolver,
            Settings.Global.BOOT_COUNT,
            -1,
        )
        val facts = mutableMapOf<String, Any?>(
            "currentBootCount" to bootOrAbsent(currentBoot),
            "recordedBootCount" to bootOrAbsent(stored.getInt(BOOT_COUNT, -1)),
            "currentProcessId" to Process.myPid(),
            "recordedProcessId" to processIdOrAbsent(stored.getInt(PROCESS_ID, -1)),
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val exits = manager.getHistoricalProcessExitReasons(context.packageName, 0, 16)
            facts["available"] = true
            facts["exits"] = exits.map { exit ->
                mapOf("processId" to exit.pid, "reason" to exit.reason)
            }
        } else {
            facts["available"] = false
            facts["exits"] = emptyList<Map<String, Int>>()
        }
        return facts
    }

    private fun noteTaken(context: Context) {
        preferences(context).edit().putBoolean(TAKEN, true).apply()
    }

    private fun forgetTaken(context: Context) {
        preferences(context).edit().putBoolean(TAKEN, false).apply()
    }

    private fun takeTaken(context: Context): Boolean {
        val stored = preferences(context)
        val taken = stored.getBoolean(TAKEN, false)
        if (taken) stored.edit().putBoolean(TAKEN, false).apply()
        return taken
    }

    private fun preferences(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun bootOrAbsent(value: Int): Int? = if (value < 0) null else value

    private fun processIdOrAbsent(value: Int): Int? = if (value <= 0) null else value

    companion object {
        const val CHANNEL = "io.github.glitchvpn/process"
        private const val PREFS = "process_end"
        private const val BOOT_COUNT = "boot_count"
        private const val PROCESS_ID = "process_id"
        private const val TAKEN = "taken"
    }
}
