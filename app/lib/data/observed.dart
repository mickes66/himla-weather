import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'open_meteo.dart' show coarse, models;

// Temperaturen just nu rättad med SMHI:s stationer (resultat/nu-temp.txt).
//
// En stations mätning rakt av slår inte modellerna, men modellernas fel
// vid stationen just nu (mätt − modell där) säger hur fel de har här också.
// Felen vägs 1/avstånd² och läggs på med halv styrka om närmaste station
// är inom 2 mil, annars 0,3. Utan station inom 5 mil gäller modellerna.
// Testat på elva stationer kring Stockholm: medelfelet −9 % med en färsk
// mätning, −7 % en timme gammal och −4 % två timmar gammal.

/// En SMHI-stations senaste mätning (temperatur i °C eller molnmängd i %).
class Station {
  const Station(this.id, this.lat, this.lon, this.time, this.value);

  final String id;
  final double lat, lon;

  /// Mätningens timme (UTC).
  final DateTime time;
  final double value;
}

/// Stationerna med en godkänd eller ogranskad mätning (inte "R", rättad
/// bort).
List<Station> parseSmhiLatest(String raw) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  return [
    for (final s in (json['station'] as List).cast<Map<String, dynamic>>())
      for (final v in (s['value'] as List? ?? const []).cast<Map>())
        if (v['quality'] != 'R' && double.tryParse('${v['value']}') != null)
          Station(
            '${s['key']}',
            (s['latitude'] as num).toDouble(),
            (s['longitude'] as num).toDouble(),
            DateTime.fromMillisecondsSinceEpoch(v['date'] as int, isUtc: true),
            double.parse('${v['value']}'),
          ),
  ];
}

/// SMHI-parametrarna appen läser: lufttemperatur, total molnmängd,
/// nederbörd senaste timmen och rådande väder (väderkod).
const smhiTemperature = 1, smhiCloud = 16, smhiPrecip = 7, smhiWeather = 13;

/// SMHI:s senaste timme för en parameter, alla stationer i ett anrop.
/// Sparas tills nästa timmes mätning bör finnas (se [smhiFresh]).
final _smhi = <int, List<Station>>{};
final _smhiFetched = <int, DateTime>{};

/// Så länge efter hela timmen SMHI brukar ha lagt ut timmens mätning
/// (mätt 2026-11-14: 17:00-mätningen kom ut 17:22, alla 103 stationer
/// samtidigt; sedan frågas var 5:e minut tills den finns).
const smhiDelay = Duration(minutes: 20);

/// Är [list] (hämtad [fetched]) fortfarande den senaste? Förut sparades den
/// 20 minuter, så en mätning kunde vara över en timme gammal fast en nyare
/// fanns: 2026-11-14 sa appen "Stjärnklart" efter Eskilstunas klara 15:00
/// fast 16:00 (mulet) var ute. Nu hämtas den igen när nästa mätning bör
/// finnas, och sedan högst var 5:e minut tills den kommer. Mätningens ålder
/// är det som avgör: en timme gammal −22 % fel mot modellerna, två −14 %
/// (scripts/nu_moln.py).
bool smhiFresh(List<Station> list, DateTime fetched, DateTime now) {
  final since = now.difference(fetched);
  if (list.isEmpty) return since < const Duration(minutes: 5);
  final newest = list.map((s) => s.time).reduce((a, b) => a.isAfter(b) ? a : b);
  final due = newest.add(const Duration(hours: 1)).add(smhiDelay);
  return now.isBefore(due)
      ? since < const Duration(hours: 1)
      : since < const Duration(minutes: 5);
}

Future<List<Station>> fetchSmhiLatest(int parameter) async {
  final at = _smhiFetched[parameter];
  final cached = _smhi[parameter];
  if (cached != null && at != null && smhiFresh(cached, at, DateTime.now())) {
    return cached;
  }
  try {
    final response = await http
        .get(
          Uri.https(
            'opendata-download-metobs.smhi.se',
            '/api/version/1.0/parameter/$parameter/station-set/all/period/latest-hour/data.json',
          ),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return cached ?? const [];
    final parsed = parseSmhiLatest(utf8.decode(response.bodyBytes));
    _smhi[parameter] = parsed;
    _smhiFetched[parameter] = DateTime.now();
    return parsed;
  } catch (_) {
    return cached ?? const [];
  }
}

/// Äldsta mätning som räknas. SMHI:s senaste timme kommer ut runt en och en
/// halv timme efter mätningen; två timmar gammal hjälper den fortfarande.
const maxAge = Duration(minutes: 150);

/// Högst fyra stationer inom 5 mil med en färsk mätning ([maxAge]),
/// närmast först.
List<(Station, double)> nearbyStations(
  List<Station> all,
  double lat,
  double lon,
  DateTime now,
) {
  final out = [
    for (final s in all)
      if (now.difference(s.time) <= maxAge)
        (s, distanceKm(lat, lon, s.lat, s.lon)),
  ].where((e) => e.$2 <= 50).toList()..sort((a, b) => a.$2.compareTo(b.$2));
  return out.take(4).toList();
}

/// Modellernas medeltemperatur per timme (UTC) vid varje station, ur ett
/// Open-Meteo-svar för flera platser (en lista, eller ett objekt för en).
Map<String, Map<DateTime, double>> parseStationModels(
  String raw,
  List<String> ids,
) {
  final json = jsonDecode(raw);
  final locations = json is List ? json : [json];
  final out = <String, Map<DateTime, double>>{};
  for (var i = 0; i < locations.length && i < ids.length; i++) {
    final hourly = (locations[i] as Map)['hourly'] as Map;
    final times = (hourly['time'] as List).cast<String>();
    final means = <DateTime, double>{};
    for (var t = 0; t < times.length; t++) {
      final values = [
        for (final m in models)
          if ((hourly['temperature_2m_$m'] as List?)?[t] case final num v)
            v.toDouble(),
      ];
      if (values.length >= 2) {
        means[DateTime.parse('${times[t]}Z')] =
            values.reduce((a, b) => a + b) / values.length;
      }
    }
    out[ids[i]] = means;
  }
  return out;
}

const _modelCacheKey = 'stationsmodell';

/// Modellerna vid stationerna, timmarna runt nu. Ett anrop för alla
/// stationerna; sparas en timme (värdet för en timme ändras bara med en ny
/// modellkörning).
Future<Map<String, Map<DateTime, double>>> fetchStationModels(
  List<Station> stations,
) async {
  final ids = [for (final s in stations) s.id];
  final prefs = await SharedPreferences.getInstance();
  try {
    final cached = jsonDecode(prefs.getString(_modelCacheKey) ?? 'null');
    if (cached is Map &&
        (cached['ids'] as List).join(',') == ids.join(',') &&
        DateTime.now().difference(DateTime.parse(cached['fetched'] as String)) <
            const Duration(hours: 1)) {
      return parseStationModels(cached['body'] as String, ids);
    }
  } catch (_) {
    // trasig cache: hämta på nytt
  }
  try {
    final response = await http
        .get(
          Uri.https('api.open-meteo.com', '/v1/forecast', {
            'latitude': [for (final s in stations) s.lat].join(','),
            'longitude': [for (final s in stations) s.lon].join(','),
            'hourly': 'temperature_2m',
            'models': models.join(','),
            'past_hours': '3',
            'forecast_hours': '3',
            'timezone': 'GMT',
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return const {};
    final body = utf8.decode(response.bodyBytes);
    final parsed = parseStationModels(body, ids);
    await prefs.setString(
      _modelCacheKey,
      jsonEncode({
        'ids': ids,
        'fetched': DateTime.now().toIso8601String(),
        'body': body,
      }),
    );
    return parsed;
  } catch (_) {
    return const {};
  }
}

/// Hur mycket temperaturen just nu ska rättas (°C), eller null när ingen
/// station i närheten har både mätning och modellvärde.
double? temperatureCorrection(
  List<(Station, double)> nearby,
  Map<String, Map<DateTime, double>> modelAt,
) {
  var sum = 0.0, weights = 0.0;
  double? nearest;
  for (final (s, km) in nearby) {
    final model = modelAt[s.id]?[s.time];
    if (model == null) continue;
    final w = 1 / pow(max(km, 1), 2);
    sum += w * (s.value - model);
    weights += w;
    nearest = min(nearest ?? km, km);
  }
  if (weights == 0) return null;
  final k = nearest! <= 20 ? 0.5 : 0.3;
  return k * sum / weights;
}

/// Allt i ett: rättningen för en plats just nu.
Future<double?> fetchTemperatureCorrection(double lat, double lon) async {
  final near = nearbyStations(
    await fetchSmhiLatest(smhiTemperature),
    lat,
    lon,
    DateTime.now(),
  );
  if (near.isEmpty) return null;
  final modelAt = await fetchStationModels([for (final (s, _) in near) s]);
  return temperatureCorrection(near, modelAt);
}

// Molnen just nu (resultat/nu-moln.txt, scripts/nu_moln.py).
//
// Modellernas median träffar dåligt med låga moln: en mulen novemberdag
// kan den säga halvklart. Närmaste SMHI-station med molnmängd inom 5 mil
// slår den: mätningen vägs 0,9 när den är högst 1,5 timme gammal, annars
// 0,7 (upp till [maxAge]). Testat på elva stationer i Mälardalen under ett
// år: medelfelet −22 % (en timme gammal) och −14 % (två), rätt kategori
// 57 % → 67 % och 63 %. Längre bort än 5 mil blev kategorin oftare fel.
//
// Grannländerna (resultat/nu-moln-norden.txt, scripts/nu_moln_norden.py):
// samma regel gav i Finland −39 % (färsk mätning, FMI:s kommer ut inom
// 10 minuter) och i Danmark −16 %. Norge har bara sju stationer och inga
// par inom 5 mil att testa; par 5–12 mil isär var sämre än modellerna
// (fjäll och fjordar), så där räknas bara en station inom 2,5 mil (den
// egna stationen slog modellerna: −42 %).

//
// Mot ett oberoende facit (scripts/nu_moln_sol.py, resultat/nu-moln-sol.txt:
// SMHI:s STRÅNG, solskenet ur satellitbilder) håller regeln: när stationen
// säger klart och modellerna mulet sken solen nästan hela timmen. Det
// omvända stämmer sämre: säger stationen minst 70 procentenheter mer moln
// än modellerna sken solen ändå minst halva timmen i 71–85 % av fallen
// (dimma, dis). Där väger mätningen bara 0,5: Mulet i solsken 15 → 12 %
// (egen station) och 30 → 27 % (granne), felet mot stationerna oförändrat.

// Satelliten (2026-11-25, vader/scripts/satellit_ir.py,
// resultat/satellit-ir.txt): stationens molnmätare ser inte ett tjockt
// molntäcke högt upp och säger luckor (16, 18 och 23 nov: appen sa
// "Halvklart" eller "Mest moln" under grå himmel). Satellitens värmebild
// såg då kalla molntoppar, −25 … −50 °C, medan klart är marken (0 … +5 °C).
// Säger satelliten så kalla toppar får stationen inte sänka molnen under
// modellernas. Låga moln och tunna slöjor (−5 … −17 °C) går inte att
// skilja åt i värmebilden; där ser molnmätaren rätt och regeln slår inte
// till. Känt fel: tjockare cirrus kan vara lika kall (15 nov kl 12 UTC,
// −40 °C, solen sken igenom).

/// Molnen just nu (%) med mätningen från [station] vägd in, eller [model]
/// när ingen station finns. Med [sat] (kalla toppar, [thickHigh]) blir
/// det aldrig mindre än [model].
double cloudNow(double model, Station? station, DateTime now, {SatTop? sat}) {
  if (station == null) return model;
  final measured = station.value.clamp(0, 100).toDouble();
  final w = measured - model >= cloudierGap
      ? 0.5
      : now.difference(station.time) <= const Duration(minutes: 90)
      ? 0.9
      : 0.7;
  final blended = (1 - w) * model + w * measured;
  return thickHigh(sat, now) ? max(blended, model) : blended;
}

/// Satellitens värmebild vid platsen (Workern, EUMETSAT MTG IR 10,5 µm,
/// timbilden): den kallaste av rutan och punkten norr om den (parallax).
class SatTop {
  const SatTop(this.time, this.temp);

  /// Bildens tid (UTC).
  final DateTime time;

  /// Molntoppens (eller markens) temperatur, °C.
  final double temp;
}

/// Så kalla toppar betyder tjocka moln högt upp.
const satCold = -25.0;

/// Så gammal får bilden vara (timbilden kommer ~40 min efter).
const satAge = Duration(minutes: 130);

bool thickHigh(SatTop? sat, DateTime now) =>
    sat != null &&
    now.toUtc().difference(sat.time) <= satAge &&
    sat.temp <= satCold;

/// Workerns svar: {"time", "temp", "tempNorth"} (°C, null om punkten
/// saknas), eller null.
SatTop? parseSatellite(String raw) {
  try {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final time = DateTime.tryParse('${json['time']}');
    final temps = [
      for (final k in ['temp', 'tempNorth'])
        if (json[k] is num) (json[k] as num).toDouble(),
    ];
    if (time == null || temps.isEmpty) return null;
    return SatTop(time.toUtc(), temps.reduce(min));
  } catch (_) {
    return null;
  }
}

/// Ser satelliten platsen? MTG står över 0° N, 0° O och ser jorden ut till
/// ~81°; bortom 80° (Amerika, Ostasien) finns ingen bild att fråga om.
/// Samma gräns som Workern (satCovers i worker/src/satellite.js).
bool satelliteCovers(double lat, double lon) =>
    cos(lat * pi / 180) * cos(lon * pi / 180) >= cos(80 * pi / 180);

/// Satellitens värmebild för platsen via Workern (som avrundar vidare till
/// en ruta på ~1 mil innan EUMETSAT frågas), eller null.
Future<SatTop?> fetchSatellite(double lat, double lon) async {
  if (!satelliteCovers(lat, lon)) return null;
  try {
    final response = await http
        .get(
          apiUri('/v1/satellite', {
            'lat': coarse(lat).toString(),
            'lon': coarse(lon).toString(),
          }),
          headers: apiHeaders(),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return null;
    return parseSatellite(utf8.decode(response.bodyBytes));
  } catch (_) {
    return null;
  }
}

/// Så mycket mer moln (procentenheter) än modellerna som stationen får säga
/// innan den väger mindre, se ovan.
const cloudierGap = 70.0;

/// Norges stationer räknas bara så här nära (km), se ovan.
const norwayKm = 25.0;

/// Grannländerna Workern har molnen för (DMI, FMI, MET:s Frost), med en
/// grov ruta runt varje: (syd, nord, väst, öst). Listan hämtas när platsen
/// ligger i rutan; närmaste station vinner sedan oavsett land, så vid Malmö
/// kan det bli en dansk och vid Haparanda en finsk.
const cloudCountries = {
  'dk': (54.4, 58.0, 7.8, 15.3),
  'fi': (59.5, 70.2, 19.0, 31.7),
  'no': (57.8, 71.3, 4.0, 31.2),
};

/// Länderna vars ruta [lat], [lon] ligger i.
List<String> cloudCountriesAt(double lat, double lon) => [
  for (final MapEntry(key: c, value: (s, n, w, e)) in cloudCountries.entries)
    if (lat >= s && lat <= n && lon >= w && lon <= e) c,
];

/// Workerns svar: {"stations": [{"id", "lat", "lon", "time", "cloud"}]}.
List<Station> parseWorkerClouds(String raw) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  return [
    for (final s in (json['stations'] as List? ?? const []).cast<Map>())
      if (s['cloud'] is num &&
          s['lat'] is num &&
          s['lon'] is num &&
          DateTime.tryParse('${s['time']}') != null)
        Station(
          '${s['id']}',
          (s['lat'] as num).toDouble(),
          (s['lon'] as num).toDouble(),
          DateTime.parse('${s['time']}').toUtc(),
          (s['cloud'] as num).toDouble(),
        ),
  ];
}

/// Ett grannlands stationer från Workern (sparas 10 minuter, som där).
final _worker = <String, List<Station>>{};
final _workerFetched = <String, DateTime>{};

Future<List<Station>> fetchWorkerClouds(String country) async {
  final at = _workerFetched[country];
  final cached = _worker[country];
  if (cached != null &&
      at != null &&
      DateTime.now().difference(at) < const Duration(minutes: 10)) {
    return cached;
  }
  try {
    final response = await http
        .get(apiUri('/v1/clouds', {'country': country}), headers: apiHeaders())
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return cached ?? const [];
    final parsed = parseWorkerClouds(utf8.decode(response.bodyBytes));
    _worker[country] = parsed;
    _workerFetched[country] = DateTime.now();
    return parsed;
  } catch (_) {
    return cached ?? const [];
  }
}

/// Närmaste station med en färsk molnmängd inom 5 mil, eller null: SMHI:s
/// och grannländernas.
Future<Station?> fetchCloudStation(double lat, double lon) async {
  final lists = await Future.wait([
    fetchSmhiLatest(smhiCloud),
    for (final c in cloudCountriesAt(lat, lon)) fetchWorkerClouds(c),
  ]);
  final near = nearbyStations(
    [for (final l in lists) ...l],
    lat,
    lon,
    DateTime.now(),
  ).where((e) => !e.$1.id.startsWith('no-') || e.$2 <= norwayKm);
  return near.isEmpty ? null : near.first.$1;
}

// Nyss blött: radarn missar lätt snö (2026-11-18 i Eskilstuna: stationen
// mätte 0,3/0,3/0,2 mm i timmen medan radarn var torr, appen sa "Grått men
// torrt" och 0 %). scripts/radar_torr.py, resultat/radar-torr.txt (tre
// orter 25 okt–18 nov): torr radar stämmer 97–98 %, men har stationen mätt
// nederbörd senaste timmen blir det blött ändå i 23 % av timmarna nu och
// 13–16 % av de närmaste. Modellernas risk rakt av blev sämre än 0 %;
// modellernas risk men högst 20 % (justWetChance) lite bättre.

/// Så nära måste nederbördsstationen ligga (km): nederbörd är lokal.
const precipKm = 15.0;

/// Så gammal får stationens timme vara (räknat från timmens slut): SMHI
/// lägger ut den ~20 min efter hela timmen, så den förra timmen gäller
/// tills nästa är ute.
const precipAge = Duration(minutes: 100);

/// Närmaste SMHI-station inom [precipKm] med en färsk timnederbörd
/// ([precipAge]), eller null. Bara Sverige.
Future<Station?> fetchPrecipStation(double lat, double lon) async {
  final all = await fetchSmhiLatest(smhiPrecip);
  return nearestPrecip(all, lat, lon, DateTime.now());
}

Station? nearestPrecip(
  List<Station> all,
  double lat,
  double lon,
  DateTime now,
) {
  Station? best;
  var bestKm = precipKm;
  for (final s in all) {
    if (now.difference(s.time) > precipAge) continue;
    final km = distanceKm(lat, lon, s.lat, s.lon);
    if (km <= bestKm) (best, bestKm) = (s, km);
  }
  return best;
}

/// Stationen mätte nederbörd senaste timmen (minst 0,1 mm).
bool wetBefore(Station? s) => s != null && s.value >= 0.1;

// Faller nu: väderkoden ser lätt nederbörd som varken radarn eller
// regnmätaren ser (2026-11-25 i Eskilstuna: snö ~20 min, radarn torr,
// mätaren 0,0 mm, koden 161 och sedan 124 "snö senaste timmen").
// vader/scripts/vaderkod.py, resultat/vaderkod.txt: radarn torr men koden
// säger nederbörd nu i ~3,5 % av timmarna; det var alltid verkligt, och
// nästa timme föll det något i 33–43 % (mot ~1 % när koden säger inget).
// Koden får inte ta bort radarns regn: när radarn är blöt och koden säger
// inget föll det ändå något i 65–96 % (koden är upp till en timme gammal).

/// Närmaste SMHI-station inom [precipKm] med en färsk väderkod, eller null.
/// Bara Sverige; mäts en gång i timmen på automatstationerna.
Future<Station?> fetchWeatherStation(double lat, double lon) async {
  final all = await fetchSmhiLatest(smhiWeather);
  return nearestPrecip(all, lat, lon, DateTime.now());
}

/// Väderkoden säger att det faller något nu: WMO 4680 + 100, 140–199
/// (nederbörd, duggregn, regn, snö, skurar, åska). 121–125 = senaste
/// timmen men inte nu, räknas inte.
bool fallingNow(Station? s) => s != null && s.value >= 140 && s.value <= 199;

double distanceKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double d) => d * pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a =
      sin(dLat / 2) * sin(dLat / 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
  return 2 * r * asin(sqrt(a));
}
