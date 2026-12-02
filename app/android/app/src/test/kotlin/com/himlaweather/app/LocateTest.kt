package com.himlaweather.app

import org.junit.Assert.assertEquals
import org.junit.Test

class LocateTest {
    // GrapheneOS utan nätverksplats fick ingen position på tio sekunder
    // (2026-11-20): kollen om telefonen flyttat sig väntar då en minut.
    @Test
    fun bara_gps_far_vanta_langre_i_kollen() {
        assertEquals(60_000L, locateTimeoutMs(patient = true, network = false))
        assertEquals(10_000L, locateTimeoutMs(patient = true, network = true))
        // Starten håller upp skärmen: alltid den korta väntan.
        assertEquals(10_000L, locateTimeoutMs(patient = false, network = false))
        assertEquals(10_000L, locateTimeoutMs(patient = false, network = true))
    }

    // Fused startade aldrig GPS:en utan nätverksplats (GrapheneOS, 2026-11-20).
    @Test
    fun utan_natverksplats_fragar_appen_gps_direkt() {
        val all = listOf("fused", "gps", "passive")
        assertEquals("gps", locateProvider(all, network = false))
        assertEquals("fused", locateProvider(listOf("fused", "network", "gps", "passive"), network = true))
        // Utan GPS heller: som förut, aldrig passive.
        assertEquals("fused", locateProvider(listOf("fused", "passive"), network = false))
        assertEquals(null, locateProvider(listOf("passive"), network = false))
    }

    // OnePlus utan simkort 2026-11-26: nätverksplatsen påslagen men tom.
    @Test
    fun gps_efter_tom_natverksplats_bara_i_bakgrundskollen() {
        val all = listOf("fused", "network", "gps", "passive")
        assertEquals(true, gpsAfterNetwork(patient = true, provider = "fused", enabled = all))
        assertEquals(false, gpsAfterNetwork(patient = false, provider = "fused", enabled = all))
        assertEquals(false, gpsAfterNetwork(patient = true, provider = "gps", enabled = all))
        assertEquals(false, gpsAfterNetwork(patient = true, provider = "fused", enabled = listOf("fused", "network")))
    }

    // Efter en omstart har Android ingen senast känd position: appens egen
    // sparade i stället för Eskilstuna (2026-12-02).
    @Test
    fun sparad_position_nar_telefonen_saknar_nyare() {
        assertEquals(true, useSaved(phoneTime = null, savedAt = 1_000L))
        assertEquals(true, useSaved(phoneTime = null, savedAt = 0L))
        assertEquals(true, useSaved(phoneTime = 500L, savedAt = 1_000L))
        assertEquals(false, useSaved(phoneTime = 1_000L, savedAt = 1_000L))
        assertEquals(false, useSaved(phoneTime = 2_000L, savedAt = 1_000L))
    }
}
