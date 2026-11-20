import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/pollen.dart';

void main() {
  test('dygnets högsta halt per sort, i lokal tid', () {
    final raw = jsonEncode({
      'hourly': {
        'time': ['2026-04-20T08:00', '2026-04-20T09:00', '2026-04-20T23:00'],
        'birch_pollen': [120.0, 340.0, 5.0],
        'grass_pollen': [null, 2.0, 0.0],
      },
    });
    final p = Pollen.parse(raw);
    // 23:00 UTC är 01:00 nästa dag i Sverige på sommartid.
    expect(p.on(DateTime(2026, 4, 20)), {
      'birch_pollen': 340.0,
      'grass_pollen': 2.0,
    });
    expect(p.on(DateTime(2026, 4, 21)), {
      'birch_pollen': 5.0,
      'grass_pollen': 0.0,
    });
  });

  test('nivåer: träd har högre gränser än gräs', () {
    expect(pollenLevel('birch_pollen', 0.5), PollenLevel.none);
    expect(pollenLevel('birch_pollen', 50), PollenLevel.moderate);
    expect(pollenLevel('grass_pollen', 50), PollenLevel.high);
    expect(pollenLevel('birch_pollen', 1500), PollenLevel.veryHigh);
  });

  test('pollen bara i Europa', () {
    expect(pollenCovers(59.37, 16.51), isTrue); // Eskilstuna
    expect(pollenCovers(68.35, 18.83), isTrue); // Abisko
    expect(pollenCovers(37.98, 23.73), isTrue); // Aten
    expect(pollenCovers(28.12, -15.43), isFalse); // Gran Canaria
    expect(pollenCovers(40.71, -74.01), isFalse); // New York
    expect(pollenCovers(13.75, 100.5), isFalse); // Bangkok
  });
}
