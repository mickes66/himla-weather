package com.himlaweather.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.util.Calendar
import java.util.TimeZone

/** Samma fall som test/nowcast_test.dart: notisen ska säga som appen. */
class RainCheckTest {
    private val now = Calendar.getInstance(TimeZone.getTimeZone("Europe/Stockholm")).apply {
        clear()
        set(2026, Calendar.OCTOBER, 25, 14, 0)
    }.timeInMillis

    private fun fake(rates: List<Double>, temp: Double = 8.0) = RainCheck.Nowcast(
        now,
        rates.mapIndexed { i, r -> RainCheck.Step(now + i * 5 * 60_000L, r) },
        true,
        temp,
    )

    private fun rain(dryBefore: Int, wet: Int, rate: Double, total: Int = 24) =
        List(total) { if (it >= dryBefore && it < dryBefore + wet) rate else 0.0 }

    private val sv = TestWords("values-sv")
    private val en = TestWords("values")

    private fun text(rates: List<Double>, temp: Double = 8.0, w: Words = sv) =
        RainCheck.text(fake(rates, temp), now, w)

    @Test
    fun uppehall() = assertNull(text(rain(0, 0, 0.0)))

    @Test
    fun regnSomBorjar() {
        assertEquals("Lätt regn om 15 min, verkar ihållande", text(rain(3, 99, 0.6)))
        assertEquals("Regn om 30 min, verkar ihållande", text(rain(6, 99, 2.0)))
        assertEquals("Kortare skur om 15 min, varar ca 20 min", text(rain(3, 4, 3.0)))
        assertEquals("Kraftigt regn om 15 min, varar ca 45 min", text(rain(3, 9, 5.0)))
    }

    @Test
    fun regnarNu() {
        assertEquals("Lätt regn nu, ser ut att hålla i sig", text(rain(0, 99, 0.4)))
        assertEquals("Regn nu, uppehåll om 25 min", text(rain(0, 5, 2.0)))
        assertEquals("Regnet slutar strax", text(rain(0, 1, 2.0)))
    }

    @Test
    fun klockslag() {
        assertEquals("Regn om 15 min, varar till runt 15:30", text(rain(3, 15, 2.0)))
        assertEquals("Regn runt 15:10, verkar ihållande", text(rain(14, 99, 2.0)))
        assertEquals("Regn nu, uppehåll runt 15:20", text(rain(0, 16, 2.0)))
    }

    @Test
    fun snoOchSnoblandat() {
        assertEquals("Lätt snöfall om 15 min, verkar ihållande", text(rain(3, 99, 0.5), -2.0))
        assertEquals("Kortare snöby om 15 min, varar ca 20 min", text(rain(3, 4, 1.5), -1.0))
        assertEquals("Snöblandat regn nu, uppehåll om 25 min", text(rain(0, 5, 2.0), 1.5))
        assertEquals("Snöfallet slutar strax", text(rain(0, 1, 2.0), 0.0))
    }

    @Test
    fun glappOchUppehall() {
        val kortGlapp = rain(0, 4, 2.0, 4) + listOf(0.0, 0.0) + rain(0, 4, 2.0, 4) + rain(0, 0, 0.0, 14)
        assertEquals("Regn nu, uppehåll om 50 min", text(kortGlapp))
        val uppehall = rain(0, 4, 2.0, 4) + listOf(0.0, 0.0, 0.0) + rain(0, 4, 2.0, 4) + rain(0, 0, 0.0, 13)
        // Och då säger notisen också när regnet kommer tillbaka, som appen.
        assertEquals("Regn nu, uppehåll om 20 min, men nytt regn om 35 min", text(uppehall))
        assertEquals("Regn om 15 min, varar till runt 15:55", text(rain(3, 20, 2.0, 23) + listOf(0.0)))
    }

    @Test
    fun merEfterUppehallet() {
        // Samma fall som nowcast_test.dart (Eskilstuna 2026-12-12).
        val sno = rain(0, 4, 0.3, 16) + rain(0, 8, 0.6, 8)
        assertEquals("Lätt snöfall nu, uppehåll om 20 min, men nytt snöfall runt 15:20", text(sno, -3.0))
        assertEquals("Regnet slutar strax, men nytt regn om 35 min", text(rain(0, 1, 2.0, 7) + rain(0, 17, 2.0, 17)))
        assertEquals(
            "Kortare skur om 15 min, varar ca 20 min, men nytt regn om 50 min",
            text(rain(3, 4, 3.0, 10) + rain(0, 14, 2.0, 14)),
        )
        assertEquals("Regn nu, uppehåll om 25 min", text(rain(0, 5, 2.0)))
        assertEquals("Light snow now, stops in 20 min, but more snow around 15:20", text(sno, -3.0, en))
    }

    @Test
    fun snartUppehall() {
        val c = fake(rain(0, 3, 2.0, 6) + listOf(0.0, 0.0, 0.0) + rain(0, 4, 2.0, 4) + rain(0, 0, 0.0, 11))
        val steps = c.from(now)
        val (_, end) = RainCheck.rainEvent(steps)!!
        assertEquals("Regnet slutar om ca 15 min, men nytt regn om 45 min", RainCheck.stopText(c, steps, end!!, now, sv))
        val d = fake(rain(0, 3, 2.0), -3.0)
        assertEquals("Snöfallet slutar om ca 15 min", RainCheck.stopText(d, d.from(now), 3, now, sv))
        assertEquals("The rain stops in about 15 min, but more rain in 45 min", RainCheck.stopText(c, steps, end, now, en))
        assertEquals("The snow stops in about 15 min", RainCheck.stopText(d, d.from(now), 3, now, en))
    }

    @Test
    fun omradenUtanforNorden() {
        assertEquals(true, RainCheck.metCovers(59.37, 16.51)) // Eskilstuna: radarn
        val arome = "meteofrance_arome_france_hd"
        assertEquals(listOf(arome), RainCheck.modelsFor(41.39, 2.17)) // Barcelona
        assertEquals(listOf(arome, "icon_d2"), RainCheck.modelsFor(48.86, 2.35)) // Paris
        assertEquals(listOf("icon_d2"), RainCheck.modelsFor(52.52, 17.0)) // Polen
        assertEquals(listOf<String>(), RainCheck.modelsFor(37.98, 23.73)) // Aten
        assertEquals(listOf<String>(), RainCheck.modelsFor(40.71, -74.01)) // New York
    }

    /** Kvartarna (mm före sin tid) blir 5-minuterssteg i mm/h; text med klockslag. */
    @Test
    fun prognosen() {
        val q = 15 * 60_000L
        val times = (0 until 13).joinToString(",") { ((now - q + it * q) / 1000).toString() }
        // Tiderna 13:45, 14:00 …; regn 0,6 mm/kvart (2,4 mm/h) i värdena vid
        // 14:45 och 15:00, alltså kvartarna 14:30–15:00.
        val mm = List(13) { if (it == 4 || it == 5) 0.6 else 0.0 }.joinToString(",")
        val raw = """{"minutely_15":{"time":[$times],"precipitation":[$mm],"temperature_2m":[${List(13) { 9.0 }.joinToString(",")}]}}"""
        val n = RainCheck.parseForecast(raw, now)!!
        assertEquals(true, n.forecast)
        assertEquals(39, n.steps.size)
        assertEquals("Regn runt 14:30, uppehåll runt 15:00 (prognos)", RainCheck.text(n, now, sv, 0.5))
        assertEquals("Rain around 14:30, stops around 15:00 (forecast)", RainCheck.text(n, now, en, 0.5))
        // Utanför modellens område: bara null.
        val empty = """{"minutely_15":{"time":[$times],"precipitation":[${List(13) { "null" }.joinToString(",")}]}}"""
        assertNull(RainCheck.parseForecast(empty, now))
    }

    /** Samma lägen på engelska som i test/nowcast_test.dart (gruppen engelska). */
    @Test
    fun engelska() {
        fun t(rates: List<Double>, temp: Double = 8.0) = text(rates, temp, en)
        assertEquals("Light rain in 15 min, looks set to last", t(rain(3, 99, 0.6)))
        assertEquals("Short shower in 15 min, lasts about 20 min", t(rain(3, 4, 3.0)))
        assertEquals("Heavy rain in 15 min, lasts about 45 min", t(rain(3, 9, 5.0)))
        assertEquals("Light rain now, looks set to continue", t(rain(0, 99, 0.4)))
        assertEquals("Rain now, stops in 25 min", t(rain(0, 5, 2.0)))
        assertEquals("The rain stops shortly", t(rain(0, 1, 2.0)))
        assertEquals("Rain in 15 min, lasts until around 15:30", t(rain(3, 15, 2.0)))
        assertEquals("Rain around 15:10, looks set to last", t(rain(14, 99, 2.0)))
        assertEquals("Rain now, stops around 15:20", t(rain(0, 16, 2.0)))
        assertEquals("Light snow in 15 min, looks set to last", t(rain(3, 99, 0.5), -2.0))
        assertEquals("Short snow shower in 15 min, lasts about 20 min", t(rain(3, 4, 1.5), -1.0))
        assertEquals("Sleet now, stops in 25 min", t(rain(0, 5, 2.0), 1.5))
        assertEquals("The snow stops shortly", t(rain(0, 1, 2.0), 0.0))
    }

    /** Engelska med 12-timmarsklocka, som nowcast_test.dart. */
    @Test
    fun engelska12h() {
        val en12 = TestWords("values", use24 = false)
        assertEquals("Rain in 15 min, lasts until around 3:30\u00A0PM", text(rain(3, 15, 2.0), w = en12))
        assertEquals("9\u00A0PM", en12.hour(21))
        assertEquals("12\u00A0AM", en12.hour(0))
    }

    /** Hur ofta radarn hämtas i bakgrunden (användarens beslut 2026-11-09). */
    @Test
    fun hamtningarna() {
        // Natten 00–05: var 90:e minut, också när det regnar.
        assertEquals(90, RainCheck.fetchEvery(0, wet = true, dryAhead = false))
        assertEquals(90, RainCheck.fetchEvery(4, wet = false, dryAhead = true))
        // Torrt och torr prognos: en gång i timmen.
        assertEquals(60, RainCheck.fetchEvery(5, wet = false, dryAhead = true))
        assertEquals(60, RainCheck.fetchEvery(23, wet = false, dryAhead = true))
        // Regn i prognosen eller nu: varje kontroll.
        assertEquals(0, RainCheck.fetchEvery(12, wet = false, dryAhead = false))
        assertEquals(0, RainCheck.fetchEvery(12, wet = true, dryAhead = true))
    }

    /** Väckarklockan: var 15:e minut, närmare när radarn ser regn på väg. */
    @Test
    fun larmet() {
        val min = 60_000L
        // Inget regn: om en kvart.
        assertEquals(now + 15 * min, RainCheck.nextAlarm(now, 0, null))
        // Regn långt bort (varningen om 40 min): en vanlig kvart.
        assertEquals(now + 15 * min, RainCheck.nextAlarm(now, now + 40 * min, null))
        // Varningen om 12 min: då, inte först om en kvart.
        assertEquals(now + 12 * min, RainCheck.nextAlarm(now, now + 12 * min, null))
        // Regn nära eller nu: om tio minuter, som uppföljningen.
        assertEquals(now + 10 * min, RainCheck.nextAlarm(now, now + 3 * min, null))
        assertEquals(now + 10 * min, RainCheck.nextAlarm(now, now - 20 * min, null))
        // Gammalt värde från ett regn för länge sedan räknas inte.
        assertEquals(now + 15 * min, RainCheck.nextAlarm(now, now - 2 * 60 * min, null))
        // Tyst tid: när den slutar.
        assertEquals(now + 9 * 60 * min, RainCheck.nextAlarm(now, now + 3 * min, now + 9 * 60 * min))
    }

    /** Larm utan exakt tid: tidigt nog att komma senast när det ska. */
    @Test
    fun larmUtanExaktTid() {
        val min = 60_000L
        for (ahead in listOf(10L, 12L, 15L, 60L, 105L, 9 * 60L)) {
            val at = now + ahead * min
            val t = RainCheck.inexactAt(now, at)
            // Android kan skjuta upp det 75 % av väntan, högst en timme.
            val latest = t + minOf((t - now) * 3 / 4, 60 * min)
            assert(latest <= at + min / 2) { "$ahead min: senast ${(latest - now) / min} min" }
            assert(t - now >= 6 * min || t == at) { "$ahead min: för tidigt" }
        }
        // En kvart: tidigast efter 8,6 min.
        assertEquals(now + 15 * min * 4 / 7, RainCheck.inexactAt(now, now + 15 * min))
    }

    @Test
    fun tystTidensSlut() {
        val stockholm = TimeZone.getDefault()
        TimeZone.setDefault(TimeZone.getTimeZone("Europe/Stockholm"))
        try {
            // 14:00 → 07:00 nästa dag; 06:00 → 07:00 samma dag.
            val seven = RainCheck.nextMinuteOfDay(now, 7 * 60)
            assertEquals(17 * 60 * 60_000L, seven - now)
            assertEquals(60 * 60_000L, RainCheck.nextMinuteOfDay(now - 8 * 60 * 60_000L, 7 * 60) - (now - 8 * 60 * 60_000L))
        } finally {
            TimeZone.setDefault(stockholm)
        }
    }
}
