package com.himlaweather.app

import android.Manifest
import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Geocoder
import android.location.Location
import android.location.LocationManager
import android.location.LocationRequest
import android.os.Build
import android.os.CancellationSignal
import android.os.SystemClock
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.util.Locale
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import kotlin.math.cos
import kotlin.math.sqrt

/**
 * Följ med i bakgrunden (Inställningar → Plats, av från början): telefonens
 * position läses även när appen är stängd, så att widgetarna, regnnotisen,
 * varningarna och dagens väder gäller där man är och inte där appen senast
 * öppnades. Sony-testaren 2026-11-23: widgeten visade Göteborg i två timmar
 * i Mölndal, andra väderappars widgetar hade flyttat sig.
 *
 * Kräver att appen får använda platsen hela tiden
 * (ACCESS_BACKGROUND_LOCATION, Android 10 och senare; HimlaActivity ber om
 * den). Bakgrundskollen (RainWorker, var 15:e minut), regnkollens larm
 * (RainReceiver, går även när jobbkön väntar) och dagens väder
 * anropar [update]; positioner som andra appar bett om kommer via [listen]:
 *   - telefonens senast kända position; är den äldre än [FRESH_MS] frågas
 *     telefonen om en ny ur wifi och mobilmaster (låg energi, aldrig GPS:en);
 *   - äldre än [MAX_AGE_MS]: ingenting ändras, den sparade platsen gäller;
 *   - avrundad till ~1 km som i appen, och den sparade platsen byts först
 *     när man flyttat sig minst [MOVE_KM]: inte en ny position till
 *     tjänsterna vid varje kontroll.
 * Widgetarna flyttar efter (HomeWidgets.refresh med [moved]), med ortnamnet
 * från [placeName].
 */
object Follow {
    const val KEY = "follow"
    const val MOVE_KM = 2.0
    const val SAVED_AT = "pos_tid"
    private const val FRESH_MS = 10 * 60_000L
    private const val MAX_AGE_MS = 2 * 3_600_000L
    private const val WAIT_MS = 10_000L
    private const val PASSIVE_MS = 5 * 60_000L
    private const val PASSIVE_M = 1_000f
    private const val PREFS = "regn"
    private const val ASKED_MS = 60_000L
    private val lock = Any()
    private var asked = -ASKED_MS

    /** Får appen läsa platsen när den är stängd? Före Android 10 räcker vanlig plats. */
    fun allowed(context: Context): Boolean {
        fun has(p: String) = context.checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED
        if (!has(Manifest.permission.ACCESS_COARSE_LOCATION)) return false
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || has(Manifest.permission.ACCESS_BACKGROUND_LOCATION)
    }

    /**
     * Påslagen och tillåten. Tar användaren bort "hela tiden" i telefonens
     * inställningar är den av, och på igen om den ges tillbaka.
     */
    fun on(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY, false) && allowed(context)

    fun set(context: Context, on: Boolean) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY, on).apply()
    }

    /**
     * Läser platsen och byter den sparade om telefonen flyttat sig; true då.
     * [quick] (dagens väder, larmet väntar): bara den senast kända
     * positionen och ortnamnet bara ur appens sparade, inget nät.
     */
    fun update(context: Context, quick: Boolean = false, log: (String) -> Unit = {}): Boolean = synchronized(lock) {
        if (!on(context)) return false
        // Larmet och bakgrundskollen kommer ofta samma sekund (Android
        // släpper fram den uppskjutna kollen när larmet väcker telefonen):
        // en fråga om platsen räcker, den första har redan bytt den.
        val now = SystemClock.elapsedRealtime()
        if (now - asked in 0L until ASKED_MS) return false
        asked = now
        val l = runCatching { locate(context, quick) }.getOrNull()
        if (l == null) {
            log("följ: ingen ny position")
            return false
        }
        return take(context, l, network = !quick, log = log)
    }

    /**
     * En position som en annan app redan bett om (FollowReceiver, [listen]);
     * true om den sparade platsen byttes.
     */
    fun passive(context: Context, l: Location, log: (String) -> Unit = {}): Boolean = synchronized(lock) {
        if (!on(context) || age(l) >= MAX_AGE_MS) return false
        return take(context, l, network = true) { log("passiv: $it") }
    }

    private fun take(context: Context, l: Location, network: Boolean, log: (String) -> Unit): Boolean {
        val lat = RainCheck.coarse(l.latitude)
        val lon = RainCheck.coarse(l.longitude)
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val oldLat = prefs.getFloat("lat", Float.NaN)
        val oldLon = prefs.getFloat("lon", Float.NaN)
        val km = if (oldLat.isNaN()) null else km(oldLat.toDouble(), oldLon.toDouble(), lat, lon)
        // När positionen togs, inte när den kom fram (en passiv kan vara
        // några minuter gammal).
        val at = System.currentTimeMillis() - age(l)
        if (km != null && km < MOVE_KM) {
            // Kvar på samma plats: den sparade platsen gäller fortfarande.
            prefs.edit().putLong(SAVED_AT, at).apply()
            return false
        }
        RainCheck.savePosition(context, lat, lon, at)
        // Radarn och varningarna hämtas direkt för den nya platsen, inte
        // först när deras vanliga intervall gått.
        prefs.edit().putLong("nc_hamtad", 0).putLong("varn_tid", 0).apply()
        // Ortnamnet nu, så att dagens väder kan säga det; widgetarna slår
        // upp det själva om det saknas (HomeWidgets.refresh).
        placeName(context, lat, lon, network = network)
        // Bara avståndet i loggen, ingen position.
        log("följ: ny plats (${km?.let { "%.0f km".format(Locale.ROOT, it) } ?: "första"})")
        return true
    }

    /**
     * Den sparade platsen om Följ med är på och den ligger minst [MOVE_KM]
     * från [lat], [lon] (widgetarnas plats, appens sparade prognos); annars
     * null. Utan Följ med byts platsen bara när appen öppnas, som själv
     * lämnar nytt till widgetarna.
     */
    fun moved(context: Context, lat: Double, lon: Double): Pair<Double, Double>? {
        if (!on(context)) return null
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val savedLat = prefs.getFloat("lat", Float.NaN)
        val savedLon = prefs.getFloat("lon", Float.NaN)
        if (savedLat.isNaN()) return null
        if (!fresh(prefs.getLong(SAVED_AT, 0), System.currentTimeMillis())) return null
        val here = RainCheck.coarse(savedLat.toDouble()) to RainCheck.coarse(savedLon.toDouble())
        return here.takeIf { km(lat, lon, it.first, it.second) >= MOVE_KM }
    }

    /**
     * Får widgetarna flytta till den sparade platsen? Bara om den är högst
     * [MAX_AGE_MS] gammal. OnePlus utan simkort 2026-11-26: platsen sparades
     * i Strängnäs utan nät, widgeten kunde inte hämta prognosen där, och
     * timmar senare (hemma, med wifi men ingen ny position) hade den annars
     * hoppat till Strängnäs. Gammal plats: widgeten står kvar där den är.
     * [savedAt] 0 = sparad av en äldre version utan tid: okänd ålder, räknas
     * som gammal (OnePlus samma kväll: Strängnäs utan tid hade annars
     * flyttat widgeten ändå). Nästa position, även på samma plats, ger
     * platsen en tid (take).
     */
    internal fun fresh(savedAt: Long, now: Long): Boolean =
        savedAt > 0L && now - savedAt <= MAX_AGE_MS

    private fun age(l: Location) = (SystemClock.elapsedRealtimeNanos() - l.elapsedRealtimeNanos) / 1_000_000L

    /**
     * Positionerna andra appar ber om (kartan, andra väderappars widgetar)
     * kommer också hit, via telefonens passiva källa: ingen egen mätning,
     * ingen extra energi. Android ger appar i bakgrunden sådana bara några
     * gånger i timmen, men utan att vänta på bakgrundskollen eller larmet
     * (Sony-testaren 2026-11-24: andra väderappars widgetar flyttade efter
     * snabbare). Bara när man flyttat sig [PASSIVE_M], och högst var
     * [PASSIVE_MS]. Ställs om vid varje RainCheck.arm, eftersom Android
     * glömmer det vid omstart och uppdatering; av när Följ med är av.
     */
    @SuppressLint("MissingPermission")
    fun listen(context: Context) {
        val manager = context.getSystemService(LocationManager::class.java) ?: return
        // Muterbar: Android lägger positionen i intentet.
        val pending = PendingIntent.getBroadcast(
            context, 0, Intent(context, FollowReceiver::class.java),
            PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        if (!on(context)) return manager.removeUpdates(pending)
        runCatching {
            manager.requestLocationUpdates(LocationManager.PASSIVE_PROVIDER, PASSIVE_MS, PASSIVE_M, pending)
        }
    }

    @SuppressLint("MissingPermission")
    private fun locate(context: Context, quick: Boolean): Location? {
        val manager = context.getSystemService(LocationManager::class.java)
        val enabled = manager.getProviders(true)
        val last = enabled.mapNotNull { runCatching { manager.getLastKnownLocation(it) }.getOrNull() }
            .minByOrNull { age(it) }
        val best = if (quick || (last != null && age(last) < FRESH_MS)) last else current(manager, enabled) ?: last
        return best?.takeIf { age(it) < MAX_AGE_MS }
    }

    /**
     * En ny position ur wifi och mobilmaster, högst [WAIT_MS]: fused med låg
     * energi (Android 12+), annars nätverksleverantören. Aldrig GPS:en; utan
     * nätverksplats (GrapheneOS) bara den senast kända. Android ger appar i
     * bakgrunden nya positioner bara några gånger i timmen.
     */
    @SuppressLint("MissingPermission")
    private fun current(manager: LocationManager, enabled: List<String>): Location? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return null
        val fused = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && LocationManager.FUSED_PROVIDER in enabled
        val network = runCatching { manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) }.getOrDefault(false)
        if (!network) return null
        val latch = CountDownLatch(1)
        var found: Location? = null
        val cancel = CancellationSignal()
        val executor = Executors.newSingleThreadExecutor()
        try {
            val done = { l: Location? ->
                found = l
                latch.countDown()
            }
            if (fused) {
                val request = LocationRequest.Builder(1_000L)
                    .setQuality(LocationRequest.QUALITY_LOW_POWER)
                    .setDurationMillis(WAIT_MS)
                    .build()
                manager.getCurrentLocation(LocationManager.FUSED_PROVIDER, request, cancel, executor) { done(it) }
            } else {
                manager.getCurrentLocation(LocationManager.NETWORK_PROVIDER, cancel, executor) { done(it) }
            }
            latch.await(WAIT_MS, TimeUnit.MILLISECONDS)
        } finally {
            cancel.cancel()
            executor.shutdown()
        }
        return found
    }

    // ------------------------------------------------------------ ortnamnet

    /**
     * Ortnamnet för platsen som i appen (place.dart), sparat bland
     * inställningarna med platsen: appens sparade namn för samma ruta,
     * annars (med [network]) appens server (OpenStreetMap), sist telefonens
     * Geocoder. null om inget gick.
     */
    fun placeName(context: Context, lat: Double, lon: Double, network: Boolean = true): String? {
        savedName(context, lat, lon)?.let { return it }
        val lang = Lang.code(context)
        val name = fromApp(context, lat, lon, lang)
            ?: (if (network) fromServer(context, lat, lon, lang) ?: fromGeocoder(context, lat, lon, lang) else null)
            ?: return null
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString("folj_namn", name)
            .putFloat("folj_namn_lat", lat.toFloat())
            .putFloat("folj_namn_lon", lon.toFloat())
            .putString("folj_namn_sprak", lang)
            .apply()
        return name
    }

    /** Namnet [placeName] sparade för samma ruta och språk, utan att slå upp något. */
    fun savedName(context: Context, lat: Double, lon: Double): String? {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (prefs.getString("folj_namn_sprak", null) != Lang.code(context)) return null
        val near = kotlin.math.abs(prefs.getFloat("folj_namn_lat", 0f) - lat) < 0.005 &&
            kotlin.math.abs(prefs.getFloat("folj_namn_lon", 0f) - lon) < 0.005
        return prefs.getString("folj_namn", null)?.takeIf { near }
    }

    /** Namnet appen redan slagit upp för samma ruta (Flutters "ort3:…", place.dart). */
    private fun fromApp(context: Context, lat: Double, lon: Double, lang: String): String? {
        val flutter = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val name = runCatching { flutter.getString(appKey(lat, lon, lang), null) }.getOrNull() ?: return null
        return if (isRegion(name)) null else shortPlaceName(name)
    }

    private fun fromServer(context: Context, lat: Double, lon: Double, lang: String): String? = runCatching {
        val query = "lat=$lat&lon=$lon" + if (lang != "sv") "&lang=" + URLEncoder.encode(lang, "UTF-8") else ""
        val conn = URL("https://api.himlaweather.com/v1/place?$query").openConnection() as HttpURLConnection
        conn.setRequestProperty("User-Agent", "HimlaVader/1.0 https://himlaweather.com")
        conn.connectTimeout = 10_000
        conn.readTimeout = 10_000
        val body = try {
            if (conn.responseCode != 200) return null
            conn.inputStream.bufferedReader().readText()
        } finally {
            conn.disconnect()
        }
        val json = JSONObject(body)
        val address = json.optJSONObject("address") ?: JSONObject()
        val c = Lang.context(context)
        val name = osmPlaceName(
            address.toMap(),
            json.optString("name").takeIf { it.isNotEmpty() },
        ) { id, city -> c.getString(id, city) }
        name?.takeIf { it.isNotEmpty() }?.let(::shortPlaceName)
    }.getOrNull()

    @Suppress("DEPRECATION")
    private fun fromGeocoder(context: Context, lat: Double, lon: Double, lang: String): String? = runCatching {
        if (!Geocoder.isPresent()) return null
        val locale = if (lang == "sv") Locale("sv", "SE") else Locale.forLanguageTag(lang)
        val a = Geocoder(context, locale).getFromLocation(lat, lon, 1)?.firstOrNull() ?: return null
        val name = a.locality ?: a.subLocality ?: a.subAdminArea ?: return null
        if (isRegion(name)) null else shortPlaceName(name)
    }.getOrNull()

    private fun JSONObject.toMap(): Map<String, String> =
        keys().asSequence().associateWith { optString(it) }
}

/** Avståndet i km mellan två punkter (nära varandra räcker en platt jord). */
internal fun km(lat1: Double, lon1: Double, lat2: Double, lon2: Double): Double {
    val dy = (lat2 - lat1) * 111.2
    val dx = (lon2 - lon1) * 111.2 * cos(Math.toRadians((lat1 + lat2) / 2))
    return sqrt(dx * dx + dy * dy)
}

/**
 * Nyckeln appen sparar ortnamnet under (place.dart): "ort3:57.7,11.97" på
 * svenska, "ort3:en:57.7,11.97" annars; talen som Darts double.toString.
 */
internal fun appKey(lat: Double, lon: Double, lang: String): String {
    val prefix = if (lang == "sv") "ort3:" else "ort3:$lang:"
    return "flutter.$prefix${RainCheck.coarse(lat)},${RainCheck.coarse(lon)}"
}

/** Städerna där OpenStreetMaps city_district är kommunens stadsområden (place.dart). */
private val districtCities = setOf("G\u00f6teborg", "Gothenburg", "Stockholm", "Tukholma", "Malm\u00f6", "Malm\u00f8")

/** Ortnamnet ur Nominatims adress, som osmPlaceName i place.dart. */
internal fun osmPlaceName(
    address: Map<String, String>,
    fallback: String?,
    format: (Int, String) -> String,
): String? {
    val city = address["city"]
    val district = address["city_district"]
    if (city != null && district != null && address["country_code"] == "se" && city in districtCities) {
        return districtName(district, city, format)
    }
    return address["city"] ?: address["town"] ?: address["village"] ?: address["municipality"] ?: fallback
}

/** Stadsområdets namn som ett ortnamn, som districtName i place.dart. */
internal fun districtName(district: String, city: String, format: (Int, String) -> String): String {
    val d = district.trim()
    val id = when (d.lowercase(Locale.ROOT)) {
        "norr" -> R.string.place_north
        "s\u00f6der" -> R.string.place_south
        "\u00f6ster" -> R.string.place_east
        "v\u00e4ster" -> R.string.place_west
        "nordost" -> R.string.place_north_east
        "nordv\u00e4st" -> R.string.place_north_west
        "sydost" -> R.string.place_south_east
        "sydv\u00e4st" -> R.string.place_south_west
        "centrum", "innerstaden" -> R.string.place_centre
        else -> null
    }
    if (id != null) return format(id, city)
    val suffix = " stadsdelsomr\u00e5de"
    if (d.endsWith(suffix)) {
        val base = d.removeSuffix(suffix)
        return if (base.endsWith("s")) base.dropLast(1) else base
    }
    return d
}

/** Ett län eller en region, inte en ort (place.dart). */
internal fun isRegion(name: String): Boolean {
    val n = name.trim()
    return n.endsWith(" l\u00e4n") || n.endsWith(" County") || n.startsWith("Region ")
}

/** Ortnamn som slutar på s på riktigt (place.dart). */
private val endsWithS = setOf(
    "Bengtsfors", "Bolln\u00e4s", "Bor\u00e5s", "Degerfors", "Grums", "Hofors", "H\u00f6gan\u00e4s",
    "Kramfors", "M\u00f6nster\u00e5s", "Robertsfors", "Soten\u00e4s", "V\u00e4nn\u00e4s", "V\u00e4ster\u00e5s",
)

/** "Eskilstuna kommun" → "Eskilstuna", som shortPlaceName i place.dart. */
internal fun shortPlaceName(name: String): String {
    val t = name.trim()
    Regex("^(.+?) Municipality$").find(t)?.let { return it.groupValues[1] }
    val m = Regex("^(.+?) (kommun|stad|Stad)$").find(t) ?: return name
    val base = m.groupValues[1]
    if (base == "Falu") return "Falun"
    if (base.endsWith("s") && base !in endsWithS) return base.dropLast(1)
    return base
}

/**
 * Tar emot positionerna från [Follow.listen]. Har telefonen flyttat sig
 * följer regnkollen och widgetarna med direkt, som efter larmet
 * (RainReceiver).
 */
class FollowReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        @Suppress("DEPRECATION")
        val l = intent.getParcelableExtra<Location>(LocationManager.KEY_LOCATION_CHANGED) ?: return
        val pending = goAsync()
        Thread {
            try {
                if (Follow.passive(app, l) { RainCheck.log(app, it) }) {
                    RainCheck.check(app, force = true)
                    runCatching { HomeWidgets.refresh(app) }
                    HomeWidgets.updateAll(app)
                }
            } catch (e: Exception) {
                RainCheck.log(app, "passiv: fel ${e.javaClass.simpleName}")
            } finally {
                pending.finish()
            }
        }.start()
    }
}
