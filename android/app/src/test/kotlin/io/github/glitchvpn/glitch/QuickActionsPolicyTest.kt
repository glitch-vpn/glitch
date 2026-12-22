// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import com.glitch_vpn.core.SessionPhase
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class QuickActionsPolicyTest {
    private val words = QuickWords(
        notConnected = "Not connected",
        connecting = "Connecting…",
        disconnecting = "Disconnecting…",
        noServer = "No server",
        connect = "Connect",
        disconnect = "Disconnect",
    )
    private val chosen = QuickPublication(hasServer = true, serverName = "Frankfurt", words = words)
    private val none = QuickPublication(hasServer = false, serverName = "Auto", words = words)

    private val everyPhase = SessionPhase.values().toList()
    private val liveConnection = listOf(SessionPhase.Connecting, SessionPhase.LinkLost, SessionPhase.Connected)

    @Test
    fun theTileIsUnavailableBeforeAServerIsChosenAndBeforeTheInterfaceHasSpoken() {
        assertEquals(
            TileFace(TileTint.Unavailable, "No server", TileIcon.Outline),
            QuickActionsPolicy.tile(none, SessionPhase.Idle, disguised = false),
        )
        assertEquals(
            TileFace(TileTint.Unavailable, null, TileIcon.Outline),
            QuickActionsPolicy.tile(null, SessionPhase.Idle, disguised = false),
        )
    }

    @Test
    fun aLiveTunnelShowsWithoutANameBeforeTheInterfaceHasSpoken() {
        assertEquals(
            TileFace(TileTint.Active, null, TileIcon.Filled),
            QuickActionsPolicy.tile(null, SessionPhase.Connected, disguised = false),
        )
        for (phase in listOf(SessionPhase.Connecting, SessionPhase.LinkLost)) {
            assertEquals(
                TileFace(TileTint.Inactive, null, TileIcon.Dots),
                QuickActionsPolicy.tile(null, phase, disguised = false),
            )
        }
    }

    @Test
    fun aPressEndsALiveTunnelWhoseSelectionWasNeverPublished() {
        for (phase in liveConnection) {
            assertEquals(Press.Disconnect, QuickActionsPolicy.press(null, phase))
            assertEquals(Press.Disconnect, QuickActionsPolicy.requested(false, null, phase))
        }
        assertEquals(Press.Nothing, QuickActionsPolicy.press(null, SessionPhase.Disconnecting))
        assertEquals(Press.Nothing, QuickActionsPolicy.requested(true, null, SessionPhase.Idle))
    }

    @Test
    fun theTileIsLitOnlyWhenConnectedAndNamesTheServer() {
        assertEquals(
            TileFace(TileTint.Active, "Frankfurt", TileIcon.Filled),
            QuickActionsPolicy.tile(chosen, SessionPhase.Connected, disguised = false),
        )
        for (phase in everyPhase - SessionPhase.Connected) {
            assertEquals(TileTint.Inactive, QuickActionsPolicy.tile(chosen, phase, disguised = false).tint)
        }
    }

    @Test
    fun aLostLinkDrawsAsConnectingDoes() {
        assertEquals(
            QuickActionsPolicy.tile(chosen, SessionPhase.Connecting, disguised = false),
            QuickActionsPolicy.tile(chosen, SessionPhase.LinkLost, disguised = false),
        )
    }

    @Test
    fun aDetachedInterfaceLeavesTheTileToTheLiveTunnel() {
        val cancelling = chosen.copy(connectOverStop = true, switching = "Switching")
        val detached = cancelling.withoutInterfaceState()
        assertEquals(TileFace(TileTint.Active, "Frankfurt", TileIcon.Filled),
            QuickActionsPolicy.tile(detached, SessionPhase.Connected, disguised = false))
        assertEquals(Press.Disconnect, QuickActionsPolicy.press(detached, SessionPhase.Connected))
    }

    @Test
    fun aStandingChangeKeepsTheConnectedTileAndUsesTheSharedStatusWord() {
        val switching = chosen.copy(switching = "Switching")
        assertEquals(TileFace(TileTint.Active, "Switching", TileIcon.Filled),
            QuickActionsPolicy.tile(switching, SessionPhase.Connected, disguised = false))
        assertEquals(TileFace(TileTint.Inactive, "Switching", TileIcon.Dots),
            QuickActionsPolicy.tile(switching, SessionPhase.Connecting, disguised = false))
        assertEquals(Press.Disconnect, QuickActionsPolicy.press(switching, SessionPhase.Connected))
    }

    @Test
    fun theTileIconFollowsTheState() {
        assertEquals(TileIcon.Outline, QuickActionsPolicy.tile(chosen, SessionPhase.Idle, disguised = false).icon)
        assertEquals(TileIcon.Dots, QuickActionsPolicy.tile(chosen, SessionPhase.Connecting, disguised = false).icon)
        assertEquals(TileIcon.Filled, QuickActionsPolicy.tile(chosen, SessionPhase.Connected, disguised = false).icon)
    }

    @Test
    fun theSecondLineIsTheStatesWord() {
        assertEquals("Not connected", QuickActionsPolicy.tile(chosen, SessionPhase.Idle, disguised = false).subtitle)
        assertEquals("Connecting…", QuickActionsPolicy.tile(chosen, SessionPhase.Connecting, disguised = false).subtitle)
        assertEquals("Connecting…", QuickActionsPolicy.tile(chosen, SessionPhase.LinkLost, disguised = false).subtitle)
        assertEquals("Disconnecting…", QuickActionsPolicy.tile(chosen, SessionPhase.Disconnecting, disguised = false).subtitle)
    }

    @Test
    fun aDisguisedLauncherDrawsAnUnavailableTileThatSaysNothingOfTheApp() {
        for (phase in everyPhase) {
            assertEquals(
                TileFace(TileTint.Unavailable, null, TileIcon.Neutral),
                QuickActionsPolicy.tile(chosen, phase, disguised = true),
            )
        }
    }

    @Test
    fun aTileThatSaysOtherThanTheStateIsStaleAndAMatchingOneIsNot() {
        val connected = QuickActionsPolicy.tile(chosen, SessionPhase.Connected, disguised = false)
        val idle = QuickActionsPolicy.tile(chosen, SessionPhase.Idle, disguised = false)
        assertTrue(QuickActionsPolicy.stale(TileShown(TileTint.Active, "Frankfurt"), idle))
        assertTrue(QuickActionsPolicy.stale(TileShown(TileTint.Inactive, "Connecting…"), idle))
        assertFalse(QuickActionsPolicy.stale(TileShown(TileTint.Inactive, "Not connected"), idle))
        assertFalse(QuickActionsPolicy.stale(TileShown(TileTint.Active, null), connected))
        assertFalse(QuickActionsPolicy.stale(TileShown(TileTint.Inactive, null), idle))
    }

    @Test
    fun aPressThatWokeTheServiceIsOnTheDrawingItCorrected() {
        assertTrue(QuickActionsPolicy.pressedOldDrawing(correctedAt = 5_000, now = 5_040))
        assertFalse(QuickActionsPolicy.pressedOldDrawing(correctedAt = 5_000, now = 6_000))
        assertFalse(QuickActionsPolicy.pressedOldDrawing(correctedAt = null, now = 5_040))
    }

    @Test
    fun theShortcutSaysConnectOnlyWhenNothingIsUpAndIsAbsentWithNoServer() {
        assertEquals("Connect", QuickActionsPolicy.shortcutLabel(chosen, SessionPhase.Idle))
        for (phase in everyPhase - SessionPhase.Idle) {
            assertEquals("Disconnect", QuickActionsPolicy.shortcutLabel(chosen, phase))
        }
        assertNull(QuickActionsPolicy.shortcutLabel(none, SessionPhase.Idle))
        assertNull(QuickActionsPolicy.shortcutLabel(null, SessionPhase.Idle))
    }

    @Test
    fun aPressConnectsDisconnectsOrCancelsAndIgnoresADimTile() {
        assertEquals(Press.Connect, QuickActionsPolicy.press(chosen, SessionPhase.Idle))
        for (phase in liveConnection) {
            assertEquals(Press.Disconnect, QuickActionsPolicy.press(chosen, phase))
        }
        assertEquals(Press.Nothing, QuickActionsPolicy.press(chosen, SessionPhase.Disconnecting))
        val cancelling = chosen.copy(connectOverStop = true)
        for (phase in everyPhase) {
            assertEquals(Press.Connect, QuickActionsPolicy.press(cancelling, phase))
            assertEquals(
                "Not connected",
                QuickActionsPolicy.tile(cancelling, phase, disguised = false).subtitle,
            )
            assertEquals("Connect", QuickActionsPolicy.shortcutLabel(cancelling, phase))
        }
        assertEquals(
            Press.Connect,
            QuickActionsPolicy.requested(true, cancelling, SessionPhase.Connecting),
        )
        assertEquals(
            Press.Nothing,
            QuickActionsPolicy.requested(false, cancelling, SessionPhase.Connecting),
        )
        assertEquals(Press.Nothing, QuickActionsPolicy.press(none, SessionPhase.Idle))
        assertEquals(Press.Nothing, QuickActionsPolicy.press(null, SessionPhase.Idle))
    }

    @Test
    fun aShortcutDoesWhatItSaidWhenTheTunnelStillAllowsIt() {
        assertEquals(Press.Connect, QuickActionsPolicy.requested(true, chosen, SessionPhase.Idle))
        for (phase in liveConnection) {
            assertEquals(Press.Disconnect, QuickActionsPolicy.requested(false, chosen, phase))
        }
    }

    @Test
    fun aShortcutDrawnBeforeTheStateChangedDoesNotUndoIt() {
        for (phase in liveConnection + SessionPhase.Disconnecting) {
            assertEquals(Press.Nothing, QuickActionsPolicy.requested(true, chosen, phase))
        }
        assertEquals(Press.Nothing, QuickActionsPolicy.requested(false, chosen, SessionPhase.Idle))
        assertEquals(Press.Nothing, QuickActionsPolicy.requested(false, chosen, SessionPhase.Disconnecting))
        assertEquals(Press.Nothing, QuickActionsPolicy.requested(true, none, SessionPhase.Idle))
    }

    @Test
    fun aPressOnALockedPhoneIsWhatItWasWhenMade() {
        // Pressed on a lit tile (a disconnect), then the tunnel ended while the phone stayed locked.
        val wantedConnect = QuickActionsPolicy.press(chosen, SessionPhase.Connected) == Press.Connect
        assertFalse(wantedConnect)
        assertEquals(Press.Nothing, QuickActionsPolicy.requested(wantedConnect, chosen, SessionPhase.Idle))
        // Pressed on a dark tile (a connect), then a tunnel came up meanwhile.
        for (phase in liveConnection) {
            assertEquals(Press.Nothing, QuickActionsPolicy.requested(true, chosen, phase))
        }
        // A press meant to turn off never becomes a connect.
        for (phase in everyPhase) {
            assertTrue(QuickActionsPolicy.requested(false, chosen, phase) != Press.Connect)
        }
    }

    @Test
    fun aDisguisedLauncherDisablesTheShortcutAndTheRealOneEnablesIt() {
        for (phase in everyPhase) {
            assertEquals(ShortcutState.Disabled, QuickActionsPolicy.shortcut(chosen, phase, disguised = true))
            assertEquals(ShortcutState.Disabled, QuickActionsPolicy.shortcut(null, phase, disguised = true))
        }
        assertEquals(
            ShortcutState.Shown("Connect"),
            QuickActionsPolicy.shortcut(chosen, SessionPhase.Idle, disguised = false),
        )
        assertEquals(ShortcutState.Absent, QuickActionsPolicy.shortcut(none, SessionPhase.Idle, disguised = false))
    }

    @Test
    fun aShortcutWithNoWordIsAbsent() {
        val blank = chosen.copy(words = words.copy(connect = ""))
        assertNull(QuickActionsPolicy.shortcutLabel(blank, SessionPhase.Idle))
    }

    @Test
    fun theTileComponentIsOffForATelevisionAtOnceAndForADisguiseAfterItsLastDrawing() {
        assertEquals(TileComponent.DisabledNow, QuickActionsPolicy.tileComponent(television = true, disguised = false))
        assertEquals(TileComponent.DisabledNow, QuickActionsPolicy.tileComponent(television = true, disguised = true))
        assertEquals(
            TileComponent.DisabledAfterDrawing,
            QuickActionsPolicy.tileComponent(television = false, disguised = true),
        )
        assertEquals(TileComponent.Default, QuickActionsPolicy.tileComponent(television = false, disguised = false))
    }

    @Test
    fun aConnectRequestStandsForThirtySecondsOnceMade() {
        assertTrue(QuickActionsPolicy.connectRequestStands(requestedAt = 1_000, now = 1_000))
        assertTrue(QuickActionsPolicy.connectRequestStands(requestedAt = 1_000, now = 31_000))
        assertFalse(QuickActionsPolicy.connectRequestStands(requestedAt = 1_000, now = 31_001))
        assertFalse(QuickActionsPolicy.connectRequestStands(requestedAt = null, now = 1_000))
        assertFalse(QuickActionsPolicy.connectRequestStands(requestedAt = 5_000, now = 1_000))
    }

    private class Effects(var consent: Boolean = true) {
        val calls = mutableListOf<String>()
        val runner = PressRunner(
            consentGranted = { calls += "consent"; consent },
            connect = { calls += "connect" },
            disconnect = { calls += "disconnect" },
            openApp = { calls += "openApp" },
        )
    }

    @Test
    fun theConsentIsAskedOnlyForAConnect() {
        for (press in listOf(Press.Disconnect, Press.Nothing)) {
            val effects = Effects()
            effects.runner.run(press)
            assertFalse("a $press asked for the consent", "consent" in effects.calls)
        }
        val effects = Effects()
        effects.runner.run(Press.Connect)
        assertEquals(listOf("consent", "connect"), effects.calls)
    }

    @Test
    fun aConnectWithNoConsentOpensTheAppAndStartsNothing() {
        val effects = Effects(consent = false)
        effects.runner.run(Press.Connect)
        assertEquals(listOf("consent", "openApp"), effects.calls)
    }

    @Test
    fun aProxyConnectSkipsTheConsentCheck() {
        val effects = Effects(consent = false)
        effects.runner.run(Press.Connect, requiresVpnConsent = false)
        assertEquals(listOf("connect"), effects.calls)
    }

    @Test
    fun aDisconnectGoesToTheServiceWhateverTheConsent() {
        val effects = Effects(consent = false)
        effects.runner.run(Press.Disconnect)
        assertEquals(listOf("disconnect"), effects.calls)
    }

    @Test
    fun theChannelsArgumentsAreReadBackAndAnyMissingFieldRefusesThem() {
        val words = mapOf(
            "notConnected" to "a", "connecting" to "b", "disconnecting" to "c",
            "noServer" to "d", "connect" to "e", "disconnect" to "f",
        )
        val arguments = mapOf("hasServer" to true, "serverName" to "Frankfurt", "words" to words)
        assertEquals(
            QuickPublication(true, "Frankfurt", QuickWords("a", "b", "c", "d", "e", "f")),
            QuickPublication.fromChannel(arguments),
        )
        assertNull(QuickPublication.fromChannel(null))
        assertNull(QuickPublication.fromChannel(arguments - "hasServer"))
        assertNull(QuickPublication.fromChannel(arguments + ("serverName" to 3)))
        assertNull(QuickPublication.fromChannel(arguments + ("words" to words - "noServer")))
    }
}
