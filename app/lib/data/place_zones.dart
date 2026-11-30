import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'place_time.dart';

/// Tidszonen för platser appen har visat förut, så att klockan
/// (place_time.dart) kan bytas direkt när man byter plats. Annars byts den
/// först när prognosen, som säger zonen, kommit, och det som hämtas
/// samtidigt (regnet, pollenet) räknades om med den förra platsens klocka:
/// München med New York-tid, 2026-11-30.
///
/// Nyckel: positionen avrundad till 0,1° (~10 km); zonerna byter inte
/// närmare än så utom precis vid gränserna, och där rättar prognosen.
class PlaceZones {
  static const _key = 'platszoner';

  /// Fler sparas inte (de senast visade behålls).
  static const _max = 200;

  static Map<String, String> _zones = {};

  static String _at(double lat, double lon) =>
      '${(lat * 10).round()},${(lon * 10).round()}';

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        _zones = (jsonDecode(raw) as Map<String, dynamic>)
            .cast<String, String>();
      }
    } catch (_) {
      _zones = {};
    }
  }

  /// Zonen där appen senast visade vädret för positionen, eller null.
  static String? of(double lat, double lon) => _zones[_at(lat, lon)];

  /// Ställer appens klocka på positionens zon om den är känd; true då.
  static bool useFor(double lat, double lon) {
    final zone = of(lat, lon);
    if (zone == null) return false;
    PlaceTime.use(zone);
    return true;
  }

  /// Prognosen för positionen sa [zone].
  static void remember(double lat, double lon, String? zone) {
    if (zone == null) return;
    final at = _at(lat, lon);
    if (_zones[at] == zone) return;
    _zones.remove(at);
    _zones[at] = zone; // sist = senast
    while (_zones.length > _max) {
      _zones.remove(_zones.keys.first);
    }
    _save();
  }

  static Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(_zones));
    } catch (_) {
      // Ingen lagring (testerna): zonen gäller ändå så länge appen lever.
    }
  }
}
