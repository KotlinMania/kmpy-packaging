package io.github.kotlinmania.packaging

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

/** Behavioral port of packaging 23.2 tests/test_structures.py. */
class StructuresTest {
    @Test
    fun infinityRepresentation() = assertEquals("Infinity", Infinity.toString())

    @Test
    fun negativeInfinityRepresentation() = assertEquals("-Infinity", NegativeInfinity.toString())

    @Test
    fun infinityHash() = assertEquals(Infinity.hashCode(), Infinity.hashCode())

    @Test
    fun negativeInfinityHash() = assertEquals(NegativeInfinity.hashCode(), NegativeInfinity.hashCode())

    @Test
    fun infinityComparison() {
        // These are Python's reflected comparisons: left < Infinity calls Infinity.gt(left).
        for (left in listOf(1, "a", "b" to 4)) {
            assertTrue(Infinity.gt(left))
            assertTrue(Infinity.ge(left))
            assertNotEquals<Any>(left, Infinity)
            assertFalse(Infinity.lt(left))
            assertFalse(Infinity.le(left))
        }
    }

    @Test
    fun negativeInfinityComparison() {
        for (left in listOf(1, "a", "b" to 4)) {
            assertFalse(NegativeInfinity.gt(left))
            assertFalse(NegativeInfinity.ge(left))
            assertNotEquals<Any>(left, NegativeInfinity)
            assertTrue(NegativeInfinity.lt(left))
            assertTrue(NegativeInfinity.le(left))
        }
    }

    @Test
    fun infinityEqual() = assertEquals(Infinity, Infinity)

    @Test
    fun negativeInfinityEqual() = assertEquals(NegativeInfinity, NegativeInfinity)

    @Test
    fun negateInfinity() {
        assertIs<NegativeInfinityType>(-Infinity as Any)
    }

    @Test
    fun negateNegativeInfinity() {
        assertIs<InfinityType>(-NegativeInfinity as Any)
    }
}
