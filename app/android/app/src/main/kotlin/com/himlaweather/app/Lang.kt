package com.himlaweather.app

import android.app.NotificationManager
import android.content.Context
import android.content.res.Configuration
import android.os.Build
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

/**
 * Appens språk på Android-sidan. Dart löser upp språket (Inställningar eller
 * telefonens, lib/data/language.dart) och sparar det som "sprak" bland
 * notisinställningarna, så att notiserna i bakgrunden följer appens val och
 * inte bara telefonens. Texterna ligger i res/values*\/strings.xml
 * (values/ = svenska tills engelskan är klar, se TODO.md, Språk).
 */
object Lang {
    fun code(context: Context): String =
        context.getSharedPreferences("regn", Context.MODE_PRIVATE)
            .getString("sprak", null) ?: "sv"

    /** En Context med appens språk, för getString. */
    fun context(context: Context): Context {
        val config = Configuration(context.resources.configuration)
        config.setLocale(Locale.forLanguageTag(code(context)))
        return context.createConfigurationContext(config)
    }

    fun get(context: Context, id: Int): String = context(context).getString(id)

    /**
     * Notiskategorierna som redan finns får namn på appens nya språk. Annars
     * byter de först när nästa notis av varje slag kommer, och knappen till
     * telefonens notisinställningar visar dem på det gamla språket.
     */
    fun renameChannels(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java)
        val c = context(context)
        val names = mapOf(
            RainCheck.CHANNEL to (R.string.channel_rain to R.string.channel_rain_desc),
            RainCheck.CHANNEL_STOP to (R.string.channel_stop to R.string.channel_stop_desc),
            RainCheck.CHANNEL_REMIND to (R.string.channel_remind to R.string.channel_remind_desc),
            DailyNotice.CHANNEL to (R.string.channel_daily to R.string.channel_daily_desc),
            DailyNotice.CHANNEL_QUIET to (R.string.channel_daily_quiet to R.string.channel_daily_quiet_desc),
            WarningCheck.CHANNEL to (R.string.channel_warnings to R.string.channel_warnings_desc),
            StatusTemp.CHANNEL to (R.string.channel_status to R.string.channel_status_desc),
        )
        for (channel in manager.notificationChannels) {
            val (name, desc) = names[channel.id] ?: continue
            channel.name = c.getString(name)
            channel.description = c.getString(desc)
            manager.createNotificationChannel(channel)
        }
    }

    /** Texterna med appens språk, för de rena funktionerna (RainCheck.text …). */
    fun words(context: Context): Words {
        val c = context(context)
        val tag = code(context)
        val h24 = use24(context)
        return object : Words {
            override fun get(id: Int, vararg args: Any): String = c.getString(id, *args)
            override val locale: Locale = Locale.forLanguageTag(tag)
            override val use24 = h24
        }
    }

    /**
     * 24-timmarsklocka? Alltid utom på engelska, där appens val gäller
     * ("klocka": system, 24 eller 12, sparat av appen) och "system" följer
     * telefonens inställning.
     */
    fun use24(context: Context): Boolean {
        if (code(context) != "en") return true
        return when (context.getSharedPreferences("regn", Context.MODE_PRIVATE).getString("klocka", "system")) {
            "24" -> true
            "12" -> false
            else -> android.text.format.DateFormat.is24HourFormat(context)
        }
    }
}

/**
 * En text ur strings.xml med argument. De rena funktionerna (regnets
 * meningar) tar en Words i stället för en Context, så att enhetstesterna,
 * som saknar Android-resurser, kan läsa strings.xml själva (TestWords).
 */
interface Words {
    fun get(id: Int, vararg args: Any): String

    /** Språket, för veckodagarnas namn. */
    val locale: Locale

    /** 24-timmarsklocka (alltid utom på engelska med 12 h, Lang.use24). */
    val use24: Boolean get() = true

    /**
     * Klockslaget, "15:20", "3:20 PM" eller på finska "15.20" (punkt och
     * ingen nolla först, som hhmm() i appen); [zone] för widgetarnas plats.
     */
    fun time(t: Long, zone: TimeZone = TimeZone.getDefault()): String =
        SimpleDateFormat(
            when {
                !use24 -> "h:mm a"
                locale.language == "fi" -> "H.mm"
                else -> "HH:mm"
            },
            Locale.ENGLISH,
        ).apply { timeZone = zone }.format(t).replace(' ', '\u00A0')

    /**
     * Timmen i "kl. 15" / "15:00" (clock_hour i strings.xml) eller "3 PM".
     * Klockan ett har en egen text: spanskan säger "la 1:00" men "las 15:00".
     */
    fun hour(h: Int): String =
        if (use24) get(if (h == 1) R.string.clock_hour_one else R.string.clock_hour, h) else "${if (h % 12 == 0) 12 else h % 12}\u00A0${if (h < 12) "AM" else "PM"}"

    /** Timraden i widgetarna: "15" eller "3 PM". */
    fun hourLabel(t: Long, zone: TimeZone = TimeZone.getDefault()): String =
        SimpleDateFormat(if (use24) "HH" else "h a", Locale.ENGLISH).apply { timeZone = zone }.format(t).replace(' ', '\u00A0')
}
