// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import com.glitch_vpn.core.SessionPhase

data class QuickWords(
    val notConnected: String,
    val connecting: String,
    val disconnecting: String,
    val noServer: String,
    val connect: String,
    val disconnect: String,
)

/** What only the interface knows: whether a server is saved, the chosen one's name, and the words in the app's language. */
data class QuickPublication(
    val hasServer: Boolean,
    val serverName: String,
    val words: QuickWords,
    val requiresVpnConsent: Boolean = true,
    /** A cancel is under way: the tile reads Connect, so the press is not a second cancel. */
    val connectOverStop: Boolean = false,
    val switching: String? = null,
) {
    fun withoutInterfaceState() = copy(connectOverStop = false, switching = null)

    companion object {
        /** The channel's `publish` arguments, or null when any field is missing or of another type. */
        fun fromChannel(arguments: Map<*, *>?): QuickPublication? {
            val words = arguments?.get("words") as? Map<*, *> ?: return null
            fun word(name: String) = words[name] as? String
            return QuickPublication(
                hasServer = arguments["hasServer"] as? Boolean ?: return null,
                serverName = arguments["serverName"] as? String ?: return null,
                requiresVpnConsent = arguments["requiresVpnConsent"] as? Boolean ?: true,
                connectOverStop = arguments["connectOverStop"] as? Boolean ?: false,
                switching = (arguments["switching"] as? String)?.takeIf { it.isNotBlank() },
                words = QuickWords(
                    notConnected = word("notConnected") ?: return null,
                    connecting = word("connecting") ?: return null,
                    disconnecting = word("disconnecting") ?: return null,
                    noServer = word("noServer") ?: return null,
                    connect = word("connect") ?: return null,
                    disconnect = word("disconnect") ?: return null,
                ),
            )
        }
    }
}

/**
 * The glyph of the tile: an outline off, three dots while it connects, the filled mask on. [Neutral] is
 * the tile of a disguised launcher, which carries nothing of the app: a plain ring, named as the launcher is.
 */
enum class TileIcon { Outline, Dots, Filled, Neutral }

enum class TileTint { Unavailable, Inactive, Active }

/** What the tile shows. [subtitle] is null where the interface has not yet said a word. */
data class TileFace(val tint: TileTint, val subtitle: String?, val icon: TileIcon)

/** What the tile was drawn as when it was pressed: its tint, and its second line where Android keeps one. */
data class TileShown(val tint: TileTint, val subtitle: String?)

enum class Press { Connect, Disconnect, Nothing }

/** What the launcher's shortcut is: [Absent], [Disabled] under a disguise, or [Shown] with its word. */
sealed interface ShortcutState {
    object Absent : ShortcutState
    object Disabled : ShortcutState
    data class Shown(val label: String) : ShortcutState
}

/** What the tile's component should be: the manifest's default, or off at once, or off once its last drawing is out. */
enum class TileComponent { Default, DisabledNow, DisabledAfterDrawing }

/**
 * Does what a press decided. The consent is asked only for a connect: `VpnService.prepare` takes the VPN
 * from another app when the consent is on record, so a press that does not connect must never reach it.
 * [openApp] shows the app where Android has to ask.
 */
class PressRunner(
    private val consentGranted: () -> Boolean,
    private val connect: () -> Unit,
    private val disconnect: () -> Unit,
    private val openApp: () -> Unit,
) {
    fun run(press: Press, requiresVpnConsent: Boolean = true) {
        when (press) {
            Press.Connect -> if (!requiresVpnConsent || consentGranted()) connect() else openApp()
            Press.Disconnect -> disconnect()
            Press.Nothing -> Unit
        }
    }
}

/** What the tile and the shortcut decide, with no Android in it. The phase is the plugin's own. */
object QuickActionsPolicy {
    /** Connecting, connected or with the link lost: a press ends it. */
    private fun connectionLive(phase: SessionPhase) = when (phase) {
        SessionPhase.Connecting, SessionPhase.Connected, SessionPhase.LinkLost -> true
        SessionPhase.Idle, SessionPhase.Disconnecting -> false
    }

    /** Before the interface has spoken, a live tunnel still shows as one, without a name. */
    private fun unpublished(phase: SessionPhase) = when (phase) {
        SessionPhase.Connected -> TileFace(TileTint.Active, null, TileIcon.Filled)
        SessionPhase.Connecting, SessionPhase.LinkLost -> TileFace(TileTint.Inactive, null, TileIcon.Dots)
        SessionPhase.Disconnecting -> TileFace(TileTint.Inactive, null, TileIcon.Filled)
        SessionPhase.Idle -> TileFace(TileTint.Unavailable, null, TileIcon.Outline)
    }

    fun tile(publication: QuickPublication?, phase: SessionPhase, disguised: Boolean): TileFace {
        if (disguised) return TileFace(TileTint.Unavailable, null, TileIcon.Neutral)
        if (publication == null) return unpublished(phase)
        if (!publication.hasServer) {
            return TileFace(TileTint.Unavailable, publication.words.noServer, TileIcon.Outline)
        }
        val words = publication.words
        val shown = if (publication.connectOverStop) SessionPhase.Idle else phase
        val face = when (shown) {
            SessionPhase.Idle -> TileFace(TileTint.Inactive, words.notConnected, TileIcon.Outline)
            SessionPhase.Connecting, SessionPhase.LinkLost ->
                TileFace(TileTint.Inactive, words.connecting, TileIcon.Dots)
            SessionPhase.Connected -> TileFace(TileTint.Active, publication.serverName, TileIcon.Filled)
            SessionPhase.Disconnecting -> TileFace(TileTint.Inactive, words.disconnecting, TileIcon.Filled)
        }
        val switching = publication.switching
        return if (switching != null && connectionLive(shown)) face.copy(subtitle = switching) else face
    }

    /**
     * Whether the tile as it stands in the shade says something else than [face], as after a force stop,
     * when nothing of ours ran to redraw it. A press on such a tile only draws it again.
     */
    fun stale(shown: TileShown, face: TileFace): Boolean =
        shown.tint != face.tint || (shown.subtitle != null && shown.subtitle != face.subtitle)

    /**
     * Whether a press at [now] was made on the drawing that a new process corrected at [correctedAt].
     * Android starts the process for the press itself: it says `onStartListening`, where a stale tile is
     * drawn right, and the press follows at once. Nobody reads a new drawing and presses it within a second.
     */
    fun pressedOldDrawing(correctedAt: Long?, now: Long): Boolean =
        correctedAt != null && now - correctedAt < 1_000

    /** The shortcut's word, or null where there is no shortcut: before a server is chosen. */
    fun shortcutLabel(publication: QuickPublication?, phase: SessionPhase): String? {
        if (publication == null || !publication.hasServer) return null
        val shown = if (publication.connectOverStop) SessionPhase.Idle else phase
        val label = when (shown) {
            SessionPhase.Idle -> publication.words.connect
            SessionPhase.Connecting, SessionPhase.Connected, SessionPhase.LinkLost, SessionPhase.Disconnecting ->
                publication.words.disconnect
        }
        return label.ifBlank { null }
    }

    /**
     * The shortcut as it should stand. A pin cannot be removed by an app, so under a disguise it is
     * disabled instead, and enabled again with the real launcher.
     */
    fun shortcut(publication: QuickPublication?, phase: SessionPhase, disguised: Boolean): ShortcutState {
        if (disguised) return ShortcutState.Disabled
        val label = shortcutLabel(publication, phase) ?: return ShortcutState.Absent
        return ShortcutState.Shown(label)
    }

    /** A television has no shade, and a disguised launcher has no tile. */
    fun tileComponent(television: Boolean, disguised: Boolean): TileComponent = when {
        television -> TileComponent.DisabledNow
        disguised -> TileComponent.DisabledAfterDrawing
        else -> TileComponent.Default
    }

    /** How long a press's request for the interface to connect stays valid. */
    const val CONNECT_REQUEST_LIFETIME_MILLIS = 30_000L

    /** Whether a request made at [requestedAt] still stands at [now], both on the monotonic clock. */
    fun connectRequestStands(requestedAt: Long?, now: Long): Boolean =
        requestedAt != null && now - requestedAt in 0..CONNECT_REQUEST_LIFETIME_MILLIS

    /** A tap on the tile. A connect under way is cancelled, as Home's button does. */
    fun press(publication: QuickPublication?, phase: SessionPhase): Press {
        if (publication != null && !publication.hasServer) return Press.Nothing
        if (publication?.connectOverStop == true) return Press.Connect
        if (publication == null && !connectionLive(phase)) return Press.Nothing
        return when (phase) {
            SessionPhase.Idle -> Press.Connect
            SessionPhase.Connecting, SessionPhase.Connected, SessionPhase.LinkLost -> Press.Disconnect
            SessionPhase.Disconnecting -> Press.Nothing
        }
    }

    /**
     * What a press decided to do, run when the tunnel may have moved on (a locked phone runs it after the
     * unlock): a connect over a tunnel that is already up, or a disconnect with none, does nothing.
     */
    fun requested(wantConnect: Boolean, publication: QuickPublication?, phase: SessionPhase): Press {
        val overStop = publication?.connectOverStop == true
        return when {
            wantConnect && (phase == SessionPhase.Idle || overStop) -> press(publication, phase)
            !wantConnect && connectionLive(phase) && !overStop -> press(publication, phase)
            else -> Press.Nothing
        }
    }
}
