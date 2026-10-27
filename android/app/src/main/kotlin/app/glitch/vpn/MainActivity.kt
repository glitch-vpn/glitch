package app.glitch.vpn

import android.Manifest
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Hands the `glitchvpn://` link an intent carries to Dart: once for the launch, then per new intent.
 * Answers the QR scanner's two questions the camera plugin cannot: whether the system would still show
 * its camera dialog, and the app's settings page.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var initialLink: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
    }
}
