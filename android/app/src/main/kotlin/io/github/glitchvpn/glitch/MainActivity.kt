package io.github.glitchvpn.glitch

import android.Manifest
import android.app.Activity
import android.app.ActivityManager
import android.app.AppOpsManager
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.graphics.Point
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.os.Process
import android.provider.OpenableColumns
import android.provider.Settings
import android.view.KeyEvent
import android.view.ViewGroup
import android.view.inputmethod.InputMethodManager
import android.widget.FrameLayout
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.github.glitchvpn.television.TelevisionPlugin
import java.io.ByteArrayOutputStream
import java.util.concurrent.Callable
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.TimeoutException
import kotlin.concurrent.thread

/**
 * Hands the `glitch://` link an intent carries to Dart, once each ([PressHandover]).
 * Answers the QR scanner's two questions the camera plugin cannot: whether the system would still show
 * its camera dialog, and the app's settings page. Answers whether the network the device is on carries
 * a limit, which a background download waits on when the user asked it to. Says whether the system shows
 * the app's notifications and opens the page that changes it. Opens the system's VPN
 * settings, where the user turns the always-on VPN and its lockdown on, and names the Android release. Writes a file the user picks
 * through the system's document picker, from bytes Dart hands over, and reads one it picks up to a limit
 * Dart names, refusing a larger one before it is read. Says the name the device's user gave it, which
 * the device link shows the other end. On Xiaomi, reads
 * Autostart and opens the Autostart list, or App info when the list cannot be opened. Tells Dart when
 * this activity is created again against an engine that is already running. Reports whether
 * Android calls the device low on RAM and how much memory it has, which Reduce motion reads. Reads why the
 * previous process ended. On a television,
 * takes the keyboard's first Back before the keyboard does while that keyboard is up for the
 * app. Dart saying it is handled, stopping the watch, and leaving the app all end that wait. Hands over the
 * notice a tap on the shade opened, and lends the background refresh its engine while it is attached.
 * Holds a phone upright. Of the intent it was opened with it keeps what the app answers ([answeredIntent]).
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private val notices by lazy { Notices(this) }
    private val links = PressHandover<String> { channel?.invokeMethod("link", it) }
    private var pendingDocument: MethodChannel.Result? = null
    private var pendingDocumentBytes: ByteArray? = null
    private var pendingOpen: MethodChannel.Result? = null
    private var pendingOpenLimit = 0L
    private var keyboardForcedShown = false
    private var television: MethodChannel? = null
    private var watchingKeyboard = false
    private var keyboardUp = false
    private var selfUpdate: AutoCloseable? = null
    private var quickActions: AutoCloseable? = null

    // Flutter sends the MaterialApp title to Recents after the activity opens.
    @Suppress("DEPRECATION")
    override fun setTaskDescription(taskDescription: ActivityManager.TaskDescription) {
        val description = try {
            val launcher = LauncherDisguise(this)
            if (launcher.isDisguised()) ActivityManager.TaskDescription(launcher.label()) else taskDescription
        } catch (_: RuntimeException) {
            ActivityManager.TaskDescription("")
        }
        super.setTaskDescription(description)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        LauncherDisguise(this).register(flutterEngine)
        SecretClipboard(this).register(flutterEngine.dartExecutor.binaryMessenger)
        quickActions?.close()
        quickActions = QuickActions.register(this, flutterEngine.dartExecutor.binaryMessenger)
        notices.register(flutterEngine.dartExecutor.binaryMessenger)
        BackgroundRefresh.register(this, flutterEngine.dartExecutor.binaryMessenger)
        BackgroundRefresh.attachedEngine = flutterEngine
        selfUpdate?.close()
        selfUpdate = SelfUpdate.register(this, flutterEngine.dartExecutor.binaryMessenger)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "takeInitialLink") {
                    result.success(links.takeWaiting())
                    links.sendOvertaken()
                } else {
                    result.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CAMERA_CHANNEL)
            .setMethodCallHandler(::handleCamera)
        DeviceNetwork.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NOTIFICATIONS_CHANNEL)
            .setMethodCallHandler(::handleNotifications)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_SETTINGS_CHANNEL)
            .setMethodCallHandler(::handleSystemSettings)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DOCUMENTS_CHANNEL)
            .setMethodCallHandler(::handleDocuments)
        television = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TELEVISION_CHANNEL).also {
            it.setMethodCallHandler(::handleTelevision)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler(::handleDevice)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUTOSTART_CHANNEL)
            .setMethodCallHandler(::handleAutostart)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        if (BackgroundRefresh.attachedEngine === flutterEngine) BackgroundRefresh.attachedEngine = null
        quickActions?.close()
        quickActions = null
        selfUpdate?.close()
        selfUpdate = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun handleDevice(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "deviceName") {
            // The key of Settings.Global.DEVICE_NAME, which the constant names only from API 25.
            val name = Settings.Global.getString(contentResolver, "device_name")
            result.success(if (name.isNullOrBlank()) Build.MODEL else name)
        } else if (call.method == "memory") {
            val manager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val memory = ActivityManager.MemoryInfo().also { manager.getMemoryInfo(it) }
            result.success(
                mapOf(
                    "isLowRamDevice" to manager.isLowRamDevice,
                    "totalMemoryBytes" to memory.totalMem,
                )
            )
        } else {
            result.notImplemented()
        }
    }

    /**
     * Asks for the keyboard as a forced show. A television's keyboard takes the remote's D-pad only
     * then; Flutter shows it unforced.
     */
    @Suppress("DEPRECATION")
    private fun showKeyboardForced() {
        val view = currentFocus ?: window.decorView
        val manager = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
        manager.showSoftInput(view, InputMethodManager.SHOW_FORCED)
        keyboardForcedShown = true
        keyboardUp = watchingKeyboard
    }

    /**
     * A television's keyboard floats: it reports no inset, and it takes the first Back for itself
     * without the app seeing it. Back reaches the app's views before the keyboard, so while the
     * keyboard is up for the app it takes that first Back, hides the keyboard itself and says so;
     * the next Back goes on as any other. The watch can still be on after that Back, after Dart
     * says the keyboard is handled, and after the app is left: those end the keyboard being up,
     * not the watch.
     */
    private fun takeBackForKeyboard(event: KeyEvent): Boolean {
        if (!keyboardUp || event.keyCode != KeyEvent.KEYCODE_BACK) return false
        if (event.action == KeyEvent.ACTION_DOWN) {
            keyboardUp = false
            val manager = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
            manager.hideSoftInputFromWindow(window.decorView.windowToken, 0)
            television?.invokeMethod("keyboardHidden", null)
        }
        return true
    }

    /** Stands between the window and the Flutter view to see a key before the keyboard does. */
    private inner class KeyboardBackWatcher : FrameLayout(this) {
        override fun dispatchKeyEventPreIme(event: KeyEvent): Boolean =
            takeBackForKeyboard(event) || super.dispatchKeyEventPreIme(event)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        intent = answeredIntent(intent)
        links.activityStarted(
            launch = linkOf(intent),
            launchFlags = intent.flags,
            restored = savedInstanceState != null,
            saved = savedInstanceState?.getString(WAITING_LINK),
        )
        notices.activityStarted(intent, savedInstanceState)
        holdUpright()
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
        val content = findViewById<ViewGroup>(android.R.id.content)
        val flutterView = content.getChildAt(0) ?: return
        val params = flutterView.layoutParams
        content.removeView(flutterView)
        val watcher = KeyboardBackWatcher()
        watcher.addView(flutterView, FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT,
        ))
        content.addView(watcher, params)
        flutterView.requestFocus()
    }

    /** A foldable opened or closed is another screen: it is asked for again. */
    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        holdUpright()
    }

    /**
     * Asks for [orientationFor] the display this activity stands on. The display is measured, not
     * the window, which split screen narrows under a phone's width on a tablet.
     */
    @Suppress("DEPRECATION")
    private fun holdUpright() {
        val density = resources.displayMetrics.density
        val size = Point()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val bounds = windowManager.maximumWindowMetrics.bounds
            size.set(bounds.width(), bounds.height())
        } else {
            windowManager.defaultDisplay.getRealSize(size)
        }
        val wanted = orientationFor(size.x, size.y, density, TelevisionPlugin.isTelevision(this))
        if (requestedOrientation != wanted) requestedOrientation = wanted
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        linkToSave(links.waiting)?.let { outState.putString(WAITING_LINK, it) }
        notices.saveWaiting(outState)
    }

    /**
     * Whether an app opens a document. Android TV resolves the request to a stub that only answers
     * "no app supports this", which counts as none.
     */
    private fun canOpenDocument(): Boolean {
        val request = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
        }
        return packageManager.queryIntentActivities(request, PackageManager.MATCH_DEFAULT_ONLY).any {
            it.activityInfo.packageName != DOCUMENT_STUBS_PACKAGE
        }
    }

    private fun handleTelevision(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "showKeyboardForced" -> {
                showKeyboardForced()
                result.success(null)
            }
            "watchKeyboard" -> {
                watchingKeyboard = true
                keyboardUp = false
                result.success(null)
            }
            "keyboardHandled" -> {
                keyboardUp = false
                result.success(null)
            }
            "stopWatchingKeyboard" -> {
                watchingKeyboard = false
                keyboardUp = false
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // A forced show can leave the keyboard up once the app is left on API 29, so it goes with the app.
    // Only that show: an ordinary keyboard stays with its field across a dialog or the share sheet.
    override fun onPause() {
        // Leaving the app hides a forced keyboard, so the next Back is not one
        // the app is still waiting to take for it.
        keyboardUp = false
        if (keyboardForcedShown) {
            val manager = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
            manager.hideSoftInputFromWindow(window.decorView.windowToken, 0)
            keyboardForcedShown = false
        }
        super.onPause()
    }

    private fun handleDocuments(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "canOpenDocument") {
            result.success(canOpenDocument())
            return
        }
        if (call.method == "openDocument") {
            openDocument(call, result)
            return
        }
        if (call.method != "createDocument") {
            result.notImplemented()
            return
        }
        if (pendingDocument != null) {
            result.error("BUSY", null, null)
            return
        }
        pendingDocument = result
        pendingDocumentBytes = call.argument<ByteArray>("bytes")
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = call.argument<String>("mimeType")
            putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
        }
        try {
            startActivityForResult(intent, CREATE_DOCUMENT_REQUEST)
        } catch (error: Exception) {
            pendingDocument = null
            pendingDocumentBytes = null
            result.error("NO_PICKER", null, null)
        }
    }

    /**
     * Raises the system's document picker and answers `{bytes}` with the picked file's content, null when
     * nothing was picked, or the error `TOO_LARGE` for a file over `maximumBytes` and `READ_FAILED` for one
     * that could not be read. The picker plugin reads a whole
     * file into memory before Dart sees it, which a large file can turn into an out-of-memory end.
     */
    private fun openDocument(call: MethodCall, result: MethodChannel.Result) {
        if (pendingOpen != null) {
            result.error("BUSY", null, null)
            return
        }
        pendingOpen = result
        pendingOpenLimit = (call.argument<Number>("maximumBytes") ?: 0).toLong()
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
        }
        try {
            startActivityForResult(intent, OPEN_DOCUMENT_REQUEST)
        } catch (error: Exception) {
            pendingOpen = null
            result.error("NO_PICKER", null, null)
        }
    }

    /**
     * The picked document's bytes, read up to [limit]. Throws [DocumentTooLarge] for one over it, and
     * [java.io.IOException] for one that cannot be read, that stops sending for [DOCUMENT_SILENCE_SECONDS],
     * that takes longer than [DOCUMENT_READ_SECONDS] in all, or that does not come from another app's
     * content provider.
     */
    private fun readDocument(uri: Uri, limit: Long): ByteArray {
        val authority = uri.authority
        // The resolver strips a multi-user `userId@` prefix before it looks the provider up, so the owner is
        // resolved the same way.
        val owner = authority?.let { packageManager.resolveContentProvider(it.substringAfter('@'), 0)?.packageName }
        if (uri.scheme != "content" || owner == null || owner == packageName) {
            throw java.io.IOException("Not another app's document: $uri")
        }
        val reported = contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use {
            if (it.moveToFirst() && !it.isNull(0)) it.getLong(0) else null
        }
        if (reported != null && reported > limit) throw DocumentTooLarge()
        // A provider may report no size or a wrong one, so the read stops one byte past the limit.
        val stream = contentResolver.openInputStream(uri) ?: throw java.io.IOException("No stream for $uri")
        val reader = Executors.newSingleThreadExecutor()
        try {
            val buffer = ByteArrayOutputStream(minOf(maxOf(reported ?: 0L, 0L), limit + 1).toInt())
            val chunk = ByteArray(8192)
            var total = 0L
            val deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(DOCUMENT_READ_SECONDS)
            while (total <= limit) {
                val remaining = deadline - System.nanoTime()
                if (remaining <= 0) throw java.io.IOException("Provider too slow: $uri")
                val wanted = minOf(chunk.size.toLong(), limit + 1 - total).toInt()
                val read = try {
                    reader.submit(Callable { stream.read(chunk, 0, wanted) }).get(minOf(TimeUnit.SECONDS.toNanos(DOCUMENT_SILENCE_SECONDS), remaining), TimeUnit.NANOSECONDS)
                } catch (error: TimeoutException) {
                    throw java.io.IOException("Provider went silent: $uri")
                }
                if (read < 0) break
                buffer.write(chunk, 0, read)
                total += read
            }
            if (total > limit) throw DocumentTooLarge()
            return buffer.toByteArray()
        } finally {
            reader.shutdownNow()
            try {
                stream.close()
            } catch (error: Exception) {
                // A stalled provider may refuse to close.
            }
        }
    }

    private class DocumentTooLarge : Exception()

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == OPEN_DOCUMENT_REQUEST) {
            val result = pendingOpen ?: return
            val limit = pendingOpenLimit
            pendingOpen = null
            val uri = data?.data
            if (resultCode != Activity.RESULT_OK || uri == null) {
                result.success(null)
                return
            }
            thread {
                val bytes = try {
                    readDocument(uri, limit)
                } catch (error: DocumentTooLarge) {
                    runOnUiThread { result.error(DOCUMENT_TOO_LARGE, null, null) }
                    return@thread
                } catch (error: Exception) {
                    null
                } catch (error: OutOfMemoryError) {
                    null
                }
                runOnUiThread {
                    if (bytes != null) result.success(mapOf("bytes" to bytes)) else result.error(DOCUMENT_READ_FAILED, null, null)
                }
            }
            return
        }
        if (requestCode != CREATE_DOCUMENT_REQUEST) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingDocument
        val bytes = pendingDocumentBytes
        pendingDocument = null
        pendingDocumentBytes = null
        val uri = data?.data
        if (result == null) return
        if (resultCode != Activity.RESULT_OK || uri == null || bytes == null) {
            result.success(false)
            return
        }
        thread {
            val written = try {
                contentResolver.openOutputStream(uri, "w")?.use { it.write(bytes) } != null
            } catch (error: Exception) {
                false
            }
            runOnUiThread {
                if (written) result.success(true) else result.error("WRITE_FAILED", null, null)
            }
        }
    }

    private fun handleSystemSettings(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openVpnSettings" -> {
                startActivity(Intent(Settings.ACTION_VPN_SETTINGS))
                result.success(null)
            }
            "openAppBattery" -> {
                openAppBattery()
                result.success(null)
            }
            // The request intent starts without the permission and shows nothing,
            // and it shows nothing when the app is already exempt.
            "canRequestBatteryExemption" -> {
                val held = checkSelfPermission(
                    Manifest.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                ) == PackageManager.PERMISSION_GRANTED
                if (!held) {
                    result.success(false)
                } else {
                    val power = getSystemService(Context.POWER_SERVICE) as PowerManager
                    result.success(!power.isIgnoringBatteryOptimizations(packageName))
                }
            }
            "osRelease" -> result.success(Build.VERSION.RELEASE)
            else -> result.notImplemented()
        }
    }

    private fun handleNotifications(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "areAllowed" -> {
                val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                result.success(manager.areNotificationsEnabled())
            }
            // The permission exists from Android 13; earlier releases ask nothing.
            "permissionIsAsked" -> result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)
            "openSettings" -> {
                val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                } else {
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
                }
                try {
                    startActivity(intent)
                } catch (missing: ActivityNotFoundException) {
                    // A ROM without the notification page: the app's details page has the switch too.
                    startActivity(
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
                    )
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun handleAutostart(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "read" -> result.success(readXiaomiAutostart())
            // The list is an activity private to MIUI that an update can remove, hence the fallback to App info.
            "openList" -> result.success(
                tryStartSettings(
                    Intent().setComponent(
                        ComponentName(
                            "com.miui.securitycenter",
                            "com.miui.permcenter.autostart.AutoStartManagementActivity",
                        ),
                    ),
                ),
            )
            "openApp" -> result.success(
                tryStartSettings(
                    Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    ),
                ),
            )
            else -> result.notImplemented()
        }
    }

    /** On, off, unknown, or absent when this is not MIUI or HyperOS. */
    private fun readXiaomiAutostart(): String {
        if (!runsMiuiOrHyperOs()) return "absent"
        return try {
            val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
            val mode = appOps.javaClass.getMethod(
                "checkOpNoThrow",
                Int::class.javaPrimitiveType,
                Int::class.javaPrimitiveType,
                String::class.java,
            ).invoke(appOps, XIAOMI_AUTOSTART_OP, Process.myUid(), packageName) as Int
            when (mode) {
                AppOpsManager.MODE_ALLOWED -> "on"
                AppOpsManager.MODE_IGNORED, AppOpsManager.MODE_DEFAULT -> "off"
                else -> "unknown"
            }
        } catch (_: Exception) {
            "unknown"
        }
    }

    /** MIUI and HyperOS name themselves. The manufacturer alone does not. */
    private fun runsMiuiOrHyperOs(): Boolean =
        systemProperty("ro.miui.ui.version.name").isNotEmpty() ||
            systemProperty("ro.mi.os.version.name").isNotEmpty()

    private fun systemProperty(key: String): String =
        try {
            val properties = Class.forName("android.os.SystemProperties")
            val get = properties.getMethod("get", String::class.java, String::class.java)
            get.invoke(null, key, "") as String
        } catch (_: Exception) {
            ""
        }

    private fun tryStartSettings(intent: Intent): Boolean {
        return try {
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: SecurityException) {
            false
        }
    }

    /** The app's battery page, then the system list, then the app's info page. */
    private fun openAppBattery() {
        val detail = Intent("android.settings.VIEW_ADVANCED_POWER_USAGE_DETAIL").apply {
            data = Uri.parse("package:$packageName")
            putExtra("android.provider.extra.APP_PACKAGE", packageName)
        }
        try {
            startActivity(detail)
        } catch (_: ActivityNotFoundException) {
            try {
                startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            } catch (_: ActivityNotFoundException) {
                startActivity(
                    Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    ),
                )
            }
        }
    }

    private fun handleCamera(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "canAskAgain" -> result.success(shouldShowRequestPermissionRationale(Manifest.permission.CAMERA))
            "openSettings" -> {
                startActivity(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
                )
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onNewIntent(intent: Intent) {
        val answered = answeredIntent(intent)
        super.onNewIntent(answered)
        setIntent(answered)
        linkOf(answered)?.let(links::pressed)
        notices.opened(answered)
        QuickActions.launched(answered)
    }

    private fun linkOf(intent: Intent?): String? =
        if (intent?.action == Intent.ACTION_VIEW) intent.dataString else null

    private companion object {
        // The same name is in `os_link_source.dart` and `windows/runner/flutter_window.cpp`.
        const val CHANNEL = "io.github.glitchvpn/links"
        const val WAITING_LINK = "waiting_link"
        // The same name is in `camera_qr_scanner.dart`.
        const val CAMERA_CHANNEL = "io.github.glitchvpn/camera"
        // The same name is in `system_consents.dart`.
        const val NOTIFICATIONS_CHANNEL = "io.github.glitchvpn/notifications"
        // The same name is `systemSettingsChannel` in `system_kill_switch.dart`.
        const val SYSTEM_SETTINGS_CHANNEL = "io.github.glitchvpn/system_settings"
        // The same name is `documentsChannel` in `platform_channels.dart`.
        const val DOCUMENTS_CHANNEL = "io.github.glitchvpn/documents"
        // The same name is `televisionChannel` in `platform_channels.dart`.
        const val TELEVISION_CHANNEL = "io.github.glitchvpn/television"
        // The same name is `deviceChannel` in `platform_channels.dart` and in
        // `windows/runner/flutter_window.cpp`.
        const val DEVICE_CHANNEL = "io.github.glitchvpn/device"
        // The same name is `xiaomiAutostartChannel` in `autostart_permissions.dart`.
        const val AUTOSTART_CHANNEL = "io.github.glitchvpn/autostart"
        // MIUI and HyperOS Autostart, `appops` op 10008.
        const val XIAOMI_AUTOSTART_OP = 10008
        const val DOCUMENT_STUBS_PACKAGE = "com.google.android.tv.frameworkpackagestubs"
        const val CREATE_DOCUMENT_REQUEST = 7410
        const val OPEN_DOCUMENT_REQUEST = 7411
        // The same names are in `picked_text_file.dart`.
        const val DOCUMENT_TOO_LARGE = "TOO_LARGE"
        const val DOCUMENT_READ_FAILED = "READ_FAILED"
        // A provider silent for this long has stalled, and the read gives up.
        const val DOCUMENT_SILENCE_SECONDS = 15L
        // A provider that keeps trickling bytes is cut off after this long in all.
        const val DOCUMENT_READ_SECONDS = 60L
    }
}
