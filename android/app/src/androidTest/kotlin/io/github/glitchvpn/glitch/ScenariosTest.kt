// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.net.ConnectivityManager
import android.net.NetworkCapabilities.TRANSPORT_VPN
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Test
import org.junit.runner.RunWith
import org.junit.runners.Parameterized
import org.junit.runners.Parameterized.Parameters
import pl.leancode.patrol.PatrolJUnitRunner

/** Every scenario of integration_test/ as one Android test. */
@RunWith(Parameterized::class)
class ScenariosTest(private val scenario: String) {
    @Test
    fun runScenario() {
        DeviceShell(instrumentation).listen()
        instrumentation.runDartTest(scenario)
    }

    companion object {
        private val instrumentation: PatrolJUnitRunner
            get() = InstrumentationRegistry.getInstrumentation() as PatrolJUnitRunner

        @JvmStatic
        @Parameters(name = "{0}")
        fun scenarios(): Array<Any> {
            // The first process of a run only lists the scenarios.
            val listing = InstrumentationRegistry.getArguments()
                .getString("listTestsForOrchestrator").toBoolean()
            if (listing) refuseUnderAnotherVpn()
            instrumentation.setUp(MainActivity::class.java)
            instrumentation.waitForPatrolAppService()
            return instrumentation.listDartTests()
        }

        /** Android carries one VPN at a time, so a scenario's connect would end the one in use. */
        private fun refuseUnderAnotherVpn() {
            val networks =
                instrumentation.targetContext.getSystemService(ConnectivityManager::class.java)
            @Suppress("DEPRECATION")
            val vpnIsOn = networks.allNetworks.any {
                networks.getNetworkCapabilities(it)?.hasTransport(TRANSPORT_VPN) == true
            }
            check(!vpnIsOn) { "A VPN is on: turn it off before the scenarios" }
        }
    }
}
