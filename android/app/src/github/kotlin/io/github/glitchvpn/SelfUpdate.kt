// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn

import android.app.Activity
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageInstaller
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import kotlin.concurrent.thread

/**
 * The GitHub flavour's self-update bridge over `io.github.glitchvpn/self_update`: reports the
 * device's ABIs, checks and opens Android's «Install unknown apps» setting, streams a verified APK
 * into `PackageInstaller`, and persists whether the VPN was on before the install so
 * [PackageReplacedReceiver] reconnects it after the package is replaced.
 */
object SelfUpdate {
    // The same name is `selfUpdateChannel` in `platform_channels.dart`.
    const val CHANNEL = "io.github.glitchvpn/self_update"
    private const val PREFS_NAME = "self_update"
    private const val KEY_RECONNECT = "reconnect_after_update"
    private const val INSTALL_RESULT_SUFFIX = ".SELF_UPDATE_INSTALL_RESULT"
    private const val INSTALL_REQUEST_CODE = 7420

    fun register(activity: Activity, messenger: BinaryMessenger): AutoCloseable {
        val bridge = ActivityBridge(activity)
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(bridge::handle)
        return AutoCloseable { bridge.dispose() }
    }

    fun registerHeadless(context: Context, messenger: BinaryMessenger, onDone: () -> Unit) {
        val appContext = context.applicationContext
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "takeReconnectAfterUpdate" -> result.success(takeReconnectAfterUpdate(appContext))
                "done" -> {
                    onDone()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun shouldReconnectAfterUpdate(context: Context): Boolean =
        prefs(context).getBoolean(KEY_RECONNECT, false)

    fun setReconnectAfterUpdate(context: Context, reconnect: Boolean) {
        // Synchronous commit so the flag reaches disk before Android stops the process to install.
        prefs(context).edit().putBoolean(KEY_RECONNECT, reconnect).commit()
    }

    fun takeReconnectAfterUpdate(context: Context): Boolean {
        val shared = prefs(context)
        val wasOn = shared.getBoolean(KEY_RECONNECT, false)
        if (wasOn) {
            shared.edit().putBoolean(KEY_RECONNECT, false).commit()
        }
        return wasOn
    }

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    private class ActivityBridge(private val activity: Activity) {
        private val action = activity.packageName + INSTALL_RESULT_SUFFIX
        private var pendingInstall: MethodChannel.Result? = null
        private var receiverRegistered = false

        private val installReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                val status = intent.getIntExtra(
                    PackageInstaller.EXTRA_STATUS,
                    PackageInstaller.STATUS_FAILURE,
                )
                when (status) {
                    PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                        val confirm = extractConfirmIntent(intent)
                        if (confirm == null) {
                            finishInstall("refused")
                            return
                        }
                        try {
                            activity.startActivity(confirm)
                        } catch (_: Exception) {
                            finishInstall("refused")
                        }
                    }
                    PackageInstaller.STATUS_SUCCESS -> finishInstall("installed")
                    PackageInstaller.STATUS_FAILURE_ABORTED -> finishInstall("aborted")
                    else -> finishInstall("refused")
                }
            }
        }

        fun handle(call: MethodCall, result: MethodChannel.Result) {
            when (call.method) {
                "supportedAbis" -> result.success(Build.SUPPORTED_ABIS.toList())
                "canRequestPackageInstalls" -> {
                    val allowed =
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            activity.packageManager.canRequestPackageInstalls()
                        } else {
                            true
                        }
                    result.success(allowed)
                }
                "openInstallSettings" -> result.success(openInstallSettings())
                "installApk" -> {
                    val path = call.argument<String>("path")
                    if (path.isNullOrBlank()) {
                        result.success("refused")
                        return
                    }
                    installApk(path, result)
                }
                "setReconnectAfterUpdate" -> {
                    val reconnect = call.argument<Boolean>("reconnect") ?: false
                    setReconnectAfterUpdate(activity, reconnect)
                    result.success(null)
                }
                "takeReconnectAfterUpdate" -> {
                    result.success(takeReconnectAfterUpdate(activity))
                }
                else -> result.notImplemented()
            }
        }

        private fun openInstallSettings(): Boolean {
            val intents = buildList {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    add(
                        Intent(
                            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                            Uri.fromParts("package", activity.packageName, null),
                        )
                    )
                } else {
                    add(Intent(Settings.ACTION_SECURITY_SETTINGS))
                }
                add(
                    Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", activity.packageName, null),
                    )
                )
            }
            for (intent in intents) {
                try {
                    activity.startActivity(intent)
                    return true
                } catch (_: ActivityNotFoundException) {
                    // Try the fallback page when the ROM lacks the direct unknown-sources page.
                }
            }
            return false
        }

        private fun installApk(path: String, result: MethodChannel.Result) {
            if (pendingInstall != null) {
                result.success("busy")
                return
            }
            val file = File(path)
            if (!file.isFile || !file.canRead()) {
                result.success("refused")
                return
            }
            pendingInstall = result
            ensureReceiver()
            thread {
                val installer = activity.packageManager.packageInstaller
                var session: PackageInstaller.Session? = null
                try {
                    val params = PackageInstaller.SessionParams(
                        PackageInstaller.SessionParams.MODE_FULL_INSTALL,
                    ).apply {
                        setSize(file.length())
                        setAppPackageName(activity.packageName)
                    }
                    val sessionId = installer.createSession(params)
                    session = installer.openSession(sessionId)
                    session.openWrite("update.apk", 0, file.length()).use { out ->
                        FileInputStream(file).use { input ->
                            input.copyTo(out, bufferSize = 64 * 1024)
                        }
                        session.fsync(out)
                    }
                    val callback = Intent(action).setPackage(activity.packageName)
                    val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            PendingIntent.FLAG_MUTABLE
                        } else {
                            0
                        }
                    val sender = PendingIntent.getBroadcast(
                        activity,
                        INSTALL_REQUEST_CODE,
                        callback,
                        flags,
                    ).intentSender
                    session.commit(sender)
                    session.close()
                    session = null
                } catch (_: Exception) {
                    try {
                        session?.abandon()
                    } catch (_: Exception) {
                        // Best-effort cleanup of an uncommitted session.
                    }
                    activity.runOnUiThread { finishInstall("refused") }
                }
            }
        }

        private fun ensureReceiver() {
            if (receiverRegistered) return
            ContextCompat.registerReceiver(
                activity,
                installReceiver,
                IntentFilter(action),
                ContextCompat.RECEIVER_NOT_EXPORTED,
            )
            receiverRegistered = true
        }

        private fun finishInstall(outcome: String) {
            val pending = pendingInstall ?: return
            pendingInstall = null
            pending.success(outcome)
        }

        fun dispose() {
            finishInstall("aborted")
            if (receiverRegistered) {
                try {
                    activity.unregisterReceiver(installReceiver)
                } catch (_: IllegalArgumentException) {
                    // Already unregistered.
                }
                receiverRegistered = false
            }
        }

        @Suppress("DEPRECATION")
        private fun extractConfirmIntent(intent: Intent): Intent? =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
            } else {
                intent.getParcelableExtra(Intent.EXTRA_INTENT)
            }
    }
}
