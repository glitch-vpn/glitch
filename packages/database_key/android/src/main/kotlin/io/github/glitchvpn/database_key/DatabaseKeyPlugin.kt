// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.database_key

import android.os.Build
import android.os.UserManager
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.security.KeyStore
import java.security.UnrecoverableKeyException
import java.util.UUID
import javax.crypto.AEADBadTagException
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

private const val KEYSTORE = "AndroidKeyStore"

/**
 * Seals and opens the database's key for `lib/data/db/key_protection.dart`, which keeps the sealed bytes
 * in a file. Only an absent entry or a definite refusal is reported as lost.
 * A plugin, since every engine registers it, the headless ones the app does not configure too, and each
 * of them opens the database.
 */
class DatabaseKeyPlugin : FlutterPlugin {
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val context = binding.applicationContext
        val keys = AndroidSealingKeys("${context.packageName}.database_key")
        val seal = DatabaseKeySeal(keys, verifyAbsence = Build.VERSION.SDK_INT <= 30)
        val messenger = binding.binaryMessenger
        // The keystore can take seconds on a slow device. Not serial: a call that hangs would hold up a Retry.
        val queue = messenger.makeBackgroundTaskQueue(BinaryMessenger.TaskQueueOptions().setIsSerial(false))
        channel = MethodChannel(messenger, CHANNEL, StandardMethodCodec.INSTANCE, queue).also {
            it.setMethodCallHandler { call, result ->
                if (Build.VERSION.SDK_INT >= 24 && context.getSystemService(UserManager::class.java)?.isUserUnlocked != true) {
                    result.error("locked", null, null)
                } else {
                    onCall(call, result, seal, keys)
                }
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    private fun onCall(
        call: MethodCall,
        result: MethodChannel.Result,
        seal: DatabaseKeySeal,
        keys: AndroidSealingKeys,
    ) {
        try {
            when (call.method) {
                "seal" -> result.success(seal.seal(call.arguments as ByteArray))
                "open" -> result.success(seal.open(call.arguments as ByteArray))
                "aliases" -> result.success(keys.aliases())
                "forget" -> {
                    keys.forget(call.arguments as List<*>)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (failure: Exception) {
            val code = when (failure) {
                is MissingSealingKey -> "MissingSealingKey"
                is KeyPermanentlyInvalidatedException, is AEADBadTagException -> "RejectedSealingKey"
                else -> failure.javaClass.simpleName
            }
            result.error(code, null, null)
        }
    }

    private companion object {
        /** `databaseKeyChannel` in `database_key.dart`. */
        const val CHANNEL = "io.github.glitchvpn/database_key"
    }
}

private class MissingSealingKey : UnrecoverableKeyException()

/** The keys that seal the database's key, by name. */
interface SealingKeys {
    fun existing(name: String): SecretKey?

    fun create(name: String): SecretKey

    fun discard(name: String)
}

/**
 * AES-GCM: the sealing key's name, the IV, the content. Every [seal] makes a sealing key of its own, so of
 * two engines that seal at once neither takes the other's key away, and none waits for one that hangs.
 */
class DatabaseKeySeal(private val keys: SealingKeys, private val verifyAbsence: Boolean = true) {
    fun seal(plain: ByteArray): ByteArray {
        val name = UUID.randomUUID().toString()
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, keys.create(name))
        check(cipher.iv.size == IV_BYTES)
        return name.toByteArray() + cipher.iv + cipher.doFinal(plain)
    }

    fun open(sealed: ByteArray): ByteArray {
        // Cut off before the authentication tag, the bytes hold no key.
        if (sealed.size < CONTENT_AT + TAG_BITS / 8) throw AEADBadTagException()
        val name = sealed.decodeToString(0, NAME_BYTES)
        val key = keys.existing(name) ?: run {
            if (!verifyAbsence) throw MissingSealingKey()
            // Through Android 11 a dead keystore can also answer null.
            val probe = UUID.randomUUID().toString()
            try {
                runCatching {
                    keys.create(probe)
                    checkNotNull(keys.existing(probe))
                }.getOrElse { throw IllegalStateException(it) }
            } finally {
                runCatching { keys.discard(probe) }
            }
            keys.existing(name) ?: throw MissingSealingKey()
        }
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
    // One installed database per package. The sealed file naming its alias may itself be missing.
    private fun owns(alias: String) = alias.startsWith("$prefix.") &&
        runCatching { UUID.fromString(alias.substringAfterLast('.')).toString() == alias.removePrefix("$prefix.") }
            .getOrDefault(false)

    fun aliases(): List<String> =
        KeyStore.getInstance(KEYSTORE).apply { load(null) }.aliases().toList().filter(::owns)

    fun forget(aliases: List<*>) {
        val store = KeyStore.getInstance(KEYSTORE).apply { load(null) }
        for (alias in aliases) {
            require(alias is String && owns(alias))
            store.deleteEntry(alias)
        }
    }

    override fun discard(name: String) = forget(listOf("$prefix.$name"))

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
