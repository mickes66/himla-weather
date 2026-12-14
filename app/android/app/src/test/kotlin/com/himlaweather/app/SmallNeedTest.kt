package com.himlaweather.app

import org.junit.Assert.assertTrue
import org.junit.Test

/** Hög Liten: höjden tre timmar behöver, hela och tätast. */
class SmallNeedTest {
    // Robotos radhöjd (ascent + descent) i textstorlek 1,0.
    private val line: (Float) -> Float = { sp -> sp * 1.172f }
    private fun need(tighter: Boolean, wet: Boolean = false, scale: Float = 1f) =
        HomeWidgets.smallNeed({ line(it) * scale }, tighter, wet)

    @Test
    fun denFastaGransenVarForLag() {
        // Med 195 dp klipptes temperaturerna under timmarna på en OnePlus
        // med tätare skärm (ca 215 dp, 2026-12-14).
        assertTrue(need(tighter = false) > 215)
        // OnePlusen i vanlig täthet (ca 226 dp) ritar hela timraden.
        assertTrue(need(tighter = false) <= 226)
    }

    @Test
    fun tatareKraverMindreMenMerAnUtanTimmar() {
        assertTrue(need(tighter = true) < need(tighter = false))
        assertTrue(need(tighter = true) > 150)
    }

    @Test
    fun regnradOchStorreTextKraverMer() {
        for (t in listOf(false, true)) {
            assertTrue(need(t, wet = true) > need(t))
            assertTrue(need(t, scale = 1.3f) > need(t))
        }
    }
}
