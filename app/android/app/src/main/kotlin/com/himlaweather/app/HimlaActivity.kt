package com.himlaweather.app

import android.Manifest
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.content.pm.PackageManager
import android.location.Address
import android.location.Geocoder
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.location.LocationRequest
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import java.util.Locale
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Position avrundad till ungefär 1 km (toMap) via Androids egen
 * LocationManager, utan Google Play-tjänster. Kanalen "vader/position":
 *   last    → senast kända position eller null, direkt
 *   current → en ny position (eller null efter TIMEOUT_MS); med
 *             {"patient": true} väntar den längre när telefonen saknar
 *             nätverksplats (locateTimeoutMs)
 *   placeName → ortnamnet för {lat, lon} från telefonens Geocoder
 *   follow    → om Följ med i bakgrunden är på (och tillåten, Follow.kt)
 *   setFollow → slår på ({on: true}: ber om plats hela tiden) eller av;
 *               svarar {on, settings}: settings när Android inte frågade
 *               och appens inställningar öppnades i stället
 * last och current ber om behörighet först om den saknas (exakt plats, en
 * gång till för den som bara gett ungefärlig före 2.0); nekas den blir
 * svaret null. Bara en gång per start (locationAsk), utom med
 * {"ask": true}: när användaren själv vill ha sin position.
 * Positionen sparas också för regnnotisen (RainCheck). Kanalen "vader/rain":
 *   demo               → visar en regnnotis direkt (exempel om radarn inte ser regn)
 *   settings           → notisinställningarna och om appen får visa notiser
 *   saveSettings       → sparar dem
 *   openSystemSettings → telefonens notisinställningar för appen
 *   openExactAlarmSettings → "Alarm och påminnelser" för appen (Dagens väder på minuten)
 * Exempelnotisen från adb: am start -n com.himlaweather.app/.HimlaActivity --ez rain_demo true
 * (varningsnotisen: --ez warning_demo true; widgetarnas egen prognos direkt:
 * --ez widget_refresh true; dagens väder: --es daily_demo morning|midday|evening)
 * Kanalen "vader/widget" (hemskärmens widgetar, HomeWidgets):
 *   iconsVersion → versionen väderikonerna senast sparades för
 *   icons        → sparar ikonerna ({version, icons: {nyckel: png}})
 *   update       → sparar vädret (json) och ritar om widgetarna
 *   pin          → ber hemskärmen lägga ut widgeten kind; falskt om den inte kan
 *   theme        → widgetarnas utseende ("sky", "light", "dark")
 *   setTheme     → sparar det (theme) och ritar om widgetarna
 *   opacity      → bakgrunden ("solid", "glass", "clear", "none")
 *   setOpacity   → sparar den (opacity) och ritar om widgetarna
 * Kanalen "vader/app":
 *   version    → appens versionsnamn ("0.5.0-alpha")
 *   newInstall → sant om appen installerats men aldrig uppdaterats
 *   open       → öppnar länken (url) i webbläsaren
 *   share      → Androids delningsruta med texten (text)
 *   obsEnable, obsPending, obsSave → väderkontrollen (ObsCheck.kt)
 *   icon       → appikonen ("light" eller "dark", AppIcon)
 *   setIcon    → byter appikon (icon)
 */
class HimlaActivity : FlutterActivity() {
    private val handler = Handler(Looper.getMainLooper())

    /** Svaren som väntar på platsrutan: fler frågor kan komma medan den visas. */
    private val waiting = mutableListOf<() -> Unit>()

    /** Om appen redan frågat om platsen sedan den startade (locationAsk). */
    private var askedLocation = false
    private var waitingFollow: (() -> Unit)? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        RainCheck.schedule(this)
        // Har appen redan platsen kommer ingen platsfråga: fråga om notiser
        // direkt. Annars efter platsfrågan.
        if (granted()) askNotifications()
        demoFrom(intent)
    }

    /**
     * Tillbaka från telefonens inställningar eller en behörighetsruta: kanske
     * får appen nu ställa exakta larm, eller läsa platsen. Lyssningen på
     * andra appars positioner (Follow.listen) misslyckas tyst utan
     * platsbehörighet och ställdes annars om först vid nästa larm, upp till
     * 15 minuter senare (OnePlus-test 2026-12-21). En lyssning som redan
     * finns väcker Android själv när behörigheten kommer tillbaka.
     */
    override fun onResume() {
        super.onResume()
        runCatching { DailyNotice.schedule(this) }
        runCatching { ObsCheck.schedule(this) }
        runCatching { Follow.listen(applicationContext) }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        demoFrom(intent)
    }

    private fun demoFrom(intent: Intent?) {
        if (intent?.getBooleanExtra("obs_check", false) == true) {
            ObsCheck.markPending(applicationContext)
            intent.removeExtra("obs_check")
        }
        if (intent?.getBooleanExtra("rain_demo", false) == true) {
            Thread { RainCheck.run(applicationContext, demo = true) }.start()
        }
        intent?.getStringExtra("daily_demo")?.let { name ->
            val period = DailyNotice.Period.values().firstOrNull { it.name.equals(name, ignoreCase = true) }
            if (period != null) Thread { DailyNotice.run(applicationContext, period, demo = true) }.start()
        }
        if (intent?.getBooleanExtra("warning_demo", false) == true) {
            WarningCheck.demo(applicationContext)
        }
        if (intent?.getBooleanExtra("widget_refresh", false) == true) {
            Thread {
                HomeWidgets.refresh(applicationContext, force = true)
                HomeWidgets.updateAll(applicationContext)
            }.start()
        }
    }

    /** Android 13+ kräver lov för notiser; frågar en gång. */
    private fun askNotifications() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) return
        val prefs = getSharedPreferences("regn", MODE_PRIVATE)
        if (prefs.getBoolean("fragat", false)) return
        prefs.edit().putBoolean("fragat", true).apply()
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFY_REQUEST)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vader/app")
            .setMethodCallHandler { call, result ->
                val info = packageManager.getPackageInfo(packageName, 0)
                when (call.method) {
                    "version" -> result.success(info.versionName)
                    "newInstall" -> result.success(info.firstInstallTime == info.lastUpdateTime)
                    "open" -> {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(call.argument<String>("url"))))
                        result.success(null)
                    }
                    "share" -> {
                        val send = Intent(Intent.ACTION_SEND)
                            .setType("text/plain")
                            .putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                        startActivity(Intent.createChooser(send, null))
                        result.success(null)
                    }
                    // Väderkontrollen (ObsCheck.kt), bara i bygget med OBS_CHECK.
                    "obsEnable" -> {
                        ObsCheck.setEnabled(applicationContext, call.argument<Boolean>("on") == true)
                        result.success(null)
                    }
                    "obsPending" -> result.success(ObsCheck.takePending(applicationContext))
                    "obsSave" -> result.success(ObsCheck.save(applicationContext, call.argument<String>("line") ?: ""))
                    "icon" -> result.success(AppIcon.current(applicationContext))
                    "setIcon" -> {
                        AppIcon.set(applicationContext, call.argument<String>("icon") ?: "light")
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vader/widget")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "iconsVersion" -> result.success(HomeWidgets.iconsVersion(applicationContext))
                    "icons" -> {
                        val icons = call.argument<Map<*, *>>("icons").orEmpty()
                        val version = call.argument<String>("version")
                        Thread {
                            HomeWidgets.saveIcons(applicationContext, version, icons)
                            handler.post { result.success(null) }
                        }.start()
                    }
                    "update" -> {
                        val json = call.arguments as String
                        Thread {
                            HomeWidgets.save(applicationContext, json)
                            handler.post { result.success(null) }
                        }.start()
                    }
                    "pin" -> result.success(HomeWidgets.pin(this, call.argument<String>("kind") ?: ""))
                    "theme" -> result.success(HomeWidgets.theme(applicationContext))
                    "opacity" -> result.success(HomeWidgets.opacity(applicationContext))
                    "setOpacity" -> {
                        val opacity = call.argument<String>("opacity") ?: "glass"
                        Thread {
                            HomeWidgets.setOpacity(applicationContext, opacity)
                            handler.post { result.success(null) }
                        }.start()
                    }
                    "setTheme" -> {
                        val theme = call.argument<String>("theme") ?: "sky"
                        Thread {
                            HomeWidgets.setTheme(applicationContext, theme)
                            handler.post { result.success(null) }
                        }.start()
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vader/rain")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "demo" -> {
                        Thread { RainCheck.run(applicationContext, demo = true) }.start()
                        result.success(null)
                    }
                    "settings" -> result.success(RainCheck.settings(applicationContext))
                    "saveSettings" -> {
                        RainCheck.saveSettings(applicationContext, call.arguments as Map<*, *>)
                        result.success(null)
                    }
                    "openExactAlarmSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            startActivity(
                                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName"))
                            )
                        }
                        result.success(null)
                    }
                    "openBatterySettings" -> {
                        // Appinformationen: ett tryck till på batteriet. Listan
                        // (IGNORE_BATTERY_OPTIMIZATION_SETTINGS) visar på Pixeln
                        // bara appar som redan är obegränsade.
                        startActivity(
                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
                        )
                        result.success(null)
                    }
                    "openSystemSettings" -> {
                        startActivity(
                            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vader/position")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "placeName" -> placeName(
                        call.argument<Double>("lat")!!,
                        call.argument<Double>("lon")!!,
                        call.argument<String>("lang") ?: "sv",
                    ) { result.success(it) }
                    // Landets namn på appens språk ("Nederländerna"), för
                    // Inställningar → Högtider; null om Android inte känner koden.
                    "countryName" -> {
                        val code = call.argument<String>("code")!!.uppercase(Locale.ROOT)
                        val lang = Locale.forLanguageTag(call.argument<String>("lang") ?: "sv")
                        val name = Locale("", code).getDisplayCountry(lang)
                        result.success(name.takeIf { it.isNotBlank() && it != code })
                    }
                    // Telefonens platstjänst (snabbinställningen "Plats"). Är
                    // den av får appen ingen position fast behörigheten finns,
                    // och säger det i stället för bara "Ingen position"
                    // (en användare i IzzyOnDroids ärende 2026-12-01).
                    "locationOn" -> result.success(locationOn())
                    "openLocationSettings" -> {
                        runCatching { startActivity(Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)) }
                        result.success(null)
                    }
                    "follow" -> result.success(Follow.on(applicationContext))
                    "setFollow" -> setFollow(call.argument<Boolean>("on") == true) { result.success(it) }
                    "last", "current" -> withPermission(explicit = call.argument<Boolean>("ask") == true) { granted ->
                        when {
                            !granted -> result.success(null)
                            call.method == "last" -> result.success(lastOrSaved()?.let(::toMap))
                            else -> current(call.argument<Boolean>("patient") == true) {
                                result.success(it?.let(::toMap))
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun granted() =
        checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED

    private fun fine() =
        checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED

    /**
     * Ber om exakt plats (Android låter användaren välja ungefärlig i samma
     * ruta). Den som redan gett ungefärlig plats tillfrågas en gång till om
     * exakt ("platsExakt"): med bara ungefärlig ger Android en ny position
     * högst var tionde minut och bara ur nätet (LocationProviderManager
     * MIN_COARSE_INTERVAL_MS, QUALITY_LOW_POWER), så appen visade Hallerna
     * ända till Kungälv i bilen trots att man drog för att uppdatera
     * (Sony-testaren 2026-11-22).
     */
    private fun withPermission(explicit: Boolean = false, then: (Boolean) -> Unit) {
        val prefs = getSharedPreferences("regn", MODE_PRIVATE)
        val ready = granted() && (fine() || prefs.getBoolean("platsExakt", false))
        when (locationAsk(ready, showing = waiting.isNotEmpty(), askedBefore = askedLocation, explicit = explicit)) {
            LocationAsk.ANSWER -> then(granted())
            LocationAsk.WAIT -> waiting += { then(granted()) }
            LocationAsk.REQUEST -> {
                askedLocation = true
                prefs.edit().putBoolean("platsExakt", true).apply()
                waiting += { then(granted()) }
                requestPermissions(
                    arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION),
                    REQUEST,
                )
            }
        }
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code == REQUEST) {
            val answers = waiting.toList()
            waiting.clear()
            answers.forEach { it() }
            askNotifications()
        }
        if (code == FOLLOW_REQUEST) {
            waitingFollow?.invoke()
            waitingFollow = null
        }
    }

    /**
     * Följ med i bakgrunden (Follow.kt). Appen förklarar först (rutan i
     * Inställningar), sedan frågar Android: vanlig plats om den saknas, och
     * plats hela tiden. Android 11 och senare frågar inte i en ruta utan
     * öppnar appens platsinställning, där "hela tiden" väljs. Har användaren
     * nekat förut frågar Android inte alls (svaret kommer direkt): då öppnas
     * appens inställningar, och sidan läser om läget när man kommer tillbaka.
     */
    private fun setFollow(on: Boolean, done: (Map<String, Boolean>) -> Unit) {
        Follow.set(applicationContext, on)
        // Larmet följer läget (RainCheck.arm: Följ med med widgetar räcker).
        runCatching { RainCheck.arm(applicationContext) }
        if (!on) return done(followReply(false))
        withPermission(explicit = true) { granted ->
            when {
                !granted -> done(followReply(false))
                Follow.allowed(this) -> done(followReply(true))
                else -> {
                    val asked = SystemClock.elapsedRealtime()
                    waitingFollow = {
                        val ok = Follow.allowed(this)
                        val silent = !ok && SystemClock.elapsedRealtime() - asked < 500
                        if (silent) {
                            startActivity(
                                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")),
                            )
                        }
                        done(followReply(ok, silent))
                    }
                    requestPermissions(arrayOf(Manifest.permission.ACCESS_BACKGROUND_LOCATION), FOLLOW_REQUEST)
                }
            }
        }
    }

    /** Svaret till setFollow: på, och om appens inställningar öppnades. */
    private fun followReply(on: Boolean, settings: Boolean = false): Map<String, Boolean> =
        mapOf(Pair("on", on), Pair("settings", settings))

    private val manager get() = getSystemService(LocationManager::class.java)

    /** Leverantörerna i den ordning de brukar ha en grov position. */
    private fun providers(): List<String> {
        val all = manager.getProviders(true)
        val order = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) add(LocationManager.FUSED_PROVIDER)
            add(LocationManager.NETWORK_PROVIDER)
            add(LocationManager.GPS_PROVIDER)
            add(LocationManager.PASSIVE_PROVIDER)
        }
        return order.filter { it in all }
    }

    @Suppress("MissingPermission")
    private fun last(): Location? =
        providers().mapNotNull { runCatching { manager.getLastKnownLocation(it) }.getOrNull() }
            .maxByOrNull { it.time }

    /**
     * Telefonens senast kända position, eller appens egen sparade
     * (RainCheck.savePosition) när den är nyare. Efter en omstart har Android
     * ingen senast känd position förrän någon app frågat, och med bara GPS
     * inomhus kommer ingen ny: appen bytte då från Göteborg till Eskilstuna
     * fast den visste var man var (Breezy Weather sparar sin egen likadant,
     * 2026-12-02). Den sparade har leverantören [SAVED]: toMap sparar den inte
     * igen och märker den, så att appen säger "Ingen position, visar …".
     */
    private fun lastOrSaved(): Location? {
        val phone = last()
        val prefs = getSharedPreferences("regn", MODE_PRIVATE)
        val lat = prefs.getFloat("lat", Float.NaN)
        val lon = prefs.getFloat("lon", Float.NaN)
        if (lat.isNaN() || lon.isNaN()) return phone
        val at = prefs.getLong(Follow.SAVED_AT, 0L)
        if (!useSaved(phone?.time, at)) return phone
        return Location(SAVED).apply {
            latitude = lat.toDouble()
            longitude = lon.toDouble()
            time = at
        }
    }

    /** Om platstjänsten är på (snabbinställningen "Plats"). */
    @Suppress("DEPRECATION")
    private fun locationOn(): Boolean = runCatching {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            manager.isLocationEnabled
        } else {
            Settings.Secure.getInt(contentResolver, Settings.Secure.LOCATION_MODE) !=
                Settings.Secure.LOCATION_MODE_OFF
        }
    }.getOrDefault(true)

    /** Om telefonen kan ge en position ur wifi och mobilmaster (inte bara GPS). */
    private fun networkLocation(): Boolean =
        runCatching { manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) }.getOrDefault(false)

    @Suppress("MissingPermission")
    private fun current(patient: Boolean = false, done: (Location?) -> Unit) {
        val network = networkLocation()
        val enabled = providers()
        val provider = locateProvider(enabled, network) ?: return done(lastOrSaved())
        val wait = locateTimeoutMs(patient, network)
        ask(provider, wait) { location ->
            if (location == null && gpsAfterNetwork(patient, provider, enabled)) {
                // Nätverksplatsen sa ingenting: GPS:en resten av minuten.
                ask(LocationManager.GPS_PROVIDER, PATIENT_MS - wait) { done(it ?: lastOrSaved()) }
            } else {
                done(location ?: lastOrSaved())
            }
        }
    }

    /** En position från [provider], eller null efter [wait] ms. */
    @Suppress("MissingPermission", "DEPRECATION")
    private fun ask(provider: String, wait: Long, done: (Location?) -> Unit) {
        val cancel = CancellationSignal()
        var finished = false
        val finish = { location: Location? ->
            if (!finished) {
                finished = true
                cancel.cancel()
                done(location)
            }
        }
        handler.postDelayed({ cancel.cancel(); finish(null) }, wait)
        // Kastar telefonens platstjänst (leverantören försvann mellan
        // providers() och frågan, en tillverkare som säger SecurityException
        // fast behörigheten finns) blir svaret ingen position i stället för
        // en krasch efter behörighetsrutan eller en app som fastnar på
        // "Hittar din plats…".
        try {
            if (wait > 30_000L && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // getCurrentLocation slutar efter högst 30 s (Androids tak), så
                // den långa väntan på GPS:en som en prenumeration på en position.
                val listener = LocationListener { finish(it) }
                cancel.setOnCancelListener { runCatching { manager.removeUpdates(listener) } }
                val request = LocationRequest.Builder(1_000L).setMaxUpdates(1).setDurationMillis(wait).build()
                manager.requestLocationUpdates(provider, request, mainExecutor, listener)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                manager.getCurrentLocation(provider, cancel, mainExecutor) { finish(it) }
            } else {
                manager.requestSingleUpdate(provider, { finish(it) }, Looper.getMainLooper())
            }
        } catch (e: RuntimeException) {
            finish(null)
        }
    }

    /**
     * Ortnamnet från telefonens egen tjänst (Geocoder; på de flesta
     * telefoner Googles). Svaret: {"present": finns tjänsten, "name": ort
     * eller null, "country": landskoden eller null}. Utan tjänst slår appen
     * upp namnet själv (place.dart).
     */
    @Suppress("DEPRECATION")
    private fun placeName(lat: Double, lon: Double, lang: String, done: (Map<String, Any?>) -> Unit) {
        if (!Geocoder.isPresent()) return done(mapOf("present" to false, "name" to null, "country" to null))
        // Namnen på appens språk ("Göteborg" / "Gothenburg").
        val geocoder = Geocoder(this, if (lang == "sv") Locale("sv", "SE") else Locale.forLanguageTag(lang))
        fun answer(list: List<Address>?) {
            val a = list?.firstOrNull()
            // Inte länet (adminArea): "Södermanlands län" säger inte var man
            // är (en testare 2026-11-03); utan ort tar appen OpenStreetMap.
            val name = a?.locality ?: a?.subLocality ?: a?.subAdminArea
            // Landskoden ("SE") för högtiderna och däckreglerna (country.dart).
            handler.post { done(mapOf("present" to true, "name" to name, "country" to a?.countryCode)) }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            geocoder.getFromLocation(lat, lon, 1, object : Geocoder.GeocodeListener {
                override fun onGeocode(addresses: MutableList<Address>) = answer(addresses)
                override fun onError(message: String?) = answer(null)
            })
        } else {
            Thread { answer(runCatching { geocoder.getFromLocation(lat, lon, 1) }.getOrNull()) }.start()
        }
    }

    /**
     * Positionen avrundad till 0,01° (ungefär 1 km) innan den lämnar den
     * här klassen: med exakt plats ska ändå inget mer exakt än förut nå
     * appen, servrarna eller vädertjänsterna.
     */
    private fun toMap(l: Location): Map<String, Any> {
        val lat = RainCheck.coarse(l.latitude)
        val lon = RainCheck.coarse(l.longitude)
        val saved = l.provider == SAVED
        if (!saved) {
            RainCheck.savePosition(applicationContext, lat, lon, if (l.time > 0) l.time else System.currentTimeMillis())
        }
        return mapOf(
            "lat" to lat,
            "lon" to lon,
            "time" to l.time,
            "saved" to saved,
        )
    }

    companion object {
        private const val REQUEST = 1
        private const val NOTIFY_REQUEST = 2
        private const val FOLLOW_REQUEST = 3
        const val TIMEOUT_MS = 10_000L
        const val PATIENT_MS = 60_000L

        /** Leverantören för appens egen sparade position (lastOrSaved). */
        const val SAVED = "himla-sparad"

        // Appens id före 1.6.1-alpha.
    }
}

/**
 * Hur länge appen väntar på en ny position. Utan nätverksplats (GrapheneOS
 * har den avstängd från början, LineageOS utan microG saknar den, andra
 * Android om Googles platsnoggrannhet är av) finns bara GPS, som från kallt
 * läge ofta behöver mer än tio sekunder även utomhus: appen visade
 * reservplatsen fast telefonen kunde fått en position (2026-11-20). Den
 * långa väntan bara för kollen om telefonen flyttat sig ([patient]), som
 * inte håller upp skärmen; starten väntar som förut.
 */
internal fun locateTimeoutMs(patient: Boolean, network: Boolean): Long =
    if (patient && !network) HimlaActivity.PATIENT_MS else HimlaActivity.TIMEOUT_MS

/**
 * Vilken leverantör appen frågar ([enabled] i ordningen från providers(),
 * fused först). Utan nätverksplats GPS direkt: fused ger en grov position
 * bara ur nätverket och startade aldrig GPS:en, så en GrapheneOS-telefon
 * fick ingen position på en hel dag (2026-11-20). Android gör GPS:ens
 * position grov om användaren bara gett ungefärlig plats.
 */
/**
 * GPS:en efter en tom nätverksplats, bara i kollen om telefonen flyttat
 * sig ([patient], håller inte upp skärmen). OnePlus med LineageOS och
 * microG utan simkort 2026-11-26: nätverksplatsen var påslagen men gav
 * aldrig något, så appen tog telefonens senast kända position, en
 * GPS-punkt i Strängnäs fyra timmar gammal, fast telefonen låg hemma.
 */
/**
 * Om appens sparade position (sparad [savedAt]) ska användas i stället för
 * telefonens senast kända (tagen [phoneTime], null om den saknas): när
 * telefonen inte har någon eller den sparade är nyare.
 */
internal fun useSaved(phoneTime: Long?, savedAt: Long): Boolean =
    phoneTime == null || savedAt > phoneTime

/** Vad withPermission gör när appen behöver platsen. */
internal enum class LocationAsk {
    /** Svara direkt med behörigheten som den är. */
    ANSWER,

    /** Rutan visas redan: svara när den stängs. */
    WAIT,

    /** Visa Androids platsruta. */
    REQUEST,
}

/**
 * Om appen ska fråga om platsen ([ready]: behörigheten finns och är
 * exakt, eller appen har redan bett om exakt; [showing]: rutan visas;
 * [askedBefore]: appen har frågat sedan den startade; [explicit]:
 * användaren bad själv om sin position). Bara en gång per start av sig
 * själv: har man nekat för gott visar Android ingen ruta men startar ändå
 * sin osynliga behörighetsaktivitet, appen kommer "tillbaka", frågar
 * igen och så vidare. Runt fjorton frågor i sekunden, och en Samsung med
 * Android 17 kraschade efter några sekunder (Gotland 2026-12-04, sedan
 * 2.0.1 som frågar direkt när appen kommer tillbaka till reservplatsen).
 * Två frågor efter varandra (last, sedan current) fick också två rutor.
 */
internal fun locationAsk(ready: Boolean, showing: Boolean, askedBefore: Boolean, explicit: Boolean): LocationAsk =
    when {
        ready -> LocationAsk.ANSWER
        showing -> LocationAsk.WAIT
        askedBefore && !explicit -> LocationAsk.ANSWER
        else -> LocationAsk.REQUEST
    }

internal fun gpsAfterNetwork(patient: Boolean, provider: String, enabled: List<String>): Boolean =
    patient && provider != LocationManager.GPS_PROVIDER && LocationManager.GPS_PROVIDER in enabled

internal fun locateProvider(enabled: List<String>, network: Boolean): String? =
    if (!network && LocationManager.GPS_PROVIDER in enabled) {
        LocationManager.GPS_PROVIDER
    } else {
        enabled.firstOrNull { it != LocationManager.PASSIVE_PROVIDER }
    }
