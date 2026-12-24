// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.Instrumentation
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor.AutoCloseInputStream
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

/**
 * Opens a page for the scenario as the shell user: the app's own traffic never enters its VPN. The
 * question comes over the engine's own channel, which no other app reaches, and names a page only.
 */
class PageReader(private val instrumentation: Instrumentation) {
    fun listen() = instrumentation.runOnMainSync {
        val engine = checkNotNull(BackgroundRefresh.attachedEngine) { "The app has no engine" }
        // Also in integration_test/support/another_program.dart.
        MethodChannel(engine.dartExecutor.binaryMessenger, "scenarios/page_reader")
            .setMethodCallHandler { call, result ->
                thread {
                    val answer = runCatching { read(call.arguments as String) }
                    Handler(Looper.getMainLooper()).post {
                        answer.fold(result::success) { result.error("unread", "$it", null) }
                    }
                }
            }
    }

    /** The page, or null when OpenPage says that it does not open. */
    private fun read(address: String): String? {
        val testApk = instrumentation.context.applicationInfo.sourceDir
        val output = instrumentation.uiAutomation.executeShellCommand(
            "env CLASSPATH=$testApk app_process / ${OpenPage::class.java.name} $address",
        )
        val said = AutoCloseInputStream(output).use { it.readBytes().decodeToString() }
        if (said.startsWith(OpenPage.CLOSED)) return null
        check(said.startsWith(OpenPage.OPENED)) { "OpenPage did not read $address: «$said»" }
        return said.removePrefix(OpenPage.OPENED)
    }
}
