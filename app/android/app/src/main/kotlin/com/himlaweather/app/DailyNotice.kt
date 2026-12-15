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
import android.os.Build
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.Data
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequest
import androidx.work.OutOfQuotaPolicy
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.TimeUnit
import kotlin.math.abs
import kotlin.math.roundToInt

/**
 * Dagens väder som notis för förmiddagen (06–12), eftermiddagen (12–18) och
 * kvällen med natten (18–07), var för sig i Inställningar, på från början,
 * egen tid för varje. Rubriken "Eskilstuna Förmiddag", texten kort nog att
 * synas hopfälld: "Kall förmiddag, 7° och sol." eller "Kallare än igår, 3°
 * och mulet.", sedan högst en extra mening (frost eller halka, blåst, regn
 * senare, norrsken, fullmåne) och på kvällen morgondagen. Väderbilden till
 * höger är widgetarnas ikon. Under "Tyst på natten" kommer notisen ändå,
 * men utan ljud och vibration (en egen, tyst kanal).
 *
 * En väckarklocka (AlarmManager, även när telefonen sover) per påslagen
 * period: på minuten om användaren gett appen "Alarm och påminnelser"
 * (canExact), annars inexakt, och då ger Android den ett fönster på en timme; vid tiden hämtas prognosen (Open-Meteo, appens 13 modeller,
 * gårdagen med) för platsen regnnotiserna gäller, texten byggs här och notisen visas.
 * Hur larmet blir en notis även när telefonen sparar batteri: onAlarm.
 * Klockorna ställs om när inställningarna sparas och vid varje regnkoll
 * (RainCheck), så att de finns kvar efter en omstart.
 *
 * Exempel från adb: am start -n com.himlaweather.app/.HimlaActivity --es daily_demo evening
 */
object DailyNotice {
    private const val PREFS = "regn" // samma som RainCheck: inställningar och plats
    const val CHANNEL = "dagens"
    const val CHANNEL_QUIET = "dagens-tyst" // under "Tyst på natten": utan ljud
    private const val LATE = 90 * 60_000L // så sent en notis får komma
    private const val TRIES = 3 // larm per notis: det på tiden och två nya
    private const val RETRY = 10 * 60_000L // mellan dem (Android: ~1 per 9 min i djupsömn)
    private const val QUICK = 8_000L // så länge larmet väntar på prognosen
    private const val CACHE = "dagens-prognos.json" // senast hämtade prognosen
    private const val CACHE_AGE = 13 * 3_600_000L // kvällens räcker till morgonen
    private val lock = Any()

    enum class Period(val key: String, val defaultAt: Int, val id: Int) {
        MORNING("dayMorning", 6 * 60, 21),
        MIDDAY("dayMidday", 12 * 60, 22),
        EVENING("dayEvening", 18 * 60, 23),
    }

    /** Notiserna (id) som notisen för [p] tar bort: de andra periodernas. */
    internal fun replaces(p: Period): List<Int> = Period.values().filter { it != p }.map { it.id }

    /**
     * Så länge en notis ligger kvar om ingen ny kommer: kvällens till
     * morgonen, morgonens till kvällen när middagens är avstängd.
     */
    internal const val SHOWN_MS = 12 * 60 * 60_000L

    /** Inställningarnas nycklar och standardvärden (läggs till RainCheck.defaults). */
    val defaults: Map<String, Any> = buildMap {
        // På från början (testarna ska prova dem); appen frågar en gång om
        // tillståndet för larm, och svarar man nej stängs de av.
        for (p in Period.values()) {
            put(p.key, true)
            put("${p.key}At", p.defaultAt)
        }
        // Tipset Norrsken i appen (AppSettings), speglat hit.
        put("dayAurora", true)
    }

    // ------------------------------------------------------------ klockorna

    /** Ställer (eller tar bort) en väckarklocka per period. */
    fun schedule(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        // Före 1.5.1 var de av och sparades så med övriga inställningar: slå
        // på dem en gång, appen frågar sedan (askDailyOnce i appen).
        if (!prefs.getBoolean("dagPaSlagen", false)) {
            prefs.edit().apply { for (p in Period.values()) putBoolean(p.key, true) }
                .putBoolean("dagPaSlagen", true).apply()
        }
        val alarms = context.getSystemService(AlarmManager::class.java)
        for (p in Period.values()) {
            val pending = pendingFor(context, p)
            if (!prefs.getBoolean(p.key, true)) {
                alarms.cancel(pending)
                continue
            }
            val at = next(prefs.getInt("${p.key}At", p.defaultAt), System.currentTimeMillis())
            if (canExact(context)) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            } else {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            }
        }
    }

    /** Får appen ställa larm på minuten? (Före Android 12 alltid.) */
    fun canExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            context.getSystemService(AlarmManager::class.java).canScheduleExactAlarms()

    private fun pendingFor(context: Context, p: Period, attempt: Int = 1) = PendingIntent.getBroadcast(
        // Egen kod för de nya försöken, så att schedule() inte skriver över dem.
        context, if (attempt == 1) p.id else p.id + 100,
        Intent(context, DailyReceiver::class.java).putExtra("period", p.name).putExtra("attempt", attempt),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    /** Nästa gång klockan är [minutes] efter midnatt (telefonens tid). */
    private fun next(minutes: Int, now: Long): Long {
        val cal = Calendar.getInstance().apply {
            timeInMillis = now
            set(Calendar.HOUR_OF_DAY, minutes / 60)
            set(Calendar.MINUTE, minutes % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (cal.timeInMillis <= now) cal.add(Calendar.DAY_OF_MONTH, 1)
        return cal.timeInMillis
    }

    // ------------------------------------------------------------- larmet

    /** När periodens notis skulle ha kommit (idag, eller igår strax efter midnatt). */
    private fun due(prefs: android.content.SharedPreferences, p: Period, now: Long) =
        next(prefs.getInt("${p.key}At", p.defaultAt), now - LATE)

    /**
     * Larmet för [period] har gått, försök [attempt] (1–3). Exakta larm går
     * igenom batterisparandet, jobbkön gör det inte: med Sonys Smart batteri
     * kom kvällsnotisen aldrig (2026-11-12). Därför hämtas prognosen och
     * notisen visas direkt, under de sekunder Android ger efter ett larm.
     * Går det inte: ett nytt larm om tio minuter, och vid sista försöket
     * notisen ur den senast hämtade prognosen (högst 13 timmar gammal).
     * Jobbkön (DailyWorker) får notisen också vid första missen, som förr:
     * den tar vid när nätet kommer om telefonen sover för djupt för att
     * larmen ska få nät (morgonen 2026-11-03 på Pixeln). Den som kommer
     * först visar notisen, den andra ser att den redan kommit.
     */
    fun onAlarm(context: Context, period: Period, attempt: Int) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val retryAt = System.currentTimeMillis() + RETRY
        val last = attempt >= TRIES || retryAt - due(prefs, period, retryAt) > LATE
        if (!run(context, period, quick = true, cached = last)) return
        if (attempt == 1) enqueue(context, period)
        if (!last) {
            val pending = pendingFor(context, period, attempt + 1)
            val alarms = context.getSystemService(AlarmManager::class.java)
            if (canExact(context)) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, retryAt, pending)
            } else {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, retryAt, pending)
            }
            val at = SimpleDateFormat("HH:mm", Locale.ROOT).format(Date(retryAt))
            RainCheck.log(context, "dagens ${period.name}: nytt försök kl. $at")
        }
    }

    /** Lämnar notisen till jobbkön, som väntar in nätet och försöker igen. */
    private fun enqueue(context: Context, period: Period) {
        val request = OneTimeWorkRequest.Builder(DailyWorker::class.java)
            .setInputData(Data.Builder().putString("period", period.name).build())
            .setConstraints(Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build())
            .setBackoffCriteria(BackoffPolicy.LINEAR, 2, TimeUnit.MINUTES)
            .apply {
                // Före Android 12 kräver "expedited" en förgrundsnotis.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    setExpedited(OutOfQuotaPolicy.RUN_AS_NON_EXPEDITED_WORK_REQUEST)
                }
            }
            .build()
        WorkManager.getInstance(context)
            .enqueueUniqueWork("dagens-${period.name}", ExistingWorkPolicy.REPLACE, request)
    }

    // ---------------------------------------------------------------- körning

    /**
     * Notisen för [period]; [demo] visar den direkt, även om den redan kommit.
     * [quick]: larmet väntar, så prognosen får bara några sekunder. [cached]:
     * går den inte att hämta, ta den senast hämtade om den räcker.
     * Svarar true när prognosen inte gick att hämta och det är värt att
     * försöka igen; notisen räknas som skickad först när den visats, så att
     * ett misslyckat försök inte stänger dagen. Ett i taget: larmet och
     * jobbkön kan komma samtidigt.
     */
    fun run(
        context: Context, period: Period, demo: Boolean = false, quick: Boolean = false, cached: Boolean = false,
    ): Boolean = synchronized(lock) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        val today = SimpleDateFormat("yyyyMMdd", Locale.ROOT).format(Date(now))
        val sentKey = "dagSkickad-${period.name}"
        if (!demo) {
            if (!prefs.getBoolean(period.key, true)) return false
            // En per period och dag, och inte flera timmar för sent (telefonen
            // var avstängd).
            if (prefs.getString(sentKey, null) == today) return false
            if (now - due(prefs, period, now) > LATE) {
                RainCheck.log(context, "dagens ${period.name}: för sent")
                return false
            }
        }
        // Följ med i bakgrunden: dagens väder där man är just nu (sommarhuset,
        // hotellet), inte där appen senast öppnades (användarens beslut
        // 2026-11-23). Vid larmet ([quick]) bara den senast kända positionen.
        if (!demo) runCatching { Follow.update(context, quick = quick) { RainCheck.log(context, it) } }
        val lat = prefs.getFloat("lat", Float.NaN).toDouble()
        val lon = prefs.getFloat("lon", Float.NaN).toDouble()
        if (lat.isNaN()) {
            RainCheck.log(context, "dagens ${period.name}: ingen plats")
            return false
        }
        val deadline = if (quick) now + QUICK else null
        var cacheAge: Long? = null // timmar, när prognosen är den sparade
        var hours = download(lat, lon, deadline)?.let { body ->
            saveCache(context, lat, lon, now, body)
            runCatching { parse(body, now) }.getOrNull()
        }
        if (hours == null && cached) {
            readCache(context, period, lat, lon, now)?.let { (h, age) ->
                hours = h
                cacheAge = age / 3_600_000L
            }
        }
        val all = hours
        if (all == null) {
            RainCheck.log(context, "dagens ${period.name}: prognosen gick inte att hämta")
            return !demo
        }
        // Norrskenet bara om det finns tid kvar (larmet) och nät (inte ur sparat).
        val aurora = if (period == Period.EVENING && prefs.getBoolean("dayAurora", true) && cacheAge == null &&
            (deadline == null || deadline - System.currentTimeMillis() > 2_000)
        ) {
            runCatching {
                val (connect, read) = timeouts(deadline)
                auroraKp(connect, read)
            }.getOrNull()
        } else null
        val words = Lang.words(context)
        val notice = build(period, all, now, lat, aurora, words, windUnit(context))
        if (notice != null) {
            notify(
                context, period, title(period, placeName(context, lat, lon), words), notice.text,
                HomeWidgets.icon(context, notice.icon), silent = RainCheck.quiet(prefs),
            )
        }
        if (!demo) prefs.edit().putString(sentKey, today).apply()
        RainCheck.log(
            context,
            "dagens ${period.name}: ${if (notice != null) "visad" else "inget att säga"}" +
                (cacheAge?.let { " ur sparad prognos ($it h)" } ?: ""),
        )
        return false
    }

    /** Uppkoppling och läsning: 15 s var, eller det som är kvar till [deadline]. */
    private fun timeouts(deadline: Long?): Pair<Int, Int> {
        if (deadline == null) return 15_000 to 15_000
        val left = (deadline - System.currentTimeMillis()).coerceAtLeast(1_000L).toInt()
        return minOf(4_000, left) to left
    }

    /**
     * Prognosen som text, null om den inte gick att hämta. Utan [deadline]
     * (jobbkön, demon) ett nytt försök efter 15 s om nätet inte hunnit vakna;
     * med (larmet) nya försök tätt fram till den.
     */
    private fun download(lat: Double, lon: Double, deadline: Long?): String? {
        val url = forecastUrl(lat, lon)
        if (deadline == null) {
            return runCatching { get(url) }.getOrNull()
                ?: runCatching { Thread.sleep(15_000); get(url) }.getOrNull()
        }
        while (deadline - System.currentTimeMillis() >= 1_500) {
            val (connect, read) = timeouts(deadline)
            runCatching { return get(url, connect, read) }
            Thread.sleep(1_500)
        }
        return null
    }

    // -------------------------------------------------- den sparade prognosen

    /** Sparar prognosen (Open-Meteos svar) till nästa gång nätet inte svarar. */
    private fun saveCache(context: Context, lat: Double, lon: Double, now: Long, body: String) {
        runCatching {
            File(context.filesDir, CACHE).writeText(
                JSONObject().put("fetched", now).put("lat", lat).put("lon", lon).put("body", body).toString()
            )
        }
    }

    /**
     * Den sparade prognosen och hur gammal den är, om den gäller samma plats,
     * är högst 13 timmar gammal och har periodens timmar. Dagarna räknas om
     * från nu: kvällens "imorgon" är morgonens "idag".
     */
    private fun readCache(context: Context, period: Period, lat: Double, lon: Double, now: Long): Pair<List<Hour>, Long>? =
        runCatching {
            val o = JSONObject(File(context.filesDir, CACHE).readText())
            val age = now - o.getLong("fetched")
            if (age < 0 || age > CACHE_AGE) return null
            if (abs(o.getDouble("lat") - lat) > 0.05 || abs(o.getDouble("lon") - lon) > 0.05) return null
            val hours = parse(o.getString("body"), now)
            if (hoursFor(period, hours).isEmpty()) null else hours to age
        }.getOrNull()

    /** Appens vindenhet (widget.json "wind"), m/s om den saknas. */
    private fun windUnit(context: Context): String = runCatching {
        JSONObject(File(context.filesDir, "widget.json").readText()).optString("wind", "ms")
    }.getOrDefault("ms")

    /**
     * Ortnamnet appen senast visade för platsen (widget.json), om det är
     * samma ställe; annars det Följ med i bakgrunden slog upp (Follow.kt).
     */
    private fun placeName(context: Context, lat: Double, lon: Double): String? = runCatching {
        val o = JSONObject(File(context.filesDir, "widget.json").readText())
        if (abs(o.getDouble("lat") - lat) < 0.05 && abs(o.getDouble("lon") - lon) < 0.05) {
            // placeKnown: falskt när appen bara visar sitt ord för platsen
            // (innan ortnamnet hittats); äldre widget.json saknar det.
            o.optString("place").takeIf { it.isNotBlank() && o.optBoolean("placeKnown", it != "Din plats") }
        } else null
    }.getOrNull() ?: Follow.savedName(context, lat, lon)

    private fun title(p: Period, place: String?, w: Words): String {
        val name = w.get(
            when (p) {
                Period.MORNING -> R.string.dn_period_morning
                Period.MIDDAY -> R.string.dn_period_midday
                Period.EVENING -> R.string.dn_period_evening
            },
        )
        return if (place != null) w.get(R.string.dn_title, place, name) else name
    }

    // ------------------------------------------------------------- prognosen

    /** En timme i platsens tid: [hour] 0–23, [day] −1 igår, 0 idag, 1 imorgon. */
    class Hour(
        val day: Int,
        val hour: Int,
        val temp: Double,
        val mm: Double,
        val chance: Int,
        val code: Int,
        val gust: Double,
        val cloud: Int,
        val isDay: Boolean,
        val time: Long,
    ) {
        val wet get() = mm >= 0.2 && chance >= 40 || mm >= 0.5
        val snow get() = code in setOf(71, 73, 75, 77, 85, 86) || (wet && temp <= 0.5)
    }

    /** Samma modeller som appen (open_meteo.dart), så att notisen säger samma sak som appen. */
    private val MODELS = listOf(
        "ecmwf_ifs025", "ecmwf_aifs025_single", "icon_global", "icon_eu", "gfs_global",
        "meteofrance_arpege_europe", "ukmo_global_deterministic_10km", "metno_nordic",
        "dmi_harmonie_arome_europe", "knmi_harmonie_arome_europe", "gem_global", "jma_gsm",
        "cma_grapes_global",
    )

    private fun median(xs: List<Double>): Double {
        val s = xs.sorted()
        return if (s.size % 2 == 1) s[s.size / 2] else (s[s.size / 2 - 1] + s[s.size / 2]) / 2
    }

    /**
     * Timmarna igår, idag och imorgon, ihopvägda som i appen (blend.dart):
     * temperaturen och byarna i medel, regnet och molnen som median (en
     * modell som ensam säger mulet ska inte göra förmiddagen mulen), chansen
     * som andelen modeller med regn, åska och dimma efter andelen modeller.
     */
    private fun forecastUrl(lat: Double, lon: Double) =
        "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon" +
            "&hourly=temperature_2m,precipitation,snowfall,weather_code,wind_gusts_10m,cloud_cover,is_day" +
            "&models=${MODELS.joinToString(",")}&past_days=1&forecast_days=2" +
            "&timezone=auto&timeformat=unixtime&wind_speed_unit=ms"

    /** Open-Meteos svar ([body]) som timmar, med dagarna räknade från [now]. */
    internal fun parse(body: String, now: Long): List<Hour> {
        val o = JSONObject(body)
        val offset = o.optLong("utc_offset_seconds") * 1000
        val h = o.getJSONObject("hourly")
        val times = h.getJSONArray("time")
        fun values(key: String, i: Int) = MODELS.mapNotNull { m ->
            h.optJSONArray("${key}_$m")?.let { if (it.isNull(i)) null else it.optDouble(i).takeIf { v -> !v.isNaN() } }
        }
        val utc = TimeZone.getTimeZone("UTC")
        val todayStart = Calendar.getInstance(utc).apply {
            timeInMillis = now + offset
            set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        return (0 until times.length()).mapNotNull { i ->
            val t = times.getLong(i) * 1000
            val local = t + offset
            val temps = values("temperature_2m", i)
            if (temps.isEmpty()) return@mapNotNull null
            // Regnet, snöfallet, byarna och åskan gäller timmen FÖRE tiden hos
            // Open-Meteo; timmen märks med sin start (14 = 14–15), så de tas
            // från nästa tid (som open_meteo.dart, precedingHour). Dimman
            // och molnen gäller tiden själv.
            val j = minOf(i + 1, times.length() - 1)
            val precip = values("precipitation", j)
            val snowfall = values("snowfall", j)
            val codes = values("weather_code", i).map { it.toInt() }
            val hourCodes = values("weather_code", j).map { it.toInt() }
            val raining = precip.count { it >= 0.1 }
            fun share(xs: List<Int>, test: (Int) -> Boolean) =
                if (xs.isEmpty()) 0.0 else xs.count(test).toDouble() / xs.size
            val snowy = raining > 0 && snowfall.count { it > 0 } * 2 >= raining
            val code = when {
                share(hourCodes) { it >= 95 } >= 0.3 -> 95
                snowy -> 73
                share(codes) { it == 45 || it == 48 } >= 0.5 -> 45
                else -> 0
            }
            val dayIndex = Math.floorDiv(local - todayStart, 86_400_000L).toInt()
            Hour(
                day = dayIndex,
                hour = ((local - todayStart - dayIndex * 86_400_000L) / 3_600_000L).toInt(),
                temp = temps.average(),
                mm = if (precip.isEmpty()) 0.0 else median(precip),
                chance = if (precip.isEmpty()) 0 else raining * 100 / precip.size,
                code = code,
                gust = values("wind_gusts_10m", j).ifEmpty { listOf(0.0) }.average(),
                cloud = values("cloud_cover", i).ifEmpty { listOf(50.0) }.let { median(it).roundToInt() },
                isDay = values("is_day", i).firstOrNull() == 1.0,
                time = t,
            )
        }
    }

    /** Högsta Kp per tretimmarsperiod (NOAA), som i appen (aurora.dart). */
    private fun auroraKp(connect: Int, read: Int): List<Pair<Long, Double>> {
        val rows = JSONArray(get("https://services.swpc.noaa.gov/products/noaa-planetary-k-index-forecast.json", connect, read))
        val parse = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.ROOT).apply { timeZone = TimeZone.getTimeZone("UTC") }
        return (0 until rows.length()).mapNotNull { i ->
            val row = rows.optJSONObject(i) ?: return@mapNotNull null
            val t = runCatching { parse.parse(row.getString("time_tag"))!!.time }.getOrNull() ?: return@mapNotNull null
            val kp = row.optDouble("kp", Double.NaN).takeIf { !it.isNaN() } ?: return@mapNotNull null
            t to kp
        }
    }

    private fun get(url: String, connect: Int = 15_000, read: Int = 15_000): String {
        val conn = URL(url).openConnection() as HttpURLConnection
        conn.setRequestProperty("User-Agent", "HimlaVader/1.0 https://himlaweather.com")
        conn.connectTimeout = connect
        conn.readTimeout = read
        try {
            if (conn.responseCode != 200) throw java.io.IOException("svarade ${conn.responseCode}")
            return conn.inputStream.bufferedReader().readText()
        } finally {
            conn.disconnect()
        }
    }

    // ---------------------------------------------------------------- texten
    //
    // Samma mönster i alla tre, kort nog att synas hopfällt: först hur det
    // känns eller jämfört med igår, sedan temperaturen och vädret ("Kall
    // förmiddag, 7° och sol." / "Kallare än igår, 3° och mulet."), sedan
    // högst en extra mening om något är viktigt. På kvällen sist morgondagen.

    private fun deg(t: Double): String {
        val r = HomeWidgets.whole(t)
        return if (r < 0) "−${-r}°" else "$r°"
    }

    /**
     * "Kallare än igår" / "Varmare än igår" på två graders marginal, annars
     * hur det känns: "Kall förmiddag", "Sval kväll". [now] och [then] är
     * dagens högsta (kvällens lägsta) och gårdagens för samma timmar.
     */
    internal fun opening(p: Period, now: Double, then: Double?, w: Words): String {
        if (then != null && now - then >= 2) return w.get(R.string.dn_warmer)
        if (then != null && now - then <= -2) return w.get(R.string.dn_colder)
        // Dagen efter högsta temperaturen, kvällen efter natten lägsta;
        // 0 kall, 1 sval, 2 mild, 3 varm.
        val feel = if (p == Period.EVENING) {
            when {
                now < 1 -> 0
                now < 8 -> 1
                now < 15 -> 2
                else -> 3
            }
        } else {
            when {
                now < 8 -> 0
                now < 14 -> 1
                now < 22 -> 2
                else -> 3
            }
        }
        // Hela fraser: adjektivet böjs efter ordet på en del språk.
        val phrases = when (p) {
            Period.MORNING -> listOf(R.string.dn_cold_morning, R.string.dn_cool_morning, R.string.dn_mild_morning, R.string.dn_warm_morning)
            Period.MIDDAY -> listOf(R.string.dn_cold_midday, R.string.dn_cool_midday, R.string.dn_mild_midday, R.string.dn_warm_midday)
            Period.EVENING -> listOf(R.string.dn_cold_evening, R.string.dn_cool_evening, R.string.dn_mild_evening, R.string.dn_warm_evening)
        }
        return w.get(phrases[feel])
    }

    /** Hur timmarna ser ut: molnen, nederbörden, natt; samma som widgetarnas ikoner. */
    internal class Sky(val cover: Int, val fall: Int, val night: Boolean, val thunder: Boolean, val fog: Boolean) {
        /** Ikonens namn, som HomeWidgets.Look.key och iconKey() i appen. */
        val key get() = "$cover$fall${if (night) 1 else 0}${if (thunder) 1 else 0}${if (fog) 1 else 0}"
    }

    internal fun sky(hours: List<Hour>): Sky {
        val cloud = hours.map { it.cloud }.average()
        val cover = when {
            cloud < 25 -> 0
            cloud < 65 -> 1
            cloud < 90 -> 2
            else -> 3
        }
        val wet = hours.filter { it.wet }
        val fall = when {
            wet.isEmpty() -> 0
            wet.count { it.snow } * 10 >= wet.size * 7 -> 4
            wet.count { it.snow } * 10 >= wet.size * 3 -> 3
            hours.sumOf { it.mm } < 2 -> 1
            else -> 2
        }
        return Sky(
            cover, fall,
            night = hours.count { !it.isDay } * 2 > hours.size,
            thunder = hours.any { it.code in 95..99 },
            fog = fall == 0 && hours.count { it.code in 45..48 } * 2 >= hours.size,
        )
    }

    /** Vädret i ett ord: "sol", "halvklart", "regn" (utan tid). */
    internal fun weatherWord(hours: List<Hour>, w: Words): String {
        val s = sky(hours)
        return w.get(
            when {
                s.fall == 0 && s.fog -> R.string.dn_w_fog
                s.fall == 0 && s.cover == 0 -> if (s.night) R.string.dn_w_clear else R.string.dn_w_sun
                s.fall == 0 && s.cover == 1 -> R.string.dn_w_partly
                s.fall == 0 && s.cover == 2 -> R.string.dn_w_mostly
                s.fall == 0 -> R.string.dn_w_overcast
                s.thunder -> R.string.dn_w_thunder
                s.fall == 4 -> R.string.dn_w_snow
                s.fall == 3 -> R.string.dn_w_sleet
                else -> R.string.dn_w_rain
            },
        )
    }

    /** Vädret i ord, efter temperaturen: "sol", "halvklart", "regn från kl. 15". */
    internal fun weather(hours: List<Hour>, w: Words): String {
        val word = weatherWord(hours, w)
        if (sky(hours).fall == 0) return word
        val first = hours.indexOfFirst { it.wet }
        val last = hours.indexOfLast { it.wet }
        return when {
            // Större delen av tiden, eller utspritt: bara ordet.
            hours.count { it.wet } * 3 >= hours.size * 2 -> word
            first > 0 -> w.get(R.string.dn_w_from, word, w.hour(hours[first].hour % 24))
            last + 1 < hours.size -> w.get(R.string.dn_w_until, word, w.hour(hours[last + 1].hour % 24))
            else -> word
        }
    }

    /** "Regn från kl. 16." senare (efter perioden); null om det är uppehåll. */
    private fun later(hours: List<Hour>, w: Words): String? {
        val first = hours.firstOrNull { it.wet } ?: return null
        val wet = hours.filter { it.wet }
        val id = when {
            hours.any { it.code in 95..99 } -> R.string.dn_later_thunder
            wet.count { it.snow } * 2 >= wet.size -> R.string.dn_later_snow
            else -> R.string.dn_later_rain
        }
        return w.get(id, w.hour(first.hour % 24))
    }

    private fun windy(hours: List<Hour>, w: Words, unit: String): String? {
        val gust = hours.maxOfOrNull { it.gust } ?: return null
        return when {
            gust >= 21 -> w.get(R.string.dn_gusts_hard, Wind.text(gust, unit))
            gust >= 14 -> w.get(R.string.dn_gusts, Wind.text(gust, unit))
            else -> null
        }
    }

    private fun window(all: List<Hour>, day: Int, from: Int, to: Int) =
        all.filter { (it.day == day && it.hour >= from && it.hour < to.coerceAtMost(24)) || (to > 24 && it.day == day + 1 && it.hour < to - 24) }

    /** Timmarna notisen gäller: förmiddagen 06–12, eftermiddagen 12–18, kvällen och natten 18–07. */
    internal fun hoursFor(p: Period, all: List<Hour>, day: Int = 0) = when (p) {
        Period.MORNING -> window(all, day, 6, 12)
        Period.MIDDAY -> window(all, day, 12, 18)
        Period.EVENING -> window(all, day, 18, 31)
    }

    /** Text och ikon för perioden; null om prognosen saknar timmarna. */
    class Notice(val text: String, val icon: String)

    /** [wind]: appens vindenhet ("ms", "kmh", "mph"). */
    fun build(
        p: Period, all: List<Hour>, now: Long, lat: Double, aurora: List<Pair<Long, Double>>?, w: Words,
        wind: String = "ms",
    ): Notice? {
        val hours = hoursFor(p, all)
        if (hours.isEmpty()) return null
        val before = hoursFor(p, all, -1).takeIf { it.size * 2 >= hours.size }
        // Dagen: högsta; kvällen och natten: lägsta.
        fun main(h: List<Hour>) = if (p == Period.EVENING) h.minOf { it.temp } else h.maxOf { it.temp }
        val temp = main(hours)
        val parts = mutableListOf(w.get(R.string.dn_main, opening(p, temp, before?.let { main(it) }, w), deg(temp), weather(hours, w)))
        // Högst en extra mening, den viktigaste.
        val extra: String? = when (p) {
            Period.MORNING -> {
                val night = window(all, 0, 0, 7)
                val frost = night.isNotEmpty() && night.minOf { it.temp } <= 0
                val slippery = frost && (night.any { it.wet } || window(all, -1, 18, 24).any { it.wet })
                when {
                    slippery -> w.get(R.string.dn_slippery)
                    frost -> w.get(R.string.dn_frost_was)
                    else -> windy(hours, w, wind) ?: if (sky(hours).fall == 0) later(window(all, 0, 12, 21), w) else null
                }
            }
            Period.MIDDAY -> windy(hours, w, wind) ?: if (sky(hours).fall == 0) later(window(all, 0, 18, 23), w) else null
            Period.EVENING -> {
                val auroraText = if (aurora != null && lat >= 55) {
                    val need = kpNeeded(lat)
                    // Mörka, klara timmar i natt med tillräckligt högt Kp (som appens tips).
                    val best = hours.filter { !it.isDay && it.cloud < 40 }.maxOfOrNull { h ->
                        aurora.filter { (t, _) -> t < h.time + 3_600_000L && t + 3 * 3_600_000L > h.time }
                            .maxOfOrNull { it.second } ?: 0.0
                    } ?: 0.0
                    if (best >= need) w.get(R.string.dn_aurora, best.roundToInt()) else null
                } else null
                val evening = window(all, 0, 18, 24)
                val clearish = evening.isNotEmpty() && evening.map { it.cloud }.average() < 60
                when {
                    temp <= 0 -> w.get(if (hours.any { it.wet }) R.string.dn_slippery_tonight else R.string.dn_frost_tonight)
                    else -> windy(hours, w, wind) ?: auroraText ?: moonWord(now)?.takeIf { clearish }?.let { w.get(it) }
                }
            }
        }
        extra?.let { parts += it }
        if (p == Period.EVENING) {
            val tomorrow = window(all, 1, 7, 21)
            if (tomorrow.isNotEmpty()) {
                val wet = tomorrow.filter { it.wet }
                val what = when {
                    wet.isEmpty() -> weatherWord(window(all, 1, 9, 18).ifEmpty { tomorrow }, w)
                    wet.count { it.snow } * 2 >= wet.size -> w.get(R.string.dn_w_snow)
                    else -> w.get(R.string.dn_w_rain)
                }
                parts += w.get(R.string.dn_tomorrow, deg(tomorrow.maxOf { it.temp }), what)
            }
        }
        return Notice(parts.joinToString(" "), sky(hours).key)
    }

    /** Som kpNeeded() i appen (aurora.dart). */
    private fun kpNeeded(lat: Double) = when {
        lat >= 67 -> 2.0
        lat >= 64 -> 3.0
        lat >= 61 -> 4.0
        lat >= 58 -> 5.0
        else -> 6.0
    }

    /** "Fullmåne ikväll." eller "Nymåne ikväll." (inom ett halvt dygn), som moonPhase() i appen. */
    private fun moonWord(now: Long): Int? {
        val synodic = 29.530588853
        val known = 947_182_440_000L // nymåne 2000-01-06 18:14 UTC
        val tonight = now + 4 * 3_600_000L
        val days = (tonight - known) / 86_400_000.0
        val f = ((days / synodic) % 1 + 1) % 1
        val off = 0.5 / synodic // ett halvt dygn i fas
        return when {
            abs(f - 0.5) < off -> R.string.dn_full_moon
            f < off || f > 1 - off -> R.string.dn_new_moon
            else -> null
        }
    }

    // ---------------------------------------------------------------- notisen

    private fun notify(context: Context, p: Period, title: String, text: String, icon: Bitmap?, silent: Boolean) {
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, Lang.get(context, R.string.channel_daily), NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = Lang.get(context, R.string.channel_daily_desc)
                }
            )
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_QUIET, Lang.get(context, R.string.channel_daily_quiet), NotificationManager.IMPORTANCE_LOW).apply {
                    description = Lang.get(context, R.string.channel_daily_quiet_desc)
                }
            )
        }
        val channel = if (silent) CHANNEL_QUIET else CHANNEL
        val open = PendingIntent.getActivity(
            context, 0,
            Intent(context, HimlaActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, channel).setTimeoutAfter(SHOWN_MS)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(context)
        }
        // Den nya ersätter de andra periodernas: morgonens prognos låg annars
        // kvar bredvid kvällens tills man tog bort den själv.
        for (id in replaces(p)) manager.cancel(id)
        manager.notify(
            p.id,
            builder
                .setSmallIcon(R.drawable.ic_stat_rain)
                .setColor(0xFF3B79D6.toInt())
                .setContentTitle(title)
                .setContentText(text)
                .setStyle(Notification.BigTextStyle().bigText(text))
                // Väderbilden till höger; samma ikoner som widgetarna (appen ritar dem).
                .apply { if (icon != null) setLargeIcon(icon) }
                .setContentIntent(open)
                .setAutoCancel(true)
                // Hela notisen på låsskärmen, som regnnotisen (RainCheck.notify).
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .build(),
        )
    }
}

/** Väckarklockan för en period: ställer nästa och visar notisen (DailyNotice.onAlarm). */
class DailyReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        DailyNotice.schedule(app)
        val period = runCatching { DailyNotice.Period.valueOf(intent.getStringExtra("period") ?: "") }.getOrNull()
            ?: return
        val attempt = intent.getIntExtra("attempt", 1)
        // goAsync: hämtningen får gå klart i en egen tråd medan Android
        // fortfarande räknar larmet som pågående (nätet är öppet då).
        val pending = goAsync()
        Thread {
            try {
                DailyNotice.onAlarm(app, period, attempt)
            } catch (e: Exception) {
                RainCheck.log(app, "dagens ${period.name}: fel vid larmet: ${e.javaClass.simpleName}")
            } finally {
                pending.finish()
            }
        }.start()
    }
}

/** Dagens notis för en period, med nät; nya försök i upp till en dryg halvtimme. */
class DailyWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    override fun doWork(): Result {
        val period = runCatching { DailyNotice.Period.valueOf(inputData.getString("period") ?: "") }
            .getOrNull() ?: return Result.success()
        // Sista försöket tar den sparade prognosen om nätet inte svarar.
        val last = runAttemptCount >= 5
        val again = DailyNotice.run(applicationContext, period, cached = last)
        return if (again && !last) Result.retry() else Result.success()
    }
}
