// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.Instrumentation
import android.os.ParcelFileDescriptor.AutoCloseInputStream
import java.io.Closeable
import java.io.IOException
import java.net.InetAddress
import java.net.ServerSocket
import kotlin.concurrent.thread

/**
 * Runs a scenario's commands as the shell user, one line a connection. The app's own traffic never
 * enters its VPN, so what another program meets is asked from here.
 */
class ShellForScenarios(private val instrumentation: Instrumentation) : Closeable {
    // Also in integration_test/support/device.dart.
    private val server = ServerSocket(18599, 5, InetAddress.getByName("127.0.0.1"))

    // Where app_process finds a class of the tests.
    private val testApk = instrumentation.context.applicationInfo.sourceDir

    init {
        thread(isDaemon = true) {
            try {
                while (true) server.accept().use { asked ->
                    val command = asked.getInputStream().bufferedReader().readLine()
                    val output = instrumentation.uiAutomation
                        .executeShellCommand("env CLASSPATH=$testApk $command")
                    AutoCloseInputStream(output).use { it.copyTo(asked.getOutputStream()) }
                }
            } catch (_: IOException) {
                // close() ends the wait for the next command.
            }
        }
    }

    override fun close() = server.close()
}
