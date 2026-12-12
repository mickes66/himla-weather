import 'dart:ui' show Locale;
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import 'api.dart';
import 'open_meteo.dart' show coarse;
import 'language.dart';
import '../l10n/app_localizations.dart';

/// Väglaget på en vägsträcka (Trafikverkets RoadCondition).
class RoadStretch {
  const RoadStretch({
    required this.road,
    required this.place,
    required this.code,
    required this.text,
    this.warning,
    this.cause,
    this.since,
  });

  /// "E20", "Väg 56".
  final String road;

  /// "Eskilstuna – Kungsör".
  final String place;

  /// 1 normalt, 2 besvärligt (risk för), 3 mycket besvärligt, 4 is- och
  /// snövägbana.
  final int code;
  final String text;
  final String? warning, cause;

  /// När Trafikverket satte väglaget (StartTime), om servern skickat det.
  final DateTime? since;

  /// Väglaget först på sträckans rad, eller null när orsaken redan säger
  /// det: "Besvärligt (risk för)" stod annars före "Risk för halka" på
  /// varje rad (användaren 2026-11-07). Utan orsak "Risk för besvärligt
  /// väglag"; mycket besvärligt och is- och snövägbana visas alltid.
  String? get label => switch (code) {
    2 when warning != null || cause != null => null,
    2 => tr.roadsRiskLine,
    3 => tr.roadsVeryDifficultLine,
    _ => text,
  };

  /// Sträckan sedd från [home]: "Strängnäs – Eskilstuna" blir
  /// "Eskilstuna – Strängnäs" när man är i Eskilstuna, så att alla sträckor
  /// från orten börjar likadant. Annars som Trafikverket skrev den.
  RoadStretch from(String home) {
    final ends = place.split(' – ');
    if (ends.length != 2 || !_at(ends[1], home) || _at(ends[0], home)) {
      return this;
    }
    return RoadStretch(
      road: road,
      place: '${ends[1]} – ${ends[0]}',
      code: code,
      text: text,
      warning: warning,
      cause: cause,
      since: since,
    );
  }

  /// Börjar eller slutar sträckan i [home]?
  bool touches(String home) => place.split(' – ').any((e) => _at(e, home));

  /// "Eskilstuna" eller "Eskilstuna norra" är i Eskilstuna.
  static bool _at(String end, String home) {
    final e = end.trim().toLowerCase(), h = home.trim().toLowerCase();
    return h.isNotEmpty && (e == h || e.startsWith('$h '));
  }
}

/// En väderstation vid vägen (Trafikverkets WeatherMeasurepoint).
class RoadStation {
  const RoadStation({
    required this.name,
    required this.km,
    this.air,
    this.surface,
    this.dewpoint,
    this.wet = false,
    this.snow = false,
    this.state,
  });

  /// Vad stationen själv ser på vägbanan ("Is", "Snö", "Rimfrost" …, på
  /// appens språk), när den säger det: Vejdirektoratets stationer i Danmark
  /// och en del av Statens vegvesens i Norge (Workerns Surface.State).
  /// Trafikverkets och Fintraffics säger det inte.
  final String? state;

  final String name;

  /// Avstånd från platsen.
  final double km;
  final double? air, surface, dewpoint;

  /// Nederbörd nu (regn, snö …) respektive snö.
  final bool wet, snow;

  /// Halkrisk enligt mätningen: vägbanan kring noll och antingen nederbörd
  /// eller fukt (vägbanan kallare än daggpunkten, rimfrost).
  bool get slippery {
    if (state != null) return true;
    final s = surface;
    if (s == null || s > 0.5) return false;
    final d = dewpoint;
    return wet || (d != null && s <= d);
  }
}

/// Vägbanan så varm (°C) att "risk för halka" inte längre gäller.
const mildSurface = 3.0;

/// Vägvädret runt en plats.
class RoadReport {
  const RoadReport(
    this.stretches,
    this.stations, {
    this.sources = const ['Trafikverket'],
  });

  /// Varifrån väglaget kommer: "Trafikverket", "Fintraffic",
  /// "Vejdirektoratet" och/eller "Vegvesen" (Statens vegvesen, Workerns
  /// RESPONSE.SOURCES). Licenserna kräver källan.
  final List<String> sources;

  /// Sträckor med besvärligt väglag eller sämre, värst först.
  final List<RoadStretch> stretches;

  /// Stationerna, närmast först.
  final List<RoadStation> stations;

  /// Sträckorna sedda från [home] (RoadStretch.from): värst först, och
  /// bland lika svåra de som börjar eller slutar i orten först.
  List<RoadStretch> stretchesFrom(String home) {
    final local = [for (final s in stretches) s.from(home)];
    final order = {for (var i = 0; i < local.length; i++) local[i]: i};
    return local..sort((a, b) {
      final byCode = b.code.compareTo(a.code);
      if (byCode != 0) return byCode;
      final byHome = (b.touches(home) ? 1 : 0) - (a.touches(home) ? 1 : 0);
      return byHome != 0 ? byHome : order[a]!.compareTo(order[b]!);
    });
  }

  /// Halkrisk vid någon av de närmaste stationerna.
  bool get stationRisk => stations.take(3).any((s) => s.slippery);

  /// Något att varna för (rutan visas bara då).
  bool get warns => stretches.isNotEmpty || stationRisk;

  bool get severe => stretches.any((s) => s.code >= 3);

  /// Rubriken i rutan.
  String get headline {
    if (severe) return tr.roadsSevere;
    if (stretches.isNotEmpty) return tr.roadsSlippery;
    // En station som själv ser is eller snö går före en uträknad risk.
    final near = stations.take(3);
    final seen = near.where((s) => s.state != null).firstOrNull;
    if (seen != null) return tr.roadsObserved(seen.state!, seen.name);
    final s = near.firstWhere((s) => s.slippery);
    return tr.roadsSlipperySurface(_deg(s.surface!));
  }

  /// "Vägbanan −1°, luften +2° (Höksta)".
  String? get measured {
    // Den närmaste som mäter vägbanan: Rovaniemis närmaste (Revontuli,
    // 500 m) mäter bara luften, och raden försvann fast Santa Claus 4 km
    // bort mäter vägen (2026-12-12). Stationerna är redan bara de nära.
    final s = stations.where((s) => s.surface != null).firstOrNull;
    if (s == null) return null;
    return s.air == null
        ? tr.roadsSurface(_deg(s.surface!), s.name)
        : tr.roadsSurfaceAir(_deg(s.surface!), _deg(s.air!), s.name);
  }

  static String _deg(double c) {
    final r = c.round();
    return r > 0
        ? '+$r°'
        : r < 0
        ? '−${-r}°'
        : '0°';
  }

  /// Läser Trafikverkets svar med två frågor: väglag, sedan stationer. I
  /// Finland lägger Workern Fintraffics till i samma form (roads_fi.js),
  /// och källorna i SOURCES.
  static RoadReport parse(String raw, double lat, double lon) {
    final response =
        (jsonDecode(raw) as Map<String, dynamic>)['RESPONSE']
            as Map<String, dynamic>;
    final results = response['RESULT'] as List;
    final sources = (response['SOURCES'] as List?)?.cast<String>();
    final stretches = <RoadStretch>[];
    final stations = <RoadStation>[];
    for (final result in results.cast<Map<String, dynamic>>()) {
      for (final r
          in (result['RoadCondition'] as List? ?? const [])
              .cast<Map<String, dynamic>>()) {
        final code = (r['ConditionCode'] as num?)?.toInt() ?? 1;
        if (code < 2) continue;
        final road = (r['RoadNumber'] as String? ?? '').replaceAll('E ', 'E');
        var place = r['LocationText'] as String? ?? '';
        final prefix = r['RoadNumber'] as String? ?? '';
        if (prefix.isNotEmpty && place.startsWith(prefix)) {
          place = place.substring(prefix.length).trim();
        }
        stretches.add(
          RoadStretch(
            road: road,
            place: place.replaceAll(' - ', ' – '),
            code: code,
            text: roadPhrase(r['ConditionText'] as String? ?? ''),
            warning: _text(r['Warning']),
            cause: _text(r['Cause']),
            since: DateTime.tryParse(r['StartTime'] as String? ?? '')
                ?.toLocal(),
          ),
        );
      }
      for (final p
          in (result['WeatherMeasurepoint'] as List? ?? const [])
              .cast<Map<String, dynamic>>()) {
        final obs = p['Observation'] as Map<String, dynamic>? ?? const {};
        double? value(List<String> path) {
          Object? at = obs;
          for (final key in path) {
            at = at is Map ? at[key] : null;
          }
          return (at as num?)?.toDouble();
        }

        final point = RegExp(r'POINT \(([\d.]+) ([\d.]+)')
            .firstMatch((p['Geometry'] as Map?)?['WGS84'] as String? ?? '');
        final km = point == null
            ? 99.0
            : _km(
                lat,
                lon,
                double.parse(point.group(2)!),
                double.parse(point.group(1)!),
              );
        final precipitation =
            ((obs['Weather'] as Map?)?['Precipitation'] as String?) ?? 'no';
        final aggregated =
            ((obs['Aggregated30minutes'] as Map?)?['Precipitation'] as Map?) ??
            const {};
        stations.add(
          RoadStation(
            name: p['Name'] as String? ?? '?',
            km: km,
            air: value(['Air', 'Temperature', 'Value']),
            surface: value(['Surface', 'Temperature', 'Value']),
            dewpoint: value(['Air', 'Dewpoint', 'Value']),
            wet:
                precipitation != 'no' ||
                aggregated['Rain'] == true ||
                aggregated['Snow'] == true,
            snow: precipitation.contains('snow') || aggregated['Snow'] == true,
            state: switch ((obs['Surface'] as Map?)?['State']) {
              String s when s.isNotEmpty => roadPhrase(s),
              _ => null,
            },
          ),
        );
      }
    }
    stretches.sort((a, b) => b.code.compareTo(a.code));
    stations.sort((a, b) => a.km.compareTo(b.km));
    // "Besvärligt (risk för)" kan ligga kvar från morgonen: 2026-11-03 kl.
    // 14 stod Väg 56 Västerås–Kvicksund kvar sedan 06:26 med vägbanorna
    // +4–8°. Mäter de närmaste stationerna minst +3° på vägbanan och inget
    // faller, döljs de; "Mycket besvärligt" och värre visas alltid.
    final measured = stations.take(3).where((s) => s.surface != null);
    if (measured.isNotEmpty &&
        measured.every((s) => s.surface! >= mildSurface && !s.wet)) {
      stretches.removeWhere((s) => s.code <= 2);
    }
    return RoadReport(
      stretches,
      stations,
      sources: sources ?? const ['Trafikverket'],
    );
  }

  /// Källraderna under väglaget, en per källa.
  List<String> get sourceLines => [for (final s in sourceLinks) s.text];

  /// Källraderna med länk, där licensen ber om en (Vejdirektoratet: vd.dk).
  List<({String text, String? url})> get sourceLinks => [
    for (final s in sources)
      switch (s) {
        'Fintraffic' => (text: tr.roadsSourceFintraffic, url: null),
        'Vejdirektoratet' => (
          text: tr.roadsSourceVejdirektoratet,
          url: 'https://www.vd.dk',
        ),
        'Vegvesen' => (text: tr.roadsSourceVegvesen, url: null),
        _ => (text: tr.roadsSource, url: null),
      },
  ];

  /// Warning och Cause kan vara text eller listor av text.
  static String? _text(Object? v) => switch (v) {
    String s when s.isNotEmpty => roadPhrase(s),
    List l when l.isNotEmpty => [
      for (final x in l) roadPhrase('$x'),
    ].join(', '),
    _ => null,
  };

  static double _km(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    double rad(double d) => d * pi / 180;
    final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
    final a =
        pow(sin(dLat / 2), 2) +
        cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLon / 2), 2);
    return 2 * r * asin(sqrt(a));
  }
}

/// Väglag inom 30 km och väderstationer inom 25 km från platsen (avrundad
/// till ~1 km), från Trafikverket, i Finland Fintraffic, i Danmark
/// Vejdirektoratets och i Norge Statens vegvesens stationer (fi=1), via
/// appens server (api.dart), som har nycklarna; null om det inte går.
Future<RoadReport?> fetchRoads(double lat, double lon) async {
  try {
    final response = await http
        .get(
          apiUri('/v1/roads', {
            'lat': '${coarse(lat)}',
            'lon': '${coarse(lon)}',
            // Fintraffics väglag i Finland, med källorna i svaret.
            'fi': '1',
          }),
          headers: apiHeaders(),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return null;
    return RoadReport.parse(utf8.decode(response.bodyBytes), lat, lon);
  } catch (_) {
    return null;
  }
}

/// Trafikverkets väglagstexter (deras API har bara svenska) på appens språk:
/// de svenska texterna i lib/l10n/app_sv.arb (road*) är Trafikverkets egna.
/// Okända texter visas som de kom, hellre det än en gissning.
String roadPhrase(String sv) {
  if (Language.current == 'sv') return sv;
  final s = lookupAppLocalizations(const Locale('sv'));
  final known = {
    s.roadNormal: tr.roadNormal,
    s.roadDifficultRisk: tr.roadDifficultRisk,
    s.roadDifficult: tr.roadDifficult,
    s.roadVeryDifficult: tr.roadVeryDifficult,
    s.roadIceSnow: tr.roadIceSnow,
    s.roadSlipperyRisk: tr.roadSlipperyRisk,
    s.roadSlippery: tr.roadSlippery,
    s.roadFallingTemp: tr.roadFallingTemp,
    s.roadFrost: tr.roadFrost,
    s.roadHoarFrost: tr.roadHoarFrost,
    s.roadSnowfall: tr.roadSnowfall,
    s.roadFreezingRain: tr.roadFreezingRain,
    s.roadDriftingSnow: tr.roadDriftingSnow,
    s.roadSlush: tr.roadSlush,
    s.roadIce: tr.roadIce,
    s.roadSnow: tr.roadSnow,
    s.roadRain: tr.roadRain,
    s.roadSlipperySurface: tr.roadSlipperySurface,
    s.roadFog: tr.roadFog,
    s.roadMeltwater: tr.roadMeltwater,
    s.roadStrongWinds: tr.roadStrongWinds,
    s.roadSnowSmoke: tr.roadSnowSmoke,
    // Fintraffics PARTLY_ICY (Workern skickar den svenska texten).
    s.roadPartlyIcy: tr.roadPartlyIcy,
  };
  return known[sv.trim()] ?? sv;
}
