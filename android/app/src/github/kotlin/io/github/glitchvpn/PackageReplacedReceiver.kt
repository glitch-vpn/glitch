// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.work.BackoffPolicy
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkRequest
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import java.util.concurrent.TimeUnit
import kotlin.coroutines.cancellation.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout

/**
 * Listens for Android's package-replaced broadcast after an in-app update. Reads and clears the
 * persisted reconnect flag synchronously, and when the VPN was on before the install, schedules
 * [PostUpdateReconnectWorker] with that input so the tunnel comes back by itself.
 */
class PackageReplacedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != Intent.ACTION_MY_PACKAGE_REPLACED) return
        if (!SelfUpdate.takeReconnectAfterUpdate(context)) return
        val request = OneTimeWorkRequestBuilder<PostUpdateReconnectWorker>()
            .setInputData(workDataOf(PostUpdateReconnectWorker.KEY_WAS_CONNECTED to true))
            .setBackoffCriteria(
                BackoffPolicy.EXPONENTIAL,
                PostUpdateReconnectWorker.RETRY_BACKOFF_SECONDS,
                TimeUnit.SECONDS,
            )
            .build()
        WorkManager.getInstance(context.applicationContext)
            .enqueueUniqueWork(WORK_NAME, ExistingWorkPolicy.REPLACE, request)
    }

    private companion object {
        const val WORK_NAME = "post_update_reconnect"
    }
}

/**
 * Starts a headless Flutter engine at `onPackageReplaced`, lets Dart reconnect the stored VPN
 * selection through the plugin, and destroys the engine once Dart signals `done`. Retries once
 * with backoff on failure or timeout, then gives up.
 */
class PostUpdateReconnectWorker(
    context: Context,
    params: WorkerParameters,
) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        if (!inputData.getBoolean(KEY_WAS_CONNECTED, false)) {
            return Result.success()
        }
        val attempt = runAttemptCount + 1
        val succeeded = try {
            withTimeout(RUN_LIMIT_MS) {
                runInHeadlessEngine()
            }
        } catch (_: TimeoutCancellationException) {
            Log.w(TAG, "Post-update reconnect timed out (attempt $attempt/$MAX_ATTEMPTS)")
            false
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (error: RuntimeException) {
            Log.w(
                TAG,
                "Post-update reconnect failed with ${error.javaClass.simpleName} " +
                    "(attempt $attempt/$MAX_ATTEMPTS)",
            )
            false
        }
        if (succeeded) {
            Log.i(TAG, "Post-update reconnect completed (attempt $attempt/$MAX_ATTEMPTS)")
            return Result.success()
        }
        if (attempt < MAX_ATTEMPTS) {
            Log.w(TAG, "Post-update reconnect retrying (attempt $attempt/$MAX_ATTEMPTS)")
            return Result.retry()
        }
        Log.w(TAG, "Post-update reconnect giving up after $attempt attempts")
        return Result.failure()
    }

    private suspend fun runInHeadlessEngine(): Boolean = withContext(Dispatchers.Main) {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(applicationContext)
        loader.ensureInitializationComplete(applicationContext, null)
        val engine = FlutterEngine(applicationContext)
        try {
            val done = CompletableDeferred<Boolean>()
            SelfUpdate.registerHeadless(engine.dartExecutor.binaryMessenger) { succeeded ->
                done.complete(succeeded)
            }
            engine.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(
                    loader.findAppBundlePath(),
                    "package:glitch_vpn/app/post_update_reconnect.dart",
                    "onPackageReplaced",
                ),
                listOf("true"),
            )
            done.await()
        } finally {
            engine.destroy()
        }
    }

    companion object {
        const val KEY_WAS_CONNECTED = "was_connected"
        const val RETRY_BACKOFF_SECONDS = WorkRequest.MIN_BACKOFF_MILLIS / 1000L
        private const val TAG = "PostUpdateReconnect"
        private const val MAX_ATTEMPTS = 2
        private const val RUN_LIMIT_MS = 60 * 1000L
    }
}
