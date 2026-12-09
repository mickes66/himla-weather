import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/observed.dart';

void main() {
  final smhi = parseSmhiLatest(
    File('test/fixtures/smhi_temp.json').readAsStringSync(),
  );
  final obsTime = DateTime.utc(2026, 10, 26, 16);

  test('SMHI: stationer med mätning, även ogranskade (Y)', () {
    // Sju stationer i fixturen, två utan värde senaste timmen.
    expect(smhi.length, 5);
    final hoksta = smhi.firstWhere((s) => s.id == '19025');
    expect(hoksta.value, 10.5);
    expect(hoksta.time, obsTime);
  });

  test('närmaste färska stationer inom 5 mil, närmast först', () {
    final near = nearbyStations(
      smhi,
      59.37,
      16.51,
      obsTime.add(const Duration(minutes: 40)),
    );
    expect(near.first.$1.id, '96190'); // Eskilstuna A
    expect(near.first.$2, closeTo(3.6, 0.3));
    expect(near.length, lessThanOrEqualTo(4));
    expect(near.every((e) => e.$2 <= 50), isTrue);
    // Mätningar äldre än 2,5 timmar räknas inte.
    expect(
      nearbyStations(smhi, 59.37, 16.51, obsTime.add(const Duration(hours: 3))),
      isEmpty,
    );
  });

  test('modellerna vid stationerna ur ett svar för flera platser', () {
    final models = parseStationModels(
      File('test/fixtures/stationer_modell.json').readAsStringSync(),
      ['96190', '19025'],
    );
    expect(models.keys, ['96190', '19025']);
    expect(models['96190']![obsTime], closeTo(10.32, 0.01));
    expect(models['19025']![obsTime], closeTo(10.32, 0.01));
  });

  Station st(String id, double t) => Station(id, 0, 0, obsTime, t);

  test('rättningen: halva felet nära, 0,3 längre bort', () {
    final modelAt = {
      'a': {obsTime: 10.0},
      'b': {obsTime: 10.0},
    };
    expect(
      temperatureCorrection([(st('a', 12), 3)], modelAt),
      closeTo(1, 1e-9),
    );
    expect(
      temperatureCorrection([(st('a', 12), 30)], modelAt),
      closeTo(0.6, 1e-9),
    );
    // Två stationer: den närmaste väger mest (1/avstånd²).
    final both = temperatureCorrection([
      (st('a', 12), 2),
      (st('b', 8), 4),
    ], modelAt)!;
    expect(both, closeTo(0.5 * (2 * 4 / 5 - 2 / 5), 1e-9));
  });

  test('ingen rättning utan modellvärde för mätningens timme', () {
    expect(temperatureCorrection([(st('a', 12), 3)], {}), isNull);
    expect(temperatureCorrection([], {}), isNull);
  });

  test(
    'molnen: mätningen väger 0,9 färsk, 0,7 äldre, modellen utan station',
    () {
      final cloud = Station('96190', 0, 0, obsTime, 100);
      final fresh = obsTime.add(const Duration(minutes: 85));
      final older = obsTime.add(const Duration(minutes: 115));
      expect(cloudNow(62, cloud, fresh), closeTo(0.1 * 62 + 90, 1e-9));
      expect(cloudNow(62, cloud, older), closeTo(0.3 * 62 + 70, 1e-9));
      expect(cloudNow(62, null, fresh), 62);
    },
  );

  test('molnen: en station mycket mulnare än modellerna väger 0,5', () {
    final cloud = Station('96190', 0, 0, obsTime, 100);
    final fresh = obsTime.add(const Duration(minutes: 85));
    expect(cloudNow(20, cloud, fresh), closeTo(60, 1e-9)); // +80: 0,5
    expect(cloudNow(31, cloud, fresh), closeTo(0.1 * 31 + 90, 1e-9)); // +69
    // Klarare än modellerna: full vikt (2026-11-15 Eskilstuna: 0 % mot 100 %).
    final clear = Station('96190', 0, 0, obsTime, 0);
    expect(cloudNow(100, clear, fresh), closeTo(10, 1e-9));
  });

  test('grannländerna: rutorna väljer vilka listor som hämtas', () {
    expect(cloudCountriesAt(59.37, 16.51), [
      'no',
    ]); // Eskilstuna: bara Norges stora ruta
    expect(cloudCountriesAt(55.6, 13.0), ['dk']); // Malmö
    expect(cloudCountriesAt(65.85, 24.15), ['fi', 'no']); // Haparanda
    expect(cloudCountriesAt(57.7, 11.97), ['dk']); // Göteborg
    expect(cloudCountriesAt(48.85, 2.35), isEmpty); // Paris
  });

  test('Workerns moln: trasiga rader hoppas över, tiden blir UTC', () {
    final s = parseWorkerClouds(
      '{"stations":[{"id":"dk-06180","lat":55.6,"lon":12.6,'
      '"time":"2026-11-08T12:10:00Z","cloud":100},'
      '{"id":"x","lat":55,"lon":12,"time":"inte en tid","cloud":5},'
      '{"id":"y","lat":55,"lon":12,"time":"2026-11-08T12:00:00Z"}]}',
    );
    expect(s.length, 1);
    expect(s.single.id, 'dk-06180');
    expect(s.single.value, 100);
    expect(s.single.time, DateTime.utc(2026, 11, 8, 12, 10));
  });

  test('SMHI hämtas igen när nästa timmes mätning bör finnas', () {
    Station at(int h) =>
        Station('96190', 59.4, 16.5, DateTime.utc(2026, 11, 14, h), 0);
    final list = [at(14), at(13)]; // senaste 14:00 UTC
    final due = DateTime.utc(2026, 11, 14, 15).add(smhiDelay);
    final early = due.subtract(const Duration(minutes: 1));
    // Före: sparad (upp till en timme).
    expect(
      smhiFresh(list, early.subtract(const Duration(minutes: 30)), early),
      true,
    );
    expect(
      smhiFresh(list, early.subtract(const Duration(minutes: 61)), early),
      false,
    );
    // Efter: hämtas om, högst var 5:e minut tills 15:00 kommer.
    final late = due.add(const Duration(minutes: 1));
    expect(
      smhiFresh(list, late.subtract(const Duration(minutes: 3)), late),
      true,
    );
    expect(
      smhiFresh(list, late.subtract(const Duration(minutes: 6)), late),
      false,
    );
    // Hämtad 14:50 UTC, innan 15:00-mätningen fanns: hämtas om när den bör finnas.
    expect(smhiFresh(list, DateTime.utc(2026, 11, 14, 14, 50), late), false);
    // Tom lista: igen efter 5 minuter.
    expect(
      smhiFresh(const [], late.subtract(const Duration(minutes: 6)), late),
      false,
    );
  });

  test('nederbörd: närmaste station inom 15 km med en färsk timme', () {
    final now = DateTime.utc(2026, 11, 18, 18, 40);
    Station st(String id, double lat, int hour, double mm) =>
        Station(id, lat, 16.45, DateTime.utc(2026, 11, 18, hour), mm);
    final all = [
      st('nara-gammal', 59.37, 16, 0.5), // 2 h 40 min: för gammal
      st('nara', 59.39, 18, 0.2),
      st('langt', 59.60, 18, 0.0), // ~25 km
    ];
    expect(nearestPrecip(all, 59.37, 16.45, now)?.id, 'nara');
    expect(wetBefore(nearestPrecip(all, 59.37, 16.45, now)), isTrue);
    expect(nearestPrecip(all, 59.60, 16.45, now)?.id, 'langt');
    expect(wetBefore(nearestPrecip(all, 59.60, 16.45, now)), isFalse);
    expect(nearestPrecip(all, 60.5, 16.45, now), isNull);
    expect(wetBefore(null), isFalse);
  });

  test('väderkod: bara 140–199 betyder att det faller något nu', () {
    Station k(double code) =>
        Station('k', 59.38, 16.45, DateTime.utc(2026, 11, 25, 13), code);
    expect(fallingNow(k(161)), isTrue); // lätt regn (sensorn vid +0,6°)
    expect(fallingNow(k(171)), isTrue); // lätt snö
    expect(fallingNow(k(185)), isTrue); // snöby
    expect(fallingNow(k(151)), isTrue); // duggregn
    expect(fallingNow(k(100)), isFalse); // inget väder
    expect(fallingNow(k(110)), isFalse); // dis
    expect(fallingNow(k(124)), isFalse); // snö senaste timmen, inte nu
    expect(fallingNow(k(133)), isFalse); // dimma
    expect(fallingNow(null), isFalse);
  });

  test('molnen: satellitens kalla toppar hindrar stationens luckor', () {
    // 2026-11-23 13 UTC: Eskilstuna A 75 %, modellerna 100 %, satelliten
    // −43 °C, gråmulet hemma.
    final obs = DateTime.utc(2026, 11, 23, 13);
    final now = obs.add(const Duration(minutes: 40));
    final gaps = Station('96190', 0, 0, obs, 75);
    final cold = SatTop(obs, -43);
    expect(cloudNow(100, gaps, now), closeTo(77.5, 1e-9));
    expect(cloudNow(100, gaps, now, sat: cold), 100);
    // Varma toppar (låga moln, tunn slöja, klart): stationen som förut.
    expect(cloudNow(100, gaps, now, sat: SatTop(obs, -9)), closeTo(77.5, 1e-9));
    // Gammal bild räknas inte.
    final late = obs.add(const Duration(hours: 3));
    expect(thickHigh(cold, late), isFalse);
    // Satelliten gör aldrig molnen mindre än stationen säger.
    final full = Station('96190', 0, 0, obs, 100);
    expect(cloudNow(60, full, now, sat: cold), closeTo(0.1 * 60 + 90, 1e-9));
  });

  test('satelliten: Workerns svar, kallaste punkten', () {
    final s = parseSatellite(
      '{"time":"2026-11-25T14:00:00Z","temp":-41.2,"tempNorth":-43.9}',
    )!;
    expect(s.time, DateTime.utc(2026, 11, 25, 14));
    expect(s.temp, -43.9);
    expect(
      parseSatellite(
        '{"time":"2026-11-25T14:00:00Z","temp":4.1,"tempNorth":null}',
      )?.temp,
      4.1,
    );
    expect(parseSatellite('{"time":"2026-11-25T14:00:00Z"}'), isNull);
    expect(parseSatellite('inte json'), isNull);
    // Workerns svar utanför satellitens bild.
    expect(
      parseSatellite('{"time":null,"temp":null,"tempNorth":null}'),
      isNull,
    );
  });

  test('satelliten: frågas bara där den ser marken', () {
    expect(satelliteCovers(59.37, 16.51), isTrue); // Eskilstuna
    expect(satelliteCovers(71.17, 25.78), isTrue); // Nordkap
    expect(satelliteCovers(78.22, 15.65), isTrue); // Longyearbyen
    expect(satelliteCovers(40.42, -3.7), isTrue); // Madrid
    expect(satelliteCovers(37.42, -122.08), isFalse); // Kalifornien
    expect(satelliteCovers(41.88, -87.63), isFalse); // Chicago
    expect(satelliteCovers(-6.21, 106.85), isFalse); // Jakarta
  });
}
