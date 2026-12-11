package com.himlaweather.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Ställer väckarklockorna (regnkollen, Dagens väder, widgetarnas soluppgång
 * och solnedgång) igen efter en omstart, då Android har glömt dem. Förut kom
 * de tillbaka först när regnkollens jobb körde, upp till en kvart senare,
 * och hos tillverkare som inte startar jobbkön igen efter en omstart (Breezy
 * Weather har samma mottagare för dem) inte förrän appen öppnades.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        val app = context.applicationContext
        runCatching { RainCheck.schedule(app) }
        runCatching { HomeWidgets.scheduleSunTurn(app) }
        // Väderkontrollen kl 10 (bara i bygget med OBS_CHECK; annars av och
        // gör schedule ingenting). Saknades efter omstarten 2026-12-02.
        runCatching { ObsCheck.schedule(app) }
        // Notiserna är borta efter en omstart: temperaturen i statusfältet
        // tillbaka direkt, inte först med bakgrundskollen.
        runCatching { StatusTemp.update(app) }
    }
}
