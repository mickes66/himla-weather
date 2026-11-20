package com.himlaweather.app

import kotlin.math.roundToInt

/**
 * Vinden i appens enhet ("ms", "kmh" eller "mph", widget.json "wind"), som
 * windValue() och windUnitLabel i app_settings.dart.
 */
object Wind {
    fun value(ms: Double, unit: String): Int = when (unit) {
        "kmh" -> ms * 3.6
        "mph" -> ms * 2.23694
        else -> ms
    }.roundToInt()

    fun label(unit: String) = when (unit) {
        "kmh" -> "km/h"
        "mph" -> "mph"
        else -> "m/s"
    }

    /** "15 m/s", "54 km/h", "34 mph". */
    fun text(ms: Double, unit: String) = "${value(ms, unit)} ${label(unit)}"
}
