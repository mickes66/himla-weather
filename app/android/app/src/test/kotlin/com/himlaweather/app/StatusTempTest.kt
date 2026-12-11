package com.himlaweather.app

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import java.io.File
import java.util.TimeZone

/** Temperaturen i statusfältet: ikonens text, notisens rader och timmen som gäller. */
class StatusTempTest {
    init {
        TimeZone.setDefault(TimeZone.getTimeZone("Europe/Stockholm"))
    }

    @Test
    fun ikonensText() {
        assertEquals("8°", StatusTemp.label(8.2))
        assertEquals("25°", StatusTemp.label(24.6))
        assertEquals("−3°", StatusTemp.label(-3.4))
        // Minus och två siffror: utan gradtecken, annars blir siffrorna för små.
        assertEquals("−13", StatusTemp.label(-12.6))
        // Avrundat till noll blir noll, inte "−0".
        assertEquals("0°", StatusTemp.label(-0.4))
        assertEquals("0°", StatusTemp.label(0.3))
    }

    @Test
    fun notisensRader() {
        assertEquals("−3°, Mest moln", StatusTemp.title(-3.2, "Mest moln"))
        assertEquals("−3°", StatusTemp.title(-3.2, ""))
        assertEquals("Eskilstuna · 0° / −3°", StatusTemp.text("Eskilstuna", 0.2 to -2.8))
        assertEquals("Eskilstuna", StatusTemp.text("Eskilstuna", null))
    }

    @Test
    fun nastaHelaTimme() {
        val now = 1793130494_000L // 2026-10-27 20:28 svensk tid
        assertEquals(1793131200_000L, StatusTemp.nextHour(now)) // 21:00
        // Precis på timmen: nästa timme, inte samma.
        assertEquals(1793131200_000L + 3_600_000L, StatusTemp.nextHour(1793131200_000L))
    }

    /** widget.json från Open-Meteo-fixturen, med appens fält. */
    private fun data(now: Long, correction: Double? = null): HomeWidgets.Data {
        val raw = File("../../test/fixtures/open_meteo_widget.json").readText()
        val out = HomeWidgets.fromOpenMeteo(JSONObject(raw), now) { "text $it" }
            .put("place", "Eskilstuna").put("lat", 59.37).put("lon", 16.51)
            .put("wind", "ms").put("warnings", JSONArray())
        if (correction != null) out.put("correction", correction).put("correctionHour", now - now % 3_600_000L)
        return HomeWidgets.parse(out.toString())
    }

    @Test
    fun timmenSomPagar() {
        val now = 1793130494_000L // 20:28
        val d = data(now)
        val n = HomeWidgets.nowOf(d, now)!!
        assertEquals(now - now % 3_600_000L, n.hour.time)
        assertEquals(n.hour.temp, n.temp, 1e-9)
        assertEquals("Eskilstuna", n.place)
        // Dagens dygn (högsta och lägsta i notisen).
        assertEquals(d.days.first().date, n.today!!.date)
    }

    @Test
    fun stationensRattning() {
        val now = 1793130494_000L
        val n = HomeWidgets.nowOf(data(now, correction = -1.5), now)!!
        assertEquals(n.hour.temp - 1.5, n.temp, 1e-9)
        // Timmen efter gäller inte rättningen längre.
        val later = now + 3_600_000L
        val m = HomeWidgets.nowOf(data(now, correction = -1.5), later)!!
        assertEquals(m.hour.temp, m.temp, 1e-9)
    }

    @Test
    fun gammalPrognosGerIngenSiffra() {
        val now = 1793130494_000L
        val d = data(now)
        // Tre dygn senare finns inte timmen (48 timmar framåt): ingen notis.
        assertNull(HomeWidgets.nowOf(d, now + 3 * 24 * 3_600_000L))
        // Inte heller före första timmen.
        assertNull(HomeWidgets.nowOf(d, now - 2 * 3_600_000L))
    }
}
