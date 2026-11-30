// Regnet just nu utanför Norden: EUMETNET:s radarbild OPERA (CC BY 4.0).
//
// MET Norways radar täcker bara Norden. OPERA sätter ihop radarerna i ett
// 25-tal europeiska länder. Appen läser RATE (regnet vid marken i mm/h, var
// 15:e minut, 2 km), inte DBZH (reflektiviteten): mot 297 000 METAR vid 528
// flygplatser 16–30 nov 2026 var DBZH inte bättre än modellerna, eftersom den
// också ser nederbörd högt upp som inte når marken (vader:
// scripts/opera_utvardering.py, resultat/opera-flyg.txt). Kombon som vann:
//
//   RATE ≥ 0,1 mm/h i snitt över 3×3 punkter → det faller något nu,
//   inget eko alls i 3×3 och varmare än +2 °C → uppehåll nu,
//   annars (svagt eko, eller kallt: radarn ser snö dåligt) → prognosen.
//
// Telefonen hämtar själv, direkt från EUMETNET:s filer (inte via appens
// server): GeoTIFF med rutor om 512×512 bildpunkter, så det räcker med
// huvudet (64 kB) och rutan där platsen ligger. Platsen skickas inte, bara
// vilken ruta (en kvadrat på ungefär 100 mil).

import 'dart:io' show zlib;
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Filerna; den som svarade senast provas först. Den ordinarie adressen
/// har varit tom flera gånger (2026-11-16, 11-30), reservadressen inte.
const operaBases = [
  'https://s3.waw3-1.cloudferro.com/openradar-24h',
  'https://object-store.os-api.cci1.ecmwf.int/openradar-24h-backup',
];

/// Länderna där kombon var bättre än appens kvartsprognos (vald på första
/// veckan, prövad på den andra; ISO-koder). Utanför: Italien, Rumänien,
/// Slovakien, Lettland och Malta var sämre, och i Nordafrika, Albanien,
/// Grekland, Moldavien, Ukraina, Vitryssland och Ryssland saknas radarn
/// eller är gles. Liechtenstein, Monaco, Montenegro och Kanalöarna följer
/// grannarna.
const operaCountries = {
  'at', 'ba', 'be', 'bg', 'ch', 'cz', 'de', 'ee', 'es', 'fr', 'gb', 'gg', //
  'hr', 'hu', 'ie', 'im', 'je', 'li', 'lt', 'lu', 'mc', 'me', 'nl', 'pl', //
  'pt', 'rs', 'si',
};

/// Regn nu när RATE i snitt över 3×3 punkter är minst så här (mm/h).
const operaRain = 0.1;

/// Uppehåll nu (inget eko alls) gäller bara över den här temperaturen:
/// radarn missar mycket av snön, och vetot tog då bort snöfall som
/// prognosen hade rätt om.
const operaDryAbove = 2.0;

/// RATE kommer ~12 min efter kvarten; äldre bilder än så här används inte.
const operaMaxAge = Duration(minutes: 45);

/// Bildens projektion: Lambert azimutal ytriktig kring 55N 10E på WGS84,
/// med falsk östlig 1 950 000 och nordlig −2 100 000 (filens GeoTIFF-nycklar).
const _lat0 = 55.0, _lon0 = 10.0, _fe = 1950000.0, _fn = -2100000.0;
const _a = 6378137.0, _invF = 298.257223563;

/// Platsen i projektionen (meter), ellipsoidens formler (Snyder 1987).
(double, double) operaProject(double lat, double lon) {
  const f = 1 / _invF;
  final e2 = 2 * f - f * f, e = sqrt(e2);
  double q(double phi) {
    final s = sin(phi);
    return (1 - e2) *
        (s / (1 - e2 * s * s) - 1 / (2 * e) * log((1 - e * s) / (1 + e * s)));
  }

  final qp = q(pi / 2);
  final rq = _a * sqrt(qp / 2);
  final phi1 = _lat0 * pi / 180, phi = lat * pi / 180;
  final b1 = asin(q(phi1) / qp), b = asin(q(phi) / qp);
  final d =
      _a * cos(phi1) / sqrt(1 - e2 * sin(phi1) * sin(phi1)) / (rq * cos(b1));
  final dl = (lon - _lon0) * pi / 180;
  final bb = rq * sqrt(2 / (1 + sin(b1) * sin(b) + cos(b1) * cos(b) * cos(dl)));
  final x = bb * d * cos(b) * sin(dl);
  final y = bb / d * (cos(b1) * sin(b) - sin(b1) * cos(b) * cos(dl));
  return (_fe + x, _fn + y);
}

/// Det som behövs ur TIFF-huvudet.
class OperaHeader {
  OperaHeader({
    required this.width,
    required this.height,
    required this.tile,
    required this.pixel,
    required this.x0,
    required this.y0,
    required this.offsets,
    required this.counts,
  });

  final int width, height, tile;
  final double pixel, x0, y0;
  final List<int> offsets, counts;

  /// Läser huvudet (klassisk TIFF, little endian, rutor, deflate, två
  /// float32 per punkt); null om filen inte ser ut som väntat.
  static OperaHeader? parse(Uint8List head) {
    if (head.length < 8 ||
        head[0] != 0x49 ||
        head[1] != 0x49 ||
        head[2] != 42 ||
        head[3] != 0) {
      return null;
    }
    final bd = ByteData.sublistView(head);
    final off = bd.getUint32(4, Endian.little);
    if (off + 2 > head.length) return null;
    final n = bd.getUint16(off, Endian.little);
    final tags = <int, List<num>>{};
    for (var i = 0; i < n; i++) {
      final e = off + 2 + i * 12;
      if (e + 12 > head.length) return null;
      final tag = bd.getUint16(e, Endian.little);
      final type = bd.getUint16(e + 2, Endian.little);
      final count = bd.getUint32(e + 4, Endian.little);
      final size = switch (type) {
        3 => 2,
        4 => 4,
        12 => 8,
        _ => 0,
      };
      if (size == 0) continue;
      final at = size * count > 4 ? bd.getUint32(e + 8, Endian.little) : e + 8;
      if (at + size * count > head.length) continue;
      tags[tag] = [
        for (var k = 0; k < count; k++)
          switch (type) {
            3 => bd.getUint16(at + 2 * k, Endian.little),
            4 => bd.getUint32(at + 4 * k, Endian.little),
            _ => bd.getFloat64(at + 8 * k, Endian.little),
          },
      ];
    }
    int? one(int tag) => tags[tag]?.first.toInt();
    final w = one(256), h = one(257), tw = one(322), th = one(323);
    final compression = one(259), samples = one(277);
    final scale = tags[33550], tie = tags[33922];
    final offsets = tags[324], counts = tags[325];
    if (w == null ||
        h == null ||
        tw == null ||
        tw != th ||
        compression != 8 ||
        samples != 2 ||
        scale == null ||
        tie == null ||
        tie.length < 6 ||
        offsets == null ||
        counts == null ||
        offsets.length != counts.length ||
        offsets.length != ((w + tw - 1) ~/ tw) * ((h + tw - 1) ~/ tw)) {
      return null;
    }
    return OperaHeader(
      width: w,
      height: h,
      tile: tw,
      pixel: scale[0].toDouble(),
      x0: tie[3].toDouble(),
      y0: tie[4].toDouble(),
      offsets: [for (final o in offsets) o.toInt()],
      counts: [for (final c in counts) c.toInt()],
    );
  }

  /// (rad, kolumn) för platsen, eller null utanför bilden.
  (int, int)? pixelOf(double lat, double lon) {
    final (x, y) = operaProject(lat, lon);
    final col = ((x - x0) / pixel).floor(), row = ((y0 - y) / pixel).floor();
    if (row < 0 || col < 0 || row >= height || col >= width) return null;
    return (row, col);
  }

  /// Rutans nummer för en bildpunkt.
  int tileOf(int row, int col) =>
      (row ~/ tile) * ((width + tile - 1) ~/ tile) + col ~/ tile;
}

/// Filens "inget eko" är NaN (torrt), "ingen radar" −9 999 000.
const _noRadar = -9000000.0;

/// Regnet runt platsen enligt en bild: snittet (mm/h) av 3×3 punkter och om
/// någon av dem har eko alls.
typedef OperaCells = ({double rate, bool echo});

/// Läser 3×3 punkter runt (row, col) i en uppackad ruta ([raw]:
/// tile·tile·2 float32, regnet först); null om radarn inte ser platsen.
/// Punkter utan radar (kanten av täckningen) räknas inte.
OperaCells? cellsAt(Uint8List raw, int tile, int row, int col) {
  final bd = ByteData.sublistView(raw);
  double? value(int r, int c) {
    if (r < 0 || c < 0 || r >= tile || c >= tile) return null;
    final i = (r * tile + c) * 8;
    if (i + 4 > raw.length) return null;
    final v = bd.getFloat32(i, Endian.little);
    if (v.isNaN) return 0;
    if (v < _noRadar) return null;
    return max(v, 0).toDouble();
  }

  if (value(row, col) == null) return null;
  final rates = [
    for (var dr = -1; dr <= 1; dr++)
      for (var dc = -1; dc <= 1; dc++) ?value(row + dr, col + dc),
  ];
  return (
    rate: rates.reduce((a, b) => a + b) / rates.length,
    echo: rates.any((r) => r > 0),
  );
}

/// Regnet just nu enligt OPERA.
class OperaNow {
  const OperaNow(this.time, this.rate, {required this.echo});

  /// Radarbildens tid (UTC). Svaret sparas i minnet, så tiden räknas om
  /// till platsens klocka först när den används (withOpera): appens klocka
  /// kan byta plats medan svaret ligger kvar.
  final DateTime time;

  /// mm/h, snitt över 3×3 punkter (6×6 km).
  final double rate;

  /// Något eko alls bland de 3×3 punkterna.
  final bool echo;

  /// Vad radarn säger om nu: regnet (mm/h) när det faller något, 0 när det
  /// är uppehåll, null när den inte vet säkert (svagt eko, eller kallt
  /// [temperature] utan eko: snön syns dåligt). Se kombon överst.
  double? verdict(double? temperature) {
    if (rate >= operaRain) return rate;
    if (!echo && temperature != null && temperature > operaDryAbove) return 0;
    return null;
  }
}

/// Filens adress för en tid (UTC, jämn kvart).
Uri operaUrl(String base, DateTime t) {
  String two(int v) => v.toString().padLeft(2, '0');
  final day = '${t.year}/${two(t.month)}/${two(t.day)}';
  final stamp =
      '${t.year}${two(t.month)}${two(t.day)}T${two(t.hour)}${two(t.minute)}';
  return Uri.parse('$base/$day/OPERA/COMP/OPERA@$stamp@0@RATE.tiff');
}

/// Den senaste bild som bör finnas: RATE kommer ~12 min efter kvarten.
DateTime operaNewest(DateTime now) {
  final t = now.toUtc().subtract(const Duration(minutes: 12));
  return DateTime.utc(t.year, t.month, t.day, t.hour, t.minute - t.minute % 15);
}

(String, OperaNow?)? _cache;
String _firstBase = operaBases.first;

/// Den senaste radarbilden runt platsen, eller null (utanför bilden, ingen
/// radar där, eller inget svar). Provar de tre senaste kvartarna och sparar
/// svaret i minnet tills en nyare bild bör finnas.
Future<OperaNow?> fetchOperaNow(
  double lat,
  double lon, {
  DateTime? now,
  http.Client? client,
}) async {
  final newest = operaNewest(now ?? DateTime.now());
  // Samma ruta och samma senaste möjliga bild: inget nytt att hämta.
  final key = '${(lat * 100).round()},${(lon * 100).round()},$newest';
  final cached = _cache;
  if (cached != null && cached.$1 == key) return cached.$2;
  final c = client ?? http.Client();
  final bases = [_firstBase, ...operaBases.where((b) => b != _firstBase)];
  try {
    for (var back = 0; back <= 30; back += 15) {
      final t = newest.subtract(Duration(minutes: back));
      for (final base in bases) {
        final url = operaUrl(base, t);
        final head = await _range(c, url, 0, 65535);
        if (head == null) continue;
        _firstBase = base;
        final h = OperaHeader.parse(head);
        final px = h?.pixelOf(lat, lon);
        if (h == null || px == null) return _remember(key, null);
        final (row, col) = px;
        final i = h.tileOf(row, col);
        final tile = await _range(
          c,
          url,
          h.offsets[i],
          h.offsets[i] + h.counts[i] - 1,
        );
        if (tile == null) continue;
        final size = h.tile;
        final cells = await Isolate.run(
          () => cellsAt(
            Uint8List.fromList(zlib.decode(tile)),
            size,
            row % size,
            col % size,
          ),
        );
        return _remember(
          key,
          cells == null ? null : OperaNow(t, cells.rate, echo: cells.echo),
        );
      }
    }
    return null;
  } catch (_) {
    return null;
  } finally {
    if (client == null) c.close();
  }
}

/// Glömmer det sparade svaret (testerna).
void resetOperaCache() {
  _cache = null;
  _firstBase = operaBases.first;
}

OperaNow? _remember(String key, OperaNow? v) {
  _cache = (key, v);
  return v;
}

Future<Uint8List?> _range(http.Client c, Uri url, int from, int to) async {
  final r = await c
      .get(url, headers: {'Range': 'bytes=$from-$to'})
      .timeout(const Duration(seconds: 15));
  return r.statusCode == 206 || r.statusCode == 200 ? r.bodyBytes : null;
}
