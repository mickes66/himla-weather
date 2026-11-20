package com.himlaweather.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** Däckpåminnelsens veckor per land (Tyres.windows). */
class TyresTest {
    @Test
    fun paskdagen() {
        assertEquals(20250420, Tyres.easterPlus(2025, 0))
        assertEquals(20260405, Tyres.easterPlus(2026, 0))
        assertEquals(20270328, Tyres.easterPlus(2027, 0))
        // Annandag påsk 2027 och söndagen efter, över månadsskiftet.
        assertEquals(20270329, Tyres.easterPlus(2027, 1))
        assertEquals(20270404, Tyres.easterPlus(2027, 7))
    }

    @Test
    fun veckorna() {
        assertEquals(20260409..20260415 to 20261124..20261130, Tyres.windows("se", 2026))
        assertEquals(20260406..20260412 to 20261025..20261031, Tyres.windows("no", 2026))
        assertEquals(20260424..20260430 to 20261009..20261015, Tyres.windows("noNorth", 2026))
        assertEquals(20260409..20260415 to 20261025..20261031, Tyres.windows("dk", 2026))
        assertEquals(20260325..20260331 to 20261025..20261031, Tyres.windows("fi", 2026))
        assertNull(Tyres.windows("", 2026))
    }
}
