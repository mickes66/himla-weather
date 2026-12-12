import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/blend.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/nowcast.dart';

/// En låtsad nowcast som börjar [now] med takterna [rates] (mm/h).
Nowcast fake(DateTime now, List<double> rates, {double temp = 8}) => Nowcast(
  now,
  [for (final (i, r) in rates.indexed) (now.add(Duration(minutes: 5 * i)), r)],
  temperature: temp,
);

void main() {
  final now = DateTime(2026, 10, 25, 14);
  List<double> rain(int dryBefore, int wet, double rate, [int total = 24]) => [
    for (var i = 0; i < total; i++)
      i >= dryBefore && i < dryBefore + wet ? rate : 0,
  ];

  test('uppehåll hela fönstret ger ingen text', () {
    expect(fake(now, rain(0, 0, 0)).text(now), isNull);
    expect(fake(now, rain(0, 0, 0)).rainAhead(now), isFalse);
  });

  test('regn som börjar och håller i sig', () {
    expect(
      fake(now, rain(3, 99, 0.6)).text(now),
      'Lätt regn om 15 min, verkar ihållande',
    );
    expect(
      fake(now, rain(6, 99, 2)).text(now),
      'Regn om 30 min, verkar ihållande',
    );
  });

  test('kortare skur och längre regn', () {
    expect(
      fake(now, rain(3, 4, 3)).text(now),
      'Kortare skur om 15 min, varar ca 20 min',
    );
    expect(
      fake(now, rain(3, 9, 5)).text(now),
      'Kraftigt regn om 15 min, varar ca 45 min',
    );
    expect(
      fake(now, rain(1, 4, 3)).text(now),
      startsWith('Kortare skur strax'),
    );
  });

  test('regnar nu', () {
    expect(
      fake(now, rain(0, 99, 0.4)).text(now),
      'Lätt regn nu, ser ut att hålla i sig',
    );
    expect(fake(now, rain(0, 5, 2)).text(now), 'Regn nu, uppehåll om 25 min');
    expect(fake(now, rain(0, 1, 2)).text(now), 'Regnet slutar strax');
  });

  test('längre fram blir det klockslag', () {
    expect(
      fake(now, rain(3, 15, 2)).text(now),
      'Regn om 15 min, varar till runt 15:30',
    );
    expect(
      fake(now, rain(14, 99, 2)).text(now),
      'Regn runt 15:10, verkar ihållande',
    );
    expect(fake(now, rain(0, 16, 2)).text(now), 'Regn nu, uppehåll runt 15:20');
  });

  test('snö och snöblandat efter temperaturen', () {
    expect(
      fake(now, rain(3, 99, 0.5), temp: -2).text(now),
      'Lätt snöfall om 15 min, verkar ihållande',
    );
    expect(
      fake(now, rain(3, 4, 1.5), temp: -1).text(now),
      'Kortare snöby om 15 min, varar ca 20 min',
    );
    expect(
      fake(now, rain(0, 5, 2), temp: 1.5).text(now),
      'Snöblandat regn nu, uppehåll om 25 min',
    );
    expect(
      fake(now, rain(0, 1, 2), temp: 0).text(now),
      'Snöfallet slutar strax',
    );
  });

  test('kort glapp hör till samma regn, uppehåll är minst 15 min', () {
    // Regn 4 steg, torrt 2 (10 min), regn 4 till: ett regn på 50 min.
    final rates = [
      ...rain(0, 4, 2, 4),
      0.0,
      0.0,
      ...rain(0, 4, 2, 4),
      ...rain(0, 0, 0, 14),
    ];
    expect(fake(now, rates).text(now), 'Regn nu, uppehåll om 50 min');
    // Torrt 15 min räcker för att det ska vara uppehåll.
    final split = [
      ...rain(0, 4, 2, 4),
      0.0,
      0.0,
      0.0,
      ...rain(0, 4, 2, 4),
      ...rain(0, 0, 0, 13),
    ];
    // Och då säger rutan också när regnet kommer tillbaka.
    expect(
      fake(now, split).text(now),
      'Regn nu, uppehåll om 20 min, men nytt regn om 35 min',
    );
    // Torrt i fönstrets sista steg räknas som uppehåll (radarn ser inte
    // längre).
    expect(
      fake(now, [...rain(3, 20, 2, 23), 0.0]).text(now),
      'Regn om 15 min, varar till runt 15:55',
    );
  });

  test('mer efter uppehållet: rutan säger när (Eskilstuna 2026-12-12)', () {
    // Lätt snö 20 min, torrt till 15:20, sedan snö fönstret ut.
    final snow = [...rain(0, 4, 0.3, 16), ...rain(0, 8, 0.6, 8)];
    expect(
      fake(now, snow, temp: -3).text(now),
      'Lätt snöfall nu, uppehåll om 20 min, men nytt snöfall runt 15:20',
    );
    // Slutar strax, mer om en halvtimme.
    expect(
      fake(now, [...rain(0, 1, 2, 7), ...rain(0, 17, 2, 17)]).text(now),
      'Regnet slutar strax, men nytt regn om 35 min',
    );
    // En skur, sedan mer regn.
    expect(
      fake(now, [...rain(3, 4, 3, 10), ...rain(0, 14, 2, 14)]).text(now),
      'Kortare skur om 15 min, varar ca 20 min, men nytt regn om 50 min',
    );
    // Inget mer efter uppehållet: som förut.
    expect(fake(now, rain(0, 5, 2)).text(now), 'Regn nu, uppehåll om 25 min');
    Language.force('en');
    addTearDown(() => Language.force('sv'));
    expect(
      fake(now, snow, temp: -3).text(now),
      'Light snow now, stops in 20 min, but more snow around 15:20',
    );
  });

  test('läser MET Norways svar', () {
    final n = Nowcast.parse(
      File('test/fixtures/nowcast.json').readAsStringSync(),
    );
    expect(n.coverage, isTrue);
    expect(n.steps.length, 23);
    expect(n.steps.first.$2, 3.7);
    expect(n.temperature, 9.4);
    expect(n.text(n.steps.first.$1), 'Regn nu, uppehåll runt 15:25');
  });

  group('Open-Meteos 15-minutersprognos utanför Norden', () {
    // 10:45–13:15 i UTC; regn 1,5 mm under kvarten fram till 11:30.
    final start = DateTime.utc(2026, 10, 28, 10, 45);
    final raw = jsonEncode({
      'minutely_15': {
        'time': [
          for (var i = 0; i < 11; i++)
            start.add(Duration(minutes: 15 * i)).millisecondsSinceEpoch ~/ 1000,
        ],
        'precipitation': [0, 0, 0, 1.5, 0, 0, 0, 0, 0, 0, 0],
        'temperature_2m': [9.0, 8.5, 8, 8, 8, 8, 8, 8, 8, 8, 8],
      },
    });
    final n = Nowcast.parseMinutely(raw, DateTime.utc(2026, 10, 28, 10, 50));

    test('kvartarna blir 5-minuterssteg i mm/h, före sin tid', () {
      expect(n.radar, isFalse);
      expect(n.steps.length, 33);
      // Kvarten 11:15–11:30 (värdet vid 11:30): 1,5 mm = 6 mm/h.
      final wet = [
        for (final s in n.steps)
          if (s.$2 > 0) s,
      ];
      expect(wet.length, 3);
      expect(wet.first.$1, DateTime.utc(2026, 10, 28, 11, 15).toLocal());
      expect(wet.first.$2, 6.0);
      expect(n.temperature, 8.5);
    });

    test('samma texter som radarn', () {
      final now = DateTime.utc(2026, 10, 28, 10, 50).toLocal();
      expect(n.rainAhead(now), isTrue);
      expect(n.text(now), 'Kortare skur om 25 min, varar ca 15 min');
    });

    test('MET bara i Norden', () {
      expect(metRadarCovers(59.37, 16.51), isTrue); // Eskilstuna
      expect(metRadarCovers(69.65, 18.96), isTrue); // Tromsø
      expect(metRadarCovers(40.71, -74.01), isFalse); // New York
      expect(metRadarCovers(51.51, -0.13), isFalse); // London
    });

    test('modeller med riktiga kvartar, som notiserna', () {
      const arome = 'meteofrance_arome_france_hd';
      expect(minutelyModels(41.39, 2.17), [arome]); // Barcelona
      expect(minutelyModels(48.86, 2.35), [arome, 'icon_d2']); // Paris
      expect(minutelyModels(52.52, 17.0), ['icon_d2']); // Polen
      expect(minutelyModels(37.98, 23.73), isEmpty); // Aten
      expect(minutelyModels(40.71, -74.01), isEmpty); // New York
    });
  });

  group('engelska', () {
    setUp(() => Language.force('en'));
    tearDown(() => Language.force('sv'));

    // Samma lägen som RainCheckTest.kt (engelska), så att appen och
    // notisen säger samma sak.
    test('samma meningar som notisen', () {
      expect(
        fake(now, rain(3, 99, 0.6)).text(now),
        'Light rain in 15 min, looks set to last',
      );
      expect(
        fake(now, rain(3, 4, 3)).text(now),
        'Short shower in 15 min, lasts about 20 min',
      );
      expect(
        fake(now, rain(3, 9, 5)).text(now),
        'Heavy rain in 15 min, lasts about 45 min',
      );
      expect(
        fake(now, rain(0, 99, 0.4)).text(now),
        'Light rain now, looks set to continue',
      );
      expect(fake(now, rain(0, 5, 2)).text(now), 'Rain now, stops in 25 min');
      expect(fake(now, rain(0, 1, 2)).text(now), 'The rain stops shortly');
      expect(
        fake(now, rain(3, 15, 2)).text(now),
        'Rain in 15 min, lasts until around 15:30',
      );
      expect(
        fake(now, rain(14, 99, 2)).text(now),
        'Rain around 15:10, looks set to last',
      );
      expect(
        fake(now, rain(0, 16, 2)).text(now),
        'Rain now, stops around 15:20',
      );
      expect(
        fake(now, rain(3, 99, 0.5), temp: -2).text(now),
        'Light snow in 15 min, looks set to last',
      );
      expect(
        fake(now, rain(3, 4, 1.5), temp: -1).text(now),
        'Short snow shower in 15 min, lasts about 20 min',
      );
      expect(
        fake(now, rain(0, 5, 2), temp: 1.5).text(now),
        'Sleet now, stops in 25 min',
      );
      expect(
        fake(now, rain(0, 1, 2), temp: 0).text(now),
        'The snow stops shortly',
      );
    });
  });

  test('engelska med 12-timmarsklocka, som notisen', () {
    Language.force('en', clock: ClockFormat.h12);
    addTearDown(() => Language.force('sv'));
    expect(
      fake(now, rain(3, 15, 2)).text(now),
      'Rain in 15 min, lasts until around 3:30\u00A0PM',
    );
  });

  test('torr radar: 0 %, men högst 20 % när stationen nyss mätt nederbörd', () {
    Hour h(int hour, double chance) => Hour(
      time: DateTime(2026, 10, 25, hour),
      models: 13,
      temperature: -1,
      tempLow: -2,
      tempHigh: 0,
      precipitation: 0.3,
      rainChance: chance,
      wind: 4,
      gusts: 7,
      windFrom: 20,
      cloud: 100,
      snowShare: 1,
    );
    final hours = [h(14, 0.85), h(15, 0.1), h(16, 0.8)];
    final dry = fake(now, List.filled(24, 0.0));
    expect(dry.over(hours, now).map((h) => h.rainChance), [0, 0, 0.8]);
    final wet = dry.withWetBefore(true);
    expect(wet.over(hours, now).map((h) => h.rainChance), [0.2, 0.1, 0.8]);
    expect(wet.over(hours, now).first.precipitation, 0);
    // Regn på radarn gäller som förut.
    final rainy = fake(now, rain(0, 12, 1)).withWetBefore(true);
    expect(rainy.over(hours, now).first.rainChance, 0.9);
  });

  test(
    'torr radar men väderkoden säger nederbörd nu: 30 % nu och nästa timme',
    () {
      Hour h(int hour, double chance) => Hour(
        time: DateTime(2026, 10, 25, hour),
        models: 13,
        temperature: 0.6,
        tempLow: 0,
        tempHigh: 1,
        precipitation: 0,
        rainChance: chance,
        wind: 3,
        gusts: 5,
        windFrom: 20,
        cloud: 100,
        snowShare: 1,
      );
      // Modellerna 0 % (som 2026-11-25): ändå 30 % timmen som pågår och nästa.
      final hours = [h(14, 0), h(15, 0), h(16, 0)];
      final dry = fake(now, List.filled(24, 0.0));
      final falling = dry.withFallingNear(true);
      expect(falling.over(hours, now).map((h) => h.rainChance), [0.3, 0.3, 0]);
      expect(falling.over(hours, now).first.precipitation, 0);
      // Högre modellrisk sänks inte under regeln för nyss blött.
      final both = falling.withWetBefore(true);
      expect(both.over([h(14, 0.85)], now).first.rainChance, 0.3);
      // Koden tar inte bort radarns regn.
      final rainy = fake(now, rain(0, 12, 1)).withFallingNear(true);
      expect(rainy.over(hours, now).first.rainChance, 0.9);
      expect(dry.withFallingNear(false), same(dry));
    },
  );
}
