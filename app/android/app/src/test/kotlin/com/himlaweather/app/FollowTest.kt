package com.himlaweather.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class FollowTest {
    // Göteborg → Mölndal (Sony-testaren 2026-11-23) är en flytt; en
    // avrundning bort (0,01°) är det inte.
    @Test
    fun flytt_forst_efter_ett_par_kilometer() {
        val gbg = 57.71 to 11.97
        val molndal = 57.66 to 12.01
        assertTrue(km(gbg.first, gbg.second, molndal.first, molndal.second) >= Follow.MOVE_KM)
        assertTrue(km(57.71, 11.97, 57.72, 11.98) < Follow.MOVE_KM)
        // Longituden räknas kortare norrut.
        assertEquals(1.1, km(59.37, 16.5, 59.37, 16.52), 0.05)
    }

    // Samma nyckel som place.dart, så att appens sparade namn hittas.
    @Test
    fun appens_nyckel_for_ortnamnet() {
        assertEquals("flutter.ort3:57.71,11.97", appKey(57.7123, 11.9688, "sv"))
        assertEquals("flutter.ort3:en:59.0,16.5", appKey(59.001, 16.5, "en"))
    }

    private val format = { id: Int, city: String ->
        when (id) {
            R.string.place_north -> "Norra $city"
            R.string.place_centre -> "$city centrum"
            else -> "? $city"
        }
    }

    // Som osmPlaceName i place.dart (test/place_name_test.dart).
    @Test
    fun ortnamnet_som_i_appen() {
        val hisingen = mapOf("city" to "Göteborg", "city_district" to "Hisingen", "country_code" to "se")
        assertEquals("Hisingen", osmPlaceName(hisingen, null, format))
        val norr = mapOf("city" to "Malmö", "city_district" to "Norr", "country_code" to "se")
        assertEquals("Norra Malmö", osmPlaceName(norr, null, format))
        val sthlm = mapOf("city" to "Stockholm", "city_district" to "Kungsholmens stadsdelsområde", "country_code" to "se")
        assertEquals("Kungsholmen", osmPlaceName(sthlm, null, format))
        // Andra städer: staden, inte kyrkodistriktet.
        val lkpg = mapOf("city" to "Linköping", "city_district" to "Linköpings domkyrkodistrikt", "country_code" to "se")
        assertEquals("Linköping", osmPlaceName(lkpg, null, format))
        assertEquals("Ärla", osmPlaceName(mapOf("village" to "Ärla"), null, format))
        assertEquals("Svaret", osmPlaceName(emptyMap(), "Svaret", format))
    }

    @Test
    fun kommunen_som_ortnamn() {
        assertEquals("Eskilstuna", shortPlaceName("Eskilstuna kommun"))
        assertEquals("Stockholm", shortPlaceName("Stockholms kommun"))
        assertEquals("Västerås", shortPlaceName("Västerås stad"))
        assertEquals("Falun", shortPlaceName("Falu kommun"))
        assertEquals("Eskilstuna", shortPlaceName("Eskilstuna Municipality"))
        assertEquals("Mölndal", shortPlaceName("Mölndal"))
        assertTrue(isRegion("Södermanlands län"))
        assertTrue(isRegion("Region Skåne"))
        assertFalse(isRegion("Mölndal"))
    }
}
