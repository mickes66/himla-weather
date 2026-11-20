import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// NOAA:s prognos för norrskensaktiviteten (planetärt Kp-index) per tre
/// timmar, några dygn fram. Fri data från NOAA Space Weather Prediction
/// Center.
class AuroraForecast {
  const AuroraForecast(this.steps);

  /// (UTC-tid för tretimmarsperiodens början, Kp 0–9).
  final List<(DateTime, double)> steps;

  static AuroraForecast parse(String raw) => AuroraForecast([
    for (final row in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
      if (row['time_tag'] is String && row['kp'] is num)
        (DateTime.parse('${row['time_tag']}Z'), (row['kp'] as num).toDouble()),
  ]);

  /// Högsta Kp under perioderna som överlappar [from]–[to].
  double maxBetween(DateTime from, DateTime to) {
    var most = 0.0;
    for (final (t, kp) in steps) {
      final end = t.add(const Duration(hours: 3));
      if (end.isAfter(from) && t.isBefore(to) && kp > most) most = kp;
    }
    return most;
  }
}

/// Ungefär det Kp som krävs för att norrsken ska synas norrut på himlen på
/// en viss breddgrad i Sverige (en tumregel, inte en exakt gräns).
double kpNeeded(double lat) => lat >= 67
    ? 2
    : lat >= 64
    ? 3
    : lat >= 61
    ? 4
    : lat >= 58
    ? 5
    : 6;

const _key = 'norrsken';

/// Hämtar prognosen (sparas, hämtas igen efter tre timmar); null om det
/// inte går.
Future<AuroraForecast?> fetchAurora() async {
  final prefs = await SharedPreferences.getInstance();
  final cached = prefs.getString(_key);
  final at = DateTime.tryParse(prefs.getString('$_key.tid') ?? '');
  if (cached != null &&
      at != null &&
      DateTime.now().difference(at) < const Duration(hours: 3)) {
    try {
      return AuroraForecast.parse(cached);
    } catch (_) {}
  }
  try {
    final response = await http
        .get(
          Uri.https(
            'services.swpc.noaa.gov',
            '/products/noaa-planetary-k-index-forecast.json',
          ),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return null;
    final body = utf8.decode(response.bodyBytes);
    final forecast = AuroraForecast.parse(body);
    await prefs.setString(_key, body);
    await prefs.setString('$_key.tid', DateTime.now().toIso8601String());
    return forecast;
  } catch (_) {
    return null;
  }
}
