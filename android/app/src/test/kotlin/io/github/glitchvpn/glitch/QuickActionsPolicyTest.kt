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
    @Test
    fun aDisconnectShortcutCanCancelRecoveryBeforeTheServiceStarts() {
        assertEquals(Press.Disconnect, requested(false, chosen, SessionPhase.Idle))
    }

    @Test
    fun aPressOnTheLastProcessesTileKeepsItsDirectionThroughoutRecovery() {
        for (phase in listOf(SessionPhase.Idle, SessionPhase.Connecting, SessionPhase.Connected)) {
            val face = QuickActionsPolicy.tile(chosen, phase, disguised = false)
            fun onDrawing(shown: TileShown): Press {
                val drawn = QuickActionsPolicy.drawingAtStart(null, shown, face, words)
                return QuickActionsPolicy.pressOn(drawn, chosen, phase)
            }
            assertEquals(Press.Disconnect, onDrawing(TileShown(TileTint.Active, "Frankfurt")))
            assertEquals(Press.Disconnect, onDrawing(TileShown(TileTint.Active, null)))
            assertEquals(Press.Disconnect, onDrawing(TileShown(TileTint.Inactive, words.connecting)))
            val off = onDrawing(TileShown(TileTint.Inactive, words.notConnected))
            assertEquals(if (phase == SessionPhase.Idle) Press.Connect else Press.Nothing, off)
        }
    }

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

    private fun press(publication: QuickPublication?, phase: SessionPhase) =
        QuickActionsPolicy.press(publication, phase)

    private fun requested(
        wantConnect: Boolean,
        publication: QuickPublication?,
        phase: SessionPhase,
    ) = QuickActionsPolicy.requested(wantConnect, publication, phase)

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
            assertEquals(Press.Disconnect, press(null, phase))
            assertEquals(Press.Disconnect, requested(false, null, phase))
        }
        assertEquals(Press.Nothing, press(null, SessionPhase.Disconnecting))
        assertEquals(Press.Nothing, requested(true, null, SessionPhase.Idle))
    }

    @Test
    fun aLiveTunnelCanBeStoppedWhenNoServerIsSaved() {
        for (phase in liveConnection) {
            assertEquals(Press.Disconnect, press(none, phase))
            assertEquals(Press.Disconnect, requested(false, none, phase))
            assertEquals("Disconnect", QuickActionsPolicy.shortcutLabel(none, phase))
            assertFalse(QuickActionsPolicy.tile(none, phase, disguised = false).tint == TileTint.Unavailable)
        }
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
        assertEquals(Press.Disconnect, press(detached, SessionPhase.Connected))
    }

    @Test
    fun aStandingChangeKeepsTheConnectedTileAndUsesTheSharedStatusWord() {
        val switching = chosen.copy(switching = "Switching")
        assertEquals(TileFace(TileTint.Active, "Switching", TileIcon.Filled),
            QuickActionsPolicy.tile(switching, SessionPhase.Connected, disguised = false))
        assertEquals(TileFace(TileTint.Inactive, "Switching", TileIcon.Dots),
            QuickActionsPolicy.tile(switching, SessionPhase.Connecting, disguised = false))
        assertEquals(Press.Disconnect, press(switching, SessionPhase.Connected))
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

    private fun TileOffer.draw(phase: SessionPhase, now: Long, shown: TileShown? = null) =
        drawn(shown, QuickActionsPolicy.tile(chosen, phase, disguised = false), words, now)

    private val litByTheLastProcess = TileShown(TileTint.Active, "Frankfurt")

    @Test
    fun aPressThatWokeTheProcessIsOnTheDrawingItCorrected() {
        fun pressAfter(delay: Long) = TileOffer().run {
            draw(SessionPhase.Idle, now = 5_000, shown = litByTheLastProcess)
            press(chosen, SessionPhase.Idle, now = 5_000 + delay)
        }
        assertEquals(Press.Disconnect, pressAfter(40))
        assertEquals(Press.Disconnect, pressAfter(999))
        assertEquals(Press.Connect, pressAfter(1_000))
    }

    @Test
    fun aPressIsOnTheLitTileHoweverOftenTheNextProcessDrawsItAgain() {
        // The process comes up for the tile, and Android binds it once more for the press.
        val stillIdle = TileOffer().apply {
            draw(SessionPhase.Idle, now = 5_000, shown = litByTheLastProcess)
            draw(SessionPhase.Idle, now = 5_130, shown = TileShown(TileTint.Inactive, words.notConnected))
        }
        assertEquals(Press.Disconnect, stillIdle.press(chosen, SessionPhase.Idle, now = 5_140))

        // The recovery begins between the two.
        val recovering = TileOffer().apply {
            draw(SessionPhase.Idle, now = 5_000, shown = litByTheLastProcess)
            draw(SessionPhase.Connecting, now = 5_190, shown = TileShown(TileTint.Inactive, words.notConnected))
        }
        assertEquals(Press.Disconnect, recovering.press(chosen, SessionPhase.Connecting, now = 5_192))
    }

    @Test
    fun aDimTileOfTheLastProcessWithNoWordsIsPressedByWhatRuns() {
        fun pressDuring(phase: SessionPhase) = TileOffer().run {
            draw(phase, now = 5_000, shown = TileShown(TileTint.Inactive, null))
            press(chosen, phase, now = 5_040)
        }
        assertEquals(Press.Connect, pressDuring(SessionPhase.Idle))
        assertEquals(Press.Disconnect, pressDuring(SessionPhase.Connecting))
    }

    @Test
    fun aSecondPressIsOnWhatTheFirstOneBrought() {
        val offer = TileOffer().apply { draw(SessionPhase.Idle, now = 1_000) }
        assertEquals(Press.Connect, offer.press(chosen, SessionPhase.Idle, now = 9_000))
        offer.draw(SessionPhase.Connecting, now = 9_050)
        assertEquals(Press.Disconnect, offer.press(chosen, SessionPhase.Connecting, now = 9_600))
    }

    @Test
    fun aSessionThatEndsUnderTheFingerIsNotConnectedAgain() {
        val offer = TileOffer().apply {
            draw(SessionPhase.Connected, now = 1_000)
            draw(SessionPhase.Idle, now = 9_000)
        }
        assertEquals(Press.Disconnect, offer.press(chosen, SessionPhase.Idle, now = 9_100))
        assertEquals(Press.Connect, offer.press(chosen, SessionPhase.Idle, now = 9_900))
    }

    @Test
    fun theShortcutSaysWhatItsPressDoesAndIsAbsentWithNoServer() {
        for (phase in liveConnection) {
            assertEquals("Disconnect", QuickActionsPolicy.shortcutLabel(chosen, phase))
        }
        for (phase in listOf(SessionPhase.Idle, SessionPhase.Disconnecting)) {
            assertEquals("Connect", QuickActionsPolicy.shortcutLabel(chosen, phase))
        }
        for (phase in everyPhase) {
            val connects = QuickActionsPolicy.shortcutConnects(chosen, phase)
            assertEquals(press(chosen, phase), requested(connects, chosen, phase))
        }
        assertNull(QuickActionsPolicy.shortcutLabel(none, SessionPhase.Idle))
        assertNull(QuickActionsPolicy.shortcutLabel(null, SessionPhase.Idle))
    }

    @Test
    fun aPressConnectsDisconnectsOrCancelsAndIgnoresADimTile() {
        assertEquals(Press.Connect, press(chosen, SessionPhase.Idle))
        for (phase in liveConnection) {
            assertEquals(Press.Disconnect, press(chosen, phase))
        }
        val cancelling = chosen.copy(connectOverStop = true)
        for (phase in everyPhase) {
            assertEquals(Press.Connect, press(cancelling, phase))
            assertEquals(
                "Not connected",
                QuickActionsPolicy.tile(cancelling, phase, disguised = false).subtitle,
            )
            assertEquals("Connect", QuickActionsPolicy.shortcutLabel(cancelling, phase))
        }
        assertEquals(
            Press.Connect,
            requested(true, cancelling, SessionPhase.Connecting),
        )
        assertEquals(
            Press.Nothing,
            requested(false, cancelling, SessionPhase.Connecting),
        )
        assertEquals(Press.Nothing, press(none, SessionPhase.Idle))
        assertEquals(Press.Nothing, press(null, SessionPhase.Idle))
    }

    @Test
    fun aPressWhileTheSessionEndsConnectsOnceItIsOver() {
        val ending = SessionPhase.Disconnecting
        assertEquals("Disconnecting…", QuickActionsPolicy.tile(chosen, ending, disguised = false).subtitle)
        assertEquals(Press.Connect, press(chosen, ending))
        assertEquals(Press.Connect, requested(true, chosen, ending))
        assertEquals(Press.Nothing, requested(false, chosen, ending))
        assertEquals(Press.Nothing, press(none, ending))
        assertEquals(Press.Nothing, press(null, ending))
        assertTrue(QuickActionsPolicy.stopUnderWay(chosen, ending))
        for (phase in liveConnection + SessionPhase.Idle) {
            assertFalse(QuickActionsPolicy.stopUnderWay(chosen, phase))
        }
    }

    @Test
    fun aSessionTheAppIsEndingReadsDisconnectingBeforeThePluginStopsIt() {
        val ending = chosen.copy(sessionEnding = true)
        for (phase in everyPhase) {
            assertEquals("Disconnecting…", QuickActionsPolicy.tile(ending, phase, disguised = false).subtitle)
            assertEquals(Press.Connect, press(ending, phase))
            assertTrue(QuickActionsPolicy.stopUnderWay(ending, phase))
        }
        assertEquals(Press.Disconnect, press(ending.withoutInterfaceState(), SessionPhase.Connected))
    }

    @Test
    fun aConnectThatWaitsForTheStopReadsConnectingAndAPressTakesItBack() {
        val waiting = chosen.copy(connectWaits = true)
        for (phase in everyPhase) {
            assertEquals("Connecting…", QuickActionsPolicy.tile(waiting, phase, disguised = false).subtitle)
            assertEquals("Disconnect", QuickActionsPolicy.shortcutLabel(waiting, phase))
            assertEquals(Press.Disconnect, press(waiting, phase))
            assertTrue(QuickActionsPolicy.stopUnderWay(waiting, phase))
        }
        assertEquals(Press.Connect, press(waiting.withoutInterfaceState(), SessionPhase.Idle))
    }

    @Test
    fun aPressMeansWhatTheTileShowedAndNotWhatTheStateBecame() {
        fun drawn(publication: QuickPublication, phase: SessionPhase) =
            QuickActionsPolicy.tile(publication, phase, disguised = false)
        fun pressOn(drawn: TileFace?, publication: QuickPublication, phase: SessionPhase) =
            QuickActionsPolicy.pressOn(drawn, publication, phase)

        val ending = chosen.copy(sessionEnding = true)
        val cancelling = chosen.copy(connectOverStop = true)
        val waiting = chosen.copy(connectWaits = true)
        val switching = chosen.copy(switching = "Switching")
        val offersDisconnect = liveConnection.map { drawn(chosen, it) } + drawn(switching, SessionPhase.Connected)
        for (face in offersDisconnect) {
            // The stop began elsewhere, or by this tile, before the tile was drawn again.
            assertEquals(Press.Nothing, pressOn(face, chosen, SessionPhase.Disconnecting))
            assertEquals(Press.Disconnect, pressOn(face, chosen, SessionPhase.Idle))
            for (phase in everyPhase) {
                assertEquals(Press.Nothing, pressOn(face, ending, phase))
                assertEquals(Press.Nothing, pressOn(face, cancelling, phase))
                assertEquals(Press.Disconnect, pressOn(face, waiting, phase))
            }
            for (phase in liveConnection) assertEquals(Press.Disconnect, pressOn(face, chosen, phase))
        }

        val offersConnect = listOf(
            drawn(chosen, SessionPhase.Idle),
            drawn(chosen, SessionPhase.Disconnecting),
            drawn(ending, SessionPhase.Connected),
        )
        for (face in offersConnect) {
            for (phase in listOf(SessionPhase.Disconnecting, SessionPhase.Idle)) {
                assertEquals(Press.Connect, pressOn(face, chosen, phase))
            }
            for (phase in everyPhase) {
                assertEquals(Press.Connect, pressOn(face, ending, phase))
                assertEquals(Press.Nothing, pressOn(face, waiting, phase))
            }
            for (phase in liveConnection) assertEquals(Press.Nothing, pressOn(face, chosen, phase))
        }

        assertEquals(Press.Nothing, pressOn(null, chosen, SessionPhase.Idle))
        assertEquals(Press.Nothing, pressOn(drawn(none, SessionPhase.Idle), chosen, SessionPhase.Idle))
    }

    @Test
    fun aPressOnADrawingThatCannotBeToldConnectsOnlyWhenNothingRuns() {
        fun pressUntold(publication: QuickPublication, phase: SessionPhase) =
            QuickActionsPolicy.pressUntold(publication, phase)

        assertTrue(QuickActionsPolicy.untold(TileShown(TileTint.Inactive, null)))
        assertTrue(QuickActionsPolicy.untold(TileShown(TileTint.Inactive, "")))
        assertFalse(QuickActionsPolicy.untold(TileShown(TileTint.Inactive, "Connecting…")))
        assertFalse(QuickActionsPolicy.untold(TileShown(TileTint.Active, null)))

        assertEquals(Press.Connect, pressUntold(chosen, SessionPhase.Idle))
        for (phase in liveConnection) {
            assertEquals(Press.Disconnect, pressUntold(chosen, phase))
        }
        assertEquals(Press.Nothing, pressUntold(chosen, SessionPhase.Disconnecting))
        for (phase in everyPhase) {
            assertEquals(Press.Disconnect, pressUntold(chosen.copy(connectWaits = true), phase))
            assertEquals(Press.Nothing, pressUntold(chosen.copy(sessionEnding = true), phase))
            assertEquals(Press.Nothing, pressUntold(chosen.copy(connectOverStop = true), phase))
        }
    }

    @Test
    fun aShortcutDoesWhatItSaidWhenTheTunnelStillAllowsIt() {
        assertEquals(Press.Connect, requested(true, chosen, SessionPhase.Idle))
        for (phase in liveConnection) {
            assertEquals(Press.Disconnect, requested(false, chosen, phase))
        }
    }

    @Test
    fun aShortcutDrawnBeforeTheStateChangedDoesNotUndoIt() {
        for (phase in liveConnection) {
            assertEquals(Press.Nothing, requested(true, chosen, phase))
        }
        assertEquals(Press.Connect, requested(true, chosen, SessionPhase.Disconnecting))
        assertEquals(Press.Disconnect, requested(false, chosen, SessionPhase.Idle))
        assertEquals(Press.Nothing, requested(false, chosen, SessionPhase.Disconnecting))
        assertEquals(Press.Nothing, requested(true, none, SessionPhase.Idle))
    }

    @Test
    fun aPressOnALockedPhoneIsWhatItWasWhenMade() {
        // Pressed on a lit tile (a disconnect), then the tunnel ended while the phone stayed locked.
        val wantedConnect = press(chosen, SessionPhase.Connected) == Press.Connect
        assertFalse(wantedConnect)
        assertEquals(Press.Disconnect, requested(wantedConnect, chosen, SessionPhase.Idle))
        // Pressed on a dark tile (a connect), then a tunnel came up meanwhile.
        for (phase in liveConnection) {
            assertEquals(Press.Nothing, requested(true, chosen, phase))
        }
        // A press meant to turn off never becomes a connect.
        for (phase in everyPhase) {
            assertTrue(requested(false, chosen, phase) != Press.Connect)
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
