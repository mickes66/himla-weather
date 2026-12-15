package com.himlaweather.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.Typeface
import android.graphics.drawable.Icon
import android.os.Build
import kotlin.math.roundToInt

/**
 * Temperaturen i statusfältet, bredvid klockan (önskemål från Errek på
 * Sweclockers 2026-12-09). En app kan inte skriva text i statusfältet, men
 * en notis har en liten ikon där, och den ikonen kan appen rita själv:
 * temperaturen som vit text på genomskinligt, som Android sedan färgar
 * efter statusfältet. Notisen ligger kvar och låter inte.
 *
 * Av från början; slås på under Notiser ("statusTemp" bland
 * notisinställningarna, RainCheck.defaults). Ritas om när widgetarna gör det
 * (HomeWidgets.updateAll): när appen lämnar nytt väder, när bakgrundskollen
 * går (var 15:e minut, glesare i djupsömnen) och vid soluppgång och
 * solnedgång, och dessutom vid varje hel timme (tick), då timmen och
 * därmed temperaturen byter. Siffran är widgetarnas: timmen som pågår,
 * rättad med stationen (HomeWidgets.now).
 *
 * Egen grupp med egen sammanfattning (GROUP, SUMMARY_ID): Android 16 och
 * senare slår ihop en apps notiser utan grupp så fort de är två (Androids
 * GroupHelper, config_autoGroupAtCount = 2), och statusfältet visar då bara
 * gruppens ikon, loggan. Så försvann graderna när kvällens väder kom kl. 18
 * (Pixel, Android 17, 2026-12-10). En grupp utan sammanfattning räknas som
 * ogrupperad; en grupp med ett enda barn visar Android som en vanlig notis
 * (SystemUI:s ShadeListBuilder), med barnets ikon.
 */
object StatusTemp {
    const val CHANNEL = "statusfalt"
    const val KEY = "statusTemp"
    private const val ID = 40
    private const val SUMMARY_ID = 42
    private const val GROUP = "himla.statusTemp"
    private const val PREFS = "regn"
    internal const val ACTION_OFF = "com.himlaweather.app.STATUS_TEMP_OFF"
    internal const val ACTION_TICK = "com.himlaweather.app.STATUS_TEMP_TICK"

    fun on(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY, false)

    /** Visar, ritar om eller tar bort notisen efter inställningen och vädret. */
    fun update(context: Context, now: Long = System.currentTimeMillis()) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (!on(context)) {
            cancel(manager)
            tick(context, now, off = true)
            return
        }
        tick(context, now)
        val current = HomeWidgets.now(context, now)
        if (current == null) {
            // Prognosen har inte timmen (appen har inte öppnats på länge och
            // ingen egen hämtning har gått): hellre ingen siffra än en gammal.
            cancel(manager)
            forget(context)
            return
        }
        val lang = Lang.context(context)
        val label = label(current.temp)
        // Radarn säger hur det är nu, åt båda hållen som i appen
        // (home_page.dart, Look.withRadar).
        val radar = runCatching { HomeWidgets.radarNow(context, now) }.getOrNull()
        val (iconKey, look) = withRadar(current.hour.icon, current.hour.text, radar) { lang.getString(it) }
        val head = title(current.temp, look)
        val line = text(current.place, current.today?.let { it.hi to it.lo })
        // Samma innehåll och notisen syns redan: inget nytt anrop. Bortsvept
        // (Android 14 tillåter det även för notiser som ligger kvar) kommer
        // den tillbaka vid nästa uppdatering, så länge inställningen är på;
        // knappen Stäng av slår av den på riktigt.
        val key = "$DRAWING|$label|$head|$line|$iconKey|${Lang.code(context)}"
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val showing = runCatching {
            val active = manager.activeNotifications.map { it.id }
            ID in active && SUMMARY_ID in active
        }.getOrDefault(false)
        if (showing && prefs.getString(SHOWN, null) == key) return

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // Standardnivå utan ljud och vibration, inte "låg": tysta notiser
            // (låg nivå) visar ingen ikon i statusfältet sedan Android 12,
            // och ikonen är hela poängen.
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, lang.getString(R.string.channel_status), NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = lang.getString(R.string.channel_status_desc)
                    setSound(null, null)
                    enableVibration(false)
                    setShowBadge(false)
                }
            )
        }
        val open = PendingIntent.getActivity(
            context, 0,
            Intent(context, HimlaActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val off = PendingIntent.getBroadcast(
            context, ID,
            Intent(context, StatusTempReceiver::class.java).setAction(ACTION_OFF),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val density = context.resources.displayMetrics.density
        val small = Icon.createWithBitmap(icon(label, (24 * density).roundToInt().coerceAtLeast(48)))
        // Notisen och gruppens sammanfattning ser likadana ut: syns
        // sammanfattningen någon gång ensam (barnet bortsvept) är det samma
        // siffra och samma knapp.
        fun notice(summary: Boolean): Notification {
            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context).setPriority(Notification.PRIORITY_DEFAULT)
            }
            return builder
                .setSmallIcon(small)
                .setColor(0xFF3B79D6.toInt())
                .setContentTitle(head)
                .setContentText(line)
                .apply { HomeWidgets.icon(context, iconKey)?.let { setLargeIcon(it) } }
                .setContentIntent(open)
                .addAction(Notification.Action.Builder(null as Icon?, lang.getString(R.string.status_off), off).build())
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setShowWhen(false)
                .setCategory(Notification.CATEGORY_STATUS)
                // Bara telefonen: en klocka ska inte få en ny notis varje timme.
                .setLocalOnly(true)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setGroup(GROUP)
                .setGroupSummary(summary)
                .apply {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        setGroupAlertBehavior(Notification.GROUP_ALERT_CHILDREN)
                    }
                }
                .build()
        }
        // Barnet först: sammanfattningen utan barn räknas annars som ogrupperad.
        manager.notify(ID, notice(summary = false))
        manager.notify(SUMMARY_ID, notice(summary = true))
        prefs.edit().putString(SHOWN, key).apply()
    }

    /** Inställningen av (knappen i notisen) och notisen bort. */
    fun turnOff(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY, false).apply()
        update(context)
    }

    private const val SHOWN = "statusTemp_visad"

    /**
     * Ritsättets version: ändras ikonens ritning ritas notisen om efter
     * uppdateringen, fast innehållet är detsamma (notisen ligger kvar över
     * en uppdatering av appen).
     */
    private const val DRAWING = 4

    private fun cancel(manager: NotificationManager) {
        manager.cancel(ID)
        manager.cancel(SUMMARY_ID)
    }

    private fun forget(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().remove(SHOWN).apply()
    }

    /**
     * Ett larm strax efter nästa hela timme, då temperaturen byter timme.
     * RTC, inte RTC_WAKEUP: telefonen väcks inte, och sover den går larmet
     * när skärmen tänds, alltså innan någon hinner se statusfältet.
     */
    private fun tick(context: Context, now: Long, off: Boolean = false) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val intent = PendingIntent.getBroadcast(
            context, ID + 1,
            Intent(context, StatusTempReceiver::class.java).setAction(ACTION_TICK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        if (off) return alarms.cancel(intent)
        // Fönstret är minst 10 min (Androids gräns); börjar en halv minut
        // efter timmen, så att den nya timmen säkert har börjat.
        runCatching { alarms.setWindow(AlarmManager.RTC, nextHour(now) + 30_000L, 10 * 60_000L, intent) }
    }

    /** Nästa hela timme efter [now] (telefonens tid; hela timmar är hela i alla zoner vi har). */
    internal fun nextHour(now: Long): Long {
        val cal = java.util.Calendar.getInstance().apply {
            timeInMillis = now
            set(java.util.Calendar.MINUTE, 0)
            set(java.util.Calendar.SECOND, 0)
            set(java.util.Calendar.MILLISECOND, 0)
            add(java.util.Calendar.HOUR_OF_DAY, 1)
        }
        return cal.timeInMillis
    }

    // ----------------------------------------------------------- rena delar

    /**
     * Texten i ikonen: "8°", "−3°". Med minus och två siffror ("−13") får
     * gradtecknet inte plats i den fyrkantiga ikonen utan att siffrorna blir
     * för små, så då står det utan.
     */
    internal fun label(c: Double): String {
        val r = HomeWidgets.whole(c)
        val digits = if (r < 0) "−${-r}" else "$r"
        return if (digits.length >= 3) digits else "$digits°"
    }

    /**
     * Vad som faller i widgetikonen [icon] (appens iconKey i
     * home_widgets.dart: molnighet, Fall, natt, åska, dimma, en siffra var;
     * Fall är none, drizzle, rain, sleet, snow), eller null om inget faller.
     */
    internal fun fallOf(icon: String): RainCheck.Precip? = when (icon.getOrNull(1)) {
        '1', '2' -> RainCheck.Precip.RAIN
        '3' -> RainCheck.Precip.SLEET
        '4' -> RainCheck.Precip.SNOW
        else -> null
    }

    /** Ikonen [icon] med [fall] i stället, minst mest mulet och utan dimma (dimma bara när inget faller). */
    internal fun withFall(icon: String, fall: RainCheck.Precip): String {
        if (icon.length != 5) return icon
        val cover = maxOf(icon[0].digitToIntOrNull() ?: 2, 2)
        val digit = when (fall) {
            RainCheck.Precip.RAIN -> 2
            RainCheck.Precip.SLEET -> 3
            RainCheck.Precip.SNOW -> 4
        }
        return "$cover$digit${icon[2]}${icon[3]}0"
    }

    /** Ikonen [icon] utan nederbörd: radarn är torr. Molnen, natten och åskan står kvar. */
    internal fun withoutFall(icon: String): String =
        if (icon.length != 5) icon else "${icon[0]}0${icon[2]}${icon[3]}${icon[4]}"

    /**
     * Ikonen och texten för timmen ([icon], [text]) med radarn just nu
     * ([radar]: sort och takt, takt 0 när den är torr; null utan färsk
     * radar). Ser radarn något falla som timmen inte har (eller annat: snö
     * där modellerna sa regn) gäller radarn; är den torr medan timmen har
     * nederbörd blir det molnen utan nederbörd, "Mulet" och inte "Duggregn"
     * efter att snön slutat (2026-12-15).
     */
    internal fun withRadar(
        icon: String,
        text: String,
        radar: Pair<RainCheck.Precip, Double>?,
        word: (Int) -> String,
    ): Pair<String, String> {
        val (kind, rate) = radar ?: return icon to text
        val hourFall = fallOf(icon)
        if (rate < 0.1) {
            if (hourFall == null) return icon to text
            val dry = withoutFall(icon)
            val res = HomeWidgets.lookTextRes(dry) ?: return icon to text
            return dry to word(res)
        }
        if (hourFall == kind) return icon to text
        return withFall(icon, kind) to word(kind.word(rate))
    }

    /** Rubriken: "−3°, Mest moln". */
    internal fun title(c: Double, look: String): String =
        if (look.isEmpty()) HomeWidgets.deg(c) else "${HomeWidgets.deg(c)}, $look"

    /** Raden under: "Eskilstuna · 0° / −3°" (dagens högsta och lägsta, som widgetarna). */
    internal fun text(place: String, hiLo: Pair<Double, Double>?): String =
        if (hiLo == null) place else "$place · ${HomeWidgets.deg(hiLo.first)} / ${HomeWidgets.deg(hiLo.second)}"

    /**
     * Ikonen: [label] vit på genomskinligt, [size] px i fyrkant. Siffrorna
     * ungefär lika höga som klockans (80 % av ikonen, som Pixeln ritar
     * den); bara bredare texter krymps så att de får plats. Mätt på
     * tecknens egna konturer, inte teckenrutorna med sin luft runt om, och
     * gradtecknet mindre och upphöjt: med hela teckenrutor och ett gradtecken
     * i full storlek blev siffrorna bara 60 % av klockans (Pixel 2026-12-10).
     */
    private fun icon(label: String, size: Int): Bitmap {
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        // Bindestreck i stället för minustecknet: lika tydligt i den lilla
        // ikonen men smalare, så att siffrorna kan bli större.
        val number = label.removeSuffix("°").replace('−', '-')
        val degree = label.endsWith("°")
        val big = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            typeface = Typeface.create("sans-serif-condensed", Typeface.BOLD)
        }
        val small = Paint(big)
        val digits = Rect()
        val nb = Rect()
        val db = Rect()
        fun measure(ts: Float): Float {
            big.textSize = ts
            small.textSize = ts * 0.6f
            big.getTextBounds("0", 0, 1, digits)
            big.getTextBounds(number, 0, number.length, nb)
            small.getTextBounds("°", 0, 1, db)
            return nb.width() + if (degree) ts * 0.05f + db.width() else 0f
        }
        // Textstorleken för siffror 80 % av ikonens höjd, som klockans.
        measure(100f)
        var ts = 100f * size * 0.8f / digits.height()
        var total = measure(ts)
        if (total > size * 0.98f) {
            ts *= size * 0.98f / total
            total = measure(ts)
        }
        val h = digits.height()
        val x = (size - total) / 2f - nb.left
        val y = (size + h) / 2f
        val canvas = Canvas(bmp)
        canvas.drawText(number, x, y, big)
        if (degree) {
            // Gradtecknets överkant i jämnhöjd med siffrornas.
            canvas.drawText("°", x + nb.right + ts * 0.05f - db.left, y - h - db.top, small)
        }
        return bmp
    }
}

/** Knappen Stäng av i notisen och larmet vid varje hel timme (StatusTemp). */
class StatusTempReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        when (intent.action) {
            StatusTemp.ACTION_OFF -> StatusTemp.turnOff(app)
            StatusTemp.ACTION_TICK -> StatusTemp.update(app)
        }
    }
}
