package com.himlaweather.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.os.PowerManager
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequest
import androidx.work.PeriodicWorkRequest
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.net.InetAddress
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.TimeUnit
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sqrt

/**
 * Regnnotiserna: MET Norways nowcast (radar, 5-min steg, ~2 h) för platsen
 * där appen senast öppnades (eller där telefonen är, med Följ med i
 * bakgrunden, Follow.kt). Kollen körs var 15:e minut men radarn hämtas
 * (via Workern, som räknar anrop) bara så ofta som behövs, se fetchEvery:
 * var 15:e minut när regn är nära, en gång i timmen när prognosen är torr
 * och var 90:e minut kl. 00–05.
 *   - Regnvarning: börjar det regna inom ungefär en halvtimme kommer en
 *     notis med en mening ("Lätt regn om 15 min") och en stapelbild. En per
 *     regnomgång (inte igen förrän en halvtimme efter att regnet väntas
 *     sluta, och inte mitt i ett långt regn).
 *   - Snart uppehåll: när det regnar och slutar inom en halvtimme.
 *   - Däckpåminnelse: en vecka innan däckreglerna gäller (remindTyres).
 *   - Vädervarningar från SMHI (WarningCheck).
 *   - Hemskärmens widgetar ritas om efter varje kontroll (HomeWidgets).
 * Medan det regnar eller regn är nära kollar den var 10:e minut. Ett
 * uppehåll är minst 15 minuter torrt; kortare glapp hör till samma regn.
 * Kontrollerna körs både av jobbkön (RainWorker) och av en väckarklocka
 * (RainReceiver, arm): jobbkön skjuts upp när telefonen ligger still
 * (Doze; regnloggen på Pixeln 20–24 nov: 26 glapp över en timme, dagtid
 * upp till två), larm som får gå i djupsömnen gör det inte.
 * Snö eller snöblandat avgörs av temperaturen.
 * Båda går att stänga av, och nätterna kan vara tysta (inställningarna i
 * appen, kanalen "vader/rain" i HimlaActivity).
 *
 * Texterna är samma regler som Nowcast.text() i lib/data/nowcast.dart.
 *
 * Utanför Norden når inte radarn. I Centraleuropa (ICON-D2) och Frankrike
 * (AROME) används i stället Open-Meteos 15-minutersprognos: bara riktigt
 * regn (HEAVIER), notisen en halvtimme tidigare (EARLIER) eftersom
 * prognosen kan slå fel på tiden, och texten säger att det är en prognos.
 * Övriga länder: inga regnnotiser (bara utjämnade timvärden, för osäkert).
 */
object RainCheck {
    private const val PREFS = "regn"
    const val CHANNEL = "regn"
    const val CHANNEL_STOP = "uppehall"
    const val CHANNEL_REMIND = "paminnelser"
    private const val WORK = "regn"
    private const val WORK_SOON = "regn-snart"
    private const val GAP = 3 // torra steg i rad (15 min) som räknas som uppehåll
    private const val RAIN = 0.1 // mm/h
    private const val HEAVIER = 0.5 // mm/h: "bara regn", inte dugg
    private const val STEP = 5 * 60_000L
    private const val EARLIER = 30 // min: prognosens notis kommer så mycket tidigare

    /**
     * Minuter mellan radarhämtningarna i bakgrunden; 0: varje kontroll.
     * Varje hämtning är ett anrop till Workern, och de flesta kommer härifrån
     * (~96 om dygnet med hämtning var 15:e minut). Användarens beslut
     * 2026-11-09:
     *   - kl. 00–05 var 90:e minut, oavsett väder (få är ute då);
     *   - när det inte regnar, radarn inte såg regn på väg och prognosen är
     *     torr de närmaste 3 timmarna en gång i timmen (en skur ingen modell
     *     såg kan då få en sen notis);
     *   - annars varje kontroll (15 min, 10 när det regnar).
     */
    fun fetchEvery(hour: Int, wet: Boolean, dryAhead: Boolean): Int = when {
        hour < 5 -> 90
        !wet && dryAhead -> 60
        else -> 0
    }

    // ------------------------------------------------------- väckarklockan

    private const val ALARM = 41 // PendingIntent-kod för RainReceiver
    private const val EVERY = 15 * 60_000L
    private const val SOON = 10 * 60_000L
    private const val RECENT = 5 * 60_000L // kollat så nyligen: hoppa över
    private val lock = Any()

    /**
     * En kontroll från jobbkön eller larmet. Båda kan komma nästan samtidigt;
     * då gör bara den första kontrollen (låset, så att ingen notis kommer
     * två gånger). [force]: platsen har just bytts (Följ med).
     */
    fun check(context: Context, fromAlarm: Boolean = false, force: Boolean = false) = synchronized(lock) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        if (!force && now - prefs.getLong("kollad", 0) in 0L until RECENT) return@synchronized
        prefs.edit().putLong("kollad", now).apply()
        run(context, tag = if (fromAlarm) "larm: " else "")
    }

    /**
     * Ställer nästa larm (RainReceiver): var 15:e minut, var 10:e när regn
     * är nära, och så att kollen kommer när radarns regn är inom
     * varningsavståndet (regn_varna, run). Under tyst tid: när den slutar.
     * Larm som får gå i djupsömnen räknas inte mot gränserna för appar som
     * används sällan, högst 72 i timmen (AlarmManagerService i AOSP).
     */
    fun arm(context: Context) {
        // Andra appars positioner (Follow.listen) ställs om här också.
        runCatching { Follow.listen(context) }
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val pending = PendingIntent.getBroadcast(
            context, ALARM, Intent(context, RainReceiver::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        // Följ med och widgetar: larmet flyttar widgetarna efter även när
        // notiserna är av (RainReceiver).
        val on = prefs.getBoolean("rain", true) || prefs.getBoolean("stop", true) ||
            (Follow.on(context) && HomeWidgets.any(context))
        if (!on || prefs.getFloat("lat", Float.NaN).isNaN()) {
            alarms.cancel(pending)
            return
        }
        val now = System.currentTimeMillis()
        val quietEnd = if (quiet(prefs)) nextMinuteOfDay(now, prefs.getInt("quietTo", 7 * 60)) else null
        val at = nextAlarm(now, prefs.getLong("regn_varna", 0), quietEnd)
        val exact = DailyNotice.canExact(context) && runCatching {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
        }.isSuccess
        if (!exact) alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, inexactAt(now, at), pending)
    }

    /**
     * När nästa larm ska gå, efter en kontroll kl. [now]. [warnAt]: då regnet
     * radarn såg är så nära att varningen ska komma (0: inget regn); ett
     * gammalt värde (mer än en timme) räknas inte. [quietEnd]: tyst till dess.
     */
    internal fun nextAlarm(now: Long, warnAt: Long, quietEnd: Long?): Long {
        if (quietEnd != null) return quietEnd
        if (warnAt <= 0 || warnAt < now - 60 * 60_000L) return now + EVERY
        return warnAt.coerceIn(now + SOON, now + EVERY)
    }

    /**
     * Ett larm utan exakt tid kan komma upp till 75 % av väntetiden för sent
     * (högst en timme; maxTriggerTime i AlarmManagerService). Det ställs
     * därför så tidigt att det kommer senast [at] (en halv minut hit eller
     * dit), men inte före 6 minuter (då hoppar check() inte över det).
     */
    internal fun inexactAt(now: Long, at: Long): Long {
        val ahead = at - now
        if (ahead > 105 * 60_000L) return at - 60 * 60_000L
        return now + maxOf(ahead * 4 / 7, minOf(ahead, 6 * 60_000L))
    }

    /** Nästa gång klockan är [minutes] efter midnatt (telefonens tid). */
    internal fun nextMinuteOfDay(now: Long, minutes: Int): Long {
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

    class Step(val time: Long, val rate: Double)

    class Nowcast(
        val updated: Long,
        val steps: List<Step>,
        val coverage: Boolean,
        val temperature: Double?,
        /** Open-Meteos modellprognos, inte radar. */
        val forecast: Boolean = false,
    ) {
        fun from(now: Long) = steps.filter { it.time >= now - STEP }
    }

    /** Inställningarna i appen: nycklar och standardvärden. */
    val defaults = mapOf<String, Any>(
        "rain" to true,
        "stop" to true,
        "quiet" to true,
        "quietFrom" to 22 * 60,
        "quietTo" to 7 * 60,
        // Känslighet: även lätt regn och dugg, eller bara regn (≥ 0,5 mm/h).
        "light" to true,
        // Hur långt innan, i minuter: 15, 30 eller 60.
        "lead" to 15,
        // Däckpåminnelse en vecka innan reglerna gäller där man är (Tyres).
        "tyres" to true,
        // Däckreglerna där man är, från appen (country.dart): "se", "no",
        // "noNorth", "dk", "fi" eller tomt (inget av länderna).
        "land" to "",
        // Notis när SMHI varnar där man är (WarningCheck).
        "warnings" to true,
        // Appens språk, upplöst i Dart (Lang.kt).
        "sprak" to "sv",
        // Klockan på engelska: system (telefonens), 24 eller 12 (Lang.use24).
        "klocka" to "system",
        // Temperaturen i statusfältet (StatusTemp), av från början.
        StatusTemp.KEY to false,
    ) + DailyNotice.defaults

    fun settings(context: Context): Map<String, Any> {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val manager = context.getSystemService(NotificationManager::class.java)
        return defaults.mapValues { (key, default) ->
            when (default) {
                is Boolean -> prefs.getBoolean(key, default)
                is String -> prefs.getString(key, default) ?: default
                else -> prefs.getInt(key, default as Int)
            }
        } + ("allowed" to manager.areNotificationsEnabled()) + ("exact" to DailyNotice.canExact(context)) +
            ("optimized" to optimized(context))
    }

    /** Batterioptimerar telefonen appen? Då kan bakgrundsjobben hållas tillbaka. */
    private fun optimized(context: Context): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            !context.getSystemService(android.os.PowerManager::class.java)
                .isIgnoringBatteryOptimizations(context.packageName)

    fun saveSettings(context: Context, values: Map<*, *>) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val lang = prefs.getString("sprak", null)
        val edit = prefs.edit()
        for ((key, default) in defaults) {
            when (val v = values[key]) {
                is Boolean -> if (default is Boolean) edit.putBoolean(key, v)
                is Int -> if (default is Int) edit.putInt(key, v)
                is String -> if (default is String) edit.putString(key, v)
            }
        }
        edit.apply()
        if (values["sprak"] is String && values["sprak"] != lang) Lang.renameChannels(context)
        DailyNotice.schedule(context)
        arm(context)
        // På, av eller nytt språk: statusfältet direkt.
        runCatching { StatusTemp.update(context) }
    }

    /** Tyst just nu? Tiderna i minuter efter midnatt; kan gå över midnatt. */
    fun quiet(prefs: SharedPreferences): Boolean {
        if (!prefs.getBoolean("quiet", true)) return false
        val from = prefs.getInt("quietFrom", 22 * 60)
        val to = prefs.getInt("quietTo", 7 * 60)
        val cal = Calendar.getInstance()
        val m = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        return if (from <= to) m in from until to else m >= from || m < to
    }

    /**
     * Sparar platsen (avrundad till ~1 km) som notisen gäller.
     * [at]: när positionen togs (väggklockan). Med den vet Följ med hur
     * gammal den sparade platsen är (Follow.moved).
     */
    fun savePosition(context: Context, lat: Double, lon: Double, at: Long = System.currentTimeMillis()) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putFloat("lat", coarse(lat).toFloat())
            .putFloat("lon", coarse(lon).toFloat())
            .putLong(Follow.SAVED_AT, at)
            .apply()
    }

    fun schedule(context: Context) {
        val request = PeriodicWorkRequest.Builder(RainWorker::class.java, 15, TimeUnit.MINUTES)
            .setConstraints(
                Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build()
            )
            .build()
        WorkManager.getInstance(context)
            .enqueueUniquePeriodicWork(WORK, ExistingPeriodicWorkPolicy.KEEP, request)
        DailyNotice.schedule(context)
        arm(context)
    }

    /**
     * Medan det regnar, eller regn är nära, kollar appen var 10:e minut i
     * stället för var 15:e, så att notiserna kommer närmare en kvart innan.
     * Oftare än var 10:e minut får en app inte fråga MET Norway i bakgrunden.
     */
    private fun followUp(context: Context) {
        val request = OneTimeWorkRequest.Builder(RainWorker::class.java)
            .setInitialDelay(10, TimeUnit.MINUTES)
            .setConstraints(
                Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build()
            )
            .build()
        WorkManager.getInstance(context)
            .enqueueUniqueWork(WORK_SOON, ExistingWorkPolicy.REPLACE, request)
    }

    /**
     * En kontroll. [demo] visar regnvarningen direkt (även när det är tyst
     * och fast den redan visats); finns inget regn på radarn blir det ett
     * påhittat exempel.
     */
    fun run(context: Context, demo: Boolean = false, tag: String = "") {
        // [tag]: "larm: " när kollen kom från väckarklockan, så att loggen
        // visar vilken väg som kör.
        // Dagens väder: klockorna ställs om här också, så att de finns kvar
        // efter en omstart (WorkManager startar regnkollen igen).
        if (!demo) runCatching { DailyNotice.schedule(context) }
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        val rainOn = prefs.getBoolean("rain", true)
        val stopOn = prefs.getBoolean("stop", true)
        if (!demo && !quiet(prefs)) remindTyres(context, prefs)
        if (!demo) WarningCheck.run(context, prefs, quiet(prefs)) { log(context, it) }
        // Båda notiserna avstängda eller tyst tid (inställningarna): ingen
        // kontroll och ingen rad i loggen, så att loggens rader räcker längre.
        // Radarn hämtas ändå om det finns widgetar ("Regn om 20 min").
        val notifying = (rainOn || stopOn) && !quiet(prefs)
        if (!demo && !notifying && !HomeWidgets.any(context)) return
        val lat = prefs.getFloat("lat", Float.NaN)
        val lon = prefs.getFloat("lon", Float.NaN)
        // Radarn via Workern bara så ofta som behövs (fetchEvery); två
        // minuter tillgodo, eftersom kontrollerna inte kommer på minuten.
        if (!demo && !lat.isNaN() && metCovers(lat.toDouble(), lon.toDouble())) {
            val hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
            // Såg radarn regn på väg förra gången (regn_varna) glesas det inte
            // ut, fast modellerna säger torrt: 2026-11-24 såg den regn om 90
            // min kl. 15:22 och hoppade sedan över tre hämtningar.
            val wet = prefs.getBoolean("regnade", false) || prefs.getLong("regn_varna", 0) > 0
            val every = fetchEvery(hour, wet, HomeWidgets.dryAhead(context, now))
            val last = prefs.getLong("nc_hamtad", 0)
            if (every > 0 && now - last < (every - 2) * 60_000L) {
                // Syns i loggen, så att det går att se att kollerna går.
                val at = SimpleDateFormat("HH:mm", Locale.ROOT).format(last)
                log(context, tag + "radar: hoppar över (${if (hour < 5) "natt" else "torrt"}, var $every:e min, senast $at)")
                return
            }
            prefs.edit().putLong("nc_hamtad", now).apply()
        }
        val cast = when {
            lat.isNaN() -> null
            metCovers(lat.toDouble(), lon.toDouble()) -> fetch(prefs, lat.toDouble(), lon.toDouble())
            else -> modelsFor(lat.toDouble(), lon.toDouble()).firstNotNullOfOrNull {
                fetchForecast(prefs, lat.toDouble(), lon.toDouble(), it)
            }
        }
        val steps = cast?.takeIf { it.coverage }?.from(now).orEmpty()
        // Prognosen: bara riktigt regn, och en halvtimme tidigare.
        val forecast = cast?.forecast == true
        val threshold = if (forecast || !prefs.getBoolean("light", true)) HEAVIER else RAIN
        val lead = prefs.getInt("lead", 15)
        // Regnvarningen från prognosen kommer en halvtimme tidigare (inte uppehållet).
        val warnLead = lead + if (forecast) EARLIER else 0
        val event = rainEvent(steps, threshold)
        // Regnar det (eller är det bara ett kort glapp)? Sparas vid varje
        // kontroll, så att ett regn som pågår längre än radarn ser fram
        // bara ger en notis.
        val inRain = event != null && event.first < GAP
        val wasWet = prefs.getBoolean("regnade", false)
        if (cast != null) {
            // När regnet radarn ser är nära nog för varningen: dit ställs
            // nästa larm (arm), så att varningen hinner komma.
            val warnAt = event?.let { steps[it.first].time - (warnLead + 20) * 60_000L } ?: 0L
            prefs.edit().putBoolean("regnade", inRain).putLong("regn_varna", warnAt).apply()
        }
        if (!demo && !notifying) return

        val words = Lang.words(context)
        if (demo) {
            val real = cast?.let { text(it, now, words, threshold) }
            val shown = if (real != null) cast!! else example(now)
            if (real != null) markWarned(prefs, shown, now, threshold)
            notify(context, real ?: text(shown, now, words)!!, shown, now, real == null, CHANNEL)
            return
        }
        val state = "regn=${event?.first?.times(5)}–${event?.second?.times(5)} min " +
            "nu=$inRain förut=$wasWet steg=${steps.size}"
        if (event == null) {
            log(context, tag + (if (cast == null) "ingen radar" else "uppehåll ($state${if (forecast) ", prognos" else ""})"))
            return
        }
        val (start, end) = event
        // Kontrollerna sker var 10:e–15:e minut, så varningen kommer någon
        // gång mellan [lead] och [lead] + 20 minuter innan.
        if (start * 5 <= warnLead + 30) followUp(context)
        val text = text(cast!!, now, words, threshold) ?: return

        // Regnvarningen: regn inom ungefär en halvtimme, en gång per regn.
        if (rainOn && start * 5 <= warnLead + 20 &&
            now >= prefs.getLong("tyst_till", 0) && !(inRain && wasWet)
        ) {
            markWarned(prefs, cast, now, threshold)
            notify(context, text, cast, now, false, CHANNEL)
            log(context, tag + "regnvarning \"$text\" ($state)")
            return
        }
        // Snart uppehåll: det regnar nu och slutar inom en halvtimme.
        if (stopOn && start == 0 && end != null && end * 5 <= lead + 15 &&
            now >= prefs.getLong("slut_varnat", 0)
        ) {
            prefs.edit().putLong("slut_varnat", steps[end].time + 30 * 60_000L).apply()
            val stop = stopText(cast, steps, end, now, words, threshold)
            notify(context, stop, cast, now, false, CHANNEL_STOP)
            log(context, tag + "snart uppehåll \"$stop\" ($state)")
            return
        }
        val clock = SimpleDateFormat("HH:mm", Locale.ROOT)
        log(
            context,
            tag + "ingen notis ($state, tyst till ${clock.format(prefs.getLong("tyst_till", 0))}, " +
                "uppehållsnotis tyst till ${clock.format(prefs.getLong("slut_varnat", 0))})",
        )
    }

    /**
     * En rad per kontroll (tid och beslut, ingen position) i appens mapp på
     * telefonens lagring, som går att läsa via adb:
     * adb shell cat /sdcard/Android/data/com.himlaweather.app/files/regnlogg.txt
     * Bara de senaste ~300 raderna sparas.
     */
    fun log(context: Context, message: String) {
        try {
            val file = java.io.File(context.getExternalFilesDir(null) ?: return, "regnlogg.txt")
            val stamp = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.ROOT).format(System.currentTimeMillis())
            file.appendText("$stamp $message\n")
            val lines = file.readLines()
            if (lines.size > 400) file.writeText(lines.takeLast(300).joinToString("\n", postfix = "\n"))
        } catch (e: Exception) {
            // Loggen får aldrig stoppa kontrollen.
        }
    }

    /**
     * En vecka innan däckreglerna ändras där man är, en gång per år och
     * säsong (Tyres.windows). Reglerna kollas mot myndigheterna två gånger
     * om året (TODO.md, Högtider och däcktips efter land).
     */
    private fun remindTyres(context: Context, prefs: SharedPreferences) {
        if (!prefs.getBoolean("tyres", true)) return
        val cal = Calendar.getInstance()
        val year = cal.get(Calendar.YEAR)
        val today = Tyres.day(cal)
        val region = Tyres.region(prefs)
        val (spring, winter) = Tyres.windows(region, year) ?: return
        val (key, title, body) = when (today) {
            in spring -> Triple(
                "dack-var-$year",
                R.string.tyres_spring_title,
                when (region) {
                    "no" -> R.string.tyres_spring_text_no
                    "noNorth" -> R.string.tyres_spring_text_nonorth
                    "dk" -> R.string.tyres_spring_text_dk
                    "fi" -> R.string.tyres_spring_text_fi
                    else -> R.string.tyres_spring_text
                },
            )
            in winter -> Triple(
                "dack-vinter-$year",
                R.string.tyres_winter_title,
                when (region) {
                    "no" -> R.string.tyres_winter_text_no
                    "noNorth" -> R.string.tyres_winter_text_nonorth
                    "dk" -> R.string.tyres_winter_text_dk
                    "fi" -> R.string.tyres_winter_text_fi
                    else -> R.string.tyres_winter_text
                },
            )
            else -> return
        }
        if (prefs.getBoolean(key, false)) return
        prefs.edit().putBoolean(key, true).apply()
        val heading = Lang.get(context, title)
        notifyPlain(context, heading, Lang.get(context, body))
        log(context, "däckpåminnelse ($region) \"$heading\"")
    }

    /** En vanlig notis utan bild (påminnelser). */
    private fun notifyPlain(context: Context, title: String, text: String) {
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_REMIND, Lang.get(context, R.string.channel_remind), NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = Lang.get(context, R.string.channel_remind_desc)
                }
            )
        }
        val open = PendingIntent.getActivity(
            context, 0,
            Intent(context, HimlaActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_REMIND)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(context)
        }
        manager.notify(
            2,
            builder
                .setSmallIcon(R.drawable.ic_stat_rain)
                .setColor(0xFF3B79D6.toInt())
                .setContentTitle(title)
                .setContentText(text)
                .setStyle(Notification.BigTextStyle().bigText(text))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build(),
        )
    }

    /**
     * Efter en regnvarning: tyst till en halvtimme efter att regnet väntas
     * sluta. Säger texten redan när ett kort regn (under en timme) slutar,
     * eller att ett pågående regn slutar inom [lead] + 15 minuter, behövs
     * ingen uppehållsnotis för samma regn. Drar regnet ut på tiden kommer
     * uppehållsnotisen ändå, efter den tysta halvtimmen.
     */
    private fun markWarned(prefs: SharedPreferences, c: Nowcast, now: Long, threshold: Double) {
        val steps = c.from(now)
        val (start, end) = rainEvent(steps, threshold) ?: return
        val over = if (end != null) steps[end].time else steps.last().time
        val edit = prefs.edit().putLong("tyst_till", over + 30 * 60_000L)
        val short = end != null && (end - start) * 5 < 60
        val endsSoon = start == 0 && end != null && end * 5 <= prefs.getInt("lead", 15) + 15
        if (short || endsSoon) {
            edit.putLong("slut_varnat", over + 30 * 60_000L)
        }
        edit.apply()
    }

    /** "Regnet slutar om ca 15 min", och nästa regn om radarn ser ett. */
    fun stopText(c: Nowcast, steps: List<Step>, end: Int, now: Long, w: Words, threshold: Double = RAIN): String {
        val k = kind(c)
        if (c.forecast) return w.get(k.stopsAround, w.time(steps[end].time))
        val m = until(steps[end].time, now)
        val base = if (m <= 5) w.get(k.stopsSoon) else w.get(k.stopsIn, m)
        return withMore(base, k, steps, end, now, w, threshold)
    }

    /**
     * [base] och, om radarn ser mer efter uppehållet vid [end], "men nytt
     * regn om 35 min". Samma ord som appens radarruta (ncMore i
     * Nowcast.text): snöblandat räknas som regn.
     */
    private fun withMore(base: String, k: Precip, steps: List<Step>, end: Int, now: Long, w: Words, threshold: Double): String {
        val next = (end until steps.size).firstOrNull { steps[it].rate >= threshold }
            ?: return base
        val at = until(steps[next].time, now)
        val more = if (k == Precip.SNOW) R.string.nc_but_more_snow else R.string.nc_but_more_rain
        return w.get(more, base, at(w, steps[next].time, at))
    }

    // ------------------------------------------------------------- hämta

    internal fun coarse(d: Double) = (d * 100).roundToInt() / 100.0

    private val utc = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.ROOT).apply {
        timeZone = TimeZone.getTimeZone("UTC")
    }

    /**
     * Nowcasten för en punkt via appens server (api.himlaweather.com, se
     * api.dart), som cachar MET Norways svar för alla i samma ruta: svaret
     * sparas och hämtas inte igen förrän det gått ut (Expires); därefter
     * frågas bara om det ändrats (If-Modified-Since → 304). Appen har en
     * egen cache för samma sak (nowcast.dart).
     */
    private fun fetch(prefs: SharedPreferences, lat: Double, lon: Double): Nowcast? {
        val same = prefs.getFloat("nc_lat", Float.NaN) == lat.toFloat() &&
            prefs.getFloat("nc_lon", Float.NaN) == lon.toFloat()
        val cached = if (same) prefs.getString("nc_body", null) else null
        fun fromCache() = cached?.let { runCatching { parse(it) }.getOrNull() }
        if (cached != null && System.currentTimeMillis() < prefs.getLong("nc_expires", 0)) {
            return fromCache()
        }
        return try {
            val conn = Api.open("/v1/nowcast?lat=$lat&lon=$lon") ?: return fromCache()
            if (cached != null) {
                prefs.getString("nc_modified", null)?.let { conn.setRequestProperty("If-Modified-Since", it) }
            }
            conn.connectTimeout = 20_000
            conn.readTimeout = 20_000
            try {
                val body = when (conn.responseCode) {
                    200 -> conn.inputStream.bufferedReader().readText()
                    304 -> cached
                    else -> null
                } ?: return fromCache()
                prefs.edit()
                    .putFloat("nc_lat", lat.toFloat())
                    .putFloat("nc_lon", lon.toFloat())
                    .putString("nc_body", body)
                    .putString("nc_modified", conn.getHeaderField("Last-Modified") ?: prefs.getString("nc_modified", null))
                    .putLong("nc_expires", conn.expiration)
                    .apply()
                parse(body)
            } finally {
                conn.disconnect()
            }
        } catch (e: Exception) {
            fromCache()
        }
    }

    /** Ungefär där MET:s radar når (Norden med marginal), som metRadarCovers() i appen. */
    fun metCovers(lat: Double, lon: Double) = lat in 53.0..72.0 && lon in 0.0..35.0

    /**
     * Modellerna med riktiga 15-minutersvärden som kan nå platsen, bästa
     * först: AROME HD (Frankrike med grannländer, uppdateras varje timme),
     * sedan ICON-D2 (Centraleuropa). Tom = inga notiser. Open-Meteo svarar
     * med fel precis utanför en modells område, då provas nästa. Som
     * minutelyModels() i appen.
     */
    fun modelsFor(lat: Double, lon: Double): List<String> = buildList {
        if (lat in 37.5..55.4 && lon in -12.0..16.0) add("meteofrance_arome_france_hd")
        if (lat in 43.2..58.1 && lon in -3.9..20.3) add("icon_d2")
    }

    /** Open-Meteos 15-minutersprognos, sparad en kvart (kontrollerna kommer var 10:e–15:e minut). */
    private fun fetchForecast(prefs: SharedPreferences, lat: Double, lon: Double, model: String): Nowcast? {
        val key = "$lat,$lon,$model"
        val now = System.currentTimeMillis()
        val cached = prefs.getString("om_body", null)?.takeIf {
            prefs.getString("om_key", null) == key && now - prefs.getLong("om_tid", 0) < 15 * 60_000L
        }
        val body = cached ?: try {
            val url = URL(
                "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon" +
                    "&minutely_15=precipitation,temperature_2m&past_minutely_15=1" +
                    "&forecast_minutely_15=12&timeformat=unixtime&models=$model"
            )
            val conn = url.openConnection() as HttpURLConnection
            conn.connectTimeout = 20_000
            conn.readTimeout = 20_000
            try {
                if (conn.responseCode != 200) return null
                conn.inputStream.bufferedReader().readText().also {
                    prefs.edit().putString("om_body", it).putString("om_key", key).putLong("om_tid", now).apply()
                }
            } finally {
                conn.disconnect()
            }
        } catch (e: Exception) {
            return null
        }
        return runCatching { parseForecast(body, now) }.getOrNull()
    }

    /**
     * minutely_15 (unixtid): mm under de 15 minuterna FÖRE varje tid, som
     * mm/h i tre 5-minuterssteg. null utan värden (utanför modellens område).
     */
    fun parseForecast(raw: String, fetched: Long): Nowcast? {
        val m = JSONObject(raw).getJSONObject("minutely_15")
        val times = m.getJSONArray("time")
        val mm = m.getJSONArray("precipitation")
        val temps = m.optJSONArray("temperature_2m")
        val steps = mutableListOf<Step>()
        for (i in 0 until times.length()) {
            if (mm.isNull(i)) continue
            val end = times.getLong(i) * 1000
            for (k in 3 downTo 1) steps.add(Step(end - k * STEP, mm.getDouble(i) * 4))
        }
        if (steps.isEmpty()) return null
        val temperature = if (temps != null && temps.length() > 1 && !temps.isNull(1)) temps.getDouble(1) else null
        return Nowcast(fetched, steps, true, temperature, forecast = true)
    }

    fun parse(raw: String): Nowcast {
        val props = JSONObject(raw).getJSONObject("properties")
        val meta = props.getJSONObject("meta")
        val series = props.getJSONArray("timeseries")
        val steps = mutableListOf<Step>()
        var temperature: Double? = null
        for (i in 0 until series.length()) {
            val s = series.getJSONObject(i)
            val details = s.getJSONObject("data").getJSONObject("instant").getJSONObject("details")
            if (!details.has("precipitation_rate")) continue
            if (temperature == null && details.has("air_temperature")) {
                temperature = details.getDouble("air_temperature")
            }
            steps.add(Step(utc.parse(s.getString("time"))!!.time, details.getDouble("precipitation_rate")))
        }
        return Nowcast(
            utc.parse(meta.getString("updated_at"))!!.time,
            steps,
            meta.optString("radar_coverage") == "ok",
            temperature,
        )
    }

    /** En påhittad skur om en kvart, för exemplet när det inte regnar. */
    private fun example(now: Long): Nowcast {
        val t0 = now - now % STEP
        val rates = listOf(0.0, 0.0, 0.0, 0.4, 1.3, 2.6, 3.2, 1.8, 0.6, 0.2)
        return Nowcast(
            t0,
            List(24) { Step(t0 + it * STEP, rates.getOrElse(it) { 0.0 }) },
            true,
            10.0,
        )
    }

    // -------------------------------------------------------------- text


    private fun until(t: Long, now: Long): Int {
        val m = ((t - now) / 60_000).toInt()
        return if (m <= 0) 0 else ((m / 5.0).roundToInt() * 5).coerceAtLeast(5)
    }

    /** "om 25 min" inom en timme, annars "runt 15:15". */
    private fun at(w: Words, t: Long, minutes: Int) =
        if (minutes < 60) w.get(R.string.nc_in_minutes, minutes) else w.get(R.string.nc_around, w.time(t))

    /**
     * Snö, snöblandat eller regn efter temperaturen nu (som Precip i appen).
     * Texterna som resurser (nc_* i strings.xml, samma som nc* i lib/l10n).
     */
    enum class Precip(
        val stopsSoon: Int,
        val stopsIn: Int,
        val stopsAround: Int,
        val shower: Int,
    ) {
        RAIN(R.string.nc_stops_soon_rain, R.string.nc_stops_in_rain, R.string.nc_stops_forecast_rain, R.string.nc_shower_rain),
        SLEET(R.string.nc_stops_soon_sleet, R.string.nc_stops_in_sleet, R.string.nc_stops_forecast_sleet, R.string.nc_shower_sleet),
        SNOW(R.string.nc_stops_soon_snow, R.string.nc_stops_in_snow, R.string.nc_stops_forecast_snow, R.string.nc_shower_snow);

        /** "Lätt regn", "Snöfall" … efter den kraftigaste takten. */
        fun word(peak: Double) = when (this) {
            RAIN -> if (peak < 1) R.string.nc_light_rain else if (peak < 4) R.string.nc_rain else R.string.nc_heavy_rain
            SLEET -> if (peak < 1) R.string.nc_light_sleet else R.string.nc_sleet
            SNOW -> if (peak < 1) R.string.nc_light_snow else if (peak < 2.5) R.string.nc_snow else R.string.nc_heavy_snow
        }
    }

    fun kind(n: Nowcast): Precip {
        val t = n.temperature ?: 5.0
        return if (t <= 0.5) Precip.SNOW else if (t <= 2.5) Precip.SLEET else Precip.RAIN
    }

    /**
     * Det första regnet: (första blöta steget, första steget i ett riktigt
     * uppehåll — minst GAP torra steg, eller torrt fönstret ut), där
     * uppehållet är null om det regnar fönstret ut. Som rainEvent() i appen.
     */
    fun rainEvent(s: List<Step>, threshold: Double = RAIN): Pair<Int, Int?>? {
        val start = s.indexOfFirst { it.rate >= threshold }
        if (start < 0) return null
        var i = start
        while (i < s.size) {
            if (s[i].rate >= threshold) {
                i++
                continue
            }
            var j = i
            while (j < s.size && s[j].rate < threshold) j++
            if (j - i >= GAP || j == s.size) return start to i
            i = j
        }
        return start to null
    }

    /** Samma regler som Nowcast.text() i appen. */
    fun text(n: Nowcast, now: Long, w: Words, threshold: Double = RAIN): String? {
        val s = n.from(now)
        if (!n.coverage || s.isEmpty()) return null
        val (start, end) = rainEvent(s, threshold) ?: return null
        val peak = s.subList(start, end ?: s.size).maxOf { it.rate }
        val k = kind(n)
        val word = w.get(k.word(peak))
        // Prognosen: klockslag i kvartar, aldrig "om 15 min".
        if (n.forecast) {
            val stop = end?.let { w.time(s[it].time) }
            if (start == 0) {
                return if (stop == null) w.get(R.string.nc_fc_now, word) else w.get(R.string.nc_fc_now_stop, word, stop)
            }
            val at = w.time(s[start].time)
            return if (stop == null) w.get(R.string.nc_fc_at, word, at) else w.get(R.string.nc_fc_at_stop, word, at, stop)
        }
        if (start == 0 && end == null) return w.get(R.string.nc_now_lasting, word)
        val a = until(s[start].time, now)
        val whenText = if (a <= 5) w.get(R.string.nc_soon) else at(w, s[start].time, a)
        if (end == null) return w.get(R.string.nc_lasting, word, whenText)
        // Kommer det mer efter uppehållet säger notisen när, som appens ruta
        // (Eskilstuna 2026-12-12).
        val first = if (start == 0) {
            val stop = until(s[end].time, now)
            if (stop <= 5) w.get(k.stopsSoon) else w.get(R.string.nc_now_stops, word, at(w, s[end].time, stop))
        } else {
            val minutes = (end - start) * 5
            when {
                minutes <= 30 -> w.get(k.shower, whenText, minutes)
                minutes < 60 -> w.get(R.string.nc_lasts, word, whenText, minutes)
                else -> w.get(R.string.nc_lasts_until, word, whenText, w.time(s[end].time))
            }
        }
        return withMore(first, k, s, end, now, w, threshold)
    }

    // ------------------------------------------------------------- notis

    private fun notify(
        context: Context,
        text: String,
        n: Nowcast,
        now: Long,
        example: Boolean,
        channel: String,
    ) {
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, Lang.get(context, R.string.channel_rain), NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = Lang.get(context, R.string.channel_rain_desc)
                }
            )
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_STOP, Lang.get(context, R.string.channel_stop), NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = Lang.get(context, R.string.channel_stop_desc)
                }
            )
        }
        val open = PendingIntent.getActivity(
            context, 0,
            Intent(context, HimlaActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, channel).setTimeoutAfter(2 * 60 * 60_000L)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(context)
        }
        val chart = chart(context, n.from(now))
        val notification = builder
            .setSmallIcon(R.drawable.ic_stat_rain)
            .setColor(0xFF3B79D6.toInt())
            .setContentTitle(text)
            .apply { if (example) setContentText(Lang.get(context, R.string.example)) }
            .setStyle(Notification.BigPictureStyle().bigPicture(chart))
            .setContentIntent(open)
            .setAutoCancel(true)
            // Hela notisen på låsskärmen, också när telefonen döljer känsligt
            // innehåll: vädret är inget hemligt (Breezy Weather gör likadant).
            // Samma för varningarna och Dagens väder, inte däckpåminnelsen (den
            // är inte bråttom). Den som inte vill ha notiser på låsskärmen alls
            // stänger av dem där.
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .build()
        manager.notify(1, notification)
    }

    /**
     * Staplarna som regnradarrutan i appen när det regnar: mörk blågrå
     * ruta, ljusblå staplar och ljus text. En var 5:e minut, roten ur
     * takten.
     */
    private fun chart(context: Context, steps: List<Step>): Bitmap {
        val w = 1200
        val h = 420
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val card = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFF2B3250.toInt() }
        c.drawRoundRect(RectF(0f, 0f, w.toFloat(), h.toFloat()), 36f, 36f, card)
        val left = 40f
        val right = w - 40f
        val top = 50f
        val base = h - 70f
        val ink = 0xFFF2EEE8.toInt()
        val faint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0x1FF2EEE8; strokeWidth = 3f }
        val label = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = ink
            alpha = 170
            textSize = 32f
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        }
        fun height(rate: Double) = (sqrt(min(rate, 8.0) / 8.0) * (base - top)).toFloat()
        c.drawLine(left, base, right, base, faint)
        val lang = Lang.context(context)
        // Klockslagen under staplarna i appens klocka (12 eller 24 h).
        val words = Lang.words(context)
        for ((rate, name) in listOf(
            0.5 to lang.getString(R.string.chart_light),
            4.0 to lang.getString(R.string.chart_heavy),
        )) {
            val y = base - height(rate)
            c.drawLine(left, y, right, y, faint)
            c.drawText(name, right - label.measureText(name), y - 8f, label)
        }
        if (steps.isEmpty()) return bmp
        val slot = (right - left) / 24
        val start = steps.first().time
        val bar = Paint(Paint.ANTI_ALIAS_FLAG)
        for (s in steps) {
            if (s.rate < RAIN) continue
            val i = (s.time - start) / STEP
            bar.color = if (s.rate < 0.5) 0x8C7DB3FF.toInt() else 0xF27DB3FF.toInt()
            val x = left + i * slot
            c.drawRoundRect(
                RectF(x + slot * 0.15f, base - maxOf(height(s.rate), 6f), x + slot * 0.85f, base),
                8f, 8f, bar,
            )
        }
        c.drawText(lang.getString(R.string.now), left, base + 46f, label)
        for (s in steps.drop(3)) {
            val cal = Calendar.getInstance().apply { timeInMillis = s.time }
            if (cal.get(Calendar.MINUTE) % 30 != 0) continue
            val name = words.time(s.time)
            val x = left + (s.time - start) / STEP * slot
            c.drawText(name, x - label.measureText(name) / 2, base + 46f, label)
        }
        return bmp
    }
}

class RainWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    override fun doWork(): Result {
        // Inget nät att tala om än: WorkManager kör om jobbet efter 30 s,
        // 1 min, 2 min … (standardvärdet), i stället för att vänta en kvart.
        if (!waitForDns()) return Result.retry()
        // Följ med i bakgrunden: platsen först, så att allt nedan gäller där
        // telefonen är (Follow.kt).
        val moved = runCatching { Follow.update(applicationContext) { RainCheck.log(applicationContext, it) } }
            .getOrDefault(false)
        RainCheck.check(applicationContext, force = moved)
        // Appens prognos högst en timme gammal när den öppnas.
        runCatching { AppForecast.refresh(applicationContext) { RainCheck.log(applicationContext, it) } }
        // Egen prognos om appens är äldre än en timme; timmarna flyttas
        // fram, radarn och varningarna är nya.
        runCatching { HomeWidgets.refresh(applicationContext) }
        HomeWidgets.updateAll(applicationContext)
        // Larmet igen efter en omstart eller uppdatering (då försvinner det),
        // och med det senaste om regnet.
        runCatching { RainCheck.arm(applicationContext) }
        return Result.success()
    }

    /**
     * Ibland går inga namn att slå upp när jobbet startar, fast telefonen
     * säger att nätet finns (en VPN som återansluter efter djupsömnen?):
     * "Unable to resolve host" för radarn, varningarna och prognosen i samma
     * körning, var tredje gång i loggen 2026-11-07. Först ett nytt försök
     * efter 8 s; går det inte heller körs jobbet om senare (doWork), för 8 s
     * räckte inte alltid (användarens WireGuard, alltid på, efter djupsömnen).
     */
    private fun waitForDns(): Boolean {
        // Utan server (fork utan API_HOST) räcker Open-Meteo som prov.
        val host = Api.host.ifEmpty { "api.open-meteo.com" }
        fun resolves() = runCatching { InetAddress.getByName(host) }.isSuccess
        if (resolves()) return true
        Thread.sleep(8_000)
        val ok = resolves()
        RainCheck.log(applicationContext, "nätet: namnuppslag misslyckades, efter 8 s " + if (ok) "ok" else "fel, körs om (försök ${runAttemptCount + 1})")
        return ok
    }
}

/**
 * Väckarklockan för regnkollen (RainCheck.arm): går också när telefonen
 * ligger still och jobbkön väntar. Kollen görs direkt, under de sekunder
 * Android ger efter ett larm (nätet är öppet då), som DailyReceiver. Med
 * Följ med flyttar den också widgetarna efter.
 */
class RainReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        // Nästa larm först, så att kedjan håller även om kollen avbryts.
        runCatching { RainCheck.arm(app) }
        val pending = goAsync()
        Thread {
            try {
                // En ny position om den senast kända är gammal, utom i
                // djupsömnen: då ligger telefonen still och den senast kända
                // gäller, och kollen ska hinna inom larmets sekunder.
                val idle = app.getSystemService(PowerManager::class.java)?.isDeviceIdleMode ?: false
                val moved = runCatching { Follow.update(app, quick = idle) { RainCheck.log(app, it) } }
                    .getOrDefault(false)
                RainCheck.check(app, fromAlarm = true, force = moved)
                // Ny plats: widgetarnas prognos och ortnamn direkt, inte
                // först när bakgrundskollen hinner (Sony-testaren 2026-11-24:
                // widgeten flyttade efter under resa, men långsammare än
                // andra väderappars).
                if (moved) runCatching { HomeWidgets.refresh(app) }
                HomeWidgets.updateAll(app)
            } catch (e: Exception) {
                RainCheck.log(app, "larm: fel ${e.javaClass.simpleName}")
            } finally {
                runCatching { RainCheck.arm(app) }
                pending.finish()
            }
        }.start()
    }
}
