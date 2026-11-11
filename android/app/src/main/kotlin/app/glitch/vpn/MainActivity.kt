package app.glitch.vpn

import android.Manifest
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Hands the `glitchvpn://` link an intent carries to Dart: once for the launch, then per new intent.
 * Answers the QR scanner's two questions the camera plugin cannot: whether the system would still show
 * its camera dialog, and the app's settings page. Answers whether the network the device is on carries
 * a limit, which a background download waits on when the user asked it to. Opens the system's VPN
 * settings, where the user turns the always-on VPN and its lockdown on.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var initialLink: String? = null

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
    }

    private fun handleSystemSettings(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "openVpnSettings") {
            startActivity(Intent(Settings.ACTION_VPN_SETTINGS))
            result.success(null)
        } else {
            result.notImplemented()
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
        // The same name is in `os_link_source.dart`.
        const val CHANNEL = "app.glitch.vpn/links"
        // The same name is in `camera_qr_scanner.dart`.
        const val CAMERA_CHANNEL = "app.glitch.vpn/camera"
        // The same name is in `background_download_gate.dart`.
        const val NETWORK_CHANNEL = "app.glitch.vpn/network"
        // The same name is in `system_kill_switch.dart`.
        const val SYSTEM_SETTINGS_CHANNEL = "app.glitch.vpn/system_settings"
    }
}
