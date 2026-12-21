package org.waaiya.app

import org.junit.Assert.assertEquals
import org.junit.Test

class NudityTurnsTest {
    @Test fun slowPhoneSeesEveryPartOfAStillScreen() {
        // one of 5 parts per pass: the first pass is over the new frame, the others over the kept copy
        var left = NudityTurns.left(0, still = false, ran = true, views = 5, done = 1)
        var passes = 1
        while (left != 0) { left = NudityTurns.left(left, still = true, ran = true, views = 5, done = 1); passes++ }
        assertEquals(5, passes)
    }

    @Test fun frameTheModelSkippedIsOwedWhole() {
        var left = NudityTurns.left(0, still = false, ran = false, views = 3, done = 3)
        assertEquals(-1, left)
        // a tile-only pass in between changes nothing
        left = NudityTurns.left(left, still = true, ran = false, views = 3, done = 3)
        assertEquals(-1, left)
        left = NudityTurns.left(left, still = true, ran = true, views = 3, done = 2)
        assertEquals(1, left)
        assertEquals(0, NudityTurns.left(left, still = true, ran = true, views = 3, done = 2))
    }

    @Test fun fastPhoneOwesNothing() =
        assertEquals(0, NudityTurns.left(4, still = false, ran = true, views = 3, done = 3))
}
