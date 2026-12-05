// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn

import android.content.Context
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit
import kotlin.coroutines.cancellation.CancellationException
import kotlin.coroutines.resume
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout

/**
 * Refreshes the subscriptions that are due while the app is not on screen: a periodic job, every hour
 * within a quarter-hour's flex, that needs a network. With the activity's engine attached it asks that
 * engine's Dart to run the due refresh on its one database connection; otherwise it starts a headless
 * engine at `onBackgroundRefresh`, waits for `done` and destroys it. A run that ends in any way is a
 * success, since the next period tries again.
 */
class BackgroundRefreshWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        try {
            withTimeout(RUN_LIMIT_MS) {
                if (!runInAttachedEngine()) runInHeadlessEngine()
            }
            // What the headless run wrote reaches the interface's streams only when it is told.
            withContext(Dispatchers.Main) { notifyAttached("refreshed") }
        } catch (timeout: TimeoutCancellationException) {
            // The engine is destroyed by the run's own cleanup.
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (failure: RuntimeException) {
            // A start that failed leaves the job for the next period.
        }
        return Result.success()
    }

    private suspend fun runInAttachedEngine(): Boolean = withContext(Dispatchers.Main) {
        // Read on the main thread, where the activity destroys its engine.
        val engine = BackgroundRefresh.attachedEngine ?: return@withContext false
        suspendCancellableCoroutine { continuation ->
            // An engine destroyed mid-run never answers; the headless run takes over at once.
            val listener = object : FlutterEngine.EngineLifecycleListener {
                override fun onPreEngineRestart() {}
                override fun onEngineWillDestroy() {
                    if (continuation.isActive) continuation.resume(false)
                }
            }
            engine.addEngineLifecycleListener(listener)
            continuation.invokeOnCancellation { engine.removeEngineLifecycleListener(listener) }
            MethodChannel(engine.dartExecutor.binaryMessenger, BackgroundRefresh.CHANNEL)
                .invokeMethod("runDue", null, object : MethodChannel.Result {
                    override fun success(result: Any?) = finish(true)
                    override fun error(code: String, message: String?, details: Any?) = finish(true)
                    // The activity's Dart has not set its handler yet.
                    override fun notImplemented() = finish(false)

                    private fun finish(ran: Boolean) {
                        engine.removeEngineLifecycleListener(listener)
                        if (continuation.isActive) continuation.resume(ran)
                    }
                })
        }
    }

    private suspend fun runInHeadlessEngine() = withContext(Dispatchers.Main) {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(applicationContext)
        loader.ensureInitializationComplete(applicationContext, null)
        val engine = FlutterEngine(applicationContext)
        try {
            val done = CompletableDeferred<Unit>()
            // The push posts through this engine's channel once the interface is gone.
            Notices(applicationContext).register(engine.dartExecutor.binaryMessenger, null)
            MethodChannel(engine.dartExecutor.binaryMessenger, BackgroundRefresh.CHANNEL)
                .setMethodCallHandler { call, result ->
                    if (call.method == "done") {
                        done.complete(Unit)
                        result.success(null)
                    } else {
                        result.notImplemented()
                    }
                }
            engine.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(
                    loader.findAppBundlePath(),
                    "package:glitch_vpn/app/background_refresh.dart",
                    "onBackgroundRefresh",
                )
            )
            done.await()
        } finally {
            engine.destroy()
        }
    }

    private fun notifyAttached(method: String) {
        val engine = BackgroundRefresh.attachedEngine ?: return
        MethodChannel(engine.dartExecutor.binaryMessenger, BackgroundRefresh.CHANNEL).invokeMethod(method, null)
    }

    private companion object {
        // Under the ten minutes WorkManager lets a job run.
        const val RUN_LIMIT_MS = 9 * 60 * 1000L
    }
}

/**
 * The background refresh's switch and the engine it prefers: the one `MainActivity` has attached, so one
 * database connection serves a run while the interface is up. Dart enables the job while a subscription
 * exists and cancels it when none does, over the channel `io.github.glitchvpn/background`.
 */
object BackgroundRefresh {
    // The same name is `backgroundChannel` in `platform_channels.dart`.
    const val CHANNEL = "io.github.glitchvpn/background"
    private const val WORK_NAME = "background_refresh"

    internal val constraints = Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build()

    @Volatile
    var attachedEngine: FlutterEngine? = null

    fun register(context: Context, messenger: BinaryMessenger) {
        val appContext = context.applicationContext
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result -> handle(appContext, call, result) }
    }

    private fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "schedule" -> {
                schedule(context)
                result.success(null)
            }
            "cancel" -> {
                WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // UPDATE keeps the period's place while it is already enqueued, so a launch does not restart the hour.
    private fun schedule(context: Context) {
        val request = PeriodicWorkRequestBuilder<BackgroundRefreshWorker>(1, TimeUnit.HOURS, 15, TimeUnit.MINUTES)
            .setConstraints(constraints)
            .build()
        WorkManager.getInstance(context)
            .enqueueUniquePeriodicWork(WORK_NAME, ExistingPeriodicWorkPolicy.UPDATE, request)
    }
}
