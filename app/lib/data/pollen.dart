import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'open_meteo.dart' show coarse;
import 'place_time.dart';
import 'language.dart';

/// Pollensorterna som spelar roll i Sverige, med Open-Meteos namn (CAMS,
/// korn per m³).
Map<String, String> get pollenTypes => {
  'alder_pollen': tr.pollenAlder,
  'birch_pollen': tr.pollenBirch,
  'grass_pollen': tr.pollenGrass,
  'mugwort_pollen': tr.pollenMugwort,
};

/// Ligger platsen i CAMS Europa-område (25° V–45° Ö, 30–72° N)? Utanför
/// finns ingen pollenprognos, och rutan visas inte.
bool pollenCovers(double lat, double lon) =>
    lat >= 30 && lat <= 72 && lon >= -25 && lon <= 45;

enum PollenLevel { none, low, moderate, high, veryHigh }

/// Nivå efter halten (korn/m³), ungefär som Pollenrapporten: träd har
/// högre gränser än gräs och gråbo.
PollenLevel pollenLevel(String type, double grains) {
  final tree = type == 'alder_pollen' || type == 'birch_pollen';
  final (low, moderate, high) = tree
      ? (10.0, 100.0, 1000.0)
      : (10.0, 30.0, 80.0);
  if (grains < 1) return PollenLevel.none;
  if (grains < low) return PollenLevel.low;
  if (grains < moderate) return PollenLevel.moderate;
  if (grains < high) return PollenLevel.high;
  return PollenLevel.veryHigh;
}

/// Dygnets högsta halt per sort, lokala datum, och UV-index per timme
/// (samma anrop till luftkvalitets-API:t, CAMS).
class Pollen {
  Pollen(this.byDay, [this.uv = const {}]);

  /// datum → sort → högsta halt.
  final Map<DateTime, Map<String, double>> byDay;

  /// Timmens början (lokal tid, hel timme) → UV-index.
  final Map<DateTime, double> uv;

  /// UV-index för timmen som börjar [t], null om det saknas.
  double? uvAt(DateTime t) => uv[DateTime(t.year, t.month, t.day, t.hour)];

  Map<String, double> on(DateTime date) =>
      byDay[DateTime(date.year, date.month, date.day)] ?? const {};

  static Pollen parse(String raw) {
    final hourly =
        (jsonDecode(raw) as Map<String, dynamic>)['hourly']
            as Map<String, dynamic>;
    final times = [
      for (final t in hourly['time'] as List)
        PlaceTime.of(DateTime.parse('${t}Z')),
    ];
    final byDay = <DateTime, Map<String, double>>{};
    for (final type in pollenTypes.keys) {
      final values = hourly[type] as List?;
      if (values == null) continue;
      for (var i = 0; i < times.length; i++) {
        final v = (values[i] as num?)?.toDouble();
        if (v == null) continue;
        final day = byDay.putIfAbsent(
          DateTime(times[i].year, times[i].month, times[i].day),
          () => {},
        );
        if (v > (day[type] ?? -1)) day[type] = v;
      }
    }
    final uv = <DateTime, double>{};
    final uvValues = hourly['uv_index'] as List?;
    for (var i = 0; uvValues != null && i < times.length; i++) {
      final v = (uvValues[i] as num?)?.toDouble();
      final t = times[i];
      if (v != null) uv[DateTime(t.year, t.month, t.day, t.hour)] = v;
    }
    return Pollen(byDay, uv);
  }
}

// Nytt namn när UV kom med, så att en sparad hämtning utan UV inte används.
const _key = 'luft';

/// Hämtar pollenprognosen och UV-index (4 dygn) och sparar dem; null om
/// det inte går. Pollen finns bara i Europa, UV-index överallt.
/// Samma plats inom tre timmar: den sparade (CAMS räknar om en gång per
/// dygn).
Future<Pollen?> fetchPollen(double lat, double lon) async {
  final prefs = await SharedPreferences.getInstance();
  final at = DateTime.tryParse(prefs.getString('$_key.tid') ?? '');
  final place = '${coarse(lat)},${coarse(lon)}';
  if (at != null &&
      DateTime.now().difference(at) < const Duration(hours: 3) &&
      prefs.getString('$_key.plats') == place) {
    final cached = await cachedPollen();
    if (cached != null) return cached;
  }
  try {
    final response = await http
        .get(
          Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
            'latitude': coarse(lat).toString(),
            'longitude': coarse(lon).toString(),
            'hourly': [...pollenTypes.keys, 'uv_index'].join(','),
            'forecast_days': '4',
            'past_days': '1',
            'timezone': 'GMT',
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return null;
    final body = utf8.decode(response.bodyBytes);
    final pollen = Pollen.parse(body);
    await prefs.setString(_key, body);
    await prefs.setString('$_key.tid', DateTime.now().toIso8601String());
    await prefs.setString('$_key.plats', place);
    return pollen;
  } catch (_) {
    return null;
  }
}

Future<Pollen?> cachedPollen() async {
  try {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    return raw == null ? null : Pollen.parse(raw);
  } catch (_) {
    return null;
  }
}
