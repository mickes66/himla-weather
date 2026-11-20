package com.himlaweather.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.io.File
import java.util.Calendar

/**
 * Väderkontrollen: bara i bygget med OBS_CHECK (scripts/bygg-offentlig.sh
 * med OBS_CHECK=1), för utvecklarens egen telefon. Två frågor om dagen om
 * vädret stämmer med appen: kl 10 (sedan varje hel timme till kl 13) och kl
 * 14 (sedan varje hel timme till kl 21), tills svaret för den frågan är
 * sparat; trycket öppnar appen, som visar vad
 * den säger och sparar svaret (obs_check.dart). Svaren läggs rad för rad
 * (JSON) i observationer.jsonl i appens mapp på telefonens lagring:
 *
 *   adb pull /sdcard/Android/data/com.himlaweather.app/files/observationer.jsonl
 *
 * Appen slår på den (setEnabled) vid varje start i det bygget; i alla andra
 * byggen är den av och klockan ställs aldrig.
 *
 * Frågan direkt från adb: am start -n com.himlaweather.app/.HimlaActivity --ez obs_check true
 */
object ObsCheck {
    private const val PREFS = "kontroll"
    private const val CHANNEL = "kontroll"
    private const val ID = 7301
    /** Förmiddagens fråga kl 10–13, eftermiddagens kl 14–21 (dagsljus även i december). */
    private val SLOTS = listOf("fm" to 10..13, "em" to 14..21)

    fun setEnabled(context: Context, on: Boolean) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean("pa", on).apply()
        schedule(context)
    }

    private fun enabled(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean("pa", false)

    private fun day(cal: Calendar) = "${cal.get(Calendar.YEAR)}-${cal.get(Calendar.DAY_OF_YEAR)}"

    /** "fm" eller "em" för timmen, null utanför frågetiderna. */
    private fun slot(hour: Int) = SLOTS.firstOrNull { hour in it.second }?.first

    /** Svaren som finns, som "år-dag-fm"; bara de senaste dagarna sparas. */
    private fun answered(context: Context): Set<String> {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val set = prefs.getStringSet("svar", emptySet())!!.toMutableSet()
        // Före två frågor om dagen: ett svar per dag (det första kom 17 nov kl 15).
        prefs.getString("svarat", null)?.let { set.add("$it-em") }
        return set
    }

    private fun isAnswered(context: Context, cal: Calendar): Boolean {
        val s = slot(cal.get(Calendar.HOUR_OF_DAY)) ?: return true
        return "${day(cal)}-$s" in answered(context)
    }

    /**
     * Ställer klockan (eller tar bort den när kontrollen är av): nästa hela
     * timme i en frågetid vars svar saknas (10–13 förmiddagen, 14–21
     * eftermiddagen).
     */
    fun schedule(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val pending = PendingIntent.getBroadcast(
            context, ID, Intent(context, ObsReceiver::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        if (!enabled(context)) {
            alarms.cancel(pending)
            return
        }
        // En minuts marginal: ett larm som kommer några sekunder före hel
        // timme ska inte ställa samma timme en gång till.
        val cal = Calendar.getInstance().apply {
            timeInMillis = System.currentTimeMillis() + 60_000
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        // Högst två dygn fram; frågetiderna finns varje dag.
        repeat(48) {
            cal.add(Calendar.HOUR_OF_DAY, 1)
            if (!isAnswered(context, cal)) {
                if (DailyNotice.canExact(context)) {
                    alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cal.timeInMillis, pending)
                } else {
                    alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, cal.timeInMillis, pending)
                }
                return
            }
        }
    }

    fun notify(context: Context) {
        if (!enabled(context) || isAnswered(context, Calendar.getInstance())) return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, "Väderkontroll", NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = "Frågar en gång om dagen om vädret stämmer med appen"
                }
            )
        }
        val open = PendingIntent.getActivity(
            context, ID,
            Intent(context, HimlaActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra("obs_check", true),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(context)
        }
        manager.notify(
            ID,
            builder
                .setSmallIcon(R.drawable.ic_stat_rain)
                .setColor(0xFF3B79D6.toInt())
                .setContentTitle("Stämmer vädret?")
                .setContentText("Titta ut och jämför med appen.")
                .setContentIntent(open)
                .setAutoCancel(true)
                .build(),
        )
    }

    /** Notisen trycktes: appen frågar när den visar vädret (pending). */
    fun markPending(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean("fraga", true).apply()
        context.getSystemService(NotificationManager::class.java).cancel(ID)
    }

    /** Sant en gång efter att notisen tryckts. */
    fun takePending(context: Context): Boolean {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val pending = prefs.getBoolean("fraga", false)
        if (pending) prefs.edit().putBoolean("fraga", false).apply()
        return pending
    }

    /** Lägger en rad (JSON) sist i observationer.jsonl; sant om det gick. */
    fun save(context: Context, line: String): Boolean = runCatching {
        val dir = context.getExternalFilesDir(null) ?: context.filesDir
        File(dir, "observationer.jsonl").appendText(line.replace('\n', ' ') + "\n")
        // Svaret för den här frågetiden finns: inga fler påminnelser för den.
        // (Svar före 10 räknas till förmiddagen, efter 21 till eftermiddagen.)
        val cal = Calendar.getInstance()
        val hour = cal.get(Calendar.HOUR_OF_DAY)
        val s = slot(hour) ?: if (hour < 10) "fm" else "em"
        val today = day(cal)
        // Bara dagens svar behövs (klockan ser aldrig bakåt).
        val keep = answered(context).filter { it.startsWith("$today-") }.toMutableSet()
            .apply { add("$today-$s") }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putStringSet("svar", keep).remove("svarat").apply()
        context.getSystemService(NotificationManager::class.java).cancel(ID)
        schedule(context)
        true
    }.getOrDefault(false)
}

/** Klockan (10 och 14, sedan varje timme till svar): ställer nästa och visar notisen. */
class ObsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        ObsCheck.schedule(app)
        ObsCheck.notify(app)
    }
}
