package io.github.kotlinmania.packaging

import io.github.kotlinmania.kmpy.lang.PyBinaryReader
import io.github.kotlinmania.kmpy.lang.PyStructError
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class ElfBinaryReadTest {
    @Test
    fun generatedReadRequestsTheCalculatedRecordSize() {
        val requests = mutableListOf<Int>()
        val stream =
            PyBinaryReader {
                requests += it
                byteArrayOf(1, 2, 3, 4, 5, 6, 7, -1)
            }
        assertEquals(listOf(0x01020304050607FFuL), elfFileRead(stream, ">Q"))
        assertEquals(listOf(0xFF07060504030201uL), elfFileRead(stream, "<Q"))
        assertEquals(listOf(8, 8), requests)
    }

    @Test
    fun generatedReadDistinguishesShortReadsFromBadFormatBeforeIo() {
        val requests = mutableListOf<Int>()
        val stream =
            PyBinaryReader {
                requests += it
                byteArrayOf(0x7F, 0x45, 0x4C, 0x46)
            }
        assertFailsWith<PyStructError> { elfFileRead(stream, "16B") }
        assertFailsWith<PyStructError> { elfFileRead(stream, "2") }
        assertEquals(listOf(16), requests)
    }
}
