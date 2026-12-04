// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The notices the app posts to the shade, behind the channel `io.github.glitchvpn/notices`: the three
 * channels of its own (the VPN status channel is the plugin's), a notice's post with its group summary, and
 * its cancel. Dart decides what is posted and in which words; this only draws it. Every notice is private
 * on the lock screen, with a neutral public version, and nothing is posted while the launcher is disguised,
 * since a notification carries the app's real name.
 */
class Notices(private val context: Context) {
    private val manager = NotificationManagerCompat.from(context)
    private var dartChannel: MethodChannel? = null
    private var launchNotice: Int? = null

    /** [launch] is the intent the activity started with: a tap on a notice opens the app with it. */
    fun register(messenger: BinaryMessenger, launch: Intent?) {
        launchNotice = noticeOf(launch)
        dartChannel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(::handle) }
    }

    /** Tells Dart which notice a tap on the shade opened while the app was running. */
    fun opened(intent: Intent) {
        noticeOf(intent)?.let { dartChannel?.invokeMethod("opened", it) }
    }

    private fun noticeOf(intent: Intent?): Int? =
        if (intent?.action == ACTION_OPEN_NOTICE) intent.getIntExtra(EXTRA_NOTICE_ID, 0).takeIf { it > 0 } else null

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "createChannels" -> {
                createChannels(call.argument<String>("announcements"), call.argument<String>("ending"), call.argument<String>("updates"))
                result.success(null)
            }
            "post" -> result.success(post(call))
            "cancel" -> {
                cancel(call.argument<List<Int>>("ids") ?: emptyList())
                result.success(null)
            }
            "activeIds" -> result.success(activeNoticeIds())
            "takeLaunchNotice" -> {
                result.success(launchNotice)
                launchNotice = null
            }
            else -> result.notImplemented()
        }
    }

    // Creating a channel again renames it, so a change of language reaches the system's settings too.
    // The announcement and ending channels are silent; the user changes a channel's sound only in the
    // system's settings, once it exists.
    private fun createChannels(announcements: String?, ending: String?, updates: String?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val system = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        for ((id, name, silent) in listOf(
            Triple(ANNOUNCEMENTS_CHANNEL, announcements, true),
            Triple(ENDING_CHANNEL, ending, true),
            Triple(UPDATES_CHANNEL, updates, false),
        )) {
            val channel = NotificationChannel(id, name ?: id, NotificationManager.IMPORTANCE_DEFAULT)
            if (silent) {
                channel.setSound(null, null)
                channel.enableVibration(false)
            }
            system.createNotificationChannel(channel)
        }
    }

    /**
     * `posted`; `declined` when nothing is shown on purpose (disguised, or the system shows none), which
     * Dart records as decided; `noChannel` when the channel does not exist yet, which it does not.
     */
    private fun post(call: MethodCall): String {
        if (LauncherDisguise(context).isDisguised()) return DECLINED
        if (!manager.areNotificationsEnabled()) return DECLINED
        val id = call.argument<Int>("id") ?: return DECLINED
        val channel = when (call.argument<String>("channel")) {
            "announcements" -> ANNOUNCEMENTS_CHANNEL
            "ending" -> ENDING_CHANNEL
            "updates" -> UPDATES_CHANNEL
            else -> return DECLINED
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && manager.getNotificationChannel(channel) == null) {
            return NO_CHANNEL
        }
        val title = call.argument<String>("title") ?: return DECLINED
        val publicTitle = call.argument<String>("publicTitle") ?: return DECLINED
        val summary = call.argument<String>("summary") ?: return DECLINED
        // A security update stands out with the channel's sound; any other update posts silent.
        val sound = call.argument<Boolean>("sound") ?: false

        val publicVersion = NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(publicTitle)
            .build()
        val notice = NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(call.argument<String>("text"))
            .setStyle(NotificationCompat.BigTextStyle().bigText(call.argument<String>("text")))
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(publicVersion)
            .setGroup(GROUP)
            .setAutoCancel(true)
            .setSilent(channel != UPDATES_CHANNEL || !sound)
            .setContentIntent(openIntent(id))
            .build()
        val groupSummary = NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(summary)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(publicVersion)
            .setGroup(GROUP)
            .setGroupSummary(true)
            .setAutoCancel(true)
            .setSilent(true)
            .build()
        return try {
            manager.notify(TAG, id, notice)
            manager.notify(TAG, SUMMARY_ID, groupSummary)
            POSTED
        } catch (denied: SecurityException) {
            DECLINED
        }
    }

    private fun openIntent(id: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .setAction(ACTION_OPEN_NOTICE)
            .putExtra(EXTRA_NOTICE_ID, id)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            context, id, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
    }

    private fun cancel(ids: List<Int>) {
        for (id in ids) manager.cancel(TAG, id)
        if (activeNoticeIds().isEmpty()) manager.cancel(TAG, SUMMARY_ID)
    }

    private fun activeNoticeIds(): List<Int> {
        val system = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return system.activeNotifications
            .filter { it.tag == TAG && it.id != SUMMARY_ID }
            .map { it.id }
    }

    companion object {
        // The same name is `noticesChannel` in `platform_channels.dart`.
        const val CHANNEL = "io.github.glitchvpn/notices"
        const val ANNOUNCEMENTS_CHANNEL = "announcements"
        const val ENDING_CHANNEL = "subscription_ending"
        const val UPDATES_CHANNEL = "app_updates"
        // The same three answers are in `platform_notice_pusher.dart`.
        const val POSTED = "posted"
        const val DECLINED = "declined"
        const val NO_CHANNEL = "noChannel"
        const val TAG = "notice"
        const val GROUP = "io.github.glitchvpn.notices"
        // No notice has this id: `notices.id` starts at 1 and the summary stands apart from them.
        const val SUMMARY_ID = 0
        const val ACTION_OPEN_NOTICE = "io.github.glitchvpn.OPEN_NOTICE"
        const val EXTRA_NOTICE_ID = "noticeId"
    }
}
