// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.Activity
import android.app.ActivityManager
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import com.glitch_vpn.core.GlitchVpnService
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class LauncherDisguise(private val context: Context) {
    private val identities = mapOf("glitch" to "Glitch", "weather" to "Weather", "camera" to "Camera")
    private val preferences = context.getSharedPreferences("launcher_disguise", Context.MODE_PRIVATE)
    private val manager = context.packageManager

    fun register(engine: FlutterEngine) {
        // Dart uses launcherChannel in platform_channels.dart and LauncherIdentity.
        MethodChannel(engine.dartExecutor.binaryMessenger, "io.github.glitchvpn/launcher")
            .setMethodCallHandler { call, result ->
                try {
                    val identity = when (call.method) {
                        "isDisguised" -> return@setMethodCallHandler result.success(isDisguised())
                        "getIdentity" -> currentIdentity()
                        "setIdentity" -> call.arguments as? String
                        else -> return@setMethodCallHandler result.notImplemented()
                    }
                    if (identity == null || identity !in identities) {
                        result.error("invalid_identity", null, null)
                        return@setMethodCallHandler
                    }
                    try {
                        select(identity)
                    } finally {
                        refresh(changing = call.method == "setIdentity")
                    }
                    result.success(identity)
                } catch (error: RuntimeException) {
                    result.error("launcher_unavailable", null, null)
                }
            }
    }

    private fun component(identity: String) =
        ComponentName(context.packageName, "${context.packageName}.launcher.${identities.getValue(identity)}")

    private fun enabled(identity: String): Boolean =
        when (manager.getComponentEnabledSetting(component(identity))) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> identity == "glitch"
            else -> false
        }

    fun isDisguised(): Boolean = currentIdentity() != "glitch"

    @Suppress("DEPRECATION")
    fun refresh(changing: Boolean = false) {
        val disguised = try {
            isDisguised()
        } catch (_: RuntimeException) {
            true
        }
        // The session label is proxy.mode.vpn in every locale, also before Flutter starts.
        val neutralName = "VPN"
        GlitchVpnService.setNeutralSessionName(if (disguised) neutralName else null)
        QuickActions.refresh(context)
        try {
            if (changing && context is Activity) context.setTaskDescription(ActivityManager.TaskDescription(label()))
            if (!disguised && !changing) return
            val system = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (disguised) {
                // App notices and failed connects have tags. The live service has none.
                for (notice in system.activeNotifications) {
                    if (notice.tag != null) system.cancel(notice.tag, notice.id)
                }
            }
            // A start before Flutter supplies its words can leave the fallback channel behind.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val channel = system.getNotificationChannel(Notices.STATUS_CHANNEL) ?: return
                val appName = context.getString(R.string.app_name)
                if (channel.name.toString() == (if (disguised) appName else neutralName)) {
                    channel.name = if (disguised) neutralName else appName
                    system.createNotificationChannel(channel)
                }
            }
        } catch (_: RuntimeException) {
            Log.w("LauncherDisguise", "Could not refresh system labels")
        }
    }

    /** The name the launcher shows for the entry in force, the app's own where none is disguised. */
    fun label(): String = try {
        manager.getActivityInfo(component(currentIdentity()), 0).loadLabel(manager).toString()
    } catch (error: PackageManager.NameNotFoundException) {
        ""
    }

    private fun currentIdentity(): String {
        val saved = preferences.getString("identity", "glitch")
        return identities.keys.firstOrNull { it == saved && enabled(it) }
            ?: identities.keys.firstOrNull(::enabled)
            ?: "glitch"
    }

    private fun select(identity: String) {
        // Enable the replacement before disabling anything, even when repairing an interrupted switch.
        manager.setComponentEnabledSetting(
            component(identity), PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP
        )
        check(enabled(identity))
        check(preferences.edit().putString("identity", identity).commit())
        for (other in identities.keys.filter { it != identity }) {
            manager.setComponentEnabledSetting(
                component(other), PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP
            )
        }
    }
}
