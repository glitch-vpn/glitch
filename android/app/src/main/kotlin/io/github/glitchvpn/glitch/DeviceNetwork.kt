// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/** What Android's connectivity service says of the device's own network. */
object DeviceNetwork {
    // The same names are in device_network.dart and background_download_gate.dart.
    private const val CHANNEL = "io.github.glitchvpn/network"
    private const val ARRIVALS_CHANNEL = "io.github.glitchvpn/network_arrivals"

    fun register(context: Context, messenger: BinaryMessenger) {
        val connectivity = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isMetered" -> result.success(connectivity.isActiveNetworkMetered)
                "isOffline" -> result.success(connectivity.activeNetwork == null)
                else -> result.notImplemented()
            }
        }
        EventChannel(messenger, ARRIVALS_CHANNEL).setStreamHandler(Arrivals(connectivity))
    }

    private class Arrivals(private val connectivity: ConnectivityManager) : EventChannel.StreamHandler {
        private val main = Handler(Looper.getMainLooper())
        private var callback: ConnectivityManager.NetworkCallback? = null

        override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
            onCancel(null)
            // Registering reports the network the device is already on, which has not arrived. A network
            // that takes over from another has not either: an arrival ends a time without any.
            val present = connectivity.activeNetwork
            val watching = object : ConnectivityManager.NetworkCallback() {
                private var current: Network? = present

                override fun onAvailable(network: Network) {
                    val arrived = current == null
                    current = network
                    if (arrived) main.post { if (callback === this) events.success(null) }
                }

                override fun onLost(network: Network) {
                    if (network == current) current = null
                }
            }
            callback = watching
            connectivity.registerDefaultNetworkCallback(watching)
        }

        override fun onCancel(arguments: Any?) {
            callback?.let(connectivity::unregisterNetworkCallback)
            callback = null
        }
    }
}
