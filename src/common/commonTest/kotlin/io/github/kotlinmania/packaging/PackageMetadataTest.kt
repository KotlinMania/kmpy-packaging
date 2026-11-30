package io.github.kotlinmania.packaging

import kotlin.test.Test
import kotlin.test.assertEquals

class PackageMetadataTest {
    @Test
    fun matchesPinnedUpstreamModule() {
        assertEquals(
            listOf(
                "packaging",
                "Core utilities for Python packages",
                "https://github.com/pypa/packaging",
                "23.2",
                "Donald Stufft and individual contributors",
                "donald@stufft.io",
                "BSD-2-Clause or Apache-2.0",
                "2014 Donald Stufft and individual contributors",
            ),
            listOf(__title__, __summary__, __uri__, __version__, __author__, __email__, __license__, __copyright__),
        )
    }
}
