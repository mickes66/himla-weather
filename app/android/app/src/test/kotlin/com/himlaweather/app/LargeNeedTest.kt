package com.himlaweather.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Stor: höjden varje antal dygn behöver. */
class LargeNeedTest {
    // Robotos radhöjd (ascent + descent) i textstorlek 1,0.
    private val line: (Float) -> Float = { sp -> sp * 1.172f }
    private fun need(rows: Int, wet: Boolean = false, warn: Boolean = false, scale: Float = 1f) =
        HomeWidgets.largeNeed({ line(it) * scale }, rows, wet, warn)

    @Test
    fun ettDygnTillKostar30dp() {
        for (n in 2 until HomeWidgets.LARGE_MAX_DAYS) {
            assertEquals(30, need(n + 1) - need(n))
        }
    }

    @Test
    fun mindreAnDeGamlaFastaGranserna() {
        // De fasta gränserna gav en tom rad ovanför och nedanför fyra dygn
        // på en Samsung (Sweclockers 2026-12-14).
        val old = mapOf(2 to 270, 3 to 335, 4 to 365, 5 to 395)
        for ((n, h) in old) assertTrue("$n: ${need(n)}", need(n) < h)
        // Fyra dygn får plats där tre fick förut.
        assertTrue(need(4) <= 335)
    }

    @Test
    fun regnradVarningOchStorreTextKraverMer() {
        val base = need(4)
        assertTrue(need(4, wet = true) > base)
        assertTrue(need(4, warn = true) > base)
        assertTrue(need(4, scale = 1.3f) > base)
    }
}
