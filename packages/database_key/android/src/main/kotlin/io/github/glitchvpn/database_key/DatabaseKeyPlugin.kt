// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.database_key

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.security.KeyStore
import java.security.UnrecoverableKeyException
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

private const val KEYSTORE = "AndroidKeyStore"

/**
 * Seals and opens the database's key for `lib/data/db/key_protection.dart`, which keeps the sealed bytes
 * in a file. A failure is an error named by its exception's type, and leaves everything as it was.
 * A plugin, since every engine registers it, the headless ones the app does not configure too, and each
 * of them opens the database.
 */
class DatabaseKeyPlugin : FlutterPlugin {
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val context = binding.applicationContext
        val seal = DatabaseKeySeal(AndroidSealingKeys("${context.packageName}.database_key"))
        val messenger = binding.binaryMessenger
        // The keystore can take seconds on a slow device. Not serial: a call that hangs would hold up a Retry.
        val queue = messenger.makeBackgroundTaskQueue(BinaryMessenger.TaskQueueOptions().setIsSerial(false))
        channel = MethodChannel(messenger, CHANNEL, StandardMethodCodec.INSTANCE, queue).also {
            it.setMethodCallHandler { call, result -> onCall(call, result, seal) }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result, seal: DatabaseKeySeal) {
        try {
            when (call.method) {
                "seal" -> result.success(seal.seal(call.arguments as ByteArray))
                "open" -> result.success(seal.open(call.arguments as ByteArray))
                else -> result.notImplemented()
            }
        } catch (failure: Exception) {
            result.error(failure.javaClass.simpleName, null, null)
        }
    }

    private companion object {
        /** `databaseKeyChannel` in `database_key.dart`. */
        const val CHANNEL = "io.github.glitchvpn/database_key"
    }
}

/** The keys that seal the database's key, by name. */
interface SealingKeys {
    fun existing(name: String): SecretKey?

    fun create(name: String): SecretKey
}

/**
 * AES-GCM: the sealing key's name, the IV, the content. Every [seal] makes a sealing key of its own, so of
 * two engines that seal at once neither takes the other's key away, and none waits for one that hangs.
 */
class DatabaseKeySeal(private val keys: SealingKeys) {
    fun seal(plain: ByteArray): ByteArray {
        val name = UUID.randomUUID().toString()
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, keys.create(name))
        check(cipher.iv.size == IV_BYTES)
        return name.toByteArray() + cipher.iv + cipher.doFinal(plain)
    }

    fun open(sealed: ByteArray): ByteArray {
        require(sealed.size > CONTENT_AT)
        val name = sealed.decodeToString(0, NAME_BYTES)
        val key = keys.existing(name) ?: throw UnrecoverableKeyException()
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(TAG_BITS, sealed, NAME_BYTES, IV_BYTES))
        return cipher.doFinal(sealed, CONTENT_AT, sealed.size - CONTENT_AT)
    }

    private companion object {
        const val TRANSFORMATION = "AES/GCM/NoPadding"
        const val NAME_BYTES = 36
        const val IV_BYTES = 12
        const val CONTENT_AT = NAME_BYTES + IV_BYTES
        const val TAG_BITS = 128
    }
}

/**
 * Asks for no user authentication, so a change of the screen lock leaves the key as it is and the
 * background refresh can use it.
 */
private class AndroidSealingKeys(private val prefix: String) : SealingKeys {
    override fun existing(name: String): SecretKey? =
        KeyStore.getInstance(KEYSTORE).apply { load(null) }.getKey("$prefix.$name", null) as SecretKey?

    override fun create(name: String): SecretKey {
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE)
        generator.init(
            KeyGenParameterSpec.Builder("$prefix.$name", KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build()
        )
        return generator.generateKey()
    }
}
