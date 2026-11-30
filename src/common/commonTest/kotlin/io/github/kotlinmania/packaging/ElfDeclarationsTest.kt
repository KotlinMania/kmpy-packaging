package io.github.kotlinmania.packaging

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertSame

class ElfDeclarationsTest {
    @Test
    fun binaryHeaderConstantsUseUpstreamNumbersRatherThanKotlinOrdinals() {
        assertEquals(listOf("C32" to 1, "C64" to 2), EIClass.entries.map { it.name to it.value })
        assertEquals(listOf("Lsb" to 1, "Msb" to 2), EIData.entries.map { it.name to it.value })
        assertEquals(
            listOf("I386" to 3, "S390" to 22, "Arm" to 40, "X8664" to 62, "AArc64" to 183),
            EMachine.entries.map { it.name to it.value },
        )
    }

    @Test
    fun malformedElfExceptionPreservesCauseAndMessage() {
        val cause = IllegalArgumentException("truncated input")
        val failure =
            assertFailsWith<IllegalArgumentException> {
                throw ELFInvalid("unable to parse identification", cause)
            }
        assertEquals("unable to parse identification", failure.message)
        assertSame(cause, failure.cause)
    }
}
