package com.himlaweather.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Hemskärmens widgetar: fem färdiga i telefonens widgetlista (liten,
 * smal rad, mellan, mellan med dygn, stor), alla går att dra större och
 * mindre och visar då mer eller mindre (Android 12+ väljer layout efter
 * storleken).
 *
 * Vädret kommer från appen (lib/ui/home_widgets.dart): varje gång den
 * hämtat lämnar den 48 timmar, sex dygn och varningarna i widget.json,
 * och väderikonerna som bilder. Har appen inte lämnat något på en timme
 * hämtar widgetarna själva en enklare prognos (refresh). Widgetarna ritas
 * om när appen lämnar nytt,
 * vid varje bakgrundskoll (RainCheck, var 10:e–15:e minut: radarn och
 * varningarna) och var 30:e minut av telefonen; timmarna flyttas fram med
 * klockan. Utseendet väljs för sig på sidan Widgetar: ljust på dagen och
 * mörkt på natten, eller alltid ljust eller mörkt.
 */
object HomeWidgets {
    /**
     * Platsens tidszon (widget.json "zone"): timmar och dagar visas i
     * platsens tid, London i London-tid. Utan zon telefonens.
     */
    private var zone: TimeZone = TimeZone.getDefault()

    private fun zoneOf(id: String?): TimeZone =
        id?.takeIf { it.isNotEmpty() }?.let { TimeZone.getTimeZone(it) }?.takeIf { it.id == id }
            ?: TimeZone.getDefault()

    private fun calendar(t: Long) = Calendar.getInstance(zone).apply { timeInMillis = t }

    private fun format(pattern: String, locale: Locale = Locale.ROOT) =
        SimpleDateFormat(pattern, locale).apply { timeZone = zone }

    private const val DATA = "widget.json"
    private const val ICONS = "widget-ikoner"
    private const val PREFS = "widget"

    val kinds = mapOf(
        "small" to WidgetSmall::class.java,
        "strip" to WidgetStrip::class.java,
        "medium" to WidgetMedium::class.java,
        "large" to WidgetLarge::class.java,
        "days" to WidgetDays::class.java,
    )

    // ------------------------------------------------------------ data

    class Hour(
        val time: Long,
        val temp: Double,
        val icon: String,
        val text: String,
        val mm: Double,
        val chance: Double,
        val wind: Double,
        val gust: Double,
        val dir: Double,
        val snow: Double,
    ) {
        /** Som wet() i appens sammanfattning (likelyRain i blend.dart). */
        val wet get() = mm >= 0.1 && chance >= 0.2
    }

    class Day(
        val date: Long,
        val icon: String,
        /** "Halvklart", "Regn" (Look.text i appen). */
        val text: String,
        val lo: Double,
        val hi: Double,
        val mm: Double,
        val rise: Long?,
        val set: Long?,
        val polar: Boolean,
    )

    class Warn(val level: Int, val start: Long, val end: Long?)

    class Data(
        val place: String,
        val lat: Double,
        val lon: Double,
        /** "ms", "kmh" eller "mph" (Wind). */
        val windUnit: String,
        val correction: Double?,
        val correctionHour: Long,
        val hours: List<Hour>,
        val days: List<Day>,
        val warnings: List<Warn>,
        /**
         * Platsen flyttad i bakgrunden (Följ med, Follow.kt): appens
         * varningar gäller inte här, bakgrundskollens gör.
         */
        val followed: Boolean = false,
    )

    fun parse(raw: String): Data {
        val o = JSONObject(raw)
        zone = zoneOf(o.optString("zone"))
        fun JSONObject.long(key: String) = if (isNull(key) || !has(key)) null else getLong(key)
        fun <T> JSONArray.map(f: (JSONObject) -> T) = (0 until length()).map { f(getJSONObject(it)) }
        return Data(
            place = o.getString("place"),
            followed = o.optBoolean("followed"),
            lat = o.getDouble("lat"),
            lon = o.getDouble("lon"),
            windUnit = o.optString("wind", "ms"),
            correction = if (o.has("correction")) o.getDouble("correction") else null,
            correctionHour = o.optLong("correctionHour"),
            hours = o.getJSONArray("hours").map {
                Hour(
                    it.getLong("t"), it.getDouble("temp"), it.getString("icon"), it.getString("text"),
                    it.getDouble("mm"), it.getDouble("chance"), it.getDouble("wind"),
                    it.getDouble("gust"), it.getDouble("dir"), it.optDouble("snow", 0.0),
                )
            },
            days = o.getJSONArray("days").map {
                Day(
                    it.getLong("date"), it.getString("icon"), it.optString("text"),
                    it.getDouble("lo"), it.getDouble("hi"),
                    it.getDouble("mm"), it.long("rise"), it.long("set"), it.optBoolean("polar"),
                )
            },
            warnings = o.getJSONArray("warnings").map {
                Warn(it.getInt("level"), it.getLong("start"), it.long("end"))
            },
        )
    }

    /** Väderikonen [key] som appen ritat (saveIcons), till Dagens väder; null om den saknas. */
    fun icon(context: Context, key: String): Bitmap? =
        File(File(context.filesDir, ICONS), "$key.png").takeIf { it.exists() }
            ?.let { BitmapFactory.decodeFile(it.path) }

    fun iconsVersion(context: Context): String? =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("ikoner", null)

    fun saveIcons(context: Context, version: String?, icons: Map<*, *>) {
        val dir = File(context.filesDir, ICONS).apply { mkdirs() }
        for ((key, png) in icons) {
            if (key is String && png is ByteArray) File(dir, "$key.png").writeBytes(png)
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString("ikoner", version).apply()
    }

    /**
     * Widgetarnas utseende (sidan Widgetar i appen, valt för sig): "sky"
     * (ljust på dagen, mörkt på natten), "light" eller "dark".
     */
    fun theme(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("tema", "sky")
            ?.takeIf { it == "light" || it == "dark" } ?: "sky"

    fun setTheme(context: Context, theme: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString("tema", theme).apply()
        updateAll(context)
    }

    /** Bakgrunden: "solid" (tät), "glass" (som standard), "clear" (genomskinlig) eller "none" (ingen). */
    fun opacity(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("opacitet", "glass") ?: "glass"

    fun setOpacity(context: Context, opacity: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString("opacitet", opacity).apply()
        updateAll(context)
    }

    /** Appens nya väder: sparas och alla widgetar ritas om. */
    fun save(context: Context, json: String) {
        write(context, json)
        updateAll(context)
    }

    /**
     * widget.json hel eller inte alls: först en egen temporär fil, sedan
     * ett namnbyte (atomiskt), så att en läsare alltid ser den gamla eller
     * den nya filen. Med writeText töms filen först; Sony-testaren
     * 2026-11-24 (6 % batteri, batterisparläge) fick en tom widget,
     * "Öppna appen", tills appen öppnades och skrev filen igen. Platsen
     * sparas också för sig (savedPlace), så att widgetarna kan hämta en
     * egen prognos även om filen skulle saknas.
     */
    private fun write(context: Context, json: String) {
        writeWhole(File(context.filesDir, DATA), json)
        runCatching {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putString("plats", placeOf(json).toString()).apply()
        }
    }

    /** [text] i [file] via en egen temporär fil bredvid och ett namnbyte. */
    internal fun writeWhole(file: File, text: String) {
        val tmp = File.createTempFile(file.name, ".tmp", file.parentFile)
        try {
            FileOutputStream(tmp).use { out ->
                out.write(text.toByteArray())
                out.fd.sync()
            }
            if (!tmp.renameTo(file)) file.writeText(text)
        } finally {
            tmp.delete()
        }
    }

    /**
     * Platsen ur widget.json, utan prognos och varningar (de kan vara för
     * en annan tid): det refresh behöver för att hämta en egen prognos.
     */
    internal fun placeOf(json: String): JSONObject {
        val o = JSONObject(json)
        val place = JSONObject().put("warnings", JSONArray())
        for (key in listOf("place", "placeKnown", "lat", "lon", "wind", "followed")) place.put(key, o.opt(key))
        return place
    }

    private fun savedPlace(context: Context): JSONObject? = runCatching {
        JSONObject(context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("plats", null)!!)
            .takeIf { it.has("lat") && it.has("lon") }
    }.getOrNull()

    private fun load(context: Context): Data? = runCatching {
        parse(File(context.filesDir, DATA).readText())
    }.getOrNull()

    /**
     * Torrt de närmaste [hours] timmarna enligt prognosen appen (eller
     * widgetarnas egen hämtning) sparat: ingen timme med minst 0,1 mm och
     * minst 6 % chans (appens regnrisk när en femtedel av modellerna ger
     * regn). Saknas prognosen för timmarna: inte torrt.
     */
    fun dryAhead(context: Context, now: Long, hours: Int = 3): Boolean {
        val ahead = load(context)?.hours
            ?.filter { it.time + 3_600_000L > now && it.time < now + hours * 3_600_000L }
            .orEmpty()
        if (ahead.size < hours) return false
        return ahead.none { it.mm >= 0.1 && it.chance >= 0.06 }
    }

    /** Vädret just nu ur widgetarnas data: platsen, timmen som pågår och dagens dygn. */
    class Now(val place: String, val hour: Hour, val temp: Double, val today: Day?)

    /**
     * Timmen som pågår och dess temperatur, rättad med stationen den timme
     * rättningen gäller (som widgetarna). null om prognosen inte har timmen:
     * hellre ingen siffra än en gammal. Till temperaturen i statusfältet
     * (StatusTemp.kt).
     */
    fun now(context: Context, now: Long = System.currentTimeMillis()): Now? =
        load(context)?.let { nowOf(it, now) }

    internal fun nowOf(data: Data, now: Long): Now? {
        val h = data.hours.firstOrNull { it.time <= now && it.time + 3_600_000L > now } ?: return null
        val today = startOfDay(now)
        return Now(data.place, h, tempOf(data, h), data.days.firstOrNull { it.date == today })
    }

    /** Timmens temperatur, med stationens rättning om den gäller timmen. */
    private fun tempOf(data: Data, h: Hour) =
        h.temp + (if (h.time == data.correctionHour) data.correction ?: 0.0 else 0.0)

    /** Finns någon widget på hemskärmen? */
    fun any(context: Context): Boolean {
        val manager = AppWidgetManager.getInstance(context)
        return kinds.values.any { manager.getAppWidgetIds(ComponentName(context, it)).isNotEmpty() }
    }

    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        for (cls in kinds.values) {
            val ids = manager.getAppWidgetIds(ComponentName(context, cls))
            if (ids.isNotEmpty()) render(context, manager, ids, days = cls == WidgetDays::class.java)
        }
        scheduleSunTurn(context)
        // Temperaturen i statusfältet följer samma data och samma tillfällen.
        runCatching { StatusTemp.update(context) }
    }

    /**
     * Temat "Följ dygnet" byter ljust/mörkt vid soluppgång och solnedgång,
     * men widgetarna ritas bara om när bakgrundskollen går (ungefär en gång
     * i timmen när det är torrt) eller appen öppnas: bytet kom upp till en
     * timme sent. Ett larm vid nästa sol-tid ritar om dem. Det väcker inte
     * telefonen (RTC): sover den går larmet när skärmen tänds.
     */
    fun scheduleSunTurn(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val intent = PendingIntent.getBroadcast(
            context, 0, Intent(context, SunReceiver::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        if (theme(context) != "sky" || !any(context)) return alarms.cancel(intent)
        val at = nextSunTurn(load(context)?.days.orEmpty(), System.currentTimeMillis())
        // En minut efter, så att night() säkert har bytt; fönstret blir
        // minst 10 min (Androids gräns).
        runCatching { alarms.setWindow(AlarmManager.RTC, at + 60_000L, 10 * 60_000L, intent) }
    }

    /** Nästa soluppgång eller solnedgång efter [now]; utan soltider 07 eller 18 (som dayNight). */
    fun nextSunTurn(days: List<Day>, now: Long): Long {
        val sun = days.flatMap { listOfNotNull(it.rise, it.set) }.filter { it > now }.minOrNull()
        if (sun != null && sun - now < 36 * 3_600_000L) return sun
        val c = calendar(now)
        val h = c.get(Calendar.HOUR_OF_DAY)
        c.set(Calendar.MINUTE, 0)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        when {
            h < 7 -> c.set(Calendar.HOUR_OF_DAY, 7)
            h < 18 -> c.set(Calendar.HOUR_OF_DAY, 18)
            else -> { c.add(Calendar.DAY_OF_MONTH, 1); c.set(Calendar.HOUR_OF_DAY, 7) }
        }
        return c.timeInMillis
    }

    /** Ber hemskärmen lägga ut en widget av slaget [kind]. */
    fun pin(context: Context, kind: String): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val manager = AppWidgetManager.getInstance(context)
        val cls = kinds[kind] ?: return false
        if (!manager.isRequestPinAppWidgetSupported) return false
        return manager.requestPinAppWidget(ComponentName(context, cls), null, null)
    }

    // ----------------------------------------------------------- ritning

    private class Theme(val dark: Boolean, opacity: String) {
        val ink = if (dark) 0xFFF2EEE8.toInt() else 0xFF22304A.toInt()
        val soft = if (dark) 0xADF2EEE8.toInt() else 0xAD22304A.toInt()
        val rain = if (dark) 0xFF7DB3FF.toInt() else 0xFF3B79D6.toInt()
        val line = if (dark) 0x24F2EEE8 else 0x2422304A
        val track = if (dark) 0x1FF2EEE8 else 0x3322304A
        val background = when (opacity) {
            "solid" -> if (dark) R.drawable.widget_bg_dark_solid else R.drawable.widget_bg_light_solid
            "clear" -> if (dark) R.drawable.widget_bg_dark_clear else R.drawable.widget_bg_light_clear
            "none" -> R.drawable.widget_bg_none
            else -> if (dark) R.drawable.widget_bg_dark_glass else R.drawable.widget_bg_light_glass
        }

        /** Staplarnas färger; i ljust mättade och lite mörkare, så att de syns mot det ljusa. */
        fun temp(c: Int): Int {
            if (dark) return c
            val hsv = FloatArray(3)
            android.graphics.Color.colorToHSV(c, hsv)
            hsv[1] = (hsv[1] * 1.9f).coerceAtMost(1f)
            hsv[2] *= 0.88f
            return android.graphics.Color.HSVToColor(hsv)
        }
    }

    /** Varningarnas färger, som warningEdge() i appen. */
    private fun warnColor(level: Int) = when (level) {
        3 -> 0xFFE0382E.toInt()
        2 -> 0xFFF08A24.toInt()
        else -> 0xFFF2C21B.toInt()
    }

    private fun warnName(context: Context, level: Int) = Lang.get(
        context,
        when (level) {
            3 -> R.string.warning_red
            2 -> R.string.warning_orange
            else -> R.string.warning_yellow
        },
    )

    /** Allt som behövs för att rita, räknat en gång per omritning. */
    private class Frame(
        val data: Data?,
        val now: Long,
        val theme: Theme,
        val hours: List<Hour>,
        val days: List<Day>,
        val rain: Pair<String, Boolean>?,
        val warning: Int,
        val icons: (String) -> Bitmap?,
        val open: PendingIntent,
    )

    /** [days]: Mellan med dygn, som visar två dygn redan på 4×2. */
    fun render(context: Context, manager: AppWidgetManager, ids: IntArray, days: Boolean = false) {
        val frame = frame(context)
        for (id in ids) {
            // Bredden i dp (stående), för dygnsraderna i den stora.
            val options = manager.getAppWidgetOptions(id)
            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            val views = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // Telefonen väljer den största som får plats (bredd × höjd i dp).
                RemoteViews(
                    (listOfNotNull(
                        SizeF(40f, 40f) to build(context, frame, R.layout.widget_tiny),
                        SizeF(110f, 80f) to build(context, frame, R.layout.widget_mini),
                        SizeF(110f, 150f) to build(context, frame, R.layout.widget_small, hourCount = 0, width = width),
                    ) + smallSteps(context, frame, width) + listOfNotNull(
                        SizeF(220f, 40f) to build(context, frame, R.layout.widget_strip),
                        // Mellan med dygn på 4×2: tätare och utan vindraden, och
                        // bara det som får plats helt (withDays).
                        if (days) {
                            SizeF(220f, 150f) to withDays(context, frame, width, 150)
                        } else {
                            SizeF(220f, 150f) to medium(context, frame, width, 150)
                        },
                    ) + (if (days) daysSteps(context, frame, width) else mediumSteps(context, frame, width)) +
                        largeSteps(context, frame, width)).toMap()
                )
            } else {
                // Liten utan timmar (den får plats först i den höga varianten ovan).
                val layout = layoutFor(manager.getAppWidgetOptions(id))
                build(context, frame, layout, hourCount = if (layout == R.layout.widget_small) 0 else 5, width = width)
            }
            manager.updateAppWidget(id, views)
        }
    }

    /** Före Android 12: layouten efter den minsta storleken widgeten får. */
    private fun layoutFor(options: Bundle): Int {
        val w = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
        val h = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        return when {
            w >= 220 && h >= 270 -> R.layout.widget_large
            w >= 220 && h >= 150 -> R.layout.widget_medium
            w >= 220 -> R.layout.widget_strip
            h >= 150 -> R.layout.widget_small
            w >= 110 && h >= 80 -> R.layout.widget_mini
            else -> R.layout.widget_tiny
        }
    }

    private fun frame(context: Context): Frame {
        val data = load(context)
        val now = System.currentTimeMillis()
        val hours = data?.hours?.filter { it.time + 3_600_000L > now }.orEmpty()
        val today = startOfDay(now)
        val days = data?.days.orEmpty()
        val opacity = opacity(context)
        val theme = Theme(
            when (theme(context)) {
                "light" -> false
                "dark" -> true
                // Utan bakgrund syns bakgrundsbilden bakom texten, och den
                // byter inte färg vid solnedgången: ljus text, som
                // hemskärmens egna. Mörk text med temat Ljust.
                else -> opacity == "none" ||
                    (days.firstOrNull { it.date == today }?.let { night(it, now) } ?: dayNight(now))
            },
            opacity,
        )
        val dir = File(context.filesDir, ICONS)
        val cache = HashMap<String, Bitmap?>()
        val open = PendingIntent.getActivity(
            context, 0,
            Intent(context, HimlaActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return Frame(
            data, now, theme, hours,
            days.filter { it.date > today },
            data?.let { rainLine(context, it, hours, now) },
            data?.let { warningLevel(context, it, now) } ?: 0,
            { key -> cache.getOrPut(key) { BitmapFactory.decodeFile(File(dir, "$key.png").path) } },
            open,
        )
    }

    private fun night(d: Day, now: Long): Boolean {
        if (d.polar) return true
        val rise = d.rise ?: return false // midnattssol
        val set = d.set ?: return false
        return now < rise || now >= set
    }

    /** Utan dygnets soltider: mörkt 18–07. */
    private fun dayNight(now: Long): Boolean {
        val h = calendar(now).get(Calendar.HOUR_OF_DAY)
        return h >= 18 || h < 7
    }

    private fun startOfDay(t: Long) = calendar(t).apply {
        set(Calendar.HOUR_OF_DAY, 0)
        set(Calendar.MINUTE, 0)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
    }.timeInMillis

    private fun build(
        context: Context,
        f: Frame,
        layout: Int,
        dayCount: Int = 3,
        hourCount: Int = 5,
        width: Int = 0,
        compact: Boolean = false,
        tighter: Boolean = false,
    ): RemoteViews {
        val v = RemoteViews(context.packageName, layout)
        val t = f.theme
        val root = android.R.id.background
        v.setInt(root, "setBackgroundResource", t.background)
        v.setOnClickPendingIntent(root, f.open)
        // Hemskärmen återanvänder vyn när en ny variant har samma layout
        // (annan storlek, ny data): bara det som sätts här ändras, resten
        // ligger kvar från förra varianten. Allt som kan visas eller gömmas
        // sätts därför uttryckligen åt båda hållen. Sonys hemskärm 2026-11-09:
        // timraden och vinden gömda i en maxad Mellan med dygn, efter att den
        // låga varianten ritats först.
        val hasWind = layout == R.layout.widget_medium || layout == R.layout.widget_large
        val hasHours = hasWind || layout == R.layout.widget_small
        val data = f.data
        val h0 = f.hours.firstOrNull()
        if (data == null || h0 == null) {
            v.setTextViewText(R.id.temp, "–°")
            v.setTextColor(R.id.temp, t.ink)
            text(v, R.id.place, Lang.get(context, R.string.widget_open_app), t.ink)
            // Ingenting kvar från förra varianten (vyn återanvänds): Sonys
            // tomma widget visade en gammal måne och "-1° / -6°".
            v.setImageViewResource(R.id.icon, 0)
            text(v, R.id.hilo, "", t.soft)
            text(v, R.id.desc, "", t.soft)
            text(v, R.id.wind, "", t.soft)
            v.setContentDescription(root, Lang.get(context, R.string.widget_open_app))
            text(v, R.id.rain, "", t.rain)
            v.setViewVisibility(R.id.drop, View.GONE)
            if (hasHours) {
                show(v, R.id.line1, false)
                show(v, R.id.hours, false)
            }
            if (layout == R.layout.widget_large) {
                show(v, R.id.line2, false)
                show(v, R.id.days, false)
            }
            return v
        }
        val tiny = layout == R.layout.widget_tiny
        val temp = tempOf(data, h0)
        v.setTextViewText(R.id.temp, deg(temp))
        v.setTextColor(R.id.temp, t.ink)
        if (layout == R.layout.widget_small && width > 0 && Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            // Liten före Android 8 (utan autoSize i widget_small.xml):
            // temperaturen krymper när den inte får plats bredvid ikonen
            // (OnePlus 119 dp: "4" utan gradtecken), efter hemskärmens bredd.
            // Storleken sätts alltid, annars ligger en mindre kvar från
            // förra varianten.
            // Tätast: kanterna 20 dp och ikonen 48 dp (smallSteps).
            val tightSmall = tighter && compact && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
            val room = width - (if (tightSmall) 20 else 28) - (if (tightSmall) 48 else 54) - 4
            val need = textWidth(context, listOf(deg(temp)), 40f, 400)
            val sp = if (need > room) max(24f, 40f * room / need) else 40f
            v.setTextViewTextSize(R.id.temp, TypedValue.COMPLEX_UNIT_SP, sp)
        }
        f.icons(h0.icon)?.let { v.setImageViewBitmap(R.id.icon, it) }
        v.setContentDescription(root, "${data.place}: ${h0.text}, ${deg(temp)}")
        if (tiny) return v
        val mini = layout == R.layout.widget_mini

        text(v, R.id.place, data.place, t.ink)
        val today = data.days.firstOrNull { it.date == startOfDay(f.now) }
        val hilo = today?.let { "${deg(it.hi)} / ${deg(it.lo)}" } ?: ""
        text(v, R.id.hilo, hilo, t.soft)
        val windText = wind(h0, data.windUnit)
        // Mellan och Stor: kolumnen bredvid ikonen (58 dp) och temperaturen
        // (marginaler 16 dp), innanför kanterna (28 dp).
        val column = if (width > 0) width - 28 - 58 - 16 - textWidth(context, listOf(deg(temp)), 42f, 400) else 0
        val both = "${h0.text} · $hilo"
        val desc = when {
            // Den smala raden: högsta/lägsta och vinden på samma rad.
            layout == R.layout.widget_strip -> listOf(hilo, windText).filter { it.isNotEmpty() }.joinToString("  ·  ")
            hilo.isEmpty() -> h0.text
            // Får inte båda plats ("Heikkoja kuuroja", större text, −12°)
            // visas bara högsta/lägsta: ikonen visar redan vädret, och "…"
            // skulle kapa temperaturerna.
            column > 0 && textWidth(context, listOf(both), 13f, 600) + 2 > column -> hilo
            else -> both
        }
        text(v, R.id.desc, desc, t.soft)
        text(v, R.id.wind, windText, t.soft)
        val tight = compact && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
        val tightest = tighter && tight && hasHours
        if (hasHours && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Tätast (Sonys 4×2 i rutnätet 5×8, 150–168 dp, och Mellan med
            // dygn på en låg 4×2): smalare kanter och mindre ikon. Sätts
            // alltid, även i Stor, annars ligger de kvar.
            val pad = (TypedValue.applyDimension(
                TypedValue.COMPLEX_UNIT_DIP, if (tightest) 10f else 14f, context.resources.displayMetrics,
            )).toInt()
            v.setViewPadding(root, pad, pad, pad, pad)
            val icon = if (tightest) 48f else if (layout == R.layout.widget_small) 54f else 58f
            v.setViewLayoutWidth(R.id.icon, icon, TypedValue.COMPLEX_UNIT_DIP)
            v.setViewLayoutHeight(R.id.icon, icon, TypedValue.COMPLEX_UNIT_DIP)
            // Litens temperatur är lika hög som ikonen och krymper själv.
            if (layout == R.layout.widget_small) v.setViewLayoutHeight(R.id.temp, icon, TypedValue.COMPLEX_UNIT_DIP)
        }
        if (hasWind) show(v, R.id.wind, !tight)
        if (hasHours && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Tät: 4 dp kring linjerna, annars layoutens 8 dp.
            val margin = if (tight) 4f else 8f
            val lines = if (layout == R.layout.widget_large) intArrayOf(R.id.line1, R.id.line2) else intArrayOf(R.id.line1)
            for (line in lines) {
                v.setViewLayoutMargin(line, RemoteViews.MARGIN_TOP, margin, TypedValue.COMPLEX_UNIT_DIP)
                v.setViewLayoutMargin(line, RemoteViews.MARGIN_BOTTOM, margin, TypedValue.COMPLEX_UNIT_DIP)
            }
        }

        val (rainText, wet) = f.rain ?: ("" to false)
        text(v, R.id.rain, rainText, if (wet) t.rain else t.soft)
        v.setViewVisibility(R.id.drop, if (wet) View.VISIBLE else View.GONE)
        v.setInt(R.id.drop, "setColorFilter", t.rain)

        if (mini) return v

        if (f.warning > 0) {
            v.setViewVisibility(R.id.dot, View.VISIBLE)
            v.setInt(R.id.dot, "setColorFilter", warnColor(f.warning))
            v.setViewVisibility(R.id.warnrow, View.VISIBLE)
            text(v, R.id.warn, warnName(context, f.warning), warnColor(f.warning))
        } else {
            v.setViewVisibility(R.id.dot, View.GONE)
            v.setViewVisibility(R.id.warnrow, View.GONE)
        }

        // Timraden efter hourCount: låg Mellan (Sonys 4×2 i rutnätet 5×8),
        // låg Mellan med dygn och vanlig Liten utan timmar.
        val hourRow = hasHours && hourCount > 0
        if (hasHours) {
            show(v, R.id.line1, hourRow)
            show(v, R.id.hours, hourRow)
        }
        if (hourRow) {
            v.setInt(R.id.line1, "setBackgroundColor", t.line)
            v.removeAllViews(R.id.hours)
            val shownHours = f.hours.take(hourCount)
            // mm-raden bara när någon timme har regn: en tom rad tog en
            // textrad, och på Sonys lägre 4×2 klipptes temperaturerna.
            val mmRow = shownHours.any { it.wet }
            for ((i, h) in shownHours.withIndex()) {
                val hv = RemoteViews(context.packageName, R.layout.widget_hour)
                if (!mmRow) hv.setViewVisibility(R.id.mm, View.GONE)
                if (tightest) hv.setViewLayoutHeight(R.id.icon, 24f, TypedValue.COMPLEX_UNIT_DIP)
                text(hv, R.id.time, if (i == 0) Lang.get(context, R.string.now) else Lang.words(context).hourLabel(h.time, zone), t.soft)
                f.icons(h.icon)?.let { hv.setImageViewBitmap(R.id.icon, it) }
                text(hv, R.id.temp, deg(if (i == 0) temp else h.temp), t.ink)
                text(hv, R.id.mm, if (h.wet) mm(context, h.mm) else "", t.rain)
                v.addView(R.id.hours, hv)
            }
        }
        if (layout == R.layout.widget_large) {
            show(v, R.id.line2, true)
            show(v, R.id.days, true)
            v.setInt(R.id.line2, "setBackgroundColor", t.line)
            v.removeAllViews(R.id.days)
            val shown = f.days.take(dayCount)
            val lo = shown.minOfOrNull { it.lo } ?: 0.0
            val hi = shown.maxOfOrNull { it.hi } ?: 0.0
            // Raden efter bredden (minus kanterna, 14 dp): namn, ikon, lägst
            // och högst tar alltid sin plats, mm-siffran sin om någon dag
            // har den. Stapeln får resten, högst 60 dp, och texten
            // ("Halvklart") det som blir över.
            val room = (if (width > 0) width else 300) - 28
            val names = shown.mapIndexed { i, d ->
                if (i == 0) Lang.get(context, R.string.tomorrow) else weekday(context, d.date)
            }
            // Namnkolumnen är 72 dp, bredare när ett namn inte får plats
            // ("Keskiviikko", "Wednesday", större text i telefonens
            // inställningar). Bredden går bara att ändra från Android 12.
            val s = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
            var nameWidth = if (s) max(72, textWidth(context, names, 14f, 700) + 2) else 72
            val wet = shown.any { it.mm >= 0.1 }
            val mmTexts = shown.filter { it.mm >= 0.1 }.map { mm(context, it.mm) }
            // Lägst och högst 34 dp, mm-kolumnen 54 dp (+ 8 dp marginaler)
            // bara om någon dag är blöt.
            var loWidth = 34
            var hiWidth = 34
            var mmWidth = 54
            fun free() = room - (nameWidth + 28 + loWidth + hiWidth + 12 + 8) - if (wet) mmWidth + 8 else 0
            // Smal widget (4 av 5 rutor på en OnePlus, 250 dp): får inte
            // stapeln plats krymper kolumnerna till sitt innehåll, i stället
            // för att "2°4°" trycktes ihop och raden gick utanför.
            if (s && free() < 36) {
                nameWidth = textWidth(context, names, 14f, 700) + 6
                loWidth = textWidth(context, shown.map { deg(it.lo) }, 14f, 700) + 4
                hiWidth = textWidth(context, shown.map { deg(it.hi) }, 14f, 700) + 4
                mmWidth = min(54, textWidth(context, mmTexts + "–", 12.5f, 700) + 4)
            }
            val free = free()
            var barWidth = min(60, free)
            // Texten mäts i telefonens typsnitt och textstorlek. Hellre en
            // kortare stapel (ner till 36 dp) än avkortad text, och det som
            // ändå inte får plats visas inte alls. Samma regel som
            // exempelbilderna (scripts/widgetbilder).
            val textWidths = shown.map { textWidth(context, listOf(it.text), 13f, 600) + 2 }
            val need = textWidths.maxOrNull() ?: 0
            if (free - barWidth < need && free - need >= 36) barWidth = free - need
            val showBar = barWidth >= 20
            val textRoom = free - if (showBar) barWidth else 0
            fun colWidth(dv: RemoteViews, id: Int, dp: Int, normal: Int) {
                if (s && dp != normal) dv.setViewLayoutWidth(id, dp.toFloat(), TypedValue.COMPLEX_UNIT_DIP)
            }
            for ((i, d) in shown.withIndex()) {
                val dv = RemoteViews(context.packageName, R.layout.widget_day)
                if (compact && s) {
                    dv.setViewLayoutHeight(R.id.row, 26f, TypedValue.COMPLEX_UNIT_DIP)
                }
                colWidth(dv, R.id.name, nameWidth, 72)
                colWidth(dv, R.id.lo, loWidth, 34)
                colWidth(dv, R.id.hi, hiWidth, 34)
                colWidth(dv, R.id.mm, mmWidth, 54)
                text(dv, R.id.name, names[i], t.ink)
                f.icons(d.icon)?.let { dv.setImageViewBitmap(R.id.icon, it) }
                // Från 0,1 mm som SMHI (torra dagar utan siffra).
                val rainy = d.mm >= 0.1
                text(dv, R.id.desc, if (textWidths[i] <= textRoom) d.text else "", t.soft)
                // Torr dag bland blöta: ett dämpat streck mitt i mm-kolumnen.
                when {
                    rainy -> text(dv, R.id.mm, mm(context, d.mm), t.rain)
                    wet -> text(dv, R.id.mm, "–", (t.rain and 0xFFFFFF) or (0x80 shl 24))
                    else -> dv.setViewVisibility(R.id.mm, View.GONE)
                }
                text(dv, R.id.lo, deg(d.lo), t.soft)
                text(dv, R.id.hi, deg(d.hi), t.ink)
                if (showBar) {
                    dv.setImageViewBitmap(R.id.bar, bar(context, d.lo, d.hi, lo, hi, t, barWidth))
                } else {
                    // Osynlig men kvar: marginalerna (12 dp) håller isär
                    // lägst och högst.
                    dv.setViewVisibility(R.id.bar, View.INVISIBLE)
                }
                v.addView(R.id.days, dv)
            }
        }
        return v
    }

    private fun show(v: RemoteViews, id: Int, on: Boolean) =
        v.setViewVisibility(id, if (on) View.VISIBLE else View.GONE)

    private fun text(v: RemoteViews, id: Int, s: String, color: Int) {
        v.setTextViewText(id, s)
        v.setTextColor(id, color)
    }

    /** Den bredaste texten i dp, i widgetens typsnitt (sans-serif) med [sp] och [weight]. */
    /**
     * Mellan på höjden [height] dp: så mycket som får plats helt. Hela
     * Mellan behöver ca 200 dp (mer med större text), och Sonys hemskärm
     * gav en 4×2 på ca 170 dp i rutnätet 5×8, där temperaturerna under
     * timikonerna klipptes (2026-11-10). Tätare utan vindraden, annars
     * utan timraden.
     */
    private fun medium(context: Context, f: Frame, width: Int, height: Int): RemoteViews {
        val wet = f.hours.take(5).any { it.wet }
        return when {
            mediumNeed(context, tight = false, hours = true, wet = wet) <= height ->
                build(context, f, R.layout.widget_medium, width = width)
            mediumNeed(context, tight = true, hours = true, wet = wet) <= height ->
                build(context, f, R.layout.widget_medium, width = width, compact = true)
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                mediumNeed(context, tight = true, hours = true, wet = wet, tighter = true) <= height ->
                build(context, f, R.layout.widget_medium, width = width, compact = true, tighter = true)
            else -> build(context, f, R.layout.widget_medium, hourCount = 0, width = width)
        }
    }

    /** Mellan i fler höjder än 150 dp: där den täta och den hela får plats (under Stor, 270 dp). */
    private fun mediumSteps(context: Context, f: Frame, width: Int): List<Pair<SizeF, RemoteViews>> {
        val wet = f.hours.take(5).any { it.wet }
        return listOf(
            mediumNeed(context, tight = true, hours = true, wet = wet, tighter = true),
            mediumNeed(context, tight = true, hours = true, wet = wet),
            mediumNeed(context, tight = false, hours = true, wet = wet),
        ).distinct().filter { it in 151..269 }.map { h -> SizeF(220f, h.toFloat()) to medium(context, f, width, h) }
    }

    /**
     * Mellan med dygn på höjden [height] dp: det första steget i [daysFits]
     * som får plats helt. Med en fast gräns (225 dp) klipptes det andra
     * dygnet på en 4×2 strax över gränsen, och strax under försvann
     * timmarna fast de hade fått plats tätare (Sweclockers, Pixel 8a,
     * 2026-12-13).
     */
    private fun withDays(context: Context, f: Frame, width: Int, height: Int): RemoteViews {
        val fit = daysFit({ lineHeight(context, it) }, height, wet = f.hours.take(5).any { it.wet }, warn = f.warning > 0)
        return build(
            context, f, R.layout.widget_large, fit.dayRows, hourCount = if (fit.hours) 5 else 0,
            width = width, compact = true, tighter = fit.tighter,
        )
    }

    /** Mellan med dygn i fler höjder än 150 dp: där varje steg får plats (under Stor, 270 dp). */
    private fun daysSteps(context: Context, f: Frame, width: Int): List<Pair<SizeF, RemoteViews>> {
        val wet = f.hours.take(5).any { it.wet }
        return daysFits.map { daysNeed({ lineHeight(context, it) }, it, wet, f.warning > 0) }
            .distinct().filter { it in 151..269 }.map { h -> SizeF(220f, h.toFloat()) to withDays(context, f, width, h) }
    }

    /**
     * Stor: så många dygn som får plats helt, på höjden [largeNeed] räknar
     * ut i telefonens textstorlek. De fasta gränserna (270/335/365/395 dp)
     * var för försiktiga från tre dygn: en Samsung med fyra dygn hade en
     * tom rad ovanför och nedanför innehållet (Sweclockers 2026-12-14).
     * Två dygn tidigast på 270 dp, där Mellans steg slutar.
     */
    private fun largeSteps(context: Context, f: Frame, width: Int): List<Pair<SizeF, RemoteViews>> {
        val wet = f.hours.take(5).any { it.wet }
        return (2..LARGE_MAX_DAYS).map { n -> max(270, largeNeed({ lineHeight(context, it) }, n, wet, f.warning > 0)) to n }
            .distinctBy { it.first }
            .map { (h, n) -> SizeF(220f, h.toFloat()) to build(context, f, R.layout.widget_large, n, width = width) }
    }

    internal const val LARGE_MAX_DAYS = 5

    /**
     * Höjden (dp) Stor behöver med [dayRows] dygn, efter widget_large.xml,
     * widget_hour.xml och widget_day.xml (30 dp per dygn, 8 dp kring
     * linjerna, vindraden med). [line] ger en textrads höjd i dp för en
     * textstorlek i sp.
     */
    internal fun largeNeed(line: (Float) -> Float, dayRows: Int, wet: Boolean, warn: Boolean): Int {
        // Platsen (varningspricken 16 dp), läget, vinden och regnet, 3 dp
        // emellan, och varningen i klartext.
        val column = maxOf(line(15f), 16f) + 3 + line(13f) + 3 + line(13f) + 3 + line(13.5f) +
            if (warn) 3 + line(13f) else 0f
        val top = maxOf(58f, line(42f), column)
        val hourRow = 17 + line(12.5f) + 36 + line(15f) + if (wet) 1 + line(11f) else 0f
        val days = 17f + 30 * dayRows
        // Kanterna (28 dp) och 4 dp för vindpilen, som kommer från ett annat
        // typsnitt och gör raden 2–3 dp högre (se mediumNeed).
        return ceil(28 + top + hourRow + days).toInt() + 4
    }

    /**
     * Hög Liten: tre timmar längst ned där de får plats helt, annars
     * tätare (mindre ikoner, smalare kanter) och sist utan timmar (150 dp).
     * Den fasta gränsen (195 dp) klippte temperaturerna under timmarna på
     * en OnePlus med tätare skärm (ca 215 dp, 2026-12-14).
     */
    private fun smallSteps(context: Context, f: Frame, width: Int): List<Pair<SizeF, RemoteViews>> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return emptyList()
        val wet = f.hours.take(3).any { it.wet }
        return listOf(true, false).map { tighter ->
            smallNeed({ lineHeight(context, it) }, tighter, wet) to tighter
        }.filter { it.first > 150 }.distinctBy { it.first }.map { (h, tighter) ->
            SizeF(110f, h.toFloat()) to build(
                context, f, R.layout.widget_small, hourCount = 3, width = width,
                compact = tighter, tighter = tighter,
            )
        }
    }

    /**
     * Höjden (dp) Liten med tre timmar behöver, efter widget_small.xml och
     * widget_hour.xml. Tätast: kanterna 10 dp, ikonen 48 dp, timikonerna
     * 24 dp och 4 dp kring linjen.
     */
    internal fun smallNeed(line: (Float) -> Float, tighter: Boolean, wet: Boolean): Int {
        // Platsen (varningspricken 16 dp), ikonen och temperaturen, högsta
        // och lägsta, regnet.
        // Temperaturen är lika hög som ikonen och krymper själv (autoSize).
        val top = maxOf(line(15f), 16f) + 6 + (if (tighter) 48f else 54f) + 2 + line(13f) +
            maxOf(line(13.5f), 12f)
        val hourRow = (if (tighter) 9f else 17f) + line(12.5f) + (if (tighter) 28f else 36f) + line(15f) +
            if (wet) 1 + line(11f) else 0f
        // Ingen vindrad här, så bara 2 dp marginal.
        return ceil((if (tighter) 20 else 28) + top + hourRow).toInt() + 2
    }

    /** Ett sätt att rita Mellan med dygn: med timraden, tätast, antal dygn. */
    internal data class DaysFit(val hours: Boolean, val tighter: Boolean, val dayRows: Int)

    /**
     * Stegen, bäst först: hellre mindre ikoner än ett dygn mindre, och
     * hellre timmarna och morgondagen än bara dygnen. Det sista ritas
     * också när ingenting får plats, som förut.
     */
    internal val daysFits = listOf(
        DaysFit(hours = true, tighter = false, dayRows = 2),
        DaysFit(hours = true, tighter = true, dayRows = 2),
        DaysFit(hours = true, tighter = false, dayRows = 1),
        DaysFit(hours = true, tighter = true, dayRows = 1),
        DaysFit(hours = false, tighter = false, dayRows = 2),
    )

    internal fun daysFit(line: (Float) -> Float, height: Int, wet: Boolean, warn: Boolean): DaysFit =
        daysFits.firstOrNull { daysNeed(line, it, wet, warn) <= height } ?: daysFits.last()

    /**
     * Höjden (dp) Mellan med dygn behöver, efter widget_large.xml,
     * widget_hour.xml och widget_day.xml i den täta varianten (utan
     * vindraden, 26 dp per dygn, 4 dp kring linjerna). [line] ger en
     * textrads höjd i dp för en textstorlek i sp.
     */
    internal fun daysNeed(line: (Float) -> Float, fit: DaysFit, wet: Boolean, warn: Boolean): Int {
        // Platsen, läget och regnet, 3 dp emellan, och varningen i klartext.
        val column = line(15f) + 3 + line(13f) + 3 + line(13.5f) + if (warn) 3 + line(13f) else 0f
        val top = maxOf(if (fit.tighter) 48f else 58f, line(42f), column)
        val hourRow = if (!fit.hours) {
            0f
        } else {
            9 + line(12.5f) + (if (fit.tighter) 28f else 36f) + line(15f) + if (wet) 1 + line(11f) else 0f
        }
        val days = 9f + 26 * fit.dayRows
        // Kanterna (14 dp, tätast 10) och 4 dp marginal: hellre ett steg
        // för lite än en klippt rad.
        return ceil((if (fit.tighter) 20 else 28) + top + hourRow + days).toInt() + 4
    }

    /** Höjden (dp) Mellan behöver, efter widget_medium.xml och widget_hour.xml i telefonens textstorlek. */
    internal fun mediumNeed(context: Context, tight: Boolean, hours: Boolean, wet: Boolean, tighter: Boolean = false): Int {
        fun line(sp: Float) = lineHeight(context, sp)
        // Platsen, läget, vinden (inte i den täta) och regnet, 3 dp emellan.
        val column = line(15f) + 3 + line(13f) + (if (tight) 0f else 3 + line(13f)) + 3 + line(13.5f)
        // Tätast: ikonen 48 dp i stället för 58, timikonerna 24 i stället för 32.
        val top = maxOf(if (tighter) 48f else 58f, line(42f), column)
        val hourRow = if (!hours) {
            0f
        } else {
            (if (tight) 9f else 17f) + line(12.5f) + (if (tighter) 28f else 36f) + line(15f) +
                if (wet) 1 + line(11f) else 0f
        }
        // + 4 dp: vindpilen kommer från ett annat typsnitt och gör raden
        // 2–3 dp högre. Uppmätt på OnePlusen (textstorlek 1,0): hela 190 dp,
        // beräknat 190.
        return ceil((if (tighter) 20 else 28) + top + hourRow).toInt() + 4
    }

    /** En textrads höjd i dp, som TextView mäter den (ascent till descent). */
    private fun lineHeight(context: Context, sp: Float): Float {
        val metrics = context.resources.displayMetrics
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, metrics)
        }
        val fm = paint.fontMetrics
        return (fm.descent - fm.ascent) / metrics.density
    }

    private fun textWidth(context: Context, texts: List<String>, sp: Float, weight: Int): Int {
        val metrics = context.resources.displayMetrics
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, metrics)
            typeface = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                Typeface.create(Typeface.SANS_SERIF, weight, false)
            } else {
                Typeface.DEFAULT_BOLD
            }
        }
        val widest = texts.maxOfOrNull { paint.measureText(it) } ?: 0f
        return ceil(widest / metrics.density).toInt()
    }

    /**
     * Hela grader som i appen (Darts round): halvorna bort från noll, så
     * −4,5 blir −5. roundToInt rundar halvorna uppåt och gav −4, och
     * notisen sa min −4° när appen sa −5° (2026-12-15).
     */
    internal fun whole(c: Double): Int =
        if (c < 0) -kotlin.math.floor(-c + 0.5).toInt() else kotlin.math.floor(c + 0.5).toInt()

    /** "8°", "−3°". */
    internal fun deg(c: Double): String {
        val r = whole(c)
        return if (r < 0) "−${-r}°" else "$r°"
    }

    /** "0,4 mm" eller "0.4 mm" efter appens språk, "3 mm". */
    private fun mm(context: Context, x: Double): String =
        if (x < 1) "${String.format(Locale.forLanguageTag(Lang.code(context)), "%.1f", x)} mm" else "${x.roundToInt()} mm"

    /** "↗ 5 (9) m/s": pilen pekar dit vinden blåser. */
    private fun wind(h: Hour, unit: String): String {
        val arrows = "↑↗→↘↓↙←↖"
        val arrow = arrows[(((h.dir + 180) % 360) / 45).roundToInt() % 8]
        return "$arrow ${Wind.value(h.wind, unit)} (${Wind.value(h.gust, unit)}) ${Wind.label(unit)}"
    }

    /**
     * Veckodagen som rubrik, "Måndag". Finskans "EEEE" är formen inne i en
     * mening ("maanantaina", på måndag); rubriken vill ha grundformen.
     */
    private fun weekday(context: Context, t: Long): String {
        val lang = Lang.code(context)
        val day = format("EEEE", Locale.forLanguageTag(lang)).format(t)
        return (if (lang == "fi") day.removeSuffix("na") else day).replaceFirstChar { it.uppercase() }
    }

    /** Temperaturskalan som tempColor() i appen (look.dart). */
    private val scale = listOf(
        -15.0 to 0xFF5B7FE0.toInt(),
        -5.0 to 0xFF6FA8EE.toInt(),
        2.0 to 0xFF8CCFE6.toInt(),
        9.0 to 0xFF9FD6A4.toInt(),
        15.0 to 0xFFF4D06A.toInt(),
        22.0 to 0xFFF4A247.toInt(),
        30.0 to 0xFFEA6B4C.toInt(),
    )

    private fun tempColor(c: Double): Int {
        if (c <= scale.first().first) return scale.first().second
        for (i in 1 until scale.size) {
            val (t1, c1) = scale[i]
            if (c <= t1) {
                val (t0, c0) = scale[i - 1]
                return mix(c0, c1, ((c - t0) / (t1 - t0)).toFloat())
            }
        }
        return scale.last().second
    }

    private fun mix(a: Int, b: Int, f: Float): Int {
        fun ch(shift: Int) = (((a shr shift) and 0xFF) * (1 - f) + ((b shr shift) and 0xFF) * f).roundToInt()
        return (0xFF shl 24) or (ch(16) shl 16) or (ch(8) shl 8) or ch(0)
    }

    /** Dygnets stapel mellan lägsta och högsta, på en skala för dygnen som visas. */
    private fun bar(context: Context, lo: Double, hi: Double, min: Double, max: Double, t: Theme, width: Int): Bitmap {
        val density = context.resources.displayMetrics.density
        val w = (width * density).roundToInt()
        val h = (6 * density).roundToInt()
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val r = h / 2f
        c.drawRoundRect(RectF(0f, 0f, w.toFloat(), h.toFloat()), r, r, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = t.track })
        val span = (max - min).coerceAtLeast(1.0)
        val x0 = ((lo - min) / span * w).toFloat()
        val x1 = ((hi - min) / span * w).toFloat().coerceAtLeast(x0 + h)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(x0, 0f, x1, 0f, t.temp(tempColor(lo)), t.temp(tempColor(hi)), Shader.TileMode.CLAMP)
        }
        c.drawRoundRect(RectF(x0, 0f, x1, h.toFloat()), r, r, paint)
        return bmp
    }

    // ------------------------------------------------------ regn, varning

    /**
     * Nästa regn i några ord och om det är blött: radarn (RainCheck:s
     * senaste nowcast, om den gäller samma plats) så långt den ser,
     * timmarna därefter. "Regn om 20 min", "Uppehåll om 15 min", "Snö kl. 21".
     */
    private fun rainLine(context: Context, d: Data, hours: List<Hour>, now: Long): Pair<String, Boolean> {
        val cast = radar(context, d)
        val steps = cast?.from(now).orEmpty()
        val w = Lang.words(context)
        fun until(t: Long) = (((t - now) / 60_000.0) / 5).roundToInt() * 5
        fun noun(snow: Double) = w.get(
            if (snow >= 0.7) R.string.wl_snow else if (snow >= 0.3) R.string.wl_sleet else R.string.wl_rain,
        )
        if (cast != null && steps.size >= 6) {
            val noun = w.get(
                when (RainCheck.kind(cast)) {
                    RainCheck.Precip.SNOW -> R.string.wl_snow
                    RainCheck.Precip.SLEET -> R.string.wl_sleet
                    RainCheck.Precip.RAIN -> R.string.wl_rain
                },
            )
            val event = RainCheck.rainEvent(steps)
            if (event != null) {
                val (start, end) = event
                if (start == 0) {
                    if (end == null) return w.get(R.string.wl_now, noun) to true
                    val m = until(steps[end].time)
                    return (
                        if (m < 60) w.get(R.string.wl_dry_in, m.coerceAtLeast(5))
                        else w.get(R.string.wl_dry_around, w.time(steps[end].time, zone))
                        ) to true
                }
                val m = until(steps[start].time)
                return when {
                    m <= 5 -> w.get(R.string.wl_soon, noun)
                    m < 60 -> w.get(R.string.wl_in, noun, m)
                    else -> w.get(R.string.wl_around, noun, w.time(steps[start].time, zone))
                } to true
            }
            // Torrt så långt radarn ser: timmarna efter den.
            val radarEnd = steps.last().time + 5 * 60_000L
            val next = hours.firstOrNull { it.time >= radarEnd && it.time < now + 12 * 3_600_000L && it.wet }
                ?: return w.get(R.string.wl_dry) to false
            return at(w, noun(next.snow), next.time, now) to true
        }
        val next = hours.firstOrNull { it.time < now + 12 * 3_600_000L && it.wet }
            ?: return w.get(R.string.wl_dry) to false
        if (next.time <= now) return w.get(R.string.wl_now, noun(next.snow)) to true
        return at(w, noun(next.snow), next.time, now) to true
    }

    /** RainCheck:s senaste nowcast, om den gäller platsen i [d] och radarn täcker den. */
    private fun radar(context: Context, d: Data): RainCheck.Nowcast? {
        val prefs = context.getSharedPreferences("regn", Context.MODE_PRIVATE)
        return prefs.getString("nc_body", null)
            ?.takeIf {
                abs(prefs.getFloat("nc_lat", 0f) - d.lat) < 0.03 &&
                    abs(prefs.getFloat("nc_lon", 0f) - d.lon) < 0.05
            }
            ?.let { runCatching { RainCheck.parse(it) }.getOrNull() }
            ?.takeIf { it.coverage }
    }

    /**
     * Det som faller just nu enligt radarn (sort och takt i mm/h; takt 0
     * när radarn är torr), eller null när radarn saknas, är gammal eller
     * gäller en annan plats. Till statusfältets rubrik (StatusTemp), som
     * annars bara har modellernas timme: "Mulet" medan det snöade
     * (Eskilstuna 2026-12-12), "Duggregn" när snön slutat och radarn var
     * torr medan appen sa "Mulet" (2026-12-15).
     */
    fun radarNow(context: Context, now: Long = System.currentTimeMillis()): Pair<RainCheck.Precip, Double>? {
        val d = load(context) ?: return null
        val cast = radar(context, d) ?: return null
        return radarNowOf(cast, now)
    }

    /** Radarns bild är högst så gammal när den får säga att det är torrt. */
    private const val DRY_MAX_AGE = 30 * 60_000L

    internal fun radarNowOf(cast: RainCheck.Nowcast, now: Long): Pair<RainCheck.Precip, Double>? {
        val step = cast.from(now).firstOrNull() ?: return null
        if (step.time > now + 5 * 60_000L) return null
        if (step.rate >= 0.1) return RainCheck.kind(cast) to step.rate
        // Torrt säger bara en riktig radarbild som är färsk: utomlands är det
        // Open-Meteos prognos (forecast), och en gammal bild vet inte att det
        // börjat.
        if (cast.forecast || now - cast.updated > DRY_MAX_AGE) return null
        return RainCheck.kind(cast) to 0.0
    }

    /** Texten ("Mulet", "Duggregn" …) till en widgetikon [key] (Look.key), eller null. */
    internal fun lookTextRes(key: String): Int? {
        if (key.length != 5) return null
        val d = key.map { it.digitToIntOrNull() ?: return null }
        return Look(d[0], d[1], d[2] == 1, d[3] == 1, d[4] == 1).textRes
    }

    /** "Regn kl. 21", "vid midnatt", "inatt kl. 3", "imorgon kl. 9" (inom tolv timmar). */
    private fun at(w: Words, noun: String, t: Long, now: Long): String {
        val h = calendar(t).get(Calendar.HOUR_OF_DAY)
        // "kl. 0" ser konstigt ut.
        if (h == 0) return w.get(R.string.wl_at_midnight, noun)
        val hour = w.hour(h)
        return when {
            startOfDay(t) == startOfDay(now) ->
                w.get(if (h < 6) R.string.wl_at_night else R.string.wl_at_hour, noun, hour)
            h < 6 -> w.get(R.string.wl_at_night, noun, hour)
            else -> w.get(R.string.wl_at_tomorrow, noun, hour)
        }
    }

    /**
     * Högsta varningsnivån som gäller nu eller senare: svaren som
     * bakgrundskollen sparat (SMHI:s, och Workerns för samma ruta nära Norge
     * och Finland) om de är nyare än appens, annars appens.
     */
    private fun warningLevel(context: Context, d: Data, now: Long): Int {
        val file = File(context.cacheDir, "smhi-varningar.json")
        val dataFile = File(context.filesDir, DATA)
        val levels = if (file.exists() && (d.followed || file.lastModified() > dataFile.lastModified())) {
            runCatching {
                WarningCheck.parse(file.readText(), d.lat, d.lon, now).map { it.level } +
                    (WarningCheck.savedNordic(context, d.lat, d.lon)
                        ?.let { WarningCheck.parseWorker(it, now).map { w -> w.level } } ?: emptyList())
            }.getOrNull()
        } else {
            null
        } ?: d.warnings.filter { (it.end ?: Long.MAX_VALUE) > now }.map { it.level }
        return levels.maxOrNull() ?: 0
    }
    // ------------------------------------------------------ egen prognos

    private const val OWN_EVERY = 60 * 60_000L

    /**
     * Har appen inte lämnat något på en timme (eller widgetarna själva)
     * hämtas en enklare prognos för samma plats: Open-Meteo, en modell och
     * ett anrop, i stället för appens tretton modeller. Platsen,
     * inställningarna och varningarna står kvar från appen. Körs av
     * bakgrundskollen (RainWorker), aldrig av telefonens egna omritningar.
     * Med Följ med i bakgrunden (Follow.kt) och telefonen på en ny plats:
     * prognosen, ortnamnet och varningarna för den platsen direkt, och
     * igen vid nästa kontroll om det inte gick.
     */
    fun refresh(context: Context, force: Boolean = false) {
        // Temperaturen i statusfältet behöver timmarna lika mycket som en widget.
        if (!any(context) && !StatusTemp.on(context)) return
        val file = File(context.filesDir, DATA)
        // Saknas filen eller går den inte att läsa: platsen som sparats för
        // sig, och då hämtas det direkt (ingen "fetched").
        val old = runCatching { JSONObject(file.readText()) }.getOrNull() ?: savedPlace(context) ?: return
        val now = System.currentTimeMillis()
        val moved = Follow.moved(context, old.getDouble("lat"), old.getDouble("lon"))
        if (moved == null) {
            if (!force && now - old.optLong("fetched") < OWN_EVERY) return
            // Ett misslyckat försök görs inte om förrän efter en halvtimme.
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            if (!force && now - prefs.getLong("egen_tid", 0) < 30 * 60_000L) return
            prefs.edit().putLong("egen_tid", now).apply()
        }
        val (lat, lon) = moved ?: Pair(old.getDouble("lat"), old.getDouble("lon"))
        val lang = Lang.context(context)
        val fresh = runCatching {
            fromOpenMeteo(JSONObject(get(forecastUrl(lat, lon))), now) { lang.getString(it) }
        }
            .getOrNull() ?: return
        if (moved == null) {
            for (key in listOf("place", "placeKnown", "lat", "lon", "wind", "warnings", "followed")) {
                fresh.put(key, old.opt(key))
            }
        } else {
            val name = Follow.placeName(context, lat, lon)
            fresh.put("place", name ?: lang.getString(R.string.your_place))
                .put("placeKnown", name != null)
                .put("lat", lat)
                .put("lon", lon)
                .put("wind", old.opt("wind"))
                .put("warnings", JSONArray())
                .put("followed", true)
        }
        write(context, fresh.toString())
    }

    private fun forecastUrl(lat: Double, lon: Double) =
        "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon" +
            "&hourly=temperature_2m,precipitation,precipitation_probability,cloud_cover," +
            "wind_speed_10m,wind_gusts_10m,wind_direction_10m,weather_code" +
            "&daily=sunrise,sunset&forecast_days=6&timezone=auto&timeformat=unixtime&wind_speed_unit=ms"

    private fun get(url: String): String {
        val conn = URL(url).openConnection() as HttpURLConnection
        conn.setRequestProperty("User-Agent", "HimlaVader/1.0 https://himlaweather.com")
        conn.connectTimeout = 20_000
        conn.readTimeout = 20_000
        try {
            if (conn.responseCode != 200) throw java.io.IOException("HTTP ${conn.responseCode}")
            return conn.inputStream.bufferedReader().readText()
        } finally {
            conn.disconnect()
        }
    }

    /** Som Look i appen (look.dart): molnighet, nederbörd, åska, dimma, natt. */
    private class Look(val cover: Int, val fall: Int, val night: Boolean, val thunder: Boolean, val fog: Boolean) {
        val key get() = "$cover$fall${if (night) 1 else 0}${if (thunder) 1 else 0}${if (fog) 1 else 0}"
        private val showers get() = cover <= 1
        /** "Halvklart", "Regn" … som resurs (look_* i strings.xml). */
        val textRes get() = when {
            thunder -> if (showers) R.string.look_thunder_showers else R.string.look_thunder
            fog -> R.string.look_fog
            else -> when (fall) {
                0 -> when (cover) {
                    0 -> if (night) R.string.look_starry else R.string.look_sun
                    1 -> R.string.look_partly
                    2 -> R.string.look_mostly_cloudy
                    else -> R.string.look_overcast
                }
                1 -> if (showers) R.string.look_light_showers else R.string.look_drizzle
                2 -> if (showers) R.string.look_rain_showers else R.string.look_rain
                3 -> R.string.look_sleet
                else -> if (showers) R.string.look_snow_showers else R.string.look_snow
            }
        }

        companion object {
            fun cover(cloud: Double) = when {
                cloud < 25 -> 0
                cloud < 65 -> 1
                cloud < 90 -> 2
                else -> 3
            }

            /** Ingen, dugg, regn, snöblandat, snö; som Look._fall. */
            fun fall(amount: Double, light: Double, none: Double, snow: Double) = when {
                amount < none -> 0
                snow >= 0.7 -> 4
                snow >= 0.3 -> 3
                amount < light -> 1
                else -> 2
            }
        }
    }

    /** Snöandelen efter temperaturen (en modell ger ingen andel). */
    private fun snowShare(temp: Double) = if (temp <= 0.5) 1.0 else if (temp <= 2.0) 0.5 else 0.0

    /**
     * Open-Meteos svar (timeformat=unixtime) som widget.json: 48 timmar från
     * timmen nu och sex dygn från idag, med platsens dygn.
     */
    /** [words]: texten för en resurs (look_*), Lang.context i appen. */
    fun fromOpenMeteo(o: JSONObject, now: Long, words: (Int) -> String): JSONObject {
        zone = zoneOf(o.optString("timezone"))
        val h = o.getJSONObject("hourly")
        val times = h.getJSONArray("time")
        fun col(key: String) = h.optJSONArray(key)
        fun JSONArray?.at(i: Int, default: Double = 0.0) =
            if (this == null || isNull(i)) default else getDouble(i)
        val temp = col("temperature_2m")
        val mm = col("precipitation")
        val prob = col("precipitation_probability")
        val cloud = col("cloud_cover")
        val wind = col("wind_speed_10m")
        val gust = col("wind_gusts_10m")
        val dir = col("wind_direction_10m")
        val code = col("weather_code")
        val daily = o.getJSONObject("daily")
        val rises = daily.getJSONArray("sunrise")
        val sets = daily.getJSONArray("sunset")
        val suns = (0 until rises.length()).associate {
            val rise = rises.getLong(it) * 1000
            startOfDay(rise) to (rise to sets.getLong(it) * 1000)
        }
        fun night(t: Long): Boolean {
            val (rise, set) = suns[startOfDay(t)] ?: return dayNight(t)
            return t < rise || t >= set
        }

        /** [code] vid timmens start (dimman), [hourCode] under timmen (åskan). */
        class Row(val t: Long, val temp: Double, val mm: Double, val chance: Double, val cloud: Double,
                  val wind: Double, val gust: Double, val dir: Double, val code: Int, val hourCode: Int) {
            val snow get() = snowShare(this.temp)
            val thunder get() = this.hourCode in 95..99
        }
        val rows = (0 until times.length()).map { i ->
            // Regnet, regnrisken, byarna och åskan gäller timmen FÖRE tiden
            // hos Open-Meteo; raden märks med sin start (14 = 14–15), så de
            // tas från nästa tid (som open_meteo.dart, precedingHour).
            val j = minOf(i + 1, times.length() - 1)
            val amount = mm.at(j)
            Row(
                times.getLong(i) * 1000, temp.at(i), amount,
                // Utan sannolikhet: regnar det räknas det som troligt.
                if (prob == null || prob.isNull(j)) (if (amount >= 0.1) 0.7 else 0.0) else prob.getDouble(j) / 100,
                cloud.at(i), wind.at(i), gust.at(j, wind.at(i)), dir.at(i), code.at(i).toInt(), code.at(j).toInt(),
            )
        }
        val hourStart = now - now % 3_600_000L
        val hours = JSONArray()
        for (r in rows.filter { it.t >= hourStart }.take(48)) {
            val fall = Look.fall(r.mm, 0.5, 0.1, r.snow)
            val look = Look(Look.cover(r.cloud), fall, night(r.t), r.thunder, fall == 0 && r.code in 45..48)
            hours.put(
                JSONObject()
                    .put("t", r.t).put("temp", r.temp).put("icon", look.key).put("text", words(look.textRes))
                    .put("mm", r.mm).put("chance", r.chance).put("wind", r.wind).put("gust", r.gust)
                    .put("dir", r.dir).put("snow", r.snow)
            )
        }
        val days = JSONArray()
        val today = startOfDay(now)
        for ((day, rs) in rows.groupBy { startOfDay(it.t) }.filterKeys { it >= today }.toSortedMap().entries.take(6)) {
            // Dagen (06–18) avgör molnen, som Look.day i appen.
            val daytime = rs.filter { calendar(it.t).get(Calendar.HOUR_OF_DAY) in 6..17 }
                .ifEmpty { rs }
            val wet = rs.filter { it.mm >= 0.1 }
            val amount = rs.sumOf { it.mm }
            val look = Look(
                Look.cover(daytime.map { it.cloud }.average()),
                Look.fall(amount, 4.0, 1.0, if (wet.isEmpty()) 0.0 else wet.map { it.snow }.average()),
                false, rs.any { it.thunder }, false,
            )
            val sun = suns[day]
            days.put(
                JSONObject()
                    .put("date", day).put("icon", look.key).put("text", words(look.textRes))
                    .put("lo", rs.minOf { it.temp }).put("hi", rs.maxOf { it.temp })
                    .put("mm", amount).put("chance", rs.maxOf { it.chance })
                    .put("rise", sun?.first ?: JSONObject.NULL).put("set", sun?.second ?: JSONObject.NULL)
                    .put("polar", false)
            )
        }
        return JSONObject()
            .put("source", "widget")
            .put("zone", zone.id)
            .put("fetched", now)
            .put("correctionHour", 0)
            .put("hours", hours)
            .put("days", days)
    }
}

/** De fem widgetarna i listan; samma ritning, olika startstorlek. */
open class HomeWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        HomeWidgets.render(context, manager, ids, days = this is WidgetDays)
        HomeWidgets.scheduleSunTurn(context)
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        HomeWidgets.render(context, manager, intArrayOf(id), days = this is WidgetDays)
    }
}

/** Ritar om widgetarna vid soluppgång och solnedgång (HomeWidgets.scheduleSunTurn). */
class SunReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        HomeWidgets.updateAll(context)
    }
}

class WidgetSmall : HomeWidget()
class WidgetStrip : HomeWidget()
class WidgetMedium : HomeWidget()
class WidgetLarge : HomeWidget()
class WidgetDays : HomeWidget()
