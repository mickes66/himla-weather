package com.himlaweather.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.util.Calendar
import java.util.TimeZone

/** Samma fall som test/warnings_test.dart: notisen ska säga som appen. */
class WarningCheckTest {
    private val sv = TestWords("values-sv")
    private val en = TestWords("values")
    private val fi = TestWords("values-fi")
    private val es = TestWords("values-es")

    // SMHI:s svar 2026-10-27 (vind i södra Jämtlandsfjällen, kuling till
    // sjöss, risk för vattenbrist i Södermanland).
    private val raw = File("../../test/fixtures/smhi_varningar.json").readText()

    private fun utc(day: Int, hour: Int) = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
        clear()
        set(2026, Calendar.OCTOBER, day, hour, 0)
    }.timeInMillis

    @Test
    fun fjallen() {
        val now = utc(27, 10)
        val w = WarningCheck.parse(raw, 62.943, 12.723, now)
        assertEquals(1, w.size)
        assertEquals(R.string.warning_yellow, w[0].levelRes)
        assertEquals("Vind på kalfjället", w[0].event)
        assertEquals("Södra Jämtlands-fjällen", w[0].area)
        assertTrue(w[0].summary!!.startsWith("Tisdag förmiddag"))
        val e = WarningCheck.parse(raw, 62.943, 12.723, now, "en")[0]
        assertEquals("Wind in the alpine region", e.event)
        assertEquals("Southern Jämtland mountains", e.area)
        assertTrue(e.summary!!.startsWith("Tuesday morning"))
        assertEquals("Gäller nu till 18:00", WarningCheck.timeText(w[0], now, sv))
        assertEquals("In effect now until 18:00", WarningCheck.timeText(w[0], now, en))
        assertEquals("Voimassa nyt 18.00 asti", WarningCheck.timeText(w[0], now, TestWords("values-fi")))
        assertEquals("Vigente hasta 18:00", WarningCheck.timeText(w[0], now, es))
    }

    @Test
    fun meddelandenOchSjon() {
        val now = utc(27, 10)
        assertTrue(WarningCheck.parse(raw, 59.37, 16.51, now).isEmpty())
        assertTrue(WarningCheck.parse(raw, 57.5, 11.6, now).isEmpty())
    }

    @Test
    fun over() = assertTrue(WarningCheck.parse(raw, 62.943, 12.723, utc(27, 18)).isEmpty())

    @Test
    fun senare() {
        val now = utc(26, 18)
        val w = WarningCheck.parse(raw, 62.943, 12.723, now).first()
        assertEquals("Imorgon 09:00–18:00", WarningCheck.timeText(w, now, sv))
        assertEquals("Tomorrow\u00A009:00–18:00", WarningCheck.timeText(w, now, en))
        // Två dygn innan: veckodagen.
        val before = utc(25, 16)
        val v = WarningCheck.parse(raw, 62.943, 12.723, before)[0]
        assertEquals("Tisdag\u00A009:00–18:00", WarningCheck.timeText(v, before, sv))
        assertEquals("Tuesday\u00A009:00–18:00", WarningCheck.timeText(v, before, en))
        // Finska: "tiistaina" (på tisdag) och klockslag med punkt, som appen.
        assertEquals("Huomenna\u00A0klo\u00A09.00–18.00", WarningCheck.timeText(w, now, fi))
        assertEquals("Tiistaina\u00A0klo\u00A09.00–18.00", WarningCheck.timeText(v, before, fi))
        // Spanska: "Mañana, 09:00–18:00", veckodagen med artikel, "El martes".
        assertEquals("Mañana,\u00A009:00–18:00", WarningCheck.timeText(w, now, es))
        assertEquals("El\u00A0martes,\u00A009:00–18:00", WarningCheck.timeText(v, before, es))
    }

    // Workerns svar (/v1/warnings): tiderna i UTC, redan på appens språk.
    private val worker = """
        {"warnings": [
          {"id": "fi-635", "source": "FMI", "level": "yellow", "event": "Kraftig vind",
           "area": "Norra Lappland", "start": "2026-11-09T12:44:05.000Z", "end": "2026-11-09T21:00:00.000Z",
           "sections": [{"code": "HAPPENS", "title": "Vad händer?", "text": " Västlig vind. "}]},
          {"id": "no-wind-x", "source": "MET Norway", "level": "orange", "event": "Kraftig vind",
           "area": "Deler av Finnmark", "start": "2026-11-09T08:00:00.000Z", "end": null, "sections": []},
          {"id": "no-old", "level": "red", "event": "Gammal", "area": "-",
           "start": "2026-11-08T08:00:00.000Z", "end": "2026-11-08T10:00:00.000Z", "sections": []},
          {"id": "no-x", "level": "green", "event": "Grön", "area": "-", "sections": []}
        ]}
    """

    private fun nov(day: Int, hour: Int) = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
        clear()
        set(2026, Calendar.NOVEMBER, day, hour, 0)
    }.timeInMillis

    @Test
    fun workern() {
        val w = WarningCheck.parseWorker(worker, nov(9, 13))
        assertEquals(listOf("no-wind-x", "fi-635"), w.map { it.id })
        assertEquals(2, w[0].level)
        assertEquals(null, w[0].end)
        assertEquals("Västlig vind.", w[1].summary)
        assertEquals(nov(9, 12) + 44 * 60_000L + 5_000L, w[1].start)
        assertEquals(nov(9, 21), w[1].end)
    }

    @Test
    fun smhiIdSomText() = assertTrue(WarningCheck.parse(raw, 62.943, 12.723, utc(27, 10))[0].id.all { it.isDigit() })

    /** Samma platser som i test/warnings_test.dart. */
    @Test
    fun narNorgeOchFinland() {
        val places = mapOf(
            "Stockholm" to Triple(59.33, 18.07, listOf<String>()),
            "Kiruna" to Triple(67.86, 20.23, listOf()),
            "Umeå" to Triple(63.83, 20.26, listOf()),
            "Strömstad" to Triple(58.94, 11.17, listOf("no")),
            "Storlien" to Triple(63.32, 12.10, listOf("no")),
            "Haparanda" to Triple(65.83, 24.14, listOf("fi")),
            "Mariehamn" to Triple(60.10, 19.94, listOf("fi")),
            "Kilpisjärvi" to Triple(69.05, 20.79, listOf("no", "fi")),
            "Malmö" to Triple(55.60, 13.00, listOf()),
            "Köpenhamn" to Triple(55.68, 12.57, listOf("dk")),
            "Göteborg" to Triple(57.71, 11.97, listOf()),
        )
        for ((name, p) in places) assertEquals(name, p.third, WarningCheck.countriesAt(p.first, p.second))
    }

    /** Samma platser som askWorker i test/warnings_test.dart. */
    @Test
    fun workernUtanforSverige() {
        val places = mapOf(
            "Stockholm" to Triple(59.33, 18.07, false),
            "Sandhamn" to Triple(59.29, 18.91, false),
            "Visby" to Triple(57.64, 18.30, false),
            "Göteborg" to Triple(57.71, 11.97, false),
            "Smögen" to Triple(58.36, 11.22, false),
            "Malmö" to Triple(55.60, 13.00, false),
            "Ystad" to Triple(55.43, 13.82, false),
            "Kiruna" to Triple(67.86, 20.23, false),
            "Luleå" to Triple(65.58, 22.15, false),
            "Strömstad" to Triple(58.94, 11.17, true),
            "Haparanda" to Triple(65.83, 24.14, true),
            "Oslo" to Triple(59.91, 10.75, true),
            "Berlin" to Triple(52.52, 13.40, true),
            "Paris" to Triple(48.86, 2.35, true),
            "Tallinn" to Triple(59.44, 24.75, true),
            "Mitt i Östersjön" to Triple(56.5, 19.0, true),
        )
        for ((name, p) in places) assertEquals(name, p.third, WarningCheck.askWorker(p.first, p.second))
    }

    // FMI 2026-12-12 i Helsingfors: fyra dygnsdelar av "Dåligt körväder"
    // med uppehåll på måndagen, och "Halt för fotgängare": två notiser, som
    // rutorna i appen.
    @Test
    fun sammaVarningEnGang() {
        val fmi = File("../../test/fixtures/fmi_varningar_dygn.json").readText()
        val at = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            clear()
            set(2026, Calendar.DECEMBER, 12, 13, 8)
        }.timeInMillis
        fun dec(day: Int, hour: Int) = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            clear()
            set(2026, Calendar.DECEMBER, day, hour, 0)
        }.timeInMillis
        val w = WarningCheck.join(WarningCheck.parseWorker(fmi, at))
        assertEquals(listOf(4, 1), w.map { it.ids.size })
        assertEquals(listOf("Dåligt körväder", "Halt för fotgängare"), w.map { it.event })
        assertEquals("Lokalt i hela landet", w[0].area)
        assertEquals(w[0].ids[0], w[0].id)
        assertEquals(dec(13, 22), w[0].end)
        assertEquals(listOf(w[0].start to dec(13, 22), dec(14, 22) to dec(16, 22)), w[0].spans)
        // Notisen visar telefonens tid; testerna körs med svensk tid.
        assertEquals("Gäller nu till imorgon 23:00", WarningCheck.timeText(w[0], at, sv))
        assertEquals("Igen måndag 23:00 – onsdag 23:00", WarningCheck.againText(w[0], at, sv))
        assertEquals(null, WarningCheck.againText(w[1], at, sv))
    }
}
