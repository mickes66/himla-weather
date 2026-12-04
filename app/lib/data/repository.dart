import 'dart:math' show cos, pi, sqrt;
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'blend.dart';
import 'open_meteo.dart';
import 'place_time.dart';
import 'place_zones.dart';

/// En färdig prognos för en punkt.
class Forecast {
  Forecast(
    this.fetched,
    this.lat,
    this.lon,
    this.hours,
    this.days, {
    this.zone,
  });

  final DateTime fetched;
  final double lat, lon;
  final List<Hour> hours;
  final List<Day> days;

  /// Platsens tidszon (Europe/London), null i gammal cache.
  final String? zone;

  /// Läser svaret och byter samtidigt appens klocka till platsens
  /// (place_time.dart): appen visar en prognos i taget.
  static Forecast parse(String raw, DateTime fetched, double lat, double lon) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final zone = json['timezone'] as String?;
    PlaceTime.use(zone);
    PlaceZones.remember(lat, lon, zone);
    final f = ModelForecast.fromJson(json);
    final hours = blendHours(f);
    return Forecast(fetched, lat, lon, hours, blendDays(f, hours), zone: zone);
  }
}

class Position {
  const Position(
    this.lat,
    this.lon, {
    this.fallback = false,
    this.saved = false,
  });
  final double lat, lon;

  /// Inte där telefonen är nu: ingen position (nekad behörighet eller ingen
  /// leverantör), Eskilstuna eller appens egen sparade ([saved]).
  final bool fallback;

  /// Appens egen senast sparade position, när telefonen inte gav någon
  /// nyare (HimlaActivity.lastOrSaved). Alltid med [fallback].
  final bool saved;
}

const _channel = MethodChannel('vader/position');
const _eskilstuna = Position(59.37, 16.51, fallback: true);

Future<Position?> _ask(String method, [Map<String, Object?>? args]) async {
  try {
    final m = await _channel.invokeMapMethod<String, dynamic>(method, args);
    if (m == null) return null;
    final saved = m['saved'] == true;
    return Position(
      (m['lat'] as num).toDouble(),
      (m['lon'] as num).toDouble(),
      fallback: saved,
      saved: saved,
    );
  } on MissingPluginException {
    return null; // iPhone: inte byggt än
  } on PlatformException {
    // Fel i telefonens platstjänst: ingen position (reservplatsen), inte
    // en start som fastnar på "Hittar din plats…".
    return null;
  }
}

/// Ingen position alls (nekad behörighet, ingen leverantör): Eskilstuna.
const noPosition = _eskilstuna;

/// Om telefonens platstjänst är på. Sant om det inte går att se (iPhone).
Future<bool> locationOn() async {
  try {
    return await _channel.invokeMethod<bool>('locationOn') ?? true;
  } on MissingPluginException {
    return true;
  }
}

/// Öppnar telefonens platsinställningar.
Future<void> openLocationSettings() async {
  try {
    await _channel.invokeMethod<void>('openLocationSettings');
  } on MissingPluginException {
    // iPhone: inte byggt än
  }
}

/// Senast kända position, eller null om telefonen inte har någon.
Future<Position?> lastKnownPosition() => _ask('last');

/// Senast kända position direkt, annars en ny, annars Eskilstuna.
Future<Position> lastPosition() async =>
    await _ask('last') ?? await currentPosition();

/// [ask]: användaren bad själv om sin position (Spara min position), så
/// platsrutan får visas fast appen redan frågat sedan den startade
/// (HimlaActivity.locationAsk).
Future<Position> currentPosition({bool ask = false}) async =>
    await _ask('current', ask ? {'ask': true} : null) ?? _eskilstuna;

/// En ny position, eller null om telefonen inte ger någon (ingen Eskilstuna
/// här: används för att se om telefonen flyttat sig). Väntar upp till en
/// minut när telefonen bara har GPS (HimlaActivity.locateTimeoutMs): den
/// håller inte upp skärmen, och vädret byts när positionen kommer.
Future<Position?> newPosition() => _ask('current', {'patient': true});

/// Avståndet i km mellan två positioner (räcker för några mil).
double kmBetween(Position a, Position b) {
  const kmPerDegree = 111.2;
  final dLat = (a.lat - b.lat) * kmPerDegree;
  final dLon = (a.lon - b.lon) * kmPerDegree * cos(a.lat * pi / 180);
  return sqrt(dLat * dLat + dLon * dLon);
}

/// Cachen: senaste råsvaret med tid och position, så att appen kan visa
/// något direkt vid start.
class Cache {
  static const _key = 'forecast';

  /// [reload]: läs om från disken. Bakgrundskollen (AppForecast.kt) kan
  /// ha hämtat en nyare prognos medan appen låg i bakgrunden, och
  /// SharedPreferences håller annars kvar det den läste förra gången.
  static Future<Forecast?> load({bool reload = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (reload) await prefs.reload();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return Forecast.parse(
        m['body'] as String,
        // Bakgrundskollen skriver UTC (…Z), appen lokal tid.
        DateTime.parse(m['fetched'] as String).toLocal(),
        (m['lat'] as num).toDouble(),
        (m['lon'] as num).toDouble(),
      );
    } catch (_) {
      return null; // trasig eller gammal cache: hämta på nytt
    }
  }

  /// [url] och [opened] är för bakgrundskollen (AppForecast.kt): den
  /// hämtar samma adress en gång i timmen, men bara om appen själv hämtat
  /// något den senaste veckan.
  static Future<void> save(
    String body,
    DateTime fetched,
    double lat,
    double lon, {
    String? url,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'body': body,
        'fetched': fetched.toIso8601String(),
        'lat': lat,
        'lon': lon,
        'url': ?url,
        'opened': fetched.millisecondsSinceEpoch,
      }),
    );
  }
}

/// Hämtar en ny prognos för [p] och sparar den i cachen.
Future<Forecast> refresh(Position p) async {
  final body = await fetchForecast(p.lat, p.lon);
  final now = DateTime.now();
  await Cache.save(
    body,
    now,
    p.lat,
    p.lon,
    url: forecastUri(p.lat, p.lon).toString(),
  );
  return Forecast.parse(body, now, p.lat, p.lon);
}
