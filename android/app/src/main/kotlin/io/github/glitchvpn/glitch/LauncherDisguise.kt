// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class LauncherDisguise(private val context: Context) {
    private val identities = mapOf("glitch" to "Glitch", "weather" to "Weather", "camera" to "Camera")
    private val preferences = context.getSharedPreferences("launcher_disguise", Context.MODE_PRIVATE)
    private val manager = context.packageManager

    fun register(engine: FlutterEngine) {
        // The channel and identity values also live in lib/app/launcher_disguise.dart.
        MethodChannel(engine.dartExecutor.binaryMessenger, "io.github.glitchvpn/launcher")
            .setMethodCallHandler { call, result ->
                if (call.method != "getIdentity" && call.method != "setIdentity") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    val identity = if (call.method == "getIdentity") currentIdentity() else call.arguments as? String
                    if (identity == null || identity !in identities) {
                        result.error("invalid_identity", null, null)
                        return@setMethodCallHandler
                    }
                    select(identity)
                    QuickActions.refresh(context)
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
