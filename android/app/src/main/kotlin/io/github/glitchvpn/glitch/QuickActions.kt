// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.UiModeManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.content.pm.PackageManager
import android.net.VpnService
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.service.quicksettings.TileService
import android.util.Log
import androidx.core.content.ContextCompat
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import com.glitch_vpn.core.GlitchVpnService
import com.glitch_vpn.core.SessionPhase
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * The quick settings tile and the launcher's shortcut connect and disconnect without the interface.
 * Both connect through the plugin's system start, which runs the stored selection in a headless
 * engine, and disconnect as the tunnel's notification does, which also cancels a start still preparing.
 * The tunnel's state is the plugin's [GlitchVpnService.phase], and its broadcast brings the tile and the
 * shortcut up to date. The interface sends over `publish` what only it knows, whether a server is saved,
 * the chosen one's name and the words in the app's language, which are kept for a start with no interface.
 * While the launcher is disguised there is neither a tile nor a shortcut, since both carry the app's real
 * name and mask. A press that needs Android's consent opens the app and leaves a request in this process
 * for it to take; no intent carries it, since the activity is exported.
 */
object QuickActions {
    // Also quickActionsChannel in lib/app/quick_actions.dart.
    const val CHANNEL = "io.github.glitchvpn/quick_actions"
    const val EXTRA_CONNECT = "connect"

    // Also EXTRA_SHOW_HOME in packages/hand_disconnect's ConnectFailureNotice.kt.
    const val EXTRA_SHOW_HOME = "show_home"

    private const val SHORTCUT_ID = "quick_action"
    private const val PREFERENCES = "quick_actions"
    private const val PUBLICATION = "publication"
    private const val TAG = "QuickActions"

    // Android hands a tile's drawing to the shade apart from the call that disables its component, and
    // keeps the last drawing when the component goes. The tile is drawn neutral first, and the component
    // goes once that drawing has had this long to arrive.
    private const val TILE_DISABLE_DELAY_MILLIS = 1_500L

    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile private var publication: QuickPublication? = null
    @Volatile private var publicationRead = false

    // Null at the start of a process: what an earlier process left in the launcher is not known.
    private var shortcutApplied: ShortcutState? = null
    private var dartChannel: MethodChannel? = null
    private var launchAsksToConnect = false

    // When a press asked the interface to go on to Home's Connect, on the monotonic clock.
    @Volatile private var connectRequestedAt: Long? = null
    private var pendingTileDisable: Runnable? = null

    /**
     * Dart calls `publish` and `takeLaunchConnect`; the host calls `connect` when a launch that asks the
     * interface to connect reaches the running app, `showHome` when one from the notice of a failed connect
     * does, and `connect` and `disconnect` for a press while the session is being ended.
     */
    fun register(context: Context, messenger: BinaryMessenger): AutoCloseable {
        val app = context.applicationContext
        dartChannel?.setMethodCallHandler(null)
        publication = publication?.withoutInterfaceState()
        launchAsksToConnect = takeConnectRequest()
        val channel = MethodChannel(messenger, CHANNEL).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "publish" -> {
                        val received = QuickPublication.fromChannel(call.arguments as? Map<*, *>)
                        if (received == null) {
                            result.error("bad_arguments", null, null)
                        } else {
                            store(app, received)
                            refresh(app)
                            result.success(null)
                        }
                    }
                    "takeLaunchConnect" -> {
                        result.success(launchAsksToConnect)
                        launchAsksToConnect = false
                    }
                    else -> result.notImplemented()
                }
            }
        }
        dartChannel = channel
        return AutoCloseable {
            if (dartChannel === channel) {
                channel.setMethodCallHandler(null)
                dartChannel = null
                launchAsksToConnect = false
                publication = publication?.withoutInterfaceState()
                refresh(app)
            }
        }
    }

    private fun stopUnderWay(context: Context) = QuickActionsPolicy.stopUnderWay(publication(context), phase)

    /** Hands the running app a press made while the session is being ended. False when it is not for the app. */
    private fun handOverStop(context: Context, method: String): Boolean {
        val channel = dartChannel ?: return false
        if (!stopUnderWay(context)) return false
        channel.invokeMethod(method, null)
        return true
    }

    /** Tells Dart what a launch asked of it while the app was running: to connect, or to show Home. */
    fun launched(intent: Intent) {
        if (intent.getBooleanExtra(EXTRA_SHOW_HOME, false)) dartChannel?.invokeMethod("showHome", null)
        if (takeConnectRequest()) dartChannel?.invokeMethod("connect", null)
    }

    fun forgetStore(context: Context): Boolean {
        val removed = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE).edit()
            .remove(PUBLICATION).commit()
        publication = null
        publicationRead = true
        launchAsksToConnect = false
        connectRequestedAt = null
        refresh(context.applicationContext)
        return removed
    }

    fun publication(context: Context): QuickPublication? {
        if (!publicationRead) {
            val stored = context.applicationContext.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
                .getString(PUBLICATION, null)
            publication = stored?.let(::parse)
            publicationRead = true
        }
        return publication
    }

    private fun store(context: Context, received: QuickPublication) {
        val words = received.words
        val json = JSONObject()
            .put("hasServer", received.hasServer)
            .put("serverName", received.serverName)
            .put("requiresVpnConsent", received.requiresVpnConsent)
            .put(
                "words",
                JSONObject()
                    .put("notConnected", words.notConnected)
                    .put("connecting", words.connecting)
                    .put("disconnecting", words.disconnecting)
                    .put("noServer", words.noServer)
                    .put("connect", words.connect)
                    .put("disconnect", words.disconnect),
            )
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE).edit()
            .putString(PUBLICATION, json.toString()).apply()
        publication = received
        publicationRead = true
    }

    private fun parse(stored: String): QuickPublication? = try {
        val json = JSONObject(stored)
        val words = json.optJSONObject("words")
        // A word that is missing reads as empty: the rest of what was published is still true.
        fun word(name: String) = words?.optString(name, "") ?: ""
        QuickPublication(
            hasServer = json.getBoolean("hasServer"),
            serverName = json.getString("serverName"),
            words = QuickWords(
                notConnected = word("notConnected"),
                connecting = word("connecting"),
                disconnecting = word("disconnecting"),
                noServer = word("noServer"),
                connect = word("connect"),
                disconnect = word("disconnect"),
            ),
            requiresVpnConsent = json.optBoolean("requiresVpnConsent", true),
        )
    } catch (error: org.json.JSONException) {
        null
    }

    val phase: SessionPhase get() = GlitchVpnService.phase

    /** Does what a press decided; this is the only caller of `VpnService.prepare` (see [PressRunner]). */
    fun perform(context: Context, press: Press, openApp: (Intent) -> Unit) {
        PressRunner(
            consentGranted = { VpnService.prepare(context) == null },
            connect = { if (!handOverStop(context, "connect")) startSession(context) },
            disconnect = { if (!handOverStop(context, "disconnect")) stopSession(context) },
            openApp = {
                connectRequestedAt = SystemClock.elapsedRealtime()
                launchIntent(context)?.let(openApp)
            },
        ).run(press, requiresVpnConsent = publication(context)?.requiresVpnConsent != false)
    }

    /** The plugin's system start for a press outside the app: it connects the stored selection with no interface. */
    private fun startSession(context: Context) {
        val start = Intent(context, GlitchVpnService::class.java).setAction(GlitchVpnService.ACTION_QUICK_START)
        try {
            ContextCompat.startForegroundService(context, start)
        } catch (error: IllegalStateException) {
            Log.w(TAG, "connect refused: ${error.message}")
        } catch (error: SecurityException) {
            Log.w(TAG, "connect refused: ${error.message}")
        }
    }

    private fun stopSession(context: Context) {
        GlitchVpnService.disconnectFromQuickAction(context)
    }

    /** Opens the app on Home. */
    fun launchIntent(context: Context): Intent? =
        context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    /** Whether a press asked the interface to connect, and not too long ago; the request is used up. */
    private fun takeConnectRequest(): Boolean {
        val requestedAt = connectRequestedAt
        connectRequestedAt = null
        return QuickActionsPolicy.connectRequestStands(requestedAt, SystemClock.elapsedRealtime())
    }

    /** What the launcher's shortcut asked for when it was drawn; the tunnel may have changed since. */
    fun runShortcut(context: Context, wantConnect: Boolean) {
        if (disguised(context)) return
        val press = QuickActionsPolicy.requested(wantConnect, publication(context), phase)
        perform(context, press, context::startActivity)
        refresh(context)
    }

    /** Brings the tile, its component and the shortcut to the state the tunnel and the choice are in. */
    fun refresh(context: Context) {
        val app = context.applicationContext
        try {
            updateShortcut(app)
            QuickTileService.refresh(app)
            reconcileTileComponent(app)
        } catch (error: RuntimeException) {
            Log.w(TAG, "not refreshed: ${error.message}")
        }
    }

    fun disguised(context: Context) = LauncherDisguise(context).isDisguised()

    private fun television(context: Context) =
        (context.getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager)?.currentModeType ==
            Configuration.UI_MODE_TYPE_TELEVISION

    // Switching back leaves the tile out of the shade: Android took it off the list when the component
    // went, and the person adds it again.
    private fun reconcileTileComponent(context: Context) {
        val component = ComponentName(context, QuickTileService::class.java)
        pendingTileDisable?.let(mainHandler::removeCallbacks)
        pendingTileDisable = null
        when (QuickActionsPolicy.tileComponent(television(context), disguised(context))) {
            TileComponent.Default ->
                setTileComponent(context, component, PackageManager.COMPONENT_ENABLED_STATE_DEFAULT)
            TileComponent.DisabledNow ->
                setTileComponent(context, component, PackageManager.COMPONENT_ENABLED_STATE_DISABLED)
            TileComponent.DisabledAfterDrawing -> disableTileAfterDrawing(context, component)
        }
    }

    private fun disableTileAfterDrawing(context: Context, component: ComponentName) {
        if (context.packageManager.getComponentEnabledSetting(component) ==
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        ) return
        val release = Runnable {
            pendingTileDisable = null
            setTileComponent(context, component, PackageManager.COMPONENT_ENABLED_STATE_DISABLED)
        }
        pendingTileDisable = release
        mainHandler.postDelayed(release, TILE_DISABLE_DELAY_MILLIS)
    }

    private fun setTileComponent(context: Context, component: ComponentName, wanted: Int) {
        if (context.packageManager.getComponentEnabledSetting(component) != wanted) {
            context.packageManager.setComponentEnabledSetting(component, wanted, PackageManager.DONT_KILL_APP)
        }
    }

    /**
     * The one dynamic shortcut: Connect or Disconnect by the state, none before a server is chosen.
     * Under a disguise it is disabled, which also reaches a pin the user made, and enabled again after.
     */
    fun updateShortcut(context: Context) {
        val wanted = QuickActionsPolicy.shortcut(publication(context), phase, disguised(context))
        if (wanted == shortcutApplied) return
        when (wanted) {
            ShortcutState.Absent -> ShortcutManagerCompat.removeDynamicShortcuts(context, listOf(SHORTCUT_ID))
            ShortcutState.Disabled -> {
                ShortcutManagerCompat.removeDynamicShortcuts(context, listOf(SHORTCUT_ID))
                ShortcutManagerCompat.disableShortcuts(context, listOf(SHORTCUT_ID), null)
            }
            is ShortcutState.Shown -> {
                val launcher = launchIntent(context)?.component ?: return
                val shortcut = ShortcutInfoCompat.Builder(context, SHORTCUT_ID)
                    .setShortLabel(wanted.label)
                    .setLongLabel(wanted.label)
                    .setIcon(IconCompat.createWithResource(context, R.drawable.ic_quick_shortcut))
                    .setActivity(launcher)
                    .setIntent(
                        Intent(context, QuickActionActivity::class.java)
                            .setAction(Intent.ACTION_VIEW)
                            .putExtra(
                                EXTRA_CONNECT,
                                QuickActionsPolicy.shortcutConnects(publication(context), phase),
                            )
                    )
                    .build()
                ShortcutManagerCompat.enableShortcuts(context, listOf(shortcut))
                if (!ShortcutManagerCompat.setDynamicShortcuts(context, listOf(shortcut))) return
            }
        }
        shortcutApplied = wanted
    }
}
