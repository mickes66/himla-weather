package com.himlaweather.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Texterna i Dagens väder: "Kall förmiddag, 7° och sol." m.m. */
class DailyNoticeTest {
    private val morning = DailyNotice.Period.MORNING
    private val midday = DailyNotice.Period.MIDDAY
    private val evening = DailyNotice.Period.EVENING

    /** Igår, idag och imorgon, varje timme likadan om inget annat sägs. */
    private fun days(
        temp: (day: Int, hour: Int) -> Double = { _, _ -> 8.0 },
        cloud: (day: Int, hour: Int) -> Int = { _, _ -> 10 },
        mm: (day: Int, hour: Int) -> Double = { _, _ -> 0.0 },
        gust: Double = 5.0,
    ) = (-1..1).flatMap { d ->
        (0..23).map { h ->
            DailyNotice.Hour(d, h, temp(d, h), mm(d, h), 80, 0, gust, cloud(d, h), h in 7..16, 0L)
        }
    }

    private val sv = TestWords("values-sv")
    private val en = TestWords("values")

    private fun text(p: DailyNotice.Period, hours: List<DailyNotice.Hour>, w: Words = sv) =
        DailyNotice.build(p, hours, 0L, 59.4, null, w)!!.text

    @Test
    fun kanslaEllerJamforelse() {
        assertEquals("Kall förmiddag", DailyNotice.opening(morning, 7.0, 6.0, sv))
        assertEquals("Sval eftermiddag", DailyNotice.opening(midday, 9.0, null, sv))
        assertEquals("Mild kväll", DailyNotice.opening(evening, 10.0, 11.0, sv))
        assertEquals("Varmare än igår", DailyNotice.opening(morning, 9.0, 7.0, sv))
        assertEquals("Kallare än igår", DailyNotice.opening(evening, 3.0, 5.5, sv))
    }

    @Test
    fun forMiddagMedSolOchFrost() {
        val h = days(temp = { d, hour -> if (d == 0 && hour < 6) -2.0 else 7.0 })
        assertEquals("Kall förmiddag, 7° och sol. Var frost inatt.", text(morning, h))
    }

    @Test
    fun forMiddagenAvgorsAvSinaEgnaTimmar() {
        // Sol på förmiddagen, mulet på eftermiddagen: förmiddagen säger sol.
        val h = days(cloud = { _, hour -> if (hour < 12) 10 else 95 })
        assertTrue(text(morning, h).contains("8° och sol"))
        assertEquals("sol", DailyNotice.weather(DailyNotice.hoursFor(morning, h), sv))
        assertEquals("mulet", DailyNotice.weather(DailyNotice.hoursFor(midday, h), sv))
    }

    @Test
    fun regnSenareSomExtraMening() {
        val h = days(temp = { d, _ -> if (d == 0) 14.0 else 10.0 }, cloud = { _, _ -> 95 },
            mm = { d, hour -> if (d == 0 && hour >= 16) 1.0 else 0.0 })
        assertEquals("Varmare än igår, 14° och mulet. Regn från kl. 16.", text(morning, h))
    }

    @Test
    fun regnUnderPerioden() {
        val h = days(cloud = { _, _ -> 80 }, mm = { d, hour -> if (d == 0 && hour >= 15) 1.0 else 0.0 })
        assertEquals("Sval eftermiddag, 8° och regn från kl. 15.", text(midday, h))
    }

    @Test
    fun kvallMedHalkaOchImorgon() {
        val h = days(
            temp = { d, hour -> if (d == 1 && hour < 7) -4.0 else if (d == 1) 5.0 else 2.0 },
            cloud = { _, _ -> 40 },
            mm = { d, hour -> if (d == 0 && hour == 19) 0.6 else 0.0 },
        )
        val t = text(evening, h)
        assertTrue(t, t.startsWith("Kallare än igår, −4° och "))
        assertTrue(t, t.contains("Risk för halka inatt."))
        assertTrue(t, t.endsWith("Imorgon 5° och halvklart."))
    }

    @Test
    fun ikonenForPerioden() {
        val sun = DailyNotice.build(morning, days(), 0L, 59.4, null, sv)!!
        assertEquals("00000", sun.icon)
        // Kvällen och natten: nattikon.
        val night = DailyNotice.build(evening, days(cloud = { _, _ -> 40 }), 0L, 59.4, null, sv)!!
        assertEquals("10100", night.icon)
    }

    @Test
    fun engelska() {
        assertEquals("Cold morning", DailyNotice.opening(morning, 7.0, 6.0, en))
        assertEquals("Warmer than yesterday", DailyNotice.opening(morning, 9.0, 7.0, en))
        assertEquals("Mild evening", DailyNotice.opening(evening, 10.0, 11.0, en))
        val frost = days(temp = { d, hour -> if (d == 0 && hour < 6) -2.0 else 7.0 })
        assertEquals("Cold morning, 7° and sunny. There was frost overnight.", text(morning, frost, en))
        val rain = days(cloud = { _, _ -> 80 }, mm = { d, hour -> if (d == 0 && hour >= 15) 1.0 else 0.0 })
        assertEquals("Cool afternoon, 8° and rain from 15:00.", text(midday, rain, en))
        val evening = text(
            evening,
            days(
                temp = { d, hour -> if (d == 1 && hour < 7) -4.0 else if (d == 1) 5.0 else 2.0 },
                cloud = { _, _ -> 40 },
                mm = { d, hour -> if (d == 0 && hour == 19) 0.6 else 0.0 },
            ),
            en,
        )
        assertTrue(evening, evening.startsWith("Colder than yesterday, −4° and "))
        assertTrue(evening, evening.contains("Risk of slippery roads tonight."))
        assertTrue(evening, evening.endsWith("Tomorrow 5° and partly cloudy."))
    }

    /**
     * Spanska: "con" före vädret (inget "y" som blir "e" före "intervalos"),
     * timmen med artikel och klockan ett i singular.
     */
    @Test
    fun spanska() {
        val es = TestWords("values-es")
        assertEquals("Mañana fría", DailyNotice.opening(morning, 7.0, 6.0, es))
        assertEquals("Más calor que ayer", DailyNotice.opening(morning, 9.0, 7.0, es))
        val frost = days(temp = { d, hour -> if (d == 0 && hour < 6) -2.0 else 7.0 })
        assertEquals("Mañana fría, 7° con sol. Esta noche ha helado.", text(morning, frost, es))
        val rain = days(cloud = { _, _ -> 80 }, mm = { d, hour -> if (d == 0 && hour >= 15) 1.0 else 0.0 })
        assertEquals("Tarde fresca, 8° con lluvia desde las 15:00.", text(midday, rain, es))
        assertEquals("la 1:00", es.hour(1))
        assertEquals("las 0:00", es.hour(0))
        assertEquals("las 15:00", es.hour(15))
        assertEquals("1", sv.hour(1))
    }

    /** Byarna i appens enhet, inte alltid m/s. */
    @Test
    fun vindenhet() {
        val windy = days(gust = 15.0)
        fun t(unit: String, w: Words) = DailyNotice.build(midday, windy, 0L, 59.4, null, w, unit)!!.text
        assertTrue(t("ms", sv), t("ms", sv).endsWith("Blåsigt, byar upp till 15 m/s."))
        assertTrue(t("kmh", sv), t("kmh", sv).endsWith("Blåsigt, byar upp till 54 km/h."))
        assertTrue(t("mph", en), t("mph", en).endsWith("Windy, gusts up to 34 mph."))
        assertEquals("34 mph", Wind.text(15.0, "mph"))
    }

    /**
     * Den sparade prognosen räknas om från när den används: kvällens svar
     * (12/11 kl. 18 svensk tid) har nästa morgon idag = svarets imorgon.
     */
    @Test
    fun sparadPrognosRaknasFranNu() {
        val midnight = 1_794_441_600L - 3_600L // 2026-11-12 00:00 i Sverige
        val times = (0 until 72).map { midnight - 86_400L + it * 3_600L }
        // Temperaturen = timmar sedan gårdagens midnatt, så att den visar vilken timme det är.
        val body = org.json.JSONObject()
            .put("utc_offset_seconds", 3_600)
            .put(
                "hourly",
                org.json.JSONObject()
                    .put("time", org.json.JSONArray(times))
                    .put("temperature_2m_ecmwf_ifs025", org.json.JSONArray((0 until 72).map { it.toDouble() })),
            )
            .toString()
        fun temp(now: Long, day: Int, hour: Int) =
            DailyNotice.parse(body, now).first { it.day == day && it.hour == hour }.temp
        val evening = (midnight + 18 * 3_600L) * 1000
        assertEquals(30.0, temp(evening, 0, 6), 0.0)
        assertEquals(54.0, temp(evening, 1, 6), 0.0)
        val nextMorning = evening + 12 * 3_600_000L
        assertEquals(54.0, temp(nextMorning, 0, 6), 0.0)
        assertEquals(30.0, temp(nextMorning, -1, 6), 0.0)
    }

    /**
     * Open-Meteos regn och åska gäller timmen FÖRE tiden, timmarna här
     * märks med sin start: regn märkt 15:00 är regn 14–15, dimma märkt 14:00
     * gäller 14.
     */
    @Test
    fun regnetITimmenDetFaller() {
        val midnight = 1_794_441_600L - 3_600L // 2026-11-12 00:00 i Sverige
        val times = (0 until 24).map { midnight + it * 3_600L }
        fun col(at: Int, v: Double) = org.json.JSONArray((0 until 24).map { if (it == at) v else 0.0 })
        val hourly = org.json.JSONObject()
            .put("time", org.json.JSONArray(times))
            .put("temperature_2m_ecmwf_ifs025", col(-1, 5.0))
            .put("precipitation_ecmwf_ifs025", col(15, 1.2))
            .put("snowfall_ecmwf_ifs025", col(-1, 0.0))
            .put("weather_code_ecmwf_ifs025", org.json.JSONArray((0 until 24).map {
                when (it) { 10 -> 45.0; 18 -> 95.0; else -> 0.0 }
            }))
        val body = org.json.JSONObject().put("utc_offset_seconds", 3_600).put("hourly", hourly).toString()
        val hours = DailyNotice.parse(body, (midnight + 6 * 3_600L) * 1000).filter { it.day == 0 }
        fun at(h: Int) = hours.first { it.hour == h }
        assertEquals(1.2, at(14).mm, 0.0)
        assertEquals(0.0, at(15).mm, 0.0)
        assertEquals(45, at(10).code) // dimman: tiden själv
        assertEquals(95, at(17).code) // åskan: timmen före 18
        assertEquals(0, at(18).code)
    }

    // Morgonens prognos låg kvar bredvid kvällens (Breezy Weather rättade
    // samma sak, 2026-12-02): en ny period tar bort de andras notiser, och
    // ingen ligger kvar mer än tolv timmar.
    @Test
    fun ny_period_ersatter_de_andras_notiser() {
        assertEquals(listOf(evening.id, midday.id).sorted(), DailyNotice.replaces(morning).sorted())
        assertEquals(listOf(morning.id, evening.id).sorted(), DailyNotice.replaces(midday).sorted())
        assertTrue(evening.id !in DailyNotice.replaces(evening))
        assertEquals(12 * 60 * 60_000L, DailyNotice.SHOWN_MS)
    }
}
