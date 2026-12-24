// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.hand_disconnect

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// Why a connect failed, in the shade: the tunnel's own notification goes with
/// its service, and a start from the tile or with the device has no other place
/// to say it. It stands here since a start with no interface runs in an engine
/// that has only the plugins.
internal class ConnectFailureNotice(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(::onCall) }
    private val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    fun close() = channel.setMethodCallHandler(null)

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "show" -> {
                show(call.argument<String>("title").orEmpty(), call.argument<String>("text").orEmpty())
                result.success(null)
            }
            "cancel" -> {
                manager.cancel(TAG, ID)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun show(title: String, text: String) {
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return
        // A disguised launcher names another app, which has no VPN to speak of.
        if (launch.component?.className?.endsWith(".launcher.Glitch") != true) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && manager.getNotificationChannel(STATUS_CHANNEL) == null) {
            return
        }
        val icon = context.resources.getIdentifier("ic_notification", "drawable", context.packageName)
        if (icon == 0) return
        val open = PendingIntent.getActivity(
            context, ID, launch.putExtra(EXTRA_SHOW_HOME, true), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, STATUS_CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        manager.notify(
            TAG,
            ID,
            builder
                .setSmallIcon(icon)
                .setContentTitle(title)
                .setContentText(text)
                .setContentIntent(open)
                .setAutoCancel(true)
                .build(),
        )
    }

    private companion object {
        // The same name is in lib/app/connect_failure_notice.dart.
        const val CHANNEL = "io.github.glitchvpn/connect_failure"

        // Also EXTRA_SHOW_HOME in the app's QuickActions.kt.
        const val EXTRA_SHOW_HOME = "show_home"

        // The tunnel's own channel, which glitch_vpn_core makes; STATUS_CHANNEL in Notices.kt too.
        const val STATUS_CHANNEL = "glitch_vpn_core"
        const val TAG = "connect_failure"
        const val ID = 1
    }
}
