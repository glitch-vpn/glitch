// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.app.Instrumentation
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor.AutoCloseInputStream
import android.os.ParcelFileDescriptor.AutoCloseOutputStream
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

/**
 * Runs a script as the shell user, as `adb shell` does, for integration_test/. The script comes over
 * the engine's own channel, which no other app reaches. Android 12 and later.
 */
class DeviceShell(private val instrumentation: Instrumentation) {
    fun listen() = instrumentation.runOnMainSync {
        val engine = checkNotNull(BackgroundRefresh.attachedEngine) { "The app has no engine" }
        // Also in integration_test/support/another_program.dart.
        MethodChannel(engine.dartExecutor.binaryMessenger, "scenarios/shell")
            .setMethodCallHandler { call, result ->
                thread {
                    val answer = runCatching { run(call.arguments as String) }
                    Handler(Looper.getMainLooper()).post {
                        answer.fold(result::success) { result.error("unrun", "$it", null) }
                    }
                }
            }
    }

    /** What [script] prints, its errors too. `TEST_APK` holds [OpenPage]. */
    private fun run(script: String): String {
        val testApk = instrumentation.context.applicationInfo.sourceDir
        val (output, input) = instrumentation.uiAutomation.executeShellCommandRw("sh")
        AutoCloseOutputStream(input).use {
            it.write("exec 2>&1\nTEST_APK=$testApk\n$script\n".toByteArray())
        }
        return AutoCloseInputStream(output).use { it.readBytes().decodeToString() }
    }
}
