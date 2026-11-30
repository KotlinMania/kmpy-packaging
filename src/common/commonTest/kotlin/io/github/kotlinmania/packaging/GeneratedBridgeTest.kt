package io.github.kotlinmania.packaging

import io.github.kotlinmania.kmpy.lang.PyCompareOp
import io.github.kotlinmania.kmpy.lang.PyComparison
import io.github.kotlinmania.kmpy.lang.PyObject
import io.github.kotlinmania.kmpy.lang.PyType
import io.github.kotlinmania.kmpy.lang.pyCompare
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertSame

class GeneratedBridgeTest {
    // An opaque operand has no comparison hook, so the generated right-hand hook must run.
    private object OpaqueOperand : PyObject {
        override val pyType: PyType = PyType("opaque")
    }

    @Test
    fun dispatcherUsesGeneratedReflectedSlots() {
        assertEquals(true, pyCompare(OpaqueOperand, PyCompareOp.LT, Infinity))
        assertEquals(false, pyCompare(OpaqueOperand, PyCompareOp.GT, Infinity))
        assertEquals(true, pyCompare(OpaqueOperand, PyCompareOp.GT, NegativeInfinity))
        assertEquals(false, pyCompare(OpaqueOperand, PyCompareOp.LT, NegativeInfinity))
    }

    @Test
    fun generatedEqualityAndInequalityUseTheSameClassIdentity() {
        val anotherInfinity = InfinityType()
        assertSame(Infinity.pyType, anotherInfinity.pyType)
        assertEquals(true, pyCompare(Infinity, PyCompareOp.EQ, anotherInfinity))
        assertEquals(false, pyCompare(Infinity, PyCompareOp.NE, anotherInfinity))
        assertEquals(false, pyCompare(Infinity, PyCompareOp.EQ, NegativeInfinity))
        assertEquals(PyComparison.Value(true), Infinity.pyCompare(PyCompareOp.GT, NegativeInfinity))
    }
}
