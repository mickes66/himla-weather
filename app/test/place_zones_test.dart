import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/opera.dart';
import 'package:vader/data/nowcast.dart';
import 'package:vader/data/place_time.dart';
import 'package:vader/data/place_zones.dart';
import 'package:vader/data/repository.dart';

/// Appens klocka byts direkt vid platsbyte när zonen är känd, så att det
/// som hämtas samtidigt som prognosen räknas om med rätt tid (München med
/// New York-tid, 2026-11-30).
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PlaceTime.use(null);
  });
  tearDown(() => PlaceTime.use(null));

  test('zonen sparas per ~10 km och ställer klockan', () async {
    await PlaceZones.load();
    expect(PlaceZones.useFor(48.14, 11.58), isFalse);
    PlaceZones.remember(48.14, 11.58, 'Europe/Berlin');
    PlaceZones.remember(40.71, -74.01, 'America/New_York');
    expect(PlaceZones.of(48.13, 11.6), 'Europe/Berlin'); // samma ruta
    expect(PlaceZones.of(48.3, 11.58), isNull);
    expect(PlaceZones.useFor(40.7, -74.0), isTrue);
    expect(PlaceTime.zoneName, 'America/New_York');
    // Sparas: läses tillbaka efter omstart.
    await Future<void>.delayed(Duration.zero);
    final saved = (await SharedPreferences.getInstance()).getString(
      'platszoner',
    );
    expect(jsonDecode(saved!), containsPair('481,116', 'Europe/Berlin'));
    await PlaceZones.load();
    expect(PlaceZones.of(48.14, 11.58), 'Europe/Berlin');
  });

  test('prognosen säger platsens zon', () async {
    await PlaceZones.load();
    final raw = jsonDecode(
      File('test/fixtures/eskilstuna.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    raw['timezone'] = 'Europe/Stockholm';
    Forecast.parse(jsonEncode(raw), DateTime(2026, 11, 30), 59.37, 16.51);
    expect(PlaceZones.of(59.37, 16.51), 'Europe/Stockholm');
  });

  test('OPERA-bildens tid räknas om när den används, inte när den hämtas', () {
    // Svaret sparas i minnet med tiden i UTC; klockan står nu på München.
    PlaceTime.use('Europe/Berlin');
    final now = PlaceTime.of(DateTime.utc(2026, 11, 30, 13, 10));
    final start = DateTime(2026, 11, 30, 13, 55);
    final forecast = Nowcast(
      start,
      [for (var i = 0; i < 12; i++) (start.add(Duration(minutes: 5 * i)), 2.0)],
      radar: false,
      temperature: 6,
    );
    final seen = OperaNow(DateTime.utc(2026, 11, 30, 12, 45), 0, echo: false);
    final n = withOpera(forecast, seen, now)!;
    expect(n.observed, DateTime(2026, 11, 30, 13, 45)); // Münchens klocka
    expect(n.radarNow(now), isTrue);
    expect(n.rateNow(now), 0);
  });
}
