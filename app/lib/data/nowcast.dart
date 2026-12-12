import 'dart:convert';
import 'dart:math' show max, min;
import 'dart:io' show HttpDate;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'blend.dart' show Hour, rainHour;
import 'language.dart';
import 'open_meteo.dart' show coarse;
import 'opera.dart';
import 'place.dart' show placeCountry;
import 'place_time.dart';

const _clock = Clock();

/// Från den här takten (mm/h) räknas det som att det regnar.
const nowcastRain = 0.1;

/// Risken för en timme radarn ser torr när stationen nyss mätt nederbörd
/// (högst; modellernas om den är lägre). Se observed.dart, wetBefore.
const justWetChance = 0.2;

/// Risken för timmen som pågår och nästa när radarn är torr men närmaste
/// stationens väderkod säger nederbörd nu (observed.dart, [fallingNow]).
/// vader/scripts/vaderkod.py: en månad i Eskilstuna och Göteborg föll det
/// något nästa timme i 33–43 % av de fallen, mot ~1 % när koden säger inget.
const fallingNearChance = 0.3;

/// Ett uppehåll är minst så här många torra steg i rad (15 min), eller
/// torrt resten av fönstret; ett kortare glapp hör till samma regn.
const nowcastGap = 3;

/// Det första regnet i [s]: (första blöta steget, första steget i ett
/// riktigt uppehåll), där uppehållet är null om det regnar fönstret ut.
/// null om det inte regnar alls.
(int, int?)? rainEvent(List<(DateTime, double)> s) {
  bool wet(int i) => s[i].$2 >= nowcastRain;
  final start = Iterable<int>.generate(s.length).where(wet).firstOrNull;
  if (start == null) return null;
  var i = start;
  while (i < s.length) {
    if (wet(i)) {
      i++;
      continue;
    }
    var j = i;
    while (j < s.length && !wet(j)) {
      j++;
    }
    // Torrt fönstret ut räknas också: längre än så ser radarn inte.
    if (j - i >= nowcastGap || j == s.length) return (start, i);
    i = j;
  }
  return (start, null);
}

/// Vad som faller vid [t] grader när bara radarn vet att något faller.
Precip precipAt(double t) => t <= 0.5
    ? Precip.snow
    : t <= 2.5
    ? Precip.sleet
    : Precip.rain;

/// Snöandelen (som [Hour.snowShare]) för [precipAt]: snö 1, snöblandat
/// hälften, regn 0.
double snowShareAt(double t) => switch (precipAt(t)) {
  Precip.snow => 1.0,
  Precip.sleet => 0.5,
  Precip.rain => 0.0,
};

/// Vad som faller; [name] ("rain", "sleet", "snow") väljer texten i
/// meningarna (ncStopsSoon, ncShower).
enum Precip {
  rain,
  sleet,
  snow;

  /// Efter den kraftigaste takten (mm/h); snö mäts som smält vatten.
  String word(double peak) => switch (this) {
    rain =>
      peak < 1
          ? tr.ncLightRain
          : peak < 4
          ? tr.ncRain
          : tr.ncHeavyRain,
    sleet => peak < 1 ? tr.ncLightSleet : tr.ncSleet,
    snow =>
      peak < 1
          ? tr.ncLightSnow
          : peak < 2.5
          ? tr.ncSnow
          : tr.ncHeavySnow,
  };
}

/// MET Norways nowcast: nederbörden från radarn var 5:e minut, ungefär två
/// timmar fram. Utanför Norden i stället Open-Meteos 15-minutersprognos
/// ([radar] false), delad i samma 5-minuterssteg.
class Nowcast {
  Nowcast(
    this.updated,
    this.steps, {
    this.coverage = true,
    this.temperature,
    this.radar = true,
    this.wetBefore = false,
    this.fallingNear = false,
    this.observed,
  });

  /// Utanför Norden: tiden för OPERA-radarbilden som har satt stegen runt
  /// nu (se [withObserved]); null utan.
  final DateTime? observed;

  /// Radarn har sagt hur det är nu (MET:s radar, eller OPERA:s bild som
  /// högst [operaMaxAge] gammal), så att stora rutan får följa [rateNow].
  bool radarNow(DateTime now) {
    if (radar) return true;
    final o = observed;
    return o != null && now.difference(o) <= operaMaxAge;
  }

  /// Prognosen med radarns regn [rate] (mm/h, bilden från [at]) i stegen
  /// från bilden fram till steget som pågår nu. Senare steg är prognosens.
  Nowcast withObserved(double rate, DateTime at, DateTime now) {
    final from = at.subtract(const Duration(minutes: 5));
    final to = now.isAfter(at) ? now : at; // steget som pågår börjar ≤ to
    return Nowcast(
      updated,
      [
        for (final (t, r) in steps)
          (t, !t.isBefore(from) && !t.isAfter(to) ? rate : r),
      ],
      coverage: coverage,
      temperature: temperature,
      radar: radar,
      wetBefore: wetBefore,
      fallingNear: fallingNear,
      observed: at,
    );
  }

  /// Närmaste stationen mätte nederbörd senaste timmen (observed.dart,
  /// [wetBefore]): torrt på radarn är då inte säkert torrt.
  final bool wetBefore;

  /// Närmaste stationens väderkod säger att det faller något just nu
  /// (observed.dart, [fallingNow]): lätt nederbörd radarn inte ser.
  final bool fallingNear;

  /// Samma radar, med eller utan nyss uppmätt nederbörd.
  Nowcast withWetBefore(bool wet) =>
      wet == wetBefore ? this : _with(wet, fallingNear);

  /// Samma radar, med eller utan nederbörd i stationens väderkod.
  Nowcast withFallingNear(bool falling) =>
      falling == fallingNear ? this : _with(wetBefore, falling);

  Nowcast _with(bool wet, bool falling) => Nowcast(
    updated,
    steps,
    coverage: coverage,
    temperature: temperature,
    radar: radar,
    wetBefore: wet,
    fallingNear: falling,
    observed: observed,
  );

  /// När radarbilden räknades (prognosen: när den hämtades).
  final DateTime updated;

  /// Från radarn; false = modellprognos, som inte får bestämma vädret
  /// "nu" i stora rutan.
  final bool radar;

  /// (lokal tid, mm/h) var 5:e minut.
  final List<(DateTime, double)> steps;

  /// Radarn täcker platsen ("radar_coverage": "ok").
  final bool coverage;

  /// Lufttemperaturen nu (för snö eller regn).
  final double? temperature;

  static Nowcast parse(String raw) {
    final props =
        (jsonDecode(raw) as Map<String, dynamic>)['properties']
            as Map<String, dynamic>;
    final meta = props['meta'] as Map<String, dynamic>;
    final series = props['timeseries'] as List;
    final steps = <(DateTime, double)>[];
    double? temperature;
    for (final s in series) {
      final details =
          ((s as Map<String, dynamic>)['data']['instant']['details'])
              as Map<String, dynamic>;
      final rate = (details['precipitation_rate'] as num?)?.toDouble();
      if (rate == null) continue;
      temperature ??= (details['air_temperature'] as num?)?.toDouble();
      steps.add((PlaceTime.of(DateTime.parse(s['time'] as String)), rate));
    }
    return Nowcast(
      PlaceTime.of(DateTime.parse(meta['updated_at'] as String)),
      steps,
      coverage: meta['radar_coverage'] == 'ok',
      temperature: temperature,
    );
  }

  /// Open-Meteos minutely_15 (timeformat=unixtime): mm under de 15
  /// minuterna FÖRE varje tid, som mm/h i tre 5-minuterssteg.
  static Nowcast parseMinutely(String raw, DateTime fetched) {
    final m =
        (jsonDecode(raw) as Map<String, dynamic>)['minutely_15']
            as Map<String, dynamic>;
    final times = m['time'] as List;
    final mm = m['precipitation'] as List;
    final temps = m['temperature_2m'] as List?;
    final steps = <(DateTime, double)>[];
    for (var i = 0; i < times.length; i++) {
      final v = (mm[i] as num?)?.toDouble();
      if (v == null) continue;
      final end = DateTime.fromMillisecondsSinceEpoch(
        (times[i] as int) * 1000,
        isUtc: true,
      );
      for (var k = 3; k > 0; k--) {
        steps.add((
          PlaceTime.of(end.subtract(Duration(minutes: 5 * k))),
          v * 4,
        ));
      }
    }
    // Temperaturen för steget som pågår (det andra: det första är bakåt).
    final t = temps == null || temps.length < 2 ? null : temps[1] as num?;
    return Nowcast(
      PlaceTime.of(fetched),
      steps,
      temperature: t?.toDouble(),
      radar: false,
    );
  }

  /// Stegen från och med nu (steget som pågår räknas med).
  List<(DateTime, double)> from(DateTime now) => [
    for (final s in steps)
      if (!s.$1.isBefore(now.subtract(const Duration(minutes: 5)))) s,
  ];

  /// Något regn alls inom fönstret.
  bool rainAhead(DateTime now) =>
      coverage && from(now).any((s) => s.$2 >= nowcastRain);

  /// Snö, snöblandat eller regn: radarn ser bara att något faller, så
  /// temperaturen nu får avgöra.
  Precip get kind => precipAt(temperature ?? 5);

  /// En kort mening om regnet framåt, eller null om det är uppehåll hela
  /// fönstret. "Lätt regn om 15 min", "Kortare skur om 15 min" …
  String? text(DateTime now) {
    final s = from(now);
    if (!coverage || s.isEmpty) return null;
    final event = rainEvent(s);
    if (event == null) return null;
    final (start, end) = event;
    final peak = s
        .sublist(start, end ?? s.length)
        .map((x) => x.$2)
        .reduce((a, b) => a > b ? a : b);
    final k = kind;
    final word = k.word(peak);
    if (end == null) {
      if (start == 0) return tr.ncNowLasting(word);
      final at = _until(s[start].$1, now);
      return tr.ncLasting(word, at <= 5 ? tr.ncSoon : _at(s[start].$1, at));
    }
    final first = _first(s, start, end, now, k, word);
    // Kommer det mer efter uppehållet inom fönstret säger rutan det, så att
    // den inte bara säger "uppehåll om 20 min" fast snön kommer tillbaka
    // (Eskilstuna 2026-12-12).
    final again = Iterable<int>.generate(
      s.length - end,
      (i) => end + i,
    ).where((i) => s[i].$2 >= nowcastRain).firstOrNull;
    if (again == null) return first;
    final at = _until(s[again].$1, now);
    return tr.ncMore(first, k.name, _at(s[again].$1, at));
  }

  /// Meningen om det första regnet (som tar slut inom fönstret, vid [end]).
  static String _first(
    List<(DateTime, double)> s,
    int start,
    int end,
    DateTime now,
    Precip k,
    String word,
  ) {
    if (start == 0) {
      final stop = _until(s[end].$1, now);
      return stop <= 5
          ? tr.ncStopsSoon(k.name)
          : tr.ncNowStops(word, _at(s[end].$1, stop));
    }
    final at = _until(s[start].$1, now);
    final when = at <= 5 ? tr.ncSoon : _at(s[start].$1, at);
    final minutes = (end - start) * 5;
    if (minutes <= 30) return tr.ncShower(k.name, when, minutes);
    if (minutes < 60) return tr.ncLasts(word, when, minutes);
    return tr.ncLastsUntil(word, when, _clock.format(s[end].$1));
  }

  /// Inom en timme "om 25 min", längre fram klockslaget: "runt 15:15".
  static String _at(DateTime t, int minutes) =>
      minutes < 60 ? tr.ncInMinutes(minutes) : tr.ncAround(_clock.format(t));

  /// Minuter till [t], avrundat till 5.
  static int _until(DateTime t, DateTime now) {
    final m = t.difference(now).inMinutes;
    return m <= 0 ? 0 : ((m / 5).round() * 5).clamp(5, 999);
  }

  /// Takten just nu (steget som pågår), eller null utan radar.
  double? rateNow(DateTime now) {
    final s = from(now);
    return coverage && s.isNotEmpty ? s.first.$2 : null;
  }

  /// [hours] med radarns nederbörd för timmarna den ser: samma gräns som
  /// summary() (timmar som börjar före radarns sista steg, minst sex steg
  /// framåt), så att timraden inte visar 100 % regn när meningen säger
  /// uppehåll. Torrt på radarn blir 0 % (har stationen nyss mätt
  /// nederbörd: modellernas risk men högst [justWetChance]; säger stationens
  /// väderkod nederbörd nu: minst [fallingNearChance] för timmen som pågår
  /// och nästa), regn minst 90 %; senare timmar och timmar radarn inte når
  /// är modellernas.
  List<Hour> over(List<Hour> hours, DateTime now) {
    final s = coverage ? from(now) : const <(DateTime, double)>[];
    if (s.length < 6) return hours;
    final end = s.last.$1.add(const Duration(minutes: 5));
    // Timmen som pågår och nästa (timmarna märks med sin start).
    final near = DateTime(now.year, now.month, now.day, now.hour + 2);
    return [
      for (final h in hours)
        if (!h.time.isBefore(end))
          h
        else
          _radarHour(h, s, fallingNear && h.time.isBefore(near)),
    ];
  }

  Hour _radarHour(Hour h, List<(DateTime, double)> s, bool falling) {
    final next = h.time.add(const Duration(hours: 1));
    final rates = [
      for (final (t, r) in s)
        if (!t.isBefore(h.time) && t.isBefore(next)) r,
    ];
    if (rates.isEmpty) return h;
    if (!rates.any((r) => r >= nowcastRain)) {
      final chance = wetBefore ? min(h.rainChance, justWetChance) : 0.0;
      return h.withRain(0, falling ? max(chance, fallingNearChance) : chance);
    }
    // Snittakten under timmens radarsteg (mm/h, alltså ungefär mm).
    final mm = rates.reduce((a, b) => a + b) / rates.length;
    // Var modellerna torra timmen vet de inte vad som skulle falla
    // (snowShare 0 betyder då inget), och radarns snö blev regn: "Det snöar
    // nu … Paraplyet är en bra följeslagare idag." i -3° (Eskilstuna
    // 2026-12-12). Då får timmens temperatur avgöra, som [kind] gör nu.
    final share = h.precipitation < rainHour
        ? max(h.snowShare, snowShareAt(h.temperature))
        : null;
    return h.withRain(
      max(mm, rainHour),
      max(h.rainChance, 0.9),
      snowShare: share,
    );
  }
}

/// Hämtar nowcasten för en punkt (avrundad till ~1 km) via appens server
/// (api.dart), som cachar MET:s svar för alla i samma ruta; null om det inte
/// går. Svaret sparas och hämtas inte igen förrän det gått ut (Expires), och
/// därefter frågar appen bara om det ändrats (If-Modified-Since → 304).
Future<Nowcast?> fetchNowcast(double lat, double lon) async {
  final la = coarse(lat), lo = coarse(lon);
  final prefs = await SharedPreferences.getInstance();
  Map<String, dynamic>? cached;
  try {
    final raw = prefs.getString(_cacheKey);
    final m = raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    if (m != null && m['lat'] == la && m['lon'] == lo) cached = m;
  } catch (_) {}
  Nowcast? fromCache() {
    try {
      return cached == null ? null : Nowcast.parse(cached['body'] as String);
    } catch (_) {
      return null;
    }
  }

  final expires = DateTime.tryParse(cached?['expires'] as String? ?? '');
  if (expires != null && DateTime.now().toUtc().isBefore(expires)) {
    return fromCache();
  }
  try {
    final response = await http
        .get(
          Uri.https(apiHost, '/v1/nowcast', {'lat': '$la', 'lon': '$lo'}),
          headers: {
            if (cached?['lastModified'] != null)
              'If-Modified-Since': cached!['lastModified'] as String,
          },
        )
        .timeout(const Duration(seconds: 20));
    final status = response.statusCode;
    if (status != 200 && status != 304) return fromCache();
    final body = status == 200
        ? utf8.decode(response.bodyBytes)
        : cached?['body'] as String?;
    if (body == null) return null;
    final until = _httpDate(response.headers['expires']);
    await prefs.setString(
      _cacheKey,
      jsonEncode({
        'lat': la,
        'lon': lo,
        'body': body,
        'lastModified':
            response.headers['last-modified'] ?? cached?['lastModified'],
        if (until != null) 'expires': until.toIso8601String(),
      }),
    );
    return Nowcast.parse(body);
  } catch (_) {
    return fromCache();
  }
}

const _cacheKey = 'nowcast';

/// Ungefär där MET:s radar når (Norden med marginal). Utanför frågas MET
/// inte alls.
bool metRadarCovers(double lat, double lon) =>
    lat >= 53 && lat <= 72 && lon >= 0 && lon <= 35;

/// Regnet närmaste timmarna: MET:s radar i Norden, annars (eller utan
/// radartäckning) Open-Meteos 15-minutersprognos.
///
/// Utan MET:s radar, i länderna där det hjälper ([operaCountries]), får
/// OPERA:s radarbild säga hur det är nu när den vet ([OperaNow.verdict]).
Future<Nowcast?> fetchRainAhead(double lat, double lon) async {
  if (metRadarCovers(lat, lon)) {
    final met = await fetchNowcast(lat, lon);
    if (met != null && met.coverage) return met;
  }
  final (minutely, seen) = await (
    fetchMinutely(lat, lon),
    _operaFor(lat, lon),
  ).wait;
  return withOpera(minutely, seen, PlaceTime.now());
}

/// Prognosen med OPERA:s besked om nu, när bilden ger ett (regn, eller
/// uppehåll när det är varmt nog; temperaturen från prognosen).
Nowcast? withOpera(Nowcast? forecast, OperaNow? seen, DateTime now) {
  if (forecast == null || seen == null) return forecast;
  final rate = seen.verdict(forecast.temperature);
  if (rate == null) return forecast;
  return forecast.withObserved(rate, PlaceTime.of(seen.time), now);
}

/// OPERA:s bild om platsen ligger i ett av länderna, annars null.
Future<OperaNow?> _operaFor(double lat, double lon) async {
  try {
    final code = await placeCountry(lat, lon);
    if (code == null || !operaCountries.contains(code)) return null;
    return await fetchOperaNow(lat, lon);
  } catch (_) {
    return null;
  }
}

/// Modellerna med riktiga 15-minutersvärden som kan nå platsen, bästa
/// först (AROME HD, sedan ICON-D2); Open-Meteo svarar med fel precis
/// utanför. Som modelsFor() i RainCheck.kt, där bara de här ger notiser.
List<String> minutelyModels(double lat, double lon) => [
  if (lat >= 37.5 && lat <= 55.4 && lon >= -12 && lon <= 16)
    'meteofrance_arome_france_hd',
  if (lat >= 43.2 && lat <= 58.1 && lon >= -3.9 && lon <= 20.3) 'icon_d2',
];

String? _minutelyPlace;
String? _minutely;
DateTime? _minutelyFetched;

/// Open-Meteos 15-minutersprognos, 2,5 timme fram; sparas en kvart i
/// minnet. AROME HD eller ICON-D2 där de når (samma som notiserna), annars
/// Open-Meteos eget val (HRRR i USA, utjämnade timvärden på andra håll).
Future<Nowcast?> fetchMinutely(double lat, double lon) async {
  final place = '${coarse(lat)},${coarse(lon)}';
  final at = _minutelyFetched;
  if (_minutely == null ||
      _minutelyPlace != place ||
      at == null ||
      DateTime.now().difference(at) > const Duration(minutes: 15)) {
    String? body;
    for (final model in [...minutelyModels(lat, lon), null]) {
      try {
        final response = await http
            .get(
              Uri.https('api.open-meteo.com', '/v1/forecast', {
                'latitude': coarse(lat).toString(),
                'longitude': coarse(lon).toString(),
                'minutely_15': 'precipitation,temperature_2m',
                'past_minutely_15': '1',
                'forecast_minutely_15': '10',
                'timeformat': 'unixtime',
                'models': ?model,
              }),
            )
            .timeout(const Duration(seconds: 20));
        if (response.statusCode != 200) continue;
        final text = utf8.decode(response.bodyBytes);
        // Inom modellens ruta men utanför dess område: bara null.
        final mm = (jsonDecode(text)['minutely_15']?['precipitation'] as List?);
        if (mm == null || mm.every((v) => v == null)) continue;
        body = text;
        break;
      } catch (_) {
        return null;
      }
    }
    if (body == null) return null;
    _minutely = body;
    _minutelyPlace = place;
    _minutelyFetched = DateTime.now();
  }
  try {
    return Nowcast.parseMinutely(_minutely!, _minutelyFetched!);
  } catch (_) {
    return null;
  }
}

DateTime? _httpDate(String? s) {
  if (s == null) return null;
  try {
    return HttpDate.parse(s);
  } catch (_) {
    return null;
  }
}
