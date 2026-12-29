// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import io.github.glitchvpn.database_key.DatabaseKeySeal
import io.github.glitchvpn.database_key.SealingKeys
import java.security.GeneralSecurityException
import java.security.UnrecoverableKeyException
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import javax.crypto.AEADBadTagException
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

private class FakeSealingKeys : SealingKeys {
    val made = ConcurrentHashMap<String, SecretKey>()
    var failure: Exception? = null

    override fun discard(name: String) {
        made.remove(name)
    }

    override fun existing(name: String): SecretKey? {
        failure?.let { throw it }
        return made[name]
    }

    override fun create(name: String): SecretKey {
        failure?.let { throw it }
        return KeyGenerator.getInstance("AES").apply { init(128) }.generateKey().also { made[name] = it }
    }
}

class DatabaseKeyPluginTest {
    private val keys = FakeSealingKeys()
    private val seal = DatabaseKeySeal(keys)
    private val plain = "made up".toByteArray()

    @Test
    fun aSecondSealLeavesTheFirstOneOpening() {
        val first = seal.seal(plain)
        val second = seal.seal(plain)

        assertArrayEquals(plain, seal.open(first))
        assertArrayEquals(plain, seal.open(second))
    }

    @Test
    fun aMissingSealingKeyIsAnErrorAndNoneIsMade() {
        val sealed = seal.seal(plain)
        keys.made.clear()

        assertThrows(UnrecoverableKeyException::class.java) { seal.open(sealed) }
        assertEquals(0, keys.made.size)
    }

    @Test
    fun aNullLookupFromADeadKeystoreDoesNotReportALostKey() {
        val sealed = seal.seal(plain)
        val dead = object : SealingKeys by keys {
            override fun existing(name: String): SecretKey? = null
        }
        assertThrows(IllegalStateException::class.java) { DatabaseKeySeal(dead).open(sealed) }
        assertEquals(1, keys.made.size)
    }

    @Test
    fun aKeystoreThatFailsOnceOpensAfterwards() {
        val sealed = seal.seal(plain)
        keys.failure = UnrecoverableKeyException()

        assertThrows(UnrecoverableKeyException::class.java) { seal.open(sealed) }
        assertThrows(UnrecoverableKeyException::class.java) { seal.seal(plain) }
        keys.failure = null

        assertArrayEquals(plain, seal.open(sealed))
        assertEquals(1, keys.made.size)
    }

    @Test
    fun changedOrShortBytesOpenNothing() {
        val sealed = seal.seal(plain)
        val changed = sealed.copyOf().also { it[it.size - 1] = (it.last() + 1).toByte() }

        assertThrows(GeneralSecurityException::class.java) { seal.open(changed) }
        for (size in listOf(0, 20, 48, 63, sealed.size - 1)) {
            assertThrows(AEADBadTagException::class.java) { seal.open(sealed.copyOf(size)) }
        }
    }

    @Test
    fun aSealThatHangsDoesNotHoldUpTheNext() {
        val hung = CountDownLatch(1)
        val release = CountDownLatch(1)
        val hangingKeys = object : SealingKeys by keys {
            override fun create(name: String): SecretKey {
                hung.countDown()
                release.await()
                return keys.create(name)
            }
        }
        val hanging = Thread { DatabaseKeySeal(hangingKeys).seal(plain) }.apply { start() }
        hung.await()

        val opened = Executors.newSingleThreadExecutor()
            .submit<ByteArray> { seal.open(seal.seal(plain)) }.get(10, TimeUnit.SECONDS)

        assertArrayEquals(plain, opened)
        release.countDown()
        hanging.join()
    }
}
