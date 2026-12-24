// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/** What Android's connectivity service says of the device's own networks, beneath any VPN. */
object DeviceNetwork {
    // The same names are in device_network.dart and background_download_gate.dart.
    private const val CHANNEL = "io.github.glitchvpn/network"
    private const val CHANGES_CHANNEL = "io.github.glitchvpn/network_changes"

    fun register(context: Context, messenger: BinaryMessenger) {
        val connectivity = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isMetered" -> result.success(connectivity.isActiveNetworkMetered)
                "isOffline" -> result.success(isOffline(connectivity))
                else -> result.notImplemented()
            }
        }
        EventChannel(messenger, CHANGES_CHANNEL).setStreamHandler(Changes(connectivity))
    }

    // What a NetworkRequest asks for by itself. It leaves out VPNs and the carrier's own networks; one that
    // promises no internet, a local Wi-Fi say, is a network.
    private val ASKED = listOf(
        NetworkCapabilities.NET_CAPABILITY_NOT_VPN,
        NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED,
        NetworkCapabilities.NET_CAPABILITY_TRUSTED,
    )

    /** With a VPN up, the active network is the VPN. One that Android does not describe may be a network. */
    private fun isOffline(connectivity: ConnectivityManager): Boolean =
        connectivity.allNetworks.none { network ->
            val capabilities = connectivity.getNetworkCapabilities(network) ?: return@none true
            ASKED.all(capabilities::hasCapability)
        }

    /** Tells Dart true once the last network went and false once there is one again. */
    private class Changes(private val connectivity: ConnectivityManager) : EventChannel.StreamHandler {
        private val main = Handler(Looper.getMainLooper())
        private var callback: ConnectivityManager.NetworkCallback? = null

        override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
            onCancel(null)
            val networks = mutableSetOf<Network>()
            var offline = false
            val watching = object : ConnectivityManager.NetworkCallback() {
                override fun onAvailable(network: Network) = follow { networks.add(network) }

                override fun onLost(network: Network) = follow { networks.remove(network) }

                private fun follow(change: () -> Unit) {
                    main.post {
                        change()
                        if (callback !== this || networks.isEmpty() == offline) return@post
                        offline = !offline
                        events.success(offline)
                    }
                }
            }
            callback = watching
            // Registering reports the networks the device is on. The question comes after it, so a network
            // that goes in between is not counted for good.
            connectivity.registerNetworkCallback(NetworkRequest.Builder().build(), watching)
            offline = isOffline(connectivity)
        }

        override fun onCancel(arguments: Any?) {
            callback?.let(connectivity::unregisterNetworkCallback)
            callback = null
        }
    }
}
