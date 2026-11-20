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
}
