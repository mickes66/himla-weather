import 'dart:convert';

import 'dart:math' as math;

import 'package:http/http.dart' as http;

import 'api.dart';
import 'open_meteo.dart' show coarse;
import 'place_time.dart';
import 'language.dart';
import 'warning_outlines.dart';

/// Vädervarningarna: SMHI:s (de konsekvensbaserade, sedan 2021) hämtar
/// appen själv; i Norge och Finland MET Norways och FMI:s via Workern
/// (worker/src/warnings.js), som gör dem till samma form. Gul, orange och
/// röd. Meddelandena (som risk för vattenbrist, som kan gälla i månader)
/// och varningarna till sjöss visas inte.
enum WarningLevel { yellow, orange, red }

/// En varning som gäller platsen.
class Warning {
  const Warning({
    required this.id,
    this.source = 'SMHI',
    required this.level,
    required this.event,
    required this.area,
    required this._start,
    required this._end,
    required this.sections,
    this.parts = const [],
  });

  /// Flera varningar om samma sak ([joinWarnings]): den första delens
  /// källa, område och texter, och tiden för det första sammanhängande
  /// sträcket (resten i [spans]).
  Warning._joined(this.parts)
    : id = parts.map((w) => w.id).join('+'),
      source = parts.first.source,
      level = parts.first.level,
      event = parts.first.event,
      area = parts.first.area,
      _start = parts.first._start,
      _end = _firstEnd(parts),
      sections = parts.first.sections;

  /// Slutet på det första sammanhängande sträcket av [parts] (i tidsordning).
  static DateTime? _firstEnd(List<Warning> parts) {
    var last = parts.first;
    for (final p in parts.skip(1)) {
      final end = last.end;
      if (end == null) return null;
      if (p.start.isAfter(end)) break;
      if (p.end == null || p.end!.isAfter(end)) last = p;
    }
    return last._end;
  }

  /// Källans id för varningen (samma varning vid nästa hämtning): SMHI:s
  /// varningsområde ("12345"), Workerns "no-…" och "fi-…".
  final String id;

  /// Vädertjänsten som varnar: "SMHI", "MET Norway", "FMI" eller "DMI".
  final String source;
  final WarningLevel level;

  /// "Vind på kalfjället", "Mycket regn".
  final String event;

  /// "Södra Jämtlands-fjällen".
  final String area;

  /// Källans tider: ögonblick i UTC, eller redan platsens klocka (testerna,
  /// "nu" när källan inte säger när).
  final DateTime _start;
  final DateTime? _end;

  /// När varningen börjar, på platsens klocka. Räknas om när den läses, inte
  /// när varningen hämtades: hämtningen kan bli klar medan appens klocka
  /// fortfarande står på platsen man nyss bläddrade från (München med
  /// London-tid: "19:00" i stället för 20:00, med New York-tid "Gäller nu
  /// till imorgon 05:00"; 2026-11-30).
  DateTime get start => _place(_start);

  /// null: tills vidare.
  DateTime? get end => _end == null ? null : _place(_end);

  static DateTime _place(DateTime t) => t.isUtc ? PlaceTime.of(t) : t;

  /// Rubrikerna och texterna i källans ordning: koden (SMHI: HAPPENS,
  /// INCIDENT, WHERE, AFFECT; Workern: HAPPENS, AFFECT, ADVICE), rubriken
  /// ("Vad händer?") och texten.
  final List<(String, String, String)> sections;

  /// Delarna i tidsordning när flera varningar slagits ihop till den här
  /// ([joinWarnings]); tom för en vanlig varning.
  final List<Warning> parts;

  /// De sammanhängande tiderna (början, slut; slut null tills vidare) i
  /// tidsordning: en för en vanlig varning, fler när de ihopslagna delarna
  /// har uppehåll emellan (FMI: till måndag, sedan tisdag–torsdag).
  List<(DateTime, DateTime?)> get spans {
    if (parts.isEmpty) return [(start, end)];
    final out = <(DateTime, DateTime?)>[];
    for (final p in parts) {
      if (out.isNotEmpty) {
        final (from, to) = out.last;
        if (to == null) continue;
        if (!p.start.isAfter(to)) {
          final e = p.end;
          if (e == null || e.isAfter(to)) out[out.length - 1] = (from, e);
          continue;
        }
      }
      out.add((p.start, p.end));
    }
    return out;
  }

  /// "Gul varning".
  String get levelName => switch (level) {
    WarningLevel.yellow => tr.warningYellow,
    WarningLevel.orange => tr.warningOrange,
    WarningLevel.red => tr.warningRed,
  };

  /// Det viktigaste att läsa i rutan: "Vad händer?" (HAPPENS), annars
  /// händelsebeskrivningen (INCIDENT).
  String? get summary {
    for (final wanted in const ['HAPPENS', 'INCIDENT']) {
      for (final (code, _, text) in sections) {
        if (code == wanted) return text;
      }
    }
    return null;
  }
}

/// SMHI:s språk för appens [lang]: "sv" på svenska, annars "en" (SMHI har
/// bara de två; norrmän, danskar och finnar läser engelskan bättre,
/// användarens beslut 2026-11-07). Samma regel i WarningCheck.kt.
String smhiLanguage(String lang) => lang == 'sv' ? 'sv' : 'en';

/// Varningarna i SMHI:s svar som gäller [lat], [lon] vid [now], den
/// allvarligaste först. Texterna på svenska, annars SMHI:s engelska (de
/// har bara de två), efter [lang] (appens språk).
List<Warning> parseWarnings(
  String raw,
  double lat,
  double lon,
  DateTime now, {
  String? lang,
}) {
  final key = smhiLanguage(lang ?? Language.current);
  String pick(dynamic m) => '${m?[key] ?? m?['sv'] ?? ''}';
  final found = <Warning>[];
  for (final w in jsonDecode(raw) as List) {
    final code = '${w['event']?['code']}';
    if (code.endsWith('_SEA')) continue;
    for (final a in (w['warningAreas'] as List? ?? const [])) {
      final level = switch (a['warningLevel']?['code']) {
        'YELLOW' => WarningLevel.yellow,
        'ORANGE' => WarningLevel.orange,
        'RED' => WarningLevel.red,
        _ => null,
      };
      if (level == null) continue;
      final end = DateTime.tryParse('${a['approximateEnd']}')?.toUtc();
      if (end != null && PlaceTime.of(end).isBefore(now)) continue;
      if (!_inside(a['area']?['geometry'], lat, lon)) continue;
      found.add(
        Warning(
          id: '${a['id']}',
          level: level,
          event: _clean(
            a['eventDescription'] != null
                ? pick(a['eventDescription'])
                : pick(w['event']),
          ),
          area: _clean(pick(a['areaName'])),
          start: DateTime.tryParse('${a['approximateStart']}')?.toUtc() ?? now,
          end: end,
          sections: [
            for (final d in (a['descriptions'] as List? ?? const []))
              if (pick(d['text']).trim().isNotEmpty)
                (
                  '${d['title']?['code'] ?? ''}',
                  _clean(pick(d['title'])),
                  pick(d['text']).trim(),
                ),
          ],
        ),
      );
    }
  }
  return _bySeverity(found);
}

/// Samma varning en gång: FMI delar upp en varning per dygn med egna
/// områden ("Dåligt körväder" lokalt i hela landet till midnatt, sedan
/// lokalt i södra och mellersta delarna till måndag, sedan tisdag–torsdag i
/// västra delen; Helsingfors 2026-12-12 fick fyra sådana och två rutor om
/// samma sak). Varningar med samma källa, nivå och händelse blir en, också
/// med uppehåll emellan; olika nivåer får egna rutor. Rutan visar den första
/// delen, dess tid och "Igen tisdag 00:00 – torsdag 00:00", bladet varje
/// del. Samma som WarningCheck.join i Android (notisen).
List<Warning> joinWarnings(List<Warning> list) {
  final chains = <List<Warning>>[];
  for (final w in [...list]..sort((a, b) => a.start.compareTo(b.start))) {
    final into = chains
        .where(
          (c) =>
              c.first.source == w.source &&
              c.first.level == w.level &&
              c.first.event == w.event,
        )
        .firstOrNull;
    into == null ? chains.add([w]) : into.add(w);
  }
  return _bySeverity([
    for (final c in chains) c.length == 1 ? c.first : Warning._joined(c),
  ]);
}

/// Den allvarligaste först, sedan den som börjar först.
List<Warning> _bySeverity(List<Warning> list) => list
  ..sort((a, b) {
    final byLevel = b.level.index.compareTo(a.level.index);
    return byLevel != 0 ? byLevel : a.start.compareTo(b.start);
  });

/// Länderna där Workern har varningarna ("no", "fi", "dk") som platsen
/// ligger i eller inom 30 km från (konturerna i warning_outlines.dart,
/// förenklade till ~8 km). Gränstrakterna får då båda källorna; resten av
/// Sverige frågar bara SMHI. Danmark: DMI:s varningar via MeteoAlarm, från
/// Workern sedan 2026-11-13 (appen frågade redan, ingen ny version behövdes).
/// Samma som WarningCheck.countriesAt i Android.
List<String> warningCountriesAt(double lat, double lon) => [
  for (final MapEntry(key: c, value: rings) in warningOutlines.entries)
    if (_nearOutline(rings, lat, lon, 30)) c,
];

/// Sant om appens server (Workern) ska frågas om varningarna: i och nära
/// Norge, Finland och Danmark (warningCountriesAt) och, sedan 2.0.0,
/// överallt utanför Sverige (resten av Europa via MeteoAlarm och DWD;
/// Workern svarar med en tom lista där den inget har, så nya länder kommer
/// utan ny app). Sverige: inom 25 km från den förenklade konturen, så att
/// ytterskärgårdarna räknas (Sandhamn ~15 km); all utländsk mark så nära
/// Sverige är Norge, Finland eller Danmark, som frågas ändå. Samma som
/// WarningCheck.askWorker i Android.
bool askWorker(double lat, double lon) =>
    warningCountriesAt(lat, lon).isNotEmpty ||
    !_nearOutline(swedenOutline, lat, lon, 25);

bool _nearOutline(
  List<List<List<double>>> rings,
  double lat,
  double lon,
  double km,
) {
  if (rings.any((r) => _inRing(r, lat, lon))) return true;
  final k = math.cos(lat * math.pi / 180) * 111.2;
  for (final ring in rings) {
    for (var i = 0; i + 1 < ring.length; i++) {
      // Avståndet till sträckan, plant runt punkten (km).
      final ax = (ring[i][0] - lon) * k, ay = (ring[i][1] - lat) * 111.2;
      final bx = (ring[i + 1][0] - lon) * k,
          by = (ring[i + 1][1] - lat) * 111.2;
      final dx = bx - ax, dy = by - ay, length = dx * dx + dy * dy;
      final t = length == 0
          ? 0.0
          : (-(ax * dx + ay * dy) / length).clamp(0.0, 1.0);
      final x = ax + t * dx, y = ay + t * dy;
      if (x * x + y * y < km * km) return true;
    }
  }
  return false;
}

/// Workerns svar (/v1/warnings, redan bara de som gäller punkten och på
/// appens språk) → varningarna; utgångna vid [now] hoppas över.
List<Warning> parseWorkerWarnings(String raw, DateTime now) {
  final found = <Warning>[];
  final json = jsonDecode(raw) as Map<String, dynamic>;
  for (final w in (json['warnings'] as List? ?? const []).cast<Map>()) {
    final level = switch (w['level']) {
      'yellow' => WarningLevel.yellow,
      'orange' => WarningLevel.orange,
      'red' => WarningLevel.red,
      _ => null,
    };
    if (level == null) continue;
    final end = DateTime.tryParse('${w['end']}')?.toUtc();
    if (end != null && PlaceTime.of(end).isBefore(now)) continue;
    found.add(
      Warning(
        id: '${w['id']}',
        source: '${w['source'] ?? ''}',
        level: level,
        event: '${w['event'] ?? ''}',
        area: '${w['area'] ?? ''}',
        start: DateTime.tryParse('${w['start']}')?.toUtc() ?? now,
        end: end,
        sections: [
          for (final s in (w['sections'] as List? ?? const []).cast<Map>())
            if ('${s['text'] ?? ''}'.trim().isNotEmpty)
              ('${s['code']}', '${s['title'] ?? ''}', '${s['text']}'.trim()),
        ],
      ),
    );
  }
  return _bySeverity(found);
}

/// SMHI skriver ibland områden med punkt på slutet ("Södra
/// Jämtlands-fjällen.").
String _clean(String s) {
  final t = s.trim();
  return t.endsWith('.') ? t.substring(0, t.length - 1) : t;
}

/// Sant om punkten ligger i GeoJSON-ytan (Polygon eller MultiPolygon,
/// longitud först).
bool _inside(dynamic geometry, double lat, double lon) {
  if (geometry is! Map) return false;
  final coords = geometry['coordinates'] as List?;
  if (coords == null) return false;
  final polygons = switch (geometry['type']) {
    'Polygon' => [coords],
    'MultiPolygon' => coords,
    _ => const [],
  };
  for (final polygon in polygons) {
    final rings = polygon as List;
    if (rings.isEmpty || !_inRing(rings.first as List, lat, lon)) continue;
    // Hål i ytan (sjöar, andra områden).
    if (rings.skip(1).any((r) => _inRing(r as List, lat, lon))) continue;
    return true;
  }
  return false;
}

/// Strålkastning: antal kanter en stråle österut korsar.
bool _inRing(List ring, double lat, double lon) {
  var inside = false;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final xi = (ring[i][0] as num).toDouble(),
        yi = (ring[i][1] as num).toDouble();
    final xj = (ring[j][0] as num).toDouble(),
        yj = (ring[j][1] as num).toDouble();
    if ((yi > lat) != (yj > lat) &&
        lon < (xj - xi) * (lat - yi) / (yj - yi) + xi) {
      inside = !inside;
    }
  }
  return inside;
}

String? _raw;
String? _etag;
DateTime? _fetched;

/// Varningarna för platsen: SMHI:s, och utanför Sverige och nära
/// grannländerna Workerns (_fetchNordic, se askWorker). SMHI:s svar (alla Sveriges, ~150 kB, ~19 kB packat)
/// sparas i minnet i 15 minuter, därefter frågar appen med ETag om det
/// ändrats (304 utan innehåll; SMHI bryr sig inte om If-Modified-Since), och
/// det förra används om en ny hämtning inte går. Tom lista om inga gäller,
/// null om inget svar finns från någon av dem.
Future<List<Warning>?> fetchWarnings(double lat, double lon) async {
  // Båda på en gång; Workern bara utanför Sverige och nära grannländerna.
  final (nordic, smhi) = await (
    askWorker(lat, lon)
        ? _fetchNordic(lat, lon)
        : Future.value(const <Warning>[]),
    _fetchSmhi(lat, lon),
  ).wait;
  if (smhi == null && nordic == null) return null;
  return joinWarnings([...?smhi, ...?nordic]);
}

String? _nordicKey;
String? _nordicRaw;
DateTime? _nordicFetched;

/// Workerns varningar för rutan (~1 km) och språket, sparade i 15 minuter
/// (som SMHI:s här och källorna i Workern); går det inte används det förra
/// svaret för samma ruta.
Future<List<Warning>?> _fetchNordic(double lat, double lon) async {
  final la = coarse(lat), lo = coarse(lon);
  final lang = Language.current;
  final key = '$la,$lo,$lang';
  final at = _nordicFetched;
  if (key != _nordicKey ||
      at == null ||
      DateTime.now().difference(at) > const Duration(minutes: 15)) {
    try {
      final response = await http
          .get(
            Uri.https(apiHost, '/v1/warnings', {
              'lat': '$la',
              'lon': '$lo',
              'lang': lang,
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) {
        _nordicRaw = utf8.decode(response.bodyBytes);
        _nordicKey = key;
        _nordicFetched = DateTime.now();
      }
    } catch (_) {
      // Det förra svaret får duga.
    }
  }
  final raw = _nordicRaw;
  if (raw == null || _nordicKey != key) return null;
  try {
    return parseWorkerWarnings(raw, PlaceTime.now());
  } catch (_) {
    return null;
  }
}

Future<List<Warning>?> _fetchSmhi(double lat, double lon) async {
  final at = _fetched;
  if (at == null ||
      DateTime.now().difference(at) > const Duration(minutes: 15)) {
    try {
      final response = await http
          .get(
            Uri.https(
              'opendata-download-warnings.smhi.se',
              '/ibww/api/version/1/warning.json',
            ),
            headers: {
              if (_raw != null && _etag != null) 'If-None-Match': _etag!,
            },
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) {
        _raw = utf8.decode(response.bodyBytes);
        _etag = response.headers['etag'];
        _fetched = DateTime.now();
      } else if (response.statusCode == 304) {
        _fetched = DateTime.now();
      }
    } catch (_) {
      // Det förra svaret får duga.
    }
  }
  final raw = _raw;
  if (raw == null) return null;
  try {
    return parseWarnings(raw, lat, lon, PlaceTime.now());
  } catch (_) {
    return null;
  }
}
