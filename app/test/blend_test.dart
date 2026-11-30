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

  // Open-Meteos regn, snöfall och byar gäller timmen FÖRE tiden; appens
  // timmar märks med sin start. Regn märkt 15:00 är alltså regn 14–15.
  test('regnet hamnar i timmen det faller, dimman i timmens start', () {
    final start = DateTime.utc(2026, 11, 30, 12);
    final f = ModelForecast.fromJson(
      twoModels(start, {
        'temperature_2m': [5, 6, 7, 8],
        'precipitation': [0, 0, 1.2, 0],
        'wind_gusts_10m': [3, 4, 15, 5],
        'weather_code': [45, 0, 95, 0],
      }),
    );
    final hs = blendHours(f);
    expect([for (final h in hs) h.precipitation], [0, 1.2, 0, 0]);
    expect([for (final h in hs) h.gusts], [4, 15, 5, 5]);
    // Åskan följer regnet (timmen före), dimman är ett ögonblick.
    expect([for (final h in hs) h.thunderShare], [0, 1, 0, 0]);
    expect([for (final h in hs) h.fogShare], [1, 0, 0, 0]);
    // Temperaturen flyttas inte.
    expect([for (final h in hs) h.temperature], [5, 6, 7, 8]);
  });

  // Andelen modeller är ingen sannolikhet: hälften av dem ger regn ungefär
  // var femte gång (mätt mot SMHI 2024–2026).
  test('regnrisken är kalibrerad, inte andelen modeller', () {
    expect(hourChance(0), lessThan(0.01));
    expect(hourChance(0.5), closeTo(0.21, 0.01));
    expect(hourChance(1), closeTo(0.77, 0.01));
    expect(dayChance(0.5), closeTo(0.32, 0.01));
    expect(dayChance(1), closeTo(0.86, 0.01));
    // Hälften av 8, 12 eller 13 modeller räknas som blött, en modell
    // färre inte (summaryns och widgetarnas gräns).
    for (final n in [8, 12, 13]) {
      final half = (n / 2).ceil();
      expect(hourChance(half / n), greaterThanOrEqualTo(likelyRain));
      expect(hourChance((half - 1) / n), lessThan(likelyRain));
    }
    for (var i = 1; i <= 100; i++) {
      expect(
        hourChance(i / 100),
        greaterThanOrEqualTo(hourChance((i - 1) / 100)),
      );
      expect(
        dayChance(i / 100),
        greaterThanOrEqualTo(dayChance((i - 1) / 100)),
      );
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

  // Skärmen och skärmläsaren säger samma siffra (förut 90 % mot "86
  // procent", AI-testrundan 2026-11-29).
  test('regnrisken avrundas till tiotal', () {
    expect(rainPercent(0.44), 40);
    expect(rainPercent(0.86), 90);
    expect(rainPercent(0.35), 40);
    expect(rainPercent(0.02), 0);
  });
}

/// Går igenom två listor parvis.
/// Två modeller, fyra timmar från [start] (unixtid), med samma värden.
Map<String, dynamic> twoModels(DateTime start, Map<String, List<num?>> values) {
  final hourly = <String, dynamic>{
    'time': [
      for (var i = 0; i < 4; i++)
        start.add(Duration(hours: i)).millisecondsSinceEpoch ~/ 1000,
    ],
  };
  for (final m in ['ecmwf_ifs025', 'icon_eu']) {
    for (final v in [...variables, ...optionalVariables]) {
      hourly['${v}_$m'] = values[v] ?? [0, 0, 0, 0];
    }
  }
  return {'hourly': hourly};
}

Iterable<(A, B)> zip2<A, B>(List<A> a, List<B> b) sync* {
  for (var i = 0; i < a.length && i < b.length; i++) {
    yield (a[i], b[i]);
  }
}
