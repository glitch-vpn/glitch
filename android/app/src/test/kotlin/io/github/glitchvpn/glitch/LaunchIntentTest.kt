// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import io.flutter.embedding.android.FlutterActivity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.w3c.dom.Element
import java.io.DataInputStream
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

class LaunchIntentTest {
    // No activity runs in a JVM test, so what it hands on is read off its source.
    private val activity = File("src/main/kotlin/io/github/glitchvpn/glitch/MainActivity.kt").readText()

    private fun statementsOf(function: String): List<String> =
        activity.substringAfter("override fun $function(").substringBefore("\n    }").lines().drop(1).map(String::trim)

    @Test
    fun theIntentIsTheAppsOwnBeforeAnythingReadsIt() {
        assertEquals("intent = answeredIntent(intent)", statementsOf("onCreate").first())

        val later = statementsOf("onNewIntent")
        assertEquals("val answered = answeredIntent(intent)", later.first())
        assertTrue(later.drop(1).none { Regex("""\bintent\b""") in it })
    }

    @Test
    fun extrasThatDoNotReadAreNoneHoweverTheyFail() {
        assertEquals(7, readOrNull { 7 })
        for (failure in listOf(RuntimeException(), OutOfMemoryError(), StackOverflowError())) {
            assertNull(readOrNull<Int> { throw failure })
        }
        val answering = File("src/main/kotlin/io/github/glitchvpn/glitch/LaunchIntent.kt").readText()
        val extra = Regex("""intent\.get\w*Extra""")
        assertTrue(extra in answering)
        val guarded = answering.substringAfter("readOrNull {").substringBefore("} ?: return answered")
        assertTrue(extra !in answering.replace(guarded, ""))
        assertTrue("putExtra" !in guarded)
    }

    @Test
    fun aLinkLongerThanTheAppReadsIsNotSaved() {
        val longest = "x".repeat(64 * 1024)
        assertEquals(longest, linkToSave(longest))
        assertNull(linkToSave(longest + "x"))
        assertNull(linkToSave(null))
        assertTrue(statementsOf("onSaveInstanceState").any { it.startsWith("linkToSave(links.waiting)?.let") })
    }

    @Test
    fun everyDoorOfTheAppLeadsToThatActivity() {
        val manifest = DocumentBuilderFactory.newInstance().newDocumentBuilder()
            .parse(File("src/main/AndroidManifest.xml"))
        fun open(tag: String, target: String): List<String> {
            val found = manifest.getElementsByTagName(tag)
            return (0 until found.length).map { found.item(it) as Element }
                .filter { it.getAttribute("android:exported") != "false" }
                .map { it.getAttribute(target) }
        }
        assertEquals(listOf(".MainActivity"), open("activity", "android:name"))
        assertEquals(setOf(".MainActivity"), open("activity-alias", "android:targetActivity").toSet())
    }

    /** Fails when the embedding reads one thing more: is it among what [answeredIntent] hands on? */
    @Test
    fun theEmbeddingReadsOfAnIntentWhatItIsKnownToRead() {
        val extras = setOf("getBooleanExtra", "getExtras", "getSerializableExtra", "getStringExtra", "hasExtra")
        val readers = listOf("FlutterActivity", "FlutterActivityAndFragmentDelegate")
        val read = readers.flatMap { intentMethodsIn("/io/flutter/embedding/android/$it.class") }.toSet()
        assertEquals(extras + setOf("getAction", "getData", "getDataString"), read)
    }

    /** The methods of Intent that a compiled class names, out of its constant pool. */
    private fun intentMethodsIn(path: String): List<String> {
        val texts = mutableMapOf<Int, String>()
        val classes = mutableMapOf<Int, Int>()
        val names = mutableMapOf<Int, Int>()
        val methods = mutableListOf<Pair<Int, Int>>()
        DataInputStream(FlutterActivity::class.java.getResourceAsStream(path)!!.buffered()).use { pool ->
            pool.skipBytes(8)
            val count = pool.readUnsignedShort()
            var index = 1
            while (index < count) {
                when (val tag = pool.readUnsignedByte()) {
                    1 -> texts[index] = pool.readUTF()
                    7 -> classes[index] = pool.readUnsignedShort()
                    12 -> names[index] = pool.readUnsignedShort().also { pool.readUnsignedShort() }
                    10 -> methods += pool.readUnsignedShort() to pool.readUnsignedShort()
                    8, 16, 19, 20 -> pool.readUnsignedShort()
                    15 -> pool.skipBytes(3)
                    3, 4, 9, 11, 17, 18 -> pool.readInt()
                    5, 6 -> { pool.readLong(); index++ }
                    else -> error("constant $tag in $path")
                }
                index++
            }
        }
        return methods.filter { (type, _) -> texts[classes[type]] == "android/content/Intent" }
            .map { (_, name) -> texts.getValue(names.getValue(name)) }
    }
}
