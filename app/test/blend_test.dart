import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/blend.dart';
import 'package:vader/data/open_meteo.dart';

/// Facit från scripts/app_reference.py (samma regler som backtestet, räknat
/// i Python) på ett riktigt Open-Meteo-svar. Dygnen gäller svensk tid, så
/// testet körs med TZ=Europe/Stockholm.
void main() {
  final forecast = ModelForecast.fromJson(
    jsonDecode(File('test/fixtures/eskilstuna.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final expected = jsonDecode(
    File('test/fixtures/expected.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final hours = blendHours(forecast);
  final days = blendDays(forecast, hours);

  test('timmar som Python-facit', () {
    for (final e in (expected['hours'] as List).cast<Map<String, dynamic>>()) {
      final t = forecast.times[e['index'] as int].toLocal();
      final h = hours.firstWhere((h) => h.time == t);
      expect(h.models, e['models']);
      for (final (name, value) in [
        ('temperature', h.temperature),
        ('tempLow', h.tempLow),
        ('tempHigh', h.tempHigh),
        ('precipitation', h.precipitation),
        ('rainChance', h.rainChance),
        ('wind', h.wind),
      ]) {
        expect(
          value,
          closeTo((e[name] as num).toDouble(), 1e-9),
          reason: '$name timme ${e['index']}',
        );
      }
    }
  });

  test('dygn som Python-facit', () {
    final want = (expected['days'] as List).cast<Map<String, dynamic>>();
    expect(days.length, want.length);
    for (final (d, e) in zip2(days, want)) {
      expect(d.date.toIso8601String().substring(0, 10), e['date']);
      expect(d.models, e['models']);
      for (final (name, value) in [
        ('high', d.high),
        ('highLow', d.highLow),
        ('highHigh', d.highHigh),
        ('low', d.low),
        ('precipitation', d.precipitation),
        ('rainChance', d.rainChance),
      ]) {
        expect(
          value,
          closeTo((e[name] as num).toDouble(), 1e-9),
          reason: '$name ${e['date']}',
        );
      }
    }
  });

  test('idag: bara den vakna tiden som är kvar räknas', () {
    final d = days.firstWhere((d) => d.precipitation > 0);
    DateTime at(int hour) => d.date.add(Duration(hours: hour));
    // Före 06 och kl. 06: hela vakna delen, som dygnet.
    expect(d.rest(at(3)).precipitation, d.precipitation);
    expect(d.rest(at(6)).rainChance, d.rainChance);
    // Efter 20 finns inget kvar att regna på.
    expect(d.rest(at(20)).precipitation, 0);
    expect(d.rest(at(20)).rainChance, 0);
    // Under dagen aldrig mer än hela dygnet.
    for (var h = 7; h < 20; h++) {
      expect(d.rest(at(h)).rainChance, lessThanOrEqualTo(d.rainChance));
    }
  });

  // Svaret börjar med gårdagen (past_days 1): från hämtdagen ska tio dygn
  // finnas. (Räknat från fixturen, inte dagens datum.)
  test('dagens dygn och tio dygn finns med', () {
    final first = hours.first.time;
    final fetchDay = DateTime(first.year, first.month, first.day + 1);
    expect(
      days.where((d) => !d.date.isBefore(fetchDay)).length,
      greaterThanOrEqualTo(10),
    );
  });

  test('färre modeller längre fram, men alltid minst två', () {
    expect(hours.first.models, greaterThanOrEqualTo(10));
    expect(hours.last.models, lessThan(hours.first.models));
    expect(hours.every((h) => h.models >= 2), isTrue);
  });

  test('vindriktning som vektormedel', () {
    expect(
      meanDirection([350, 10])!,
      anyOf(closeTo(0, 1e-9), closeTo(360, 1e-9)),
    );
    expect(meanDirection([80, 100])!, closeTo(90, 1e-9));
    expect(meanDirection([]), isNull);
  });

  test('percentil och median', () {
    expect(median([3, 1, 2]), 2);
    expect(median([1, 2, 3, 4]), 2.5);
    expect(percentile([0, 10], 0.1), closeTo(1, 1e-9));
  });
}

/// Går igenom två listor parvis.
Iterable<(A, B)> zip2<A, B>(List<A> a, List<B> b) sync* {
  for (var i = 0; i < a.length && i < b.length; i++) {
    yield (a[i], b[i]);
  }
}
