// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.graphics.Typeface
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.text.SpannableString
import android.text.Spanned
import android.text.style.StyleSpan
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The notices the app posts to the shade, behind the channel `io.github.glitchvpn/notices`: the two
 * channels of its own (the VPN status channel is the plugin's), a notice's post with its group summary, and
 * its cancel. Dart decides what is posted and in which words; this only draws it. Every notice is private
 * on the lock screen, with a neutral public version, and nothing is posted while the launcher is disguised,
 * since a notification carries the app's real name.
 */
class Notices(private val context: Context) {
    private val manager = NotificationManagerCompat.from(context)
    private var dartChannel: MethodChannel? = null
    private val tapped = PressHandover<Int> { dartChannel?.invokeMethod("opened", it) }

    fun register(messenger: BinaryMessenger) {
        dartChannel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(::handle) }
    }

    /** A tap on a notice opens the app with [intent]; [savedState] is that of an activity made anew. */
    fun activityStarted(intent: Intent, savedState: Bundle?) = tapped.activityStarted(
        launch = noticeOf(intent),
        launchFlags = intent.flags,
        restored = savedState != null,
        saved = savedState?.getInt(WAITING_NOTICE)?.takeIf { it > 0 },
    )

    fun saveWaiting(state: Bundle) {
        tapped.waiting?.let { state.putInt(WAITING_NOTICE, it) }
    }

    /** A tap on the shade while the activity exists. */
    fun opened(intent: Intent) {
        noticeOf(intent)?.let(tapped::pressed)
    }

    private fun noticeOf(intent: Intent?): Int? =
        if (intent?.action == ACTION_OPEN_NOTICE) intent.getIntExtra(EXTRA_NOTICE_ID, 0).takeIf { it > 0 } else null

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "createChannels" -> {
                createChannels(call.argument<String>("announcements"), call.argument<String>("updates"))
                result.success(null)
            }
            "post" -> result.success(post(call))
            "cancel" -> {
                cancel(call.argument<List<Int>>("ids") ?: emptyList())
                result.success(null)
            }
            "forgetStore" -> {
                cancel(activeNoticeIds())
                manager.cancel(TAG, SUMMARY_ID)
                tapped.takeWaiting()
                if (QuickActions.forgetStore(context)) result.success(null)
                else result.error("preferences", null, null)
            }
            "activeIds" -> result.success(activeNoticeIds())
            "channelStates" -> result.success(channelStates())
            "openChannel" -> {
                openChannel(call.argument<String>("id"))
                result.success(null)
            }
            "takeLaunchNotice" -> result.success(tapped.takeWaiting())
            else -> result.notImplemented()
        }
    }

    // Creating a channel again renames it, so a change of language reaches the system's settings too.
    // The announcement channel is made silent (low importance) and the updates channel with sound; Android
    // lets the user change a channel's sound only in its own settings once it exists, so a notice never
    // overrides it.
    private fun createChannels(announcements: String?, updates: String?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val system = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        for ((id, name, importance) in listOf(
            Triple(ANNOUNCEMENTS_CHANNEL, announcements, NotificationManager.IMPORTANCE_LOW),
            Triple(UPDATES_CHANNEL, updates, NotificationManager.IMPORTANCE_DEFAULT),
        )) {
            system.createNotificationChannel(NotificationChannel(id, name ?: id, importance))
        }
        system.deleteNotificationChannel(SUBSCRIPTION_ENDING_CHANNEL)
    }

    /**
     * What the system holds for each of the app's three channels that exists, as `sound`, `silent` or
     * `off`. A channel not made yet is left out, as is every channel below Android 8, which has none:
     * Dart then shows no value for it.
     */
    private fun channelStates(): Map<String, String> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return emptyMap()
        val system = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val states = mutableMapOf<String, String>()
        for (id in listOf(STATUS_CHANNEL, ANNOUNCEMENTS_CHANNEL, UPDATES_CHANNEL)) {
            val channel = system.getNotificationChannel(id) ?: continue
            states[id] = when {
                channel.importance == NotificationManager.IMPORTANCE_NONE -> "off"
                channel.importance >= NotificationManager.IMPORTANCE_DEFAULT &&
                    channel.sound != null && channel.sound != Uri.EMPTY -> "sound"
                else -> "silent"
            }
        }
        return states
    }

    /**
     * Opens Android's page for the channel [id], which Dart asks for only when it exists. A ROM without
     * that page opens the app's notification settings, and one without those the app's details page.
     */
    private fun openChannel(id: String?) {
        if (id == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val pages = listOf(
            Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
                .putExtra(Settings.EXTRA_CHANNEL_ID, id),
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName),
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", context.packageName, null)),
        )
        for (page in pages) {
            try {
                context.startActivity(page.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return
            } catch (missing: ActivityNotFoundException) {
                continue
            }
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
            "updates" -> UPDATES_CHANNEL
            else -> return DECLINED
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && manager.getNotificationChannel(channel) == null) {
            return NO_CHANNEL
        }
        val title = call.argument<String>("title") ?: return DECLINED
        val publicTitle = call.argument<String>("publicTitle") ?: return DECLINED
        val summary = call.argument<String>("summary") ?: return DECLINED
        // A security update stands out with the channel's sound; any other update posts silent. The other
        // channels leave the sound to what the user set for them in Android.
        val sound = call.argument<Boolean>("sound") ?: false

        val text = styledText(call)

        val publicVersion = NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(publicTitle)
            .build()
        val notice = NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(publicVersion)
            .setGroup(GROUP)
            .setAutoCancel(true)
            .setSilent(channel == UPDATES_CHANNEL && !sound)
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

    /**
     * The notice's text with the bold and italic ranges Dart read from the provider's markup: `text` is
     * plain, and `spans` lists `start`, `end`, `bold` and `italic`. Only StyleSpans are made, never HTML,
     * since the provider's text is untrusted; a range outside the text is skipped.
     */
    private fun styledText(call: MethodCall): CharSequence {
        val text = call.argument<String>("text") ?: ""
        val styled = SpannableString(text)
        val spans = call.argument<List<Map<String, Any?>>>("spans") ?: return styled
        for (span in spans) {
            val start = span["start"] as? Int ?: continue
            val end = span["end"] as? Int ?: continue
            if (start < 0 || end > text.length || start >= end) continue
            val style = when {
                span["bold"] == true && span["italic"] == true -> Typeface.BOLD_ITALIC
                span["bold"] == true -> Typeface.BOLD
                span["italic"] == true -> Typeface.ITALIC
                else -> continue
            }
            styled.setSpan(StyleSpan(style), start, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
        }
        return styled
    }

    companion object {
        // The same name is `noticesChannel` in `platform_channels.dart`.
        const val CHANNEL = "io.github.glitchvpn/notices"
        // The plugin's own status channel, `NOTIF_CHANNEL_ID` in its GlitchVpnService, which it makes on its
        // first start; named here once until the plugin exports the id. The same ids are `NoticeChannel`'s
        // in `system_consents.dart`.
        const val STATUS_CHANNEL = "glitch_vpn_core"
        const val ANNOUNCEMENTS_CHANNEL = "announcements"
        const val SUBSCRIPTION_ENDING_CHANNEL = "subscription_ending"
        const val UPDATES_CHANNEL = "app_updates"
        private const val WAITING_NOTICE = "waiting_notice"
        // The same three answers are in `platform_notice_pusher.dart`.
        const val POSTED = "posted"
        const val DECLINED = "declined"
        const val NO_CHANNEL = "noChannel"
        const val TAG = "notice"
        const val GROUP = "io.github.glitchvpn.glitch.notices"
        // No notice has this id: `notices.id` starts at 1 and the summary stands apart from them.
        const val SUMMARY_ID = 0
        const val ACTION_OPEN_NOTICE = "io.github.glitchvpn.glitch.OPEN_NOTICE"
        const val EXTRA_NOTICE_ID = "noticeId"
    }
}
