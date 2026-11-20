package com.himlaweather.app

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager

/**
 * Appikonen i appmenyn: två activity-alias i manifestet (.MainActivity ljus,
 * .MainActivityDark mörk), bara ett påslaget. Bytet: slå på det nya först,
 * sedan av det gamla, så att appen alltid har en ikon. En del hemskärmar tar
 * bort ikonen från hemskärmen vid bytet (den finns kvar i appmenyn).
 */
object AppIcon {
    private val ALIAS = mapOf("light" to ".MainActivity", "dark" to ".MainActivityDark")

    private fun component(context: Context, icon: String) =
        ComponentName(context, context.packageName + ALIAS.getValue(icon))

    /** "light" eller "dark": den som är påslagen. */
    fun current(context: Context): String {
        val state = context.packageManager.getComponentEnabledSetting(component(context, "dark"))
        return if (state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED) "dark" else "light"
    }

    fun set(context: Context, icon: String) {
        if (icon !in ALIAS || icon == current(context)) return
        val pm = context.packageManager
        for ((name, on) in listOf(icon to true, ALIAS.keys.first { it != icon } to false)) {
            pm.setComponentEnabledSetting(
                component(context, name),
                if (on) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
    }
}
