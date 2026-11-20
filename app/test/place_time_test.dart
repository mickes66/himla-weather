import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/place_time.dart';
import 'package:vader/data/repository.dart';
import 'package:vader/data/sun.dart';

// Körs med telefonens tid = svensk (TZ=Europe/Stockholm), som telefonen.
void main() {
  tearDown(() => PlaceTime.use(null));

  test('London ligger en timme efter Sverige', () {
    PlaceTime.use('Europe/London');
    final t = PlaceTime.of(DateTime.utc(2026, 10, 28, 14, 48));
    expect((t.hour, t.minute), (14, 48));
    expect(PlaceTime.instant(t), DateTime.utc(2026, 10, 28, 14, 48));
  });

  test('New York byter till vintertid en vecka efter Europa', () {
    PlaceTime.use('America/New_York');
    // 28 oktober: sommartid kvar där (UTC−4), fem timmar efter Sverige.
    expect(PlaceTime.of(DateTime.utc(2026, 10, 28, 14)).hour, 10);
    // 2 november: vintertid (UTC−5), sex timmar efter.
    expect(PlaceTime.of(DateTime.utc(2026, 11, 2, 14)).hour, 9);
    // På våren tvärtom: sommartid 14 mars 2027 där, 28 mars här.
    expect(PlaceTime.of(DateTime.utc(2027, 3, 10, 14)).hour, 9);
    expect(PlaceTime.of(DateTime.utc(2027, 3, 20, 14)).hour, 10);
  });

  test('Aten: en timme före Sverige året om', () {
    PlaceTime.use('Europe/Athens');
    expect(PlaceTime.of(DateTime.utc(2026, 7, 1, 12)).hour, 15);
    expect(PlaceTime.of(DateTime.utc(2026, 12, 1, 12)).hour, 14);
  });

  test('svensk plats: precis som telefonens tid', () {
    PlaceTime.use('Europe/Stockholm');
    // Timmen som finns två gånger när vintertiden börjar (25 oktober).
    for (final t in [
      DateTime.utc(2026, 10, 25, 0, 30),
      DateTime.utc(2026, 10, 25, 1, 30),
      DateTime.utc(2026, 6, 1, 12),
    ]) {
      expect(PlaceTime.of(t), t.toLocal());
      expect(PlaceTime.instant(PlaceTime.of(t)), t.toLocal());
    }
  });

  test('ingen zon eller GMT (gammal cache): telefonens tid', () {
    for (final name in [null, 'GMT', 'Mars/Olympus']) {
      PlaceTime.use(name);
      final t = DateTime.utc(2026, 10, 28, 14, 48);
      expect(PlaceTime.of(t), t.toLocal());
      expect(PlaceTime.zoneName, isNull);
    }
  });

  test('solnedgången i London i London-tid', () {
    PlaceTime.use('Europe/London');
    final s = sunTimes(DateTime(2026, 10, 28), 51.51, -0.13);
    // timeanddate: 16:39 GMT.
    expect(s.set!.hour, 16);
    expect(s.set!.minute, closeTo(39, 3));
    expect(s.set!.day, 28);
  });

  test('prognosen byter klocka efter svarets tidszon', () {
    final raw = jsonDecode(
      File('test/fixtures/eskilstuna.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final hourly = raw['hourly'] as Map<String, dynamic>;
    final times = [
      for (final t in hourly['time'] as List)
        DateTime.parse('${t}Z').millisecondsSinceEpoch ~/ 1000,
    ];
    final london = jsonEncode({
      ...raw,
      'timezone': 'America/New_York',
      'hourly': {...hourly, 'time': times},
    });
    final f = Forecast.parse(london, DateTime.now(), 40.7, -74.0);
    expect(f.zone, 'America/New_York');
    expect(PlaceTime.zoneName, 'America/New_York');
    final first = DateTime.parse('${(hourly['time'] as List).first}Z');
    expect(f.hours.first.time, PlaceTime.of(first));
    // Gammal cache med GMT-text: telefonens tid igen.
    final old = Forecast.parse(
      File('test/fixtures/eskilstuna.json').readAsStringSync(),
      DateTime.now(),
      59.37,
      16.51,
    );
    expect(old.zone, 'GMT');
    expect(PlaceTime.zoneName, isNull);
    expect(old.hours.first.time, first.toLocal());
  });
}
