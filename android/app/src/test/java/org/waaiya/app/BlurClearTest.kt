package org.waaiya.app

import org.junit.Assert.assertEquals
import org.junit.Test

/** The strictness presets: the same numbers as linux/blur/test_blur_core.c. */
class BlurClearTest {
    @Test fun presetsPerCoveredSide() {
        assertEquals(listOf(0.995f, 0.97f, 0.95f), (0..2).map { Settings.blurClear(it, "women") })
        assertEquals(listOf(0.999f, 0.99f, 0.98f), (0..2).map { Settings.blurClear(it, "men") })
    }
}
