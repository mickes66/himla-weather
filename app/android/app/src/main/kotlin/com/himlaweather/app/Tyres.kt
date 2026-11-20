package com.himlaweather.app

import android.content.SharedPreferences
import java.util.Calendar
import java.util.Locale

/**
 * Däckreglerna i Sverige, Norge, Danmark och Finland (kontrollerade
 * 2026-11-15: Transportstyrelsen, Statens vegvesen och bruksforskriften
 * § 1-4, BEK nr. 1484 af 2025 § 18, tieliikennelaki 729/2018 §§ 105–106):
 *
 *   se       dubbdäck 1 okt–15 apr; vinterdäck krävs 1 dec–31 mar vid vinterväglag
 *   no       piggdekk 1 nov–söndagen efter annandag påsk; inget datum för vinterdäck
 *   noNorth  Nordland, Troms och Finnmark: piggdekk 16 okt–30 apr
 *   dk       pigdæk 1 nov–15 apr; inget krav på vinterdäck
 *   fi       vinterdäck krävs nov–mar när vädret kräver det; dubbdäck nov–mar
 *
 * Påminnelsen kommer veckan innan: på våren innan dubbdäcken ska av, på
 * hösten innan de får sitta på (i Sverige och Finland: innan vinterdäcken krävs).
 */
object Tyres {
    /** Datumet som ÅÅÅÅMMDD. */
    fun day(cal: Calendar) =
        cal.get(Calendar.YEAR) * 10000 + (cal.get(Calendar.MONTH) + 1) * 100 + cal.get(Calendar.DAY_OF_MONTH)

    /**
     * Regionen appen sparat (country.dart, HomeCountry.tyres); innan appen
     * sagt något (uppdaterad men inte öppnad än) telefonens region, så att
     * svenska användare får påminnelsen som förut.
     */
    fun region(prefs: SharedPreferences): String =
        if (prefs.contains("land")) {
            prefs.getString("land", "") ?: ""
        } else {
            when (Locale.getDefault().country.uppercase(Locale.ROOT)) {
                "SE" -> "se"
                "NO", "SJ" -> "no"
                "DK" -> "dk"
                "FI", "AX" -> "fi"
                else -> ""
            }
        }

    /** Påminnelsernas veckor som ÅÅÅÅMMDD: (våren, hösten), eller null. */
    fun windows(region: String, year: Int): Pair<IntRange, IntRange>? {
        fun d(month: Int, day: Int) = year * 10000 + month * 100 + day
        val autumn = d(10, 25)..d(10, 31)
        return when (region) {
            "se" -> d(4, 9)..d(4, 15) to d(11, 24)..d(11, 30)
            // Förbudet börjar måndagen efter annandag påsk (påskdagen + 8):
            // veckan innan är annandag påsk till söndagen efter.
            "no" -> easterPlus(year, 1)..easterPlus(year, 7) to autumn
            "noNorth" -> d(4, 24)..d(4, 30) to d(10, 9)..d(10, 15)
            "dk" -> d(4, 9)..d(4, 15) to autumn
            "fi" -> d(3, 25)..d(3, 31) to autumn
            else -> null
        }
    }

    /** Påskdagen + [days] som ÅÅÅÅMMDD (anonym gregoriansk algoritm, Meeus). */
    fun easterPlus(year: Int, days: Int): Int {
        val a = year % 19
        val b = year / 100
        val c = year % 100
        val h = (19 * a + b - b / 4 - (b - (b + 8) / 25 + 1) / 3 + 15) % 30
        val l = (32 + 2 * (b % 4) + 2 * (c / 4) - h - c % 4) % 7
        val m = (a + 11 * h + 22 * l) / 451
        val month = (h + l - 7 * m + 114) / 31
        val day = (h + l - 7 * m + 114) % 31 + 1
        val cal = Calendar.getInstance().apply {
            clear()
            set(year, month - 1, day)
            add(Calendar.DAY_OF_MONTH, days)
        }
        return day(cal)
    }
}
