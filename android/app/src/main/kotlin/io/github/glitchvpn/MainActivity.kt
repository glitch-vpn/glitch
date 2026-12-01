package io.github.glitchvpn

import android.Manifest
import android.app.Activity
import android.app.ActivityManager
import android.content.Context
import android.app.UiModeManager
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.net.ConnectivityManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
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
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread

/**
 * Hands the `glitchvpn://` link an intent carries to Dart: once for the launch, then per new intent.
 * Answers the QR scanner's two questions the camera plugin cannot: whether the system would still show
 * its camera dialog, and the app's settings page. Answers whether the network the device is on carries
 * a limit, which a background download waits on when the user asked it to. Opens the system's VPN
 * settings, where the user turns the always-on VPN and its lockdown on, and names the Android release. Writes a file the user picks
 * through the system's document picker, from bytes Dart hands over, and reads one it picks up to a limit
 * Dart names, refusing a larger one before it is read. Says whether the device is a television,
 * and the name its user gave it, which the device link shows the other end. Reports whether
 * Android calls the device low on RAM and how much memory it has, which Reduce motion reads. On a television,
 * takes the keyboard's first Back before the keyboard does while that keyboard is up for the
 * app. Dart saying it is handled, stopping the watch, and leaving the app all end that wait.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var initialLink: String? = null
    private var pendingDocument: MethodChannel.Result? = null
    private var pendingDocumentBytes: ByteArray? = null
    private var pendingOpen: MethodChannel.Result? = null
    private var pendingOpenLimit = 0L
    private var keyboardForcedShown = false
    private var television: MethodChannel? = null
    private var watchingKeyboard = false
    private var keyboardUp = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        LauncherDisguise(this).register(flutterEngine)
        initialLink = linkOf(intent)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "takeInitialLink") {
                    result.success(initialLink)
                    initialLink = null
                } else {
                    result.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CAMERA_CHANNEL)
            .setMethodCallHandler(::handleCamera)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NETWORK_CHANNEL)
            .setMethodCallHandler(::handleNetwork)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_SETTINGS_CHANNEL)
            .setMethodCallHandler(::handleSystemSettings)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DOCUMENTS_CHANNEL)
            .setMethodCallHandler(::handleDocuments)
        television = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TELEVISION_CHANNEL).also {
            it.setMethodCallHandler(::handleTelevision)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler(::handleDevice)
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
        super.onCreate(savedInstanceState)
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
            "isTelevision" -> {
                val uiMode = getSystemService(Context.UI_MODE_SERVICE) as UiModeManager
                result.success(
                    uiMode.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION ||
                        packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK)
                )
            }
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
     * Raises the system's document picker and answers with the picked file's bytes, or `tooLarge` when
     * the file is over `maximumBytes`, or null when nothing was picked. The picker plugin reads a whole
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

    private fun readDocument(uri: Uri, limit: Long): Map<String, Any> {
        val reported = contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use {
            if (it.moveToFirst() && !it.isNull(0)) it.getLong(0) else null
        }
        if (reported != null && reported > limit) return mapOf("tooLarge" to true)
        // A provider may report no size or a wrong one, so the read stops one byte past the limit.
        val stream = contentResolver.openInputStream(uri) ?: throw java.io.IOException("No stream for $uri")
        val bytes = stream.use {
            val buffer = ByteArrayOutputStream()
            val chunk = ByteArray(8192)
            var total = 0L
            while (total <= limit) {
                val wanted = minOf(chunk.size.toLong(), limit + 1 - total).toInt()
                val read = it.read(chunk, 0, wanted)
                if (read < 0) break
                buffer.write(chunk, 0, read)
                total += read
            }
            if (total > limit) null else buffer.toByteArray()
        }
        return if (bytes == null) mapOf("tooLarge" to true) else mapOf("bytes" to bytes)
    }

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
                val answer = try {
                    readDocument(uri, limit)
                } catch (error: Exception) {
                    null
                }
                runOnUiThread {
                    if (answer != null) result.success(answer) else result.error("READ_FAILED", null, null)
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
            "osRelease" -> result.success(Build.VERSION.RELEASE)
            else -> result.notImplemented()
        }
    }

    private fun handleNetwork(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "isMetered") {
            val connectivity = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
            result.success(connectivity.isActiveNetworkMetered)
        } else {
            result.notImplemented()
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
        super.onNewIntent(intent)
        setIntent(intent)
        linkOf(intent)?.let { channel?.invokeMethod("link", it) }
    }

    private fun linkOf(intent: Intent?): String? =
        if (intent?.action == Intent.ACTION_VIEW) intent.dataString else null

    private companion object {
        // The same name is in `os_link_source.dart` and `windows/runner/flutter_window.cpp`.
        const val CHANNEL = "io.github.glitchvpn/links"
        // The same name is in `camera_qr_scanner.dart`.
        const val CAMERA_CHANNEL = "io.github.glitchvpn/camera"
        // The same name is in `background_download_gate.dart`.
        const val NETWORK_CHANNEL = "io.github.glitchvpn/network"
        // The same name is `systemSettingsChannel` in `system_kill_switch.dart`.
        const val SYSTEM_SETTINGS_CHANNEL = "io.github.glitchvpn/system_settings"
        // The same name is `documentsChannel` in `platform_channels.dart`.
        const val DOCUMENTS_CHANNEL = "io.github.glitchvpn/documents"
        // The same name is `televisionChannel` in `platform_channels.dart`.
        const val TELEVISION_CHANNEL = "io.github.glitchvpn/television"
        // The same name is `deviceChannel` in `platform_channels.dart` and in
        // `windows/runner/flutter_window.cpp`.
        const val DEVICE_CHANNEL = "io.github.glitchvpn/device"
        const val DOCUMENT_STUBS_PACKAGE = "com.google.android.tv.frameworkpackagestubs"
        const val CREATE_DOCUMENT_REQUEST = 7410
        const val OPEN_DOCUMENT_REQUEST = 7411
    }
}
