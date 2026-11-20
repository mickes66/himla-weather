import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'moon.dart';
import 'open_meteo.dart' show coarse;
import 'sun.dart';
import 'place_time.dart';
import 'language.dart';

/// Månförmörkelser (delvis och totala; halvskugga syns knappt) ur NASA:s
/// tabeller (eclipse.gsfc.nasa.gov, LEdecade2021/2031), som störst i UTC.
/// Utan förmörkelser med magnitud under 0,1.
final lunarEclipses = <(DateTime, bool)>[
  (DateTime.utc(2026, 8, 28, 4, 13), false),
  (DateTime.utc(2028, 7, 6, 18, 20), false),
  (DateTime.utc(2028, 12, 31, 16, 52), true),
  (DateTime.utc(2029, 6, 26, 3, 22), true),
  (DateTime.utc(2029, 12, 20, 22, 42), true),
  (DateTime.utc(2030, 6, 15, 18, 33), false),
  (DateTime.utc(2032, 4, 25, 15, 14), true),
  (DateTime.utc(2032, 10, 18, 19, 2), true),
  (DateTime.utc(2033, 4, 14, 19, 12), true),
  (DateTime.utc(2035, 8, 19, 1, 11), false),
];

/// Månförmörkelsen som syns härifrån det närmaste dygnet: månen uppe och
/// mörkt någon gång från en timme före till en timme efter den största.
/// Visas från 18 timmar före till två timmar efter.
String? lunarEclipseText(
  DateTime now,
  double lat,
  double lon,
  SunTimes Function(DateTime) sunFor,
) {
  for (final (max, total) in lunarEclipses) {
    final at = PlaceTime.of(max);
    final left = at.difference(now);
    if (left > const Duration(hours: 18) || left < const Duration(hours: -2)) {
      continue;
    }
    final visible = [-60, 0, 60].any((m) {
      final t = at.add(Duration(minutes: m));
      return moonIsUp(t, lat, lon) && sunFor(t).isNight(t);
    });
    if (!visible) return null;
    final kind = total ? 'total' : 'partial';
    final hh = hhmm(at);
    final when = at.day == now.day
        ? (at.hour < 6
              ? 'night'
              : at.hour >= 18
              ? 'evening'
              : 'day')
        : 'night';
    return tr.skyLunarEclipse(kind, when, hh);
  }
  return null;
}

/// Meteorregnens toppnätter (IMO:s kalender; kan skifta en dag mellan år).
List<(int, int, String)> get meteorShowers => [
  (1, 3, tr.meteorQuadrantids),
  (4, 22, tr.meteorLyrids),
  (8, 12, tr.meteorPerseids),
  (10, 21, tr.meteorOrionids),
  (11, 17, tr.meteorLeonids),
  (12, 14, tr.meteorGeminids),
];

/// Meteorregnet som toppar inatt, med hur molnigt natten blir
/// ([nightCloud], 0–100, null om okänt).
String? meteorText(DateTime now, double? nightCloud) {
  for (final (month, day, name) in meteorShowers) {
    if (now.month != month || now.day != day) continue;
    final sky = nightCloud == null
        ? 'unknown'
        : nightCloud < 40
        ? 'clear'
        : nightCloud < 75
        ? 'some'
        : 'cloudy';
    return tr.skyMeteors(name, sky);
  }
  return null;
}

/// Solstånd och dagjämning, på själva dagen. Södra halvklotet får sina
/// egna namn (vintersolstånd i juni).
String? sunEventText(DateTime now, double lat) {
  for (final e in SunEvent.values) {
    final at = sunEventTime(now.year, e);
    if (at.year != now.year || at.month != now.month || at.day != now.day) {
      continue;
    }
    final south = lat < 0;
    return switch (e) {
      SunEvent.springEquinox || SunEvent.autumnEquinox =>
        (e == SunEvent.springEquinox) != south
            ? tr.skySpringEquinox
            : tr.skyAutumnEquinox,
      SunEvent.summerSolstice || SunEvent.winterSolstice =>
        (e == SunEvent.winterSolstice) != south
            ? tr.skyWinterSolstice
            : tr.skySummerSolstice,
    };
  }
  return null;
}

/// Solförmörkelse idag här, enligt USNO:s api (aa.usno.navy.mil): först
/// årets lista (sparad per år), sedan förmörkelsen sedd från platsen. null
/// när ingen syns eller det inte gick att hämta. Bara när minst 10 % av
/// solen täcks och solen står över horisonten.
Future<String?> fetchSolarEclipseText(
  DateTime now,
  double lat,
  double lon,
) async {
  final prefs = await SharedPreferences.getInstance();
  final yearKey = 'solformorkelser.${now.year}';
  try {
    var list = prefs.getString(yearKey);
    if (list == null) {
      final r = await http
          .get(
            Uri.https('aa.usno.navy.mil', '/api/eclipses/solar/year', {
              'year': '${now.year}',
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return null;
      list = r.body;
      jsonDecode(list); // bara giltiga svar sparas
      await prefs.setString(yearKey, list);
    }
    final today = (jsonDecode(list)['eclipses_in_year'] as List).any(
      (e) => e['month'] == now.month && e['day'] == now.day,
    );
    if (!today) return null;
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final r = await http
        .get(
          Uri.https('aa.usno.navy.mil', '/api/eclipses/solar/date', {
            'date': date,
            'coords': '${coarse(lat)},${coarse(lon)}',
            'height': '0',
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) return null;
    return solarEclipseText(r.body);
  } catch (_) {
    return null;
  }
}

/// "Solförmörkelse idag: 81 % av solen täcks, som mest 19:56" ur USNO:s
/// svar för en plats.
String? solarEclipseText(String raw) {
  final p = (jsonDecode(raw) as Map)['properties'] as Map?;
  if (p == null) return null;
  final obscuration = double.tryParse(
    '${p['obscuration'] ?? ''}'.replaceAll('%', ''),
  );
  if (obscuration == null || obscuration < 10) return null;
  final max = (p['local_data'] as List? ?? const []).cast<Map>().where(
    (d) => d['phenomenon'] == 'Maximum Eclipse',
  );
  if (max.isEmpty) return null;
  final altitude = double.tryParse('${max.first['altitude']}') ?? -1;
  if (altitude <= 0) return null;
  final hms = '${max.first['time']}'.split(':');
  final utc = PlaceTime.of(
    DateTime.utc(
      p['year'] as int,
      p['month'] as int,
      p['day'] as int,
      int.parse(hms[0]),
      int.parse(hms[1]),
    ),
  );
  final hh = hhmm(utc);
  return tr.skySolarEclipse(obscuration.round(), hh);
}
