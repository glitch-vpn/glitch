package io.github.glitchvpn.hand_disconnect

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// Process memory of a disconnect the user asked for. Every engine registers
/// this plugin, including one the activity does not configure, and a new
/// process starts with [disconnectedByHand] clear. For the same reach it carries
/// [ConnectFailureNotice].
class HandDisconnectPlugin : FlutterPlugin {
    private var channel: MethodChannel? = null
    private var failureNotice: ConnectFailureNotice? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(::onCall)
        this.channel = channel
        failureNotice = ConnectFailureNotice(binding.applicationContext, binding.binaryMessenger)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        failureNotice?.close()
        failureNotice = null
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "read" -> result.success(disconnectedByHand)
            "write" -> {
                disconnectedByHand = call.arguments == true
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    companion object {
        // The same name is `handDisconnectChannel` in `hand_disconnect.dart`.
        const val CHANNEL = "io.github.glitchvpn/hand_disconnect"

        @Volatile
        var disconnectedByHand: Boolean = false
    }
}
