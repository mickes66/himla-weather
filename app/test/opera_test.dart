import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vader/data/nowcast.dart';
import 'package:vader/data/opera.dart';

/// En uppackad ruta (512×512, två float32 per punkt) med [rate] (mm/h)
/// överallt och [set] för enskilda punkter.
Uint8List rawTile(double rate, {Map<(int, int), double> set = const {}}) {
  const n = 512;
  final bd = ByteData(n * n * 8);
  for (var r = 0; r < n; r++) {
    for (var c = 0; c < n; c++) {
      final i = (r * n + c) * 8;
      bd.setFloat32(i, set[(r, c)] ?? rate, Endian.little);
      bd.setFloat32(i + 4, 1, Endian.little);
    }
  }
  return bd.buffer.asUint8List();
}

void main() {
  // Riktigt huvud ur OPERA@20261130T1200@0@RATE.tiff (de första 64 kB).
  final head = File('test/fixtures/opera-rate-huvud.bin').readAsBytesSync();

  setUp(resetOperaCache);

  test('huvudet: 1900×2200, rutor om 512, 2 km', () {
    final h = OperaHeader.parse(head)!;
    expect((h.width, h.height, h.tile, h.pixel), (1900, 2200, 512, 2000.0));
    expect(h.offsets.length, 20);
    expect(OperaHeader.parse(Uint8List(64)), isNull);
  });

  test('projektionens mittpunkt hamnar på falsk östlig/nordlig', () {
    final (x, y) = operaProject(55, 10);
    expect(x, closeTo(1950000, 0.01));
    expect(y, closeTo(-2100000, 0.01));
  });

  test('orterna hamnar i rätt punkt och ruta', () {
    final h = OperaHeader.parse(head)!;
    // Samma som vader/scripts/opera_flyg.py (utvärderingens läsning).
    expect(h.pixelOf(52.52, 13.4), (1185, 1090)); // Berlin
    expect(h.tileOf(1185, 1090), 10);
    expect(h.tileOf(1219, 624), 9); // London
    expect(h.tileOf(1803, 392), 12); // Madrid
    expect(h.pixelOf(10, -60), isNull); // Atlanten, utanför bilden
  });

  test('snitt över 3×3; inget eko är torrt, ingen radar är null', () {
    expect(cellsAt(rawTile(0.5), 512, 100, 100), (rate: 0.5, echo: true));
    expect(cellsAt(rawTile(double.nan), 512, 100, 100), (
      rate: 0.0,
      echo: false,
    ));
    // En regnig punkt bland torra: en niondel, men eko.
    final one = rawTile(double.nan, set: {(99, 101): 0.9});
    final c = cellsAt(one, 512, 100, 100)!;
    expect(c.rate, closeTo(0.1, 1e-6));
    expect(c.echo, isTrue);
    expect(cellsAt(rawTile(-9999000), 512, 100, 100), isNull);
    // Punkter utan radar runt mitten räknas inte.
    final edge = rawTile(-9999000, set: {(100, 100): 0.5});
    expect(cellsAt(edge, 512, 100, 100), (rate: 0.5, echo: true));
    // Kanten av rutan: bara grannarna innanför räknas.
    expect(cellsAt(rawTile(0.4), 512, 0, 0)!.rate, closeTo(0.4, 1e-6));
  });

  test('kombon: regn, uppehåll när det är varmt, annars vet radarn inte', () {
    final t = DateTime(2026, 11, 30, 13);
    expect(OperaNow(t, 0.3, echo: true).verdict(5), 0.3);
    expect(OperaNow(t, 0.3, echo: true).verdict(-4), 0.3);
    // Inget eko alls: uppehåll, men bara över +2 °C (snön syns dåligt).
    expect(OperaNow(t, 0, echo: false).verdict(5), 0);
    expect(OperaNow(t, 0, echo: false).verdict(2), isNull);
    expect(OperaNow(t, 0, echo: false).verdict(null), isNull);
    // Svagt eko: prognosen får avgöra.
    expect(OperaNow(t, 0.05, echo: true).verdict(5), isNull);
  });

  test('senaste bilden: kvarten 12 min tidigare', () {
    expect(
      operaNewest(DateTime.utc(2026, 11, 30, 13, 11)),
      DateTime.utc(2026, 11, 30, 12, 45),
    );
    expect(
      operaNewest(DateTime.utc(2026, 11, 30, 13, 12)),
      DateTime.utc(2026, 11, 30, 13, 0),
    );
  });

  test('hämtar huvud och ruta med Range och läser platsen', () async {
    final tile = Uint8List.fromList(zlib.encode(rawTile(0.4)));
    final asked = <String>[];
    final client = MockClient((req) async {
      asked.add('${req.url.host} ${req.url.path} ${req.headers['Range']}');
      if (req.url.host.startsWith('s3.')) return http.Response('', 404);
      // Den nyaste kvarten finns inte än.
      if (req.url.path.contains('T1300')) return http.Response('', 404);
      final range = req.headers['Range']!;
      return http.Response.bytes(range == 'bytes=0-65535' ? head : tile, 206);
    });
    final got = await fetchOperaNow(
      52.52,
      13.4,
      now: DateTime.utc(2026, 11, 30, 13, 14),
      client: client,
    );
    expect(got!.rate, closeTo(0.4, 1e-6));
    expect(got.echo, isTrue);
    expect(got.time.toUtc(), DateTime.utc(2026, 11, 30, 12, 45));
    expect(asked.first, contains('T1300@0@RATE.tiff'));
    // Ordinarie adressen saknade filen, reservadressen gav huvud + ruta 10.
    final h = OperaHeader.parse(head)!;
    final o = h.offsets[10], n = h.counts[10];
    expect(asked.last, endsWith('bytes=$o-${o + n - 1}'));
  });

  test('radarbilden sätter stegen runt nu, senare steg är prognosens', () {
    final now = DateTime(2026, 11, 30, 13, 12);
    final start = DateTime(2026, 11, 30, 12, 55);
    final n = Nowcast(
      start,
      [for (var i = 0; i < 12; i++) (start.add(Duration(minutes: 5 * i)), 2.0)],
      radar: false,
      temperature: 6,
    );
    expect(n.radarNow(now), isFalse);
    final seen = n.withObserved(0, DateTime(2026, 11, 30, 13, 0), now);
    expect(seen.radarNow(now), isTrue);
    expect(seen.rateNow(now), 0);
    final rates = {for (final (t, r) in seen.steps) t.minute: r};
    // 12:55 (bilden − 5), 13:00, 13:05, 13:10 (pågår nu) = radarn; 13:15 på
    // = prognosen.
    expect(
      [rates[55], rates[0], rates[5], rates[10], rates[15]],
      [0, 0, 0, 0, 2],
    );
    // Stationens uppgifter behåller bilden.
    expect(seen.withWetBefore(true).observed, seen.observed);
    // Bilden för gammal: stora rutan följer inte längre radarn.
    expect(seen.radarNow(now.add(const Duration(minutes: 40))), isFalse);
  });

  test('withOpera: bara när radarn har ett besked', () {
    final now = DateTime(2026, 11, 30, 13, 12);
    final start = DateTime(2026, 11, 30, 12, 55);
    Nowcast forecast(double? temp) => Nowcast(
      start,
      [for (var i = 0; i < 12; i++) (start.add(Duration(minutes: 5 * i)), 2.0)],
      radar: false,
      temperature: temp,
    );
    final at = DateTime(2026, 11, 30, 12, 45);
    // Varmt och inget eko: uppehåll nu, fast prognosen säger regn.
    final dry = withOpera(forecast(6), OperaNow(at, 0, echo: false), now)!;
    expect(dry.radarNow(now), isTrue);
    expect(dry.rateNow(now), 0);
    // Kallt och inget eko: prognosen som förut.
    final cold = withOpera(forecast(0), OperaNow(at, 0, echo: false), now)!;
    expect(cold.observed, isNull);
    expect(cold.rateNow(now), 2);
    // Regn på radarn.
    final wet = withOpera(forecast(0), OperaNow(at, 0.6, echo: true), now)!;
    expect(wet.rateNow(now), 0.6);
    expect(withOpera(null, OperaNow(at, 0.6, echo: true), now), isNull);
    expect(withOpera(forecast(6), null, now)!.observed, isNull);
  });
}
