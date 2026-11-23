package com.himlaweather.app

import android.content.Context
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

/**
 * Appens prognos (alla tretton modellerna) hämtad i bakgrunden, så att den
 * är högst ungefär en timme gammal när appen öppnas. Körs av
 * bakgrundskollen (RainWorker, var 15:e minut) men hämtar bara när
 * prognosen är äldre än [EVERY]. Skriver samma post som appens cache
 * (Cache i repository.dart, nyckeln "forecast" i Flutters
 * SharedPreferences) med adressen appen själv sparade, så att svaret är
 * exakt det appen skulle ha hämtat. Ett anrop är ungefär 30 kB komprimerat.
 */
object AppForecast {
    private const val FLUTTER_PREFS = "FlutterSharedPreferences"
    private const val KEY = "flutter.forecast"
    private const val PREFS = "app_prognos"

    /** Lite under en timme: kollen körs var 15:e minut, inte på minuten. */
    private const val EVERY = 55 * 60_000L

    /** Ett misslyckat försök görs om tidigast efter en kvart. */
    private const val RETRY = 15 * 60_000L

    /** Har appen inte själv hämtat på en vecka används den inte: ingen hämtning. */
    private const val UNUSED = 7 * 24 * 60 * 60_000L

    fun refresh(context: Context, log: (String) -> Unit = {}) {
        val flutter = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
        val raw = flutter.getString(KEY, null) ?: return
        val old = runCatching { JSONObject(raw) }.getOrNull() ?: return
        // Äldre cache utan adress: appen sparar den vid nästa hämtning.
        val url = old.optString("url").takeIf { it.startsWith("https://api.open-meteo.com/") } ?: return
        // Följ med i bakgrunden har flyttat platsen: appens prognos gäller
        // där den senast öppnades, och appen hämtar ny för platsen den hittar.
        val uri = android.net.Uri.parse(url)
        val lat = uri.getQueryParameter("latitude")?.toDoubleOrNull()
        val lon = uri.getQueryParameter("longitude")?.toDoubleOrNull()
        if (lat != null && lon != null && Follow.moved(context, lat, lon) != null) return
        val now = System.currentTimeMillis()
        val opened = old.optLong("opened", 0)
        if (opened == 0L || now - opened > UNUSED) return
        val fetched = runCatching { parseFetched(old.getString("fetched")) }.getOrNull() ?: return
        if (now - fetched < EVERY) return
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (now - prefs.getLong("forsok", 0) < RETRY) return
        prefs.edit().putLong("forsok", now).apply()
        val body = runCatching { get(url) }.getOrElse {
            log("app-prognos: misslyckades (${it.message})")
            return
        }
        // Bara ett svar med timmar: annars står appens gamla kvar.
        if (runCatching { JSONObject(body).has("hourly") }.getOrDefault(false).not()) return
        val fresh = JSONObject(raw)
            .put("body", body)
            .put("fetched", format(now, utc = true) + "Z")
        flutter.edit().putString(KEY, fresh.toString()).apply()
        log("app-prognos: hämtad i bakgrunden")
    }

    /**
     * Appen skriver lokal tid utan zon ("2026-11-07T15:04:05.123456"),
     * bakgrunden UTC med Z. Sekunder räcker (java.time finns först i
     * Android 8, appen går från 7).
     */
    private fun parseFetched(text: String): Long {
        val utc = text.endsWith("Z")
        val f = SimpleDateFormat(PATTERN, Locale.ROOT)
        if (utc) f.timeZone = TimeZone.getTimeZone("UTC")
        return f.parse(text.take(19))!!.time
    }

    private fun format(millis: Long, utc: Boolean): String {
        val f = SimpleDateFormat(PATTERN, Locale.ROOT)
        if (utc) f.timeZone = TimeZone.getTimeZone("UTC")
        return f.format(millis)
    }

    private const val PATTERN = "yyyy-MM-dd'T'HH:mm:ss"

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
}
