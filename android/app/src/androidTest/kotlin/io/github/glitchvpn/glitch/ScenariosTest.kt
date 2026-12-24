// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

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
        ShellForScenarios(instrumentation).use {
            instrumentation.runDartTest(scenario)
        }
    }

    companion object {
        private val instrumentation: PatrolJUnitRunner
            get() = InstrumentationRegistry.getInstrumentation() as PatrolJUnitRunner

        @JvmStatic
        @Parameters(name = "{0}")
        fun scenarios(): Array<Any> {
            instrumentation.setUp(MainActivity::class.java)
            instrumentation.waitForPatrolAppService()
            return instrumentation.listDartTests()
        }
    }
}
