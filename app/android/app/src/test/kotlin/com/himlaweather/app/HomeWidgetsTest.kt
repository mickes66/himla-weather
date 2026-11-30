package com.himlaweather.app

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.util.TimeZone

/** Widgetarnas egen prognos: Open-Meteos svar som widget.json. */
class HomeWidgetsTest {
    // Open-Meteo för Eskilstuna 2026-10-27 kväll (sex dygn, en modell).
    private val raw = File("../../test/fixtures/open_meteo_widget.json").readText()

    init {
        TimeZone.setDefault(TimeZone.getTimeZone("Europe/Stockholm"))
    }

    private val now = 1793130494_000L // 2026-10-27 20:28

    @Test
    fun timmarOchDygn() {
        val out = HomeWidgets.fromOpenMeteo(JSONObject(raw), now) { "text $it" }
        val hours = out.getJSONArray("hours")
        val days = out.getJSONArray("days")
        assertEquals(48, hours.length())
        // Första timmen är timmen nu (20:00).
        assertEquals(now - now % 3_600_000L, hours.getJSONObject(0).getLong("t"))
        assertEquals(6, days.length())
        for (i in 0 until hours.length()) {
            val h = hours.getJSONObject(i)
            assertTrue(Regex("[0-3][0-4][01][01][01]").matches(h.getString("icon")))
            assertTrue(h.getString("text").isNotEmpty())
        }
        // Kvällen är natt (solen gick ned 16:38), dygnen aldrig.
        assertEquals('1', hours.getJSONObject(0).getString("icon")[2])
        for (i in 0 until days.length()) assertEquals('0', days.getJSONObject(i).getString("icon")[2])
    }

    @Test
    fun gårAttLäsaSomAppens() {
        val out = HomeWidgets.fromOpenMeteo(JSONObject(raw), now) { "text $it" }
            .put("place", "Eskilstuna").put("lat", 59.37).put("lon", 16.51)
            .put("wind", "ms").put("warnings", org.json.JSONArray())
        val data = HomeWidgets.parse(out.toString())
        assertEquals("Eskilstuna", data.place)
        assertEquals(48, data.hours.size)
        assertTrue(data.days.first().lo <= data.days.first().hi)
        assertTrue(data.days.all { it.rise != null && it.set != null })
    }

    @Test
    fun nastaSoltid() {
        fun day(rise: Long?, set: Long?) = HomeWidgets.Day(0, "", "", 0.0, 0.0, 0.0, rise, set, false)
        val h = 3_600_000L
        // Före solnedgången: solnedgången; efter den: morgondagens uppgång.
        val days = listOf(day(now - 12 * h, now - 4 * h), day(now + 11 * h, now + 20 * h))
        assertEquals(now + 11 * h, HomeWidgets.nextSunTurn(days, now))
        assertEquals(now - 4 * h, HomeWidgets.nextSunTurn(days, now - 5 * h))
        // Utan soltider (midnattssol, gammal data): 07 eller 18 som dayNight.
        val fallback = HomeWidgets.nextSunTurn(emptyList(), now) // 20:28 → 07:00 imorgon
        val c = java.util.Calendar.getInstance().apply { timeInMillis = fallback }
        assertEquals(7, c.get(java.util.Calendar.HOUR_OF_DAY))
        assertTrue(fallback > now && fallback - now < 12 * h)
    }

    @Test
    fun helFilEllerIngen() {
        val dir = kotlin.io.path.createTempDirectory("widget").toFile()
        val file = File(dir, "widget.json")
        file.writeText("gammal")
        HomeWidgets.writeWhole(file, "ny")
        assertEquals("ny", file.readText())
        // Ingen temporär fil ligger kvar.
        assertEquals(listOf("widget.json"), dir.list()!!.toList())
        dir.deleteRecursively()
    }

    @Test
    fun platsenForSig() {
        val json = HomeWidgets.fromOpenMeteo(JSONObject(raw), now) { "text $it" }
            .put("place", "Backadalen").put("placeKnown", true).put("lat", 57.75).put("lon", 11.98)
            .put("wind", "kmh").put("followed", true)
        val place = HomeWidgets.placeOf(json.toString())
        assertEquals("Backadalen", place.getString("place"))
        assertEquals(57.75, place.getDouble("lat"), 0.0)
        assertEquals(11.98, place.getDouble("lon"), 0.0)
        assertEquals("kmh", place.getString("wind"))
        assertTrue(place.getBoolean("followed"))
        // Ingen prognos och inga varningar: refresh hämtar nytt direkt.
        assertTrue(!place.has("hours") && !place.has("fetched"))
        assertEquals(0, place.getJSONArray("warnings").length())
    }

    /** Regnet märkt 15:00 hos Open-Meteo faller 14–15: raden 14. */
    @Test
    fun regnetITimmenDetFaller() {
        val o = JSONObject(raw)
        val h = o.getJSONObject("hourly")
        val times = h.getJSONArray("time")
        val start = now - now % 3_600_000L
        val i = (0 until times.length()).first { times.getLong(it) * 1000 == start + 3_600_000L }
        val mm = h.getJSONArray("precipitation")
        for (k in 0 until mm.length()) mm.put(k, if (k == i) 2.0 else 0.0)
        val hours = HomeWidgets.fromOpenMeteo(o, now) { "text $it" }.getJSONArray("hours")
        assertEquals(2.0, hours.getJSONObject(0).getDouble("mm"), 0.0)
        assertEquals(0.0, hours.getJSONObject(1).getDouble("mm"), 0.0)
    }
}
