package com.himlaweather.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Mellan med dygn: vad som ritas på en viss höjd. */
class DaysFitTest {
    // Robotos radhöjd (ascent + descent) i textstorlek 1,0.
    private val line: (Float) -> Float = { sp -> sp * 1.172f }
    private fun fit(height: Int, wet: Boolean = false, warn: Boolean = false) =
        HomeWidgets.daysFit(line, height, wet, warn)

    @Test
    fun timmarOchTvaDygnNarDetFarPlats() {
        assertEquals(HomeWidgets.DaysFit(hours = true, tighter = false, dayRows = 2), fit(240))
    }

    @Test
    fun straxOverGamlaGransenTatareIStalletForKlippt() {
        // Den gamla gränsen (225 dp) gav timmar och två dygn här, och
        // det andra dygnet klipptes (Sweclockers 2026-12-13).
        val f = fit(226)
        assertEquals(2, f.dayRows)
        assertTrue(f.hours && f.tighter)
    }

    @Test
    fun lag4x2FarTimmarnaKvar() {
        // Under 225 dp försvann timmarna helt förut.
        val f = fit(215)
        assertTrue(f.hours)
        assertEquals(HomeWidgets.DaysFit(hours = true, tighter = false, dayRows = 1), fit(205))
        assertEquals(HomeWidgets.DaysFit(hours = true, tighter = true, dayRows = 1), fit(190))
    }

    @Test
    fun lagstBaraDygnen() {
        assertEquals(HomeWidgets.DaysFit(hours = false, tighter = false, dayRows = 2), fit(160))
        // Ingenting får plats: samma som förut.
        assertEquals(HomeWidgets.DaysFit(hours = false, tighter = false, dayRows = 2), fit(100))
    }

    @Test
    fun regnradOchVarningKraverMerPlats() {
        val full = HomeWidgets.DaysFit(hours = true, tighter = false, dayRows = 2)
        val base = HomeWidgets.daysNeed(line, full, wet = false, warn = false)
        assertTrue(HomeWidgets.daysNeed(line, full, wet = true, warn = false) > base)
        assertTrue(HomeWidgets.daysNeed(line, full, wet = false, warn = true) > base)
        assertEquals(full, fit(base))
        assertTrue(fit(base, wet = true) != full)
    }

    @Test
    fun valtStegFarAlltidPlats() {
        for (h in 151..269) {
            for (wet in listOf(false, true)) for (warn in listOf(false, true)) {
                val f = fit(h, wet, warn)
                if (f != HomeWidgets.daysFits.last()) {
                    assertTrue("$h $f", HomeWidgets.daysNeed(line, f, wet, warn) <= h)
                }
            }
        }
    }

    @Test
    fun stegenKraverAlltMindrePlats() {
        for (wet in listOf(false, true)) for (warn in listOf(false, true)) {
            val needs = HomeWidgets.daysFits.map { HomeWidgets.daysNeed(line, it, wet, warn) }
            assertEquals(needs.sortedDescending(), needs)
        }
    }
}
