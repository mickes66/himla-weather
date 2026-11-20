import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Sammanfattningens tips som har en lång och en kort form.
enum Cozy { rainEvening, snowEvening, cold, wind, sunny, hot, heat }

/// Tipsen ska kännas som något: den långa formen alltid första dagen
/// vädret uppfyller dem, sedan ungefär var tredje dag så länge det håller
/// i sig, och de andra dagarna en kort ("Regn ikväll igen."). Minns per
/// sort första och senaste dagen i följd.
class CozyStreaks {
  static var _days = <Cozy, (DateTime, DateTime)>{};
  static const _key = 'mysigt.dagar';

  static Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return;
      _days = {
        for (final MapEntry(:key, :value)
            in (jsonDecode(raw) as Map<String, dynamic>).entries)
          Cozy.values.byName(key): (
            DateTime.parse((value as List)[0] as String),
            DateTime.parse(value[1] as String),
          ),
      };
    } catch (_) {}
  }

  /// Glömmer allt (för testerna).
  static void reset() => _days = {};

  /// Sant om tipset [kind] ska ha sin långa form idag (falskt: den korta),
  /// när vädret uppfyller det; dagen noteras. Samma svar hela dagen.
  static bool fresh(Cozy kind, DateTime now) {
    final day = DateTime.utc(now.year, now.month, now.day);
    final seen = _days[kind];
    // I följd: samma dag eller dagen efter den senaste.
    final going =
        seen != null &&
        !day.isBefore(seen.$1) &&
        day.difference(seen.$2).inDays <= 1;
    final first = going ? seen.$1 : day;
    if (seen == null || seen.$1 != first || seen.$2 != day) {
      _days[kind] = (first, day);
      _save();
    }
    if (day == first) return true;
    // Slumpat en gång av tre, men fast per dag och sort (samma frö), så
    // att tipset inte hoppar mellan hämtningar.
    final n = day.difference(DateTime.utc(2026)).inDays;
    return Random(n * 31 + kind.index).nextInt(3) == 0;
  }

  static Future<void> _save() async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key,
        jsonEncode({
          for (final MapEntry(:key, :value) in _days.entries)
            key.name: [value.$1.toIso8601String(), value.$2.toIso8601String()],
        }),
      );
    } catch (_) {}
  }
}
