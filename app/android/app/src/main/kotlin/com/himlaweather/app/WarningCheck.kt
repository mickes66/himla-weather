package com.himlaweather.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

/**
 * Notis när vädertjänsten varnar (gul, orange eller röd) för platsen där
 * appen senast öppnades: SMHI, och i och nära Norge och Finland MET Norway
 * och FMI via appens server (/v1/warnings, se worker/src/warnings.js). Körs av RainCheck.run (var 15:e minut) men hämtar högst var 30:e
 * minut; SMHI:s fil med alla varningar (~19 kB packad) frågas med ETag
 * (If-None-Match), så oftast kommer bara ett 304 utan innehåll.
 *   - En notis per varning, och igen om samma varning höjs (gul → orange).
 *   - Tyst på natten som de andra notiserna, utom röd varning; en varning
 *     som kom under natten visas när det tysta är över.
 *   - Meddelanden (som risk för vattenbrist) och sjövarningar ingår inte.
 * Workerns svar är redan bara platsens varningar, på appens språk, och
 * frågas nära Norge, Finland och Danmark och överallt utanför Sverige
 * (askWorker; resten av Europa via MeteoAlarm och DWD sedan 2.0.0).
 * Samma regler som lib/data/warnings.dart och tiderna som warningTime() i
 * lib/ui/warning_now.dart: ändra båda.
 */
object WarningCheck {
    const val CHANNEL = "varningar"
    private const val URL_ALL =
        "https://opendata-download-warnings.smhi.se/ibww/api/version/1/warning.json"
    private const val EVERY = 30 * 60_000L
    private const val NORDIC_FILE = "worker-varningar.json"

    /**
     * Workerns varningar hämtas högst en gång i timmen i bakgrunden (varje
     * anrop räknas där; varningar kommer oftast flera timmar i förväg);
     * däremellan används det sparade svaret. SMHI:s (direkt, ETag) var 30:e.
     */
    private const val NORDIC_EVERY = 60 * 60_000L

    class Warning(
        /** Källans id: SMHI:s varningsområde ("12345"), Workerns "no-…"/"fi-…". */
        val id: String,
        /** 1 gul, 2 orange, 3 röd. */
        val level: Int,
        val event: String,
        val area: String,
        val start: Long,
        val end: Long?,
        val summary: String?,
        /** "SMHI", "FMI", "MET Norway", "DMI" … (Workerns "source"). */
        val source: String = "SMHI",
        /**
         * Alla delarnas id när flera dygn slagits ihop ([join]); [id] är den
         * första delens, så att en förlängning ersätter samma notis.
         */
        val ids: List<String> = listOf(id),
        /**
         * De sammanhängande tiderna (början, slut; slut null tills vidare):
         * en för en vanlig varning, fler när ihopslagna delar har uppehåll
         * emellan. [start] och [end] är den första.
         */
        val spans: List<Pair<Long, Long?>> = listOf(start to end),
    ) {
        /** Nivåns namn ("Gul varning"), som resurs: Lang.get(context, levelRes). */
        val levelRes get() = when (level) {
            3 -> R.string.warning_red
            2 -> R.string.warning_orange
            else -> R.string.warning_yellow
        }
    }

    /** [quiet]: tyst tid just nu (inställningen). */
    fun run(context: Context, prefs: SharedPreferences, quiet: Boolean, log: (String) -> Unit) {
        if (!prefs.getBoolean("warnings", true)) return
        val lat = prefs.getFloat("lat", Float.NaN)
        val lon = prefs.getFloat("lon", Float.NaN)
        if (lat.isNaN()) return
        val now = System.currentTimeMillis()
        if (now - prefs.getLong("varn_tid", 0) < EVERY) return
        val lang = Lang.code(context)
        val raw = fetch(context, prefs)
        val nordic = askWorker(lat.toDouble(), lon.toDouble())
        val nordicRaw = if (nordic) fetchNordic(context, lat.toDouble(), lon.toDouble(), lang) else null
        if (raw == null && nordicRaw == null) return
        prefs.edit().putLong("varn_tid", now).apply()
        // Alla källor lästa: då kan varningar som inte finns kvar glömmas.
        var complete = raw != null && (!nordic || nordicRaw != null)
        val found = mutableListOf<Warning>()
        if (raw != null) {
            try {
                found += parse(raw, lat.toDouble(), lon.toDouble(), now, lang)
            } catch (e: Exception) {
                log("varningar: kunde inte läsa SMHI:s svar ($e)")
                complete = false
            }
        }
        if (nordicRaw != null) {
            try {
                found += parseWorker(nordicRaw, now)
            } catch (e: Exception) {
                log("varningar: kunde inte läsa Workerns svar ($e)")
                complete = false
            }
        }
        // Nivån varje varning senast visades med; utgångna tas bort.
        val shown = JSONObject(prefs.getString("varn_visade", "{}") ?: "{}")
        val active = found.map { it.id }.toSet()
        if (complete) for (key in shown.keys().asSequence().toList()) if (key !in active) shown.remove(key)
        // En notis per sammanhängande varning, inte en per dygn (join).
        for (w in join(found)) {
            if (w.ids.all { w.level <= shown.optInt(it, 0) }) continue
            if (quiet && w.level < 3) continue
            notify(context, w, now)
            for (id in w.ids) shown.put(id, w.level)
            log("varningsnotis \"${w.level}: ${w.event}\" (${w.area}${if (w.ids.size > 1) ", ${w.ids.size} delar" else ""})")
        }
        prefs.edit().putString("varn_visade", shown.toString()).apply()
    }

    /**
     * SMHI:s svar, eller det sparade om inget ändrats (304) eller det inte
     * gick. Svaret (~160 kB) sparas som fil, inte bland inställningarna som
     * skrivs om vid varje kontroll.
     */
    private fun fetch(context: Context, prefs: SharedPreferences): String? {
        val file = java.io.File(context.cacheDir, "smhi-varningar.json")
        val cached = if (file.exists()) runCatching { file.readText() }.getOrNull() else null
        return try {
            val conn = URL(URL_ALL).openConnection() as HttpURLConnection
            conn.setRequestProperty("User-Agent", "HimlaVader/1.0 https://himlaweather.com")
            // SMHI svarar 304 bara på ETag (If-None-Match); If-Modified-Since
            // ger hela filen igen (provat 2026-10-30).
            if (cached != null) {
                prefs.getString("varn_etag", null)?.let { conn.setRequestProperty("If-None-Match", it) }
                prefs.getString("varn_andrad", null)?.let { conn.setRequestProperty("If-Modified-Since", it) }
            }
            conn.connectTimeout = 20_000
            conn.readTimeout = 20_000
            try {
                when (conn.responseCode) {
                    200 -> conn.inputStream.bufferedReader().readText().also {
                        file.writeText(it)
                        prefs.edit()
                            .putString("varn_andrad", conn.getHeaderField("Last-Modified"))
                            .putString("varn_etag", conn.getHeaderField("ETag"))
                            .apply()
                    }
                    304 -> cached
                    else -> null
                }
            } finally {
                conn.disconnect()
            }
        } catch (e: Exception) {
            cached
        }
    }

    /** Två decimaler (~1 km), som coarse() i appen och Workern. */
    private fun coarse(v: Double) = String.format(Locale.ROOT, "%.2f", v)

    /**
     * Workerns varningar för rutan och språket, eller det sparade svaret för
     * samma ruta och språk om det inte gick. Sparas som fil med nyckeln
     * först på raden ("lat,lon,lang"), så att widgeten kan läsa samma.
     */
    private fun fetchNordic(context: Context, lat: Double, lon: Double, lang: String): String? {
        val key = "${coarse(lat)},${coarse(lon)},$lang"
        val file = java.io.File(context.cacheDir, NORDIC_FILE)
        val cached = runCatching { file.readText() }.getOrNull()
            ?.takeIf { it.substringBefore('\n') == key }?.substringAfter('\n')
        // Två minuter tillgodo: kontrollerna kommer inte på minuten.
        if (cached != null && System.currentTimeMillis() - file.lastModified() < NORDIC_EVERY - 2 * 60_000L) return cached
        return try {
            val url = URL("https://api.himlaweather.com/v1/warnings?lat=${coarse(lat)}&lon=${coarse(lon)}&lang=$lang")
            val conn = url.openConnection() as HttpURLConnection
            conn.connectTimeout = 20_000
            conn.readTimeout = 20_000
            try {
                if (conn.responseCode != 200) return cached
                conn.inputStream.bufferedReader().readText().also { file.writeText("$key\n$it") }
            } finally {
                conn.disconnect()
            }
        } catch (e: Exception) {
            cached
        }
    }

    /**
     * Workerns sparade svar om det gäller rutan [lat], [lon] (vilket språk
     * som helst: bara nivåerna används), för widgeten. null annars.
     */
    fun savedNordic(context: Context, lat: Double, lon: Double): String? {
        val text = runCatching { java.io.File(context.cacheDir, NORDIC_FILE).readText() }.getOrNull() ?: return null
        return text.substringAfter('\n').takeIf { text.startsWith("${coarse(lat)},${coarse(lon)},") }
    }

    /**
     * Sant om Workern ska frågas: nära Norge, Finland eller Danmark, eller
     * utanför Sverige (inom 25 km från konturen räknas som Sverige, för
     * ytterskärgårdarna), som askWorker() i appen.
     */
    fun askWorker(lat: Double, lon: Double): Boolean =
        countriesAt(lat, lon).isNotEmpty() || !near(WarningOutlines.sweden, lat, lon, 25.0)

    /**
     * Norges, Finlands och Danmarks konturer (WarningOutlines) som punkten ligger i
     * eller inom 30 km från, som warningCountriesAt() i appen.
     */
    fun countriesAt(lat: Double, lon: Double): List<String> =
        WarningOutlines.all.filter { (_, rings) -> near(rings, lat, lon, 30.0) }.keys.toList()

    private fun near(rings: List<DoubleArray>, lat: Double, lon: Double, km: Double): Boolean {
        for (r in rings) if (inFlatRing(r, lat, lon)) return true
        val k = Math.cos(Math.toRadians(lat)) * 111.2
        for (r in rings) {
            var i = 0
            while (i + 3 < r.size) {
                val ax = (r[i] - lon) * k
                val ay = (r[i + 1] - lat) * 111.2
                val bx = (r[i + 2] - lon) * k
                val by = (r[i + 3] - lat) * 111.2
                val dx = bx - ax
                val dy = by - ay
                val length = dx * dx + dy * dy
                val t = if (length == 0.0) 0.0 else (-(ax * dx + ay * dy) / length).coerceIn(0.0, 1.0)
                val x = ax + t * dx
                val y = ay + t * dy
                if (x * x + y * y < km * km) return true
                i += 2
            }
        }
        return false
    }

    /** Strålkastning i en ring som lon, lat, lon, lat … */
    private fun inFlatRing(r: DoubleArray, lat: Double, lon: Double): Boolean {
        var inside = false
        val n = r.size / 2
        var j = n - 1
        for (i in 0 until n) {
            val xi = r[2 * i]
            val yi = r[2 * i + 1]
            val xj = r[2 * j]
            val yj = r[2 * j + 1]
            if ((yi > lat) != (yj > lat) && lon < (xj - xi) * (lat - yi) / (yj - yi) + xi) inside = !inside
            j = i
        }
        return inside
    }

    /**
     * Workerns svar → varningarna (redan bara punktens, på appens språk;
     * tiderna i UTC); utgångna vid [now] och okända nivåer hoppas över.
     */
    fun parseWorker(raw: String, now: Long): List<Warning> {
        val found = mutableListOf<Warning>()
        val all = JSONObject(raw).optJSONArray("warnings") ?: return found
        for (i in 0 until all.length()) {
            val w = all.getJSONObject(i)
            val level = when (w.optString("level")) {
                "yellow" -> 1
                "orange" -> 2
                "red" -> 3
                else -> continue
            }
            val end = time(w.optString("end", ""))
            if (end != null && end < now) continue
            val sections = w.optJSONArray("sections") ?: JSONArray()
            fun text(code: String): String? {
                for (k in 0 until sections.length()) {
                    val d = sections.getJSONObject(k)
                    if (d.optString("code") == code) return d.optString("text").trim().takeIf { it.isNotEmpty() }
                }
                return null
            }
            found += Warning(
                id = w.optString("id"),
                level = level,
                event = w.optString("event"),
                area = w.optString("area"),
                start = time(w.optString("start", "")) ?: now,
                end = end,
                summary = text("HAPPENS"),
                source = w.optString("source"),
            )
        }
        return found.sortedWith(compareByDescending<Warning> { it.level }.thenBy { it.start })
    }

    /**
     * Samma varning en gång, som joinWarnings() i warnings.dart: samma
     * källa, nivå och händelse blir en, också med uppehåll emellan (FMI:s
     * dygn, Helsingfors 2026-12-12). Den första delens område och text, och
     * tiderna i [Warning.spans].
     */
    fun join(list: List<Warning>): List<Warning> {
        val chains = mutableListOf<MutableList<Warning>>()
        for (w in list.sortedBy { it.start }) {
            val into = chains.firstOrNull { c ->
                c[0].source == w.source && c[0].level == w.level && c[0].event == w.event
            }
            if (into == null) chains += mutableListOf(w) else into += w
        }
        return chains.map { c ->
            if (c.size == 1) return@map c[0]
            val spans = mutableListOf<Pair<Long, Long?>>()
            for (w in c) {
                val last = spans.lastOrNull()
                when {
                    last == null -> spans += w.start to w.end
                    last.second == null -> {}
                    w.start <= last.second!! -> {
                        val end = w.end
                        if (end == null || end > last.second!!) spans[spans.size - 1] = last.first to end
                    }
                    else -> spans += w.start to w.end
                }
            }
            val first = c[0]
            Warning(
                id = first.id,
                level = first.level,
                event = first.event,
                area = first.area,
                start = first.start,
                end = spans[0].second,
                summary = first.summary,
                source = first.source,
                ids = c.map { it.id },
                spans = spans,
            )
        }.sortedWith(compareByDescending<Warning> { it.level }.thenBy { it.start })
    }

    private val iso = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.ROOT).apply {
        timeZone = TimeZone.getTimeZone("UTC")
    }

    /** "2026-10-27T17:00:00.684Z" → millisekunder; null om det saknas. */
    private fun time(s: String?): Long? =
        s?.takeIf { it.length >= 19 }?.let { runCatching { iso.parse(it.substring(0, 19))?.time }.getOrNull() }

    private fun clean(s: String) = s.trim().removeSuffix(".")

    /**
     * Varningarna som gäller punkten vid [now], den allvarligaste först.
     * Texterna på svenska, annars SMHI:s engelska (de har bara de två), efter
     * [lang] (appens språk), som parseWarnings() i appen.
     */
    fun parse(raw: String, lat: Double, lon: Double, now: Long, lang: String = "sv"): List<Warning> {
        // Svenska, annars SMHI:s engelska (som smhiLanguage i warnings.dart).
        val key = if (lang == "sv") "sv" else "en"
        fun pick(o: JSONObject?) = o?.optString(key)?.takeIf { it.isNotEmpty() } ?: o?.optString("sv").orEmpty()
        val found = mutableListOf<Warning>()
        val all = JSONArray(raw)
        for (i in 0 until all.length()) {
            val w = all.getJSONObject(i)
            val event = w.optJSONObject("event")
            if (event?.optString("code").orEmpty().endsWith("_SEA")) continue
            val areas = w.optJSONArray("warningAreas") ?: continue
            for (j in 0 until areas.length()) {
                val a = areas.getJSONObject(j)
                val level = when (a.optJSONObject("warningLevel")?.optString("code")) {
                    "YELLOW" -> 1
                    "ORANGE" -> 2
                    "RED" -> 3
                    else -> continue
                }
                val end = time(a.optString("approximateEnd", ""))
                if (end != null && end < now) continue
                val geometry = a.optJSONObject("area")?.optJSONObject("geometry") ?: continue
                if (!inside(geometry, lat, lon)) continue
                val texts = a.optJSONArray("descriptions") ?: JSONArray()
                // Rubrikerna efter SMHI:s kod: HAPPENS ("Vad händer?"), INCIDENT …
                fun text(code: String): String? {
                    for (k in 0 until texts.length()) {
                        val d = texts.getJSONObject(k)
                        if (d.optJSONObject("title")?.optString("code") == code) {
                            return pick(d.optJSONObject("text")).trim().takeIf { it.isNotEmpty() }
                        }
                    }
                    return null
                }
                found += Warning(
                    id = a.get("id").toString(),
                    level = level,
                    event = clean(pick(a.optJSONObject("eventDescription") ?: event)),
                    area = clean(pick(a.optJSONObject("areaName"))),
                    start = time(a.optString("approximateStart", "")) ?: now,
                    end = end,
                    summary = text("HAPPENS") ?: text("INCIDENT"),
                )
            }
        }
        return found.sortedWith(compareByDescending<Warning> { it.level }.thenBy { it.start })
    }

    /** Punkten i GeoJSON-ytan (Polygon eller MultiPolygon, longitud först, med hål). */
    private fun inside(geometry: JSONObject, lat: Double, lon: Double): Boolean {
        val coords = geometry.optJSONArray("coordinates") ?: return false
        val polygons = when (geometry.optString("type")) {
            "Polygon" -> listOf(coords)
            "MultiPolygon" -> (0 until coords.length()).map { coords.getJSONArray(it) }
            else -> return false
        }
        for (polygon in polygons) {
            if (polygon.length() == 0 || !inRing(polygon.getJSONArray(0), lat, lon)) continue
            if ((1 until polygon.length()).any { inRing(polygon.getJSONArray(it), lat, lon) }) continue
            return true
        }
        return false
    }

    private fun inRing(ring: JSONArray, lat: Double, lon: Double): Boolean {
        var inside = false
        var j = ring.length() - 1
        for (i in 0 until ring.length()) {
            val xi = ring.getJSONArray(i).getDouble(0)
            val yi = ring.getJSONArray(i).getDouble(1)
            val xj = ring.getJSONArray(j).getDouble(0)
            val yj = ring.getJSONArray(j).getDouble(1)
            if ((yi > lat) != (yj > lat) && lon < (xj - xi) * (lat - yi) / (yj - yi) + xi) inside = !inside
            j = i
        }
        return inside
    }

    /** Dygn från idag till [t]: 0 idag, 1 imorgon … (avrundat kring sommartiden). */
    private fun days(t: Long, now: Long): Long {
        fun date(ms: Long) = Calendar.getInstance().apply {
            timeInMillis = ms
            set(Calendar.HOUR_OF_DAY, 12); set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        return Math.round((date(t) - date(now)) / 86_400_000.0)
    }

    /** "idag", "imorgon" eller veckodagen (på spanska "el lunes", weekday_in). */
    private fun day(t: Long, now: Long, w: Words) = when (days(t, now)) {
        0L -> w.get(R.string.day_today)
        1L -> w.get(R.string.day_tomorrow)
        else -> w.get(R.string.weekday_in, SimpleDateFormat("EEEE", w.locale).format(t))
    }

    /** Som warningTime() i warning_now.dart. */
    fun timeText(warning: Warning, now: Long, w: Words): String {
        val end = warning.end
        if (warning.start <= now) {
            if (end == null) return w.get(R.string.warn_until_further)
            return w.get(R.string.warn_now_until, if (days(end, now) == 0L) w.time(end) else at(end, now, w))
        }
        val text = if (end == null) w.get(R.string.warn_from, at(warning.start, now, w)) else range(warning.start, end, now, w)
        return text.replaceFirstChar { it.uppercase(w.locale) }
    }

    /** "tisdag 00:00", "idag 18:00", med hårda mellanslag som i appen (dag och tid ihop). */
    private fun at(t: Long, now: Long, w: Words) =
        w.get(R.string.warn_day_time, day(t, now, w), w.time(t)).replace(' ', '\u00A0')

    /** "tisdag 00:00 – torsdag 00:00", "idag 18:00–21:00". */
    private fun range(start: Long, end: Long, now: Long, w: Words) =
        if (days(end, now) == days(start, now)) {
            w.get(R.string.warn_range_same_day, at(start, now, w), w.time(end))
        } else {
            w.get(R.string.warn_range, at(start, now, w), at(end, now, w))
        }

    /** "Igen tisdag 00:00 – torsdag 00:00", som warningAgain() i appen; null i ett sträck. */
    fun againText(warning: Warning, now: Long, w: Words): String? {
        val later = warning.spans.drop(1)
        if (later.isEmpty()) return null
        return w.get(
            R.string.warn_again,
            later.joinToString(", ") { (from, to) -> if (to == null) at(from, now, w) else range(from, to, now, w) },
        )
    }

    /** En påhittad gul varning, för att se hur notisen ser ut. */
    fun demo(context: Context) {
        val now = System.currentTimeMillis()
        notify(
            context,
            Warning(
                id = "demo",
                level = 1,
                event = Lang.get(context, R.string.warning_demo_event),
                area = Lang.get(context, R.string.example),
                start = now - 60 * 60_000L,
                end = now + 3 * 60 * 60_000L,
                summary = Lang.get(context, R.string.warning_demo_text),
            ),
            now,
        )
    }

    private fun notify(context: Context, w: Warning, now: Long) {
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, Lang.get(context, R.string.channel_warnings), NotificationManager.IMPORTANCE_HIGH).apply {
                    description = Lang.get(context, R.string.channel_warnings_desc)
                }
            )
        }
        val open = PendingIntent.getActivity(
            context, 3,
            Intent(context, HimlaActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val words = Lang.words(context)
        val line = "${w.area} · ${timeText(w, now, words)}"
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(context)
        }
        builder
            .setSmallIcon(R.drawable.ic_stat_rain)
            .setColor(
                when (w.level) {
                    3 -> 0xFFE0382E.toInt()
                    2 -> 0xFFF08A24.toInt()
                    else -> 0xFFF2C21B.toInt()
                }
            )
            .setContentTitle("${Lang.get(context, w.levelRes)}: ${w.event}")
            .setContentText(line)
            .setStyle(Notification.BigTextStyle().bigText(listOfNotNull(line, againText(w, now, words), w.summary).joinToString("\n")))
            .setContentIntent(open)
            .setAutoCancel(true)
            // Hela varningen på låsskärmen, som regnnotisen (RainCheck.notify).
            .setVisibility(Notification.VISIBILITY_PUBLIC)
        // Ihopslagna: borta när den sista delen är över.
        val end = w.spans.last().second
        if (end != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            builder.setTimeoutAfter(maxOf(end - now, 60_000L))
        }
        // Egen notis per varning (id 1000+), så att flera kan ligga samtidigt.
        // SMHI:s id är tal (samma notis som förut); Workerns är text.
        val n = w.id.toIntOrNull()?.let { Math.floorMod(it, 100_000) } ?: Math.floorMod(w.id.hashCode(), 100_000)
        manager.notify(1000 + n, builder.build())
    }
}
