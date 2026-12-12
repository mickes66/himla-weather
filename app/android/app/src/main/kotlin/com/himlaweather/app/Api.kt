package com.himlaweather.app

import java.net.HttpURLConnection
import java.net.URL

/**
 * Appens server (api.himlaweather.com), som i lib/data/api.dart: adressen
 * läggs till när appen byggs (--dart-define=API_HOST, till BuildConfig via
 * build.gradle.kts). Utan den har bygget ingen server, och det som går via
 * den uteblir (null) som när nätet inte svarar.
 */
object Api {
    /** Kännetecknet servern känner igen appen på; samma som i Dart. */
    const val USER_AGENT = "HimlaVader/1.0 https://himlaweather.com"

    val host: String get() = BuildConfig.API_HOST

    /** En anslutning till [pathAndQuery] på servern med kännetecknet, eller null utan server. */
    fun open(pathAndQuery: String): HttpURLConnection? {
        if (host.isEmpty()) return null
        return (URL("https://$host$pathAndQuery").openConnection() as HttpURLConnection).apply {
            setRequestProperty("User-Agent", USER_AGENT)
        }
    }
}
