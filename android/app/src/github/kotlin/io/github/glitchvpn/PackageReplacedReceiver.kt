// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import kotlin.coroutines.cancellation.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout

/**
 * Listens for Android's package-replaced broadcast after an in-app update. When the VPN was on
 * before the install, schedules [PostUpdateReconnectWorker] so the tunnel comes back by itself.
 */
class PackageReplacedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != Intent.ACTION_MY_PACKAGE_REPLACED) return
        if (!SelfUpdate.shouldReconnectAfterUpdate(context)) return
        val request = OneTimeWorkRequestBuilder<PostUpdateReconnectWorker>().build()
        WorkManager.getInstance(context.applicationContext)
            .enqueueUniqueWork(WORK_NAME, ExistingWorkPolicy.REPLACE, request)
    }

    private companion object {
        const val WORK_NAME = "post_update_reconnect"
    }
}

/**
 * Starts a headless Flutter engine at `onPackageReplaced`, lets Dart reconnect the stored VPN
 * selection through the plugin, and destroys the engine once Dart signals `done`.
 */
class PostUpdateReconnectWorker(
    context: Context,
    params: WorkerParameters,
) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        try {
            withTimeout(RUN_LIMIT_MS) {
                runInHeadlessEngine()
            }
        } catch (_: TimeoutCancellationException) {
            // The engine is destroyed by the run's own cleanup.
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (_: RuntimeException) {
            // A failed reconnect leaves the app idle rather than looping.
        }
        return Result.success()
    }

    private suspend fun runInHeadlessEngine() = withContext(Dispatchers.Main) {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(applicationContext)
        loader.ensureInitializationComplete(applicationContext, null)
        val engine = FlutterEngine(applicationContext)
        try {
            val done = CompletableDeferred<Unit>()
            SelfUpdate.registerHeadless(
                applicationContext,
                engine.dartExecutor.binaryMessenger,
            ) { done.complete(Unit) }
            engine.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(
                    loader.findAppBundlePath(),
                    "package:glitch_vpn/app/post_update_reconnect.dart",
                    "onPackageReplaced",
                ),
            )
            done.await()
        } finally {
            engine.destroy()
        }
    }

    private companion object {
        const val RUN_LIMIT_MS = 60 * 1000L
    }
}
