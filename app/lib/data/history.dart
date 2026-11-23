import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'blend.dart';
import 'open_meteo.dart' show coarse;
import 'language.dart';

/// Vädret dag för dag bakåt på platsen, för "årets varmaste dag", "första
/// frostnatten" och liknande. Från Open-Meteos historiska prognoser (de
/// högupplösta modellerna, timme noll), hämtat en gång per dygn och plats.
/// Från 1 augusti året innan (för hösten och vintern) eller 1 januari,
/// det som är tidigast.
class History {
  const History(this.days);

  /// Datum → (högsta, lägsta, snö i cm).
  final Map<DateTime, (double, double, double)> days;

  Iterable<(double, double, double)> _since(DateTime from, DateTime before) =>
      days.entries
          .where((e) => !e.key.isBefore(from) && e.key.isBefore(before))
          .map((e) => e.value);

  static History parse(String raw) {
    final daily = (jsonDecode(raw) as Map)['daily'] as Map;
    final times = (daily['time'] as List).cast<String>();
    List<double?> col(String k) => [
      for (final v in daily[k] as List) (v as num?)?.toDouble(),
    ];
    final hi = col('temperature_2m_max'), lo = col('temperature_2m_min');
    final snow = col('snowfall_sum');
    return History({
      for (var i = 0; i < times.length; i++)
        if (hi[i] != null && lo[i] != null)
          DateTime.parse(times[i]): (hi[i]!, lo[i]!, snow[i] ?? 0),
    });
  }
}

/// Höstens början för frost och snö: 1 augusti.
DateTime autumnStart(DateTime now) =>
    DateTime(now.month >= 8 ? now.year : now.year - 1, 8, 1);

Future<History?> fetchHistory(double lat, double lon, DateTime now) async {
  final today = DateTime(now.year, now.month, now.day);
  final la = coarse(lat), lo = coarse(lon);
  final key = 'historik';
  final prefs = await SharedPreferences.getInstance();
  try {
    final cached = jsonDecode(prefs.getString(key) ?? 'null');
    if (cached is Map &&
        cached['dag'] == today.toIso8601String() &&
        cached['lat'] == la &&
        cached['lon'] == lo) {
      return History.parse(cached['body'] as String);
    }
  } catch (_) {
    // trasig cache: hämta på nytt
  }
  final jan1 = DateTime(now.year, 1, 1), aug1 = autumnStart(now);
  final start = jan1.isBefore(aug1) ? jan1 : aug1;
  final end = DateTime(today.year, today.month, today.day - 1);
  String d(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';
  try {
    final r = await http
        .get(
          Uri.https('historical-forecast-api.open-meteo.com', '/v1/forecast', {
            'latitude': '$la',
            'longitude': '$lo',
            'start_date': d(start),
            'end_date': d(end),
            'daily': 'temperature_2m_max,temperature_2m_min,snowfall_sum',
            'timezone': 'auto',
          }),
        )
        .timeout(const Duration(seconds: 30));
    if (r.statusCode != 200) return null;
    final h = History.parse(r.body);
    await prefs.setString(
      key,
      jsonEncode({
        'dag': today.toIso8601String(),
        'lat': la,
        'lon': lo,
        'body': r.body,
      }),
    );
    return h;
  } catch (_) {
    return null;
  }
}

/// En väderhändelse värd att nämna idag, med vilken sorts bild.
enum RecordKind { warm, cold, frost, snow }

/// "Första"-händelserna (första isdagen, frostnatten, snön osv.) som appen
/// redan har visat, med dagen de visades. Prognosen och historiken kan gå
/// isär: dagen då prognosen sa −1° som högst kan i efterhand bli +0,2°, och
/// då skulle "vinterns första isdag" annars komma tillbaka nästa kalla dag.
class SeasonFirsts {
  static Map<String, DateTime> shown = {};
  static const _key = 'seasonFirsts';

  static Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return;
      shown = {
        for (final MapEntry(:key, :value)
            in (jsonDecode(raw) as Map<String, dynamic>).entries)
          key: DateTime.parse(value as String),
      };
    } catch (_) {}
  }

  /// Sparar att [id] visades idag, om det inte redan är sparat för idag.
  static void remember(String id, DateTime today) {
    if (shown[id] == today) return;
    shown = {...shown, id: today};
    SharedPreferences.getInstance().then(
      (p) => p.setString(
        _key,
        jsonEncode({
          for (final e in shown.entries) e.key: e.value.toIso8601String(),
        }),
      ),
      onError: (_) {},
    );
  }
}

/// Väderhändelser värda att nämna idag, jämfört med historiken.
///
/// Under våren och tidig vinter slår varje ny dag "årets rekord", så där
/// gäller första gången per säsong (SMHI:s gränser): sommardag 25°,
/// högsommardag 30°, tropisk natt, frostnatt, snö, isdag och −10°. Rekord
/// ("årets varmaste") bara i juli–augusti och "vinterns kallaste" i
/// januari–februari, och har ett rekord slagits de senaste 14 dagarna krävs
/// en grad till.
///
/// [shown] är de "första" som redan visats (id → dag, se [SeasonFirsts]):
/// visades en tidigare dag samma säsong kommer den inte igen. [announce]
/// får id:t för varje "första" som visas idag.
List<(RecordKind, String)> weatherRecords(
  History h,
  List<Hour> hours,
  DateTime now, {
  Map<String, DateTime> shown = const {},
  void Function(String id, DateTime today)? announce,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final todays = hours
      .where((x) => !x.time.isBefore(today) && x.time.isBefore(tomorrow))
      .toList();
  // Natten som kommer: 18 idag till 9 imorgon.
  final night = hours
      .where(
        (x) =>
            !x.time.isBefore(today.add(const Duration(hours: 18))) &&
            x.time.isBefore(tomorrow.add(const Duration(hours: 9))),
      )
      .toList();
  if (todays.isEmpty) return const [];
  double maxOf(Iterable<double> xs) => xs.reduce((a, b) => a > b ? a : b);
  double minOf(Iterable<double> xs) => xs.reduce((a, b) => a < b ? a : b);
  final high = maxOf(todays.map((x) => x.temperature));
  final dayLow = minOf(todays.map((x) => x.temperature));
  final low = night.isEmpty ? null : minOf(night.map((x) => x.temperature));
  String deg(double c) {
    final r = c.round();
    return r < 0 ? '−${-r}°' : '$r°';
  }

  final m = now.month;
  final jan1 = DateTime(now.year, 1, 1);
  final year = h._since(jan1, today).toList();
  final autumn = h._since(autumnStart(now), today).toList();
  final winterStart = DateTime(m >= 8 ? now.year : now.year - 1, 10, 1);
  final winter = h._since(winterStart, today).toList();
  final out = <(RecordKind, String)>[];

  // En "första" som inte redan visats en tidigare dag den här säsongen
  // (kalenderåret för värmen, från 1 augusti för kylan och snön).
  bool first(String id, {bool warm = false}) {
    final at = shown[id];
    if (at != null &&
        !at.isBefore(warm ? jan1 : autumnStart(now)) &&
        at.isBefore(today)) {
      return false;
    }
    announce?.call(id, today);
    return true;
  }

  // Rekord med spärr: slogs ett rekord någon av de senaste 14 dagarna
  // (jämfört med dagarna före), krävs en grad till.
  bool recordNow(
    List<DateTime> dates,
    double Function(DateTime) value,
    double candidate, {
    required bool higher,
  }) {
    if (dates.length < 30) return false;
    double best(Iterable<DateTime> ds) =>
        ds.map(value).reduce((a, b) => (higher ? a > b : a < b) ? a : b);
    final record = best(dates);
    final cutoff = DateTime(today.year, today.month, today.day - 14);
    final before = dates.where((d) => d.isBefore(cutoff)).toList();
    final recent =
        before.isEmpty ||
        (higher ? record > best(before) : record < best(before));
    final margin = recent ? 1.0 : 0.3;
    return higher ? candidate > record + margin : candidate < record - margin;
  }

  final yearDates = h.days.keys
      .where((d) => !d.isBefore(jan1) && d.isBefore(today))
      .toList();
  final winterDates = h.days.keys
      .where((d) => !d.isBefore(winterStart) && d.isBefore(today))
      .toList();

  // Värme: första sommardagen och högsommardagen, tropisk natt, och årets
  // varmaste i juli–augusti.
  if (year.length >= 30 && m >= 4 && m <= 9) {
    final yearHigh = maxOf(year.map((d) => d.$1));
    if (high >= 30 && yearHigh < 30) {
      if (first('hotDay', warm: true)) {
        out.add((RecordKind.warm, tr.recFirstHotDay(deg(high))));
      }
    } else if (high >= 25 && yearHigh < 25) {
      if (first('summerDay', warm: true)) {
        out.add((RecordKind.warm, tr.recFirstSummerDay(deg(high))));
      }
    } else if ((m == 7 || m == 8) &&
        recordNow(yearDates, (d) => h.days[d]!.$1, high, higher: true)) {
      out.add((RecordKind.warm, tr.recWarmestDay(deg(high))));
    }
  }
  if (low != null && low >= 20 && m >= 6 && m <= 8) {
    out.add((RecordKind.warm, tr.recTropicalNight));
  }

  // Kyla och vinter.
  if (low != null && autumn.length >= 14) {
    if (m >= 8 && low <= 0 && autumn.every((d) => d.$2 > 0) && first('frost')) {
      out.add((RecordKind.frost, tr.recFirstFrost));
    }
    if (low <= -10 && autumn.every((d) => d.$2 > -10)) {
      if (first('minus10')) {
        out.add((RecordKind.cold, tr.recFirstMinus10(deg(low))));
      }
    } else if ((m == 1 || m == 2) &&
        recordNow(winterDates, (d) => h.days[d]!.$2, low, higher: false)) {
      out.add((RecordKind.cold, tr.recColdestNight(deg(low))));
    }
  }
  if (autumn.length >= 14 &&
      high < 0 &&
      dayLow < 0 &&
      autumn.every((d) => d.$1 >= 0) &&
      winter.isNotEmpty &&
      first('iceDay')) {
    out.add((RecordKind.cold, tr.recFirstIceDay));
  }
  // Första snön: snö idag (modellernas snöandel och nederbörd) och ingen
  // snö sedan 1 augusti.
  final snowToday = todays.any(
    (x) => x.snowShare >= 0.5 && x.precipitation >= 0.2,
  );
  if (snowToday &&
      autumn.length >= 14 &&
      autumn.every((d) => d.$3 < 0.2) &&
      first('snow')) {
    out.add((RecordKind.snow, tr.recFirstSnow));
  }
  return out;
}
