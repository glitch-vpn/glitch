// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

/**
 * The quick settings tile: the tunnel's state, and a press that connects or disconnects it. What it
 * shows and does is decided in [QuickActionsPolicy]. It is an active tile: Android binds it for a press
 * and when [refresh] asks, which the plugin's phase broadcast does through [QuickActionsReceiver], so it
 * is drawn right with the shade closed and no app alive. A long press opens the app (the
 * `QS_TILE_PREFERENCES` filter of [MainActivity]).
 */
class QuickTileService : TileService() {
    private var lastDrawn: TileFace? = null

    // What the shade showed as Android began to listen, null where an earlier process drew something else.
    private var shownAtStart: TileFace? = null
    private var untoldAtStart = false
    private var correctedAt: Long? = null

    override fun onTileAdded() {
        render()
    }

    override fun onStartListening() {
        lastDrawn = null
        listening = this
        val face = face()
        val shown = shown()
        shownAtStart = lastInShade ?: face.takeUnless { shown != null && QuickActionsPolicy.stale(shown, face) }
        untoldAtStart = lastInShade == null && shown != null && QuickActionsPolicy.untold(shown)
        correctedAt = if (shownAtStart == face && !untoldAtStart) null else SystemClock.elapsedRealtime()
        render()
    }

    override fun onStopListening() {
        release()
    }

    override fun onDestroy() {
        release()
        super.onDestroy()
    }

    // Nothing of ours holds the service once Android stops listening to it.
    private fun release() {
        if (listening === this) listening = null
    }

    override fun onClick() {
        val corrected = QuickActionsPolicy.pressedOldDrawing(correctedAt, SystemClock.elapsedRealtime())
        correctedAt = null
        val publication = QuickActions.publication(this)
        val phase = QuickActions.phase
        val appRuns = QuickActions.appRuns
        val decided = when {
            corrected && untoldAtStart -> QuickActionsPolicy.pressUntold(publication, phase, appRuns)
            corrected -> QuickActionsPolicy.pressOn(shownAtStart, publication, phase, appRuns)
            else -> QuickActionsPolicy.pressOn(lastDrawn, publication, phase, appRuns)
        }
        if (decided == Press.Nothing) {
            lastDrawn = null
            render()
            QuickActions.updateShortcut(this)
            return
        }
        // The direction is what the person saw when pressing; a locked phone runs it after the unlock.
        val wantConnect = decided == Press.Connect
        if (isLocked) unlockAndRun { press(wantConnect) } else press(wantConnect)
    }

    private fun press(wantConnect: Boolean) {
        val press = QuickActionsPolicy.requested(
            wantConnect,
            QuickActions.publication(this),
            QuickActions.phase,
            QuickActions.appRuns,
        )
        QuickActions.perform(this, press, ::openApp)
    }

    private fun face() = QuickActionsPolicy.tile(
        QuickActions.publication(this),
        QuickActions.phase,
        QuickActions.disguised(this),
    )

    private fun shown(): TileShown? {
        val tile = qsTile ?: return null
        return TileShown(
            tint = when (tile.state) {
                Tile.STATE_ACTIVE -> TileTint.Active
                Tile.STATE_INACTIVE -> TileTint.Inactive
                else -> TileTint.Unavailable
            },
            subtitle = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) tile.subtitle?.toString() else null,
        )
    }

    private fun openApp(launch: Intent) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(
                PendingIntent.getActivity(this, 0, launch, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            )
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(launch)
        }
    }

    private fun render() {
        val tile = qsTile ?: return
        val disguised = QuickActions.disguised(this)
        val face = face()
        if (face == lastDrawn) return
        lastDrawn = face
        tile.state = when (face.tint) {
            TileTint.Unavailable -> Tile.STATE_UNAVAILABLE
            TileTint.Inactive -> Tile.STATE_INACTIVE
            TileTint.Active -> Tile.STATE_ACTIVE
        }
        tile.label = if (disguised) LauncherDisguise(this).label() else getString(R.string.app_name)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) tile.subtitle = face.subtitle
        tile.icon = Icon.createWithResource(
            this,
            when (face.icon) {
                TileIcon.Outline -> R.drawable.ic_quick_tile_outline
                TileIcon.Dots -> R.drawable.ic_quick_tile_dots
                TileIcon.Filled -> R.drawable.ic_quick_tile_filled
                TileIcon.Neutral -> R.drawable.ic_quick_tile_neutral
            },
        )
        tile.updateTile()
        lastInShade = face
    }

    companion object {
        @Volatile private var listening: QuickTileService? = null

        // Null until the first drawing: what the shade shows then was drawn before the process ended. It outlives
        // the service, which Android binds again for each press.
        private var lastInShade: TileFace? = null
        private val handler = Handler(Looper.getMainLooper())

        /**
         * Draws the tile again: at once where Android is listening to it, otherwise by asking Android to
         * bind it, which calls [onStartListening]. A listening service is not told again.
         */
        fun refresh(context: Context) {
            val service = listening
            if (service != null) {
                handler.post(service::render)
            } else {
                requestListeningState(context, ComponentName(context, QuickTileService::class.java))
            }
        }
    }
}
