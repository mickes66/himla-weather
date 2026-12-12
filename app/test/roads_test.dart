import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/roads.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/road_now.dart';

/// Ett svar som Trafikverkets, med [roads] och [stations].
String response(List<Map> roads, List<Map> stations) => jsonEncode({
  'RESPONSE': {
    'RESULT': [
      {'RoadCondition': roads},
      {'WeatherMeasurepoint': stations},
    ],
  },
});

Map road(
  String number,
  String location,
  int code,
  String text, {
  String? warning,
}) => {
  'RoadNumber': number,
  'LocationText': '$number $location',
  'ConditionCode': code,
  'ConditionText': text,
  'Warning': ?warning,
};

Map station(
  String name,
  double lon,
  double lat,
  double air,
  double surface,
  double dew, {
  String precipitation = 'no',
}) => {
  'Name': name,
  'Geometry': {'WGS84': 'POINT ($lon $lat)'},
  'Observation': {
    'Air': {
      'Temperature': {'Value': air},
      'Dewpoint': {'Value': dew},
    },
    'Surface': {
      'Temperature': {'Value': surface},
    },
    'Weather': {'Precipitation': precipitation},
  },
};

void main() {
  test('riktigt svar en oktoberkväll: normalt, inget att varna för', () {
    final r = RoadReport.parse(
      File('test/fixtures/trafikverket.json').readAsStringSync(),
      59.37,
      16.51,
    );
    expect(r.stretches, isEmpty);
    expect(r.stations.length, greaterThan(3));
    expect(r.warns, isFalse);
    expect(r.measured, startsWith('Vägbanan '));
  });

  test('besvärligt väglag: rubrik, värst först, vägnamn utan mellanslag', () {
    final r = RoadReport.parse(
      response(
        [
          road(
            'E 20',
            'Eskilstuna - Kungsör',
            2,
            'Besvärligt (risk för)',
            warning: 'Halka',
          ),
          road('Väg 56', 'Kvicksund - Eskilstuna', 3, 'Mycket besvärligt'),
          road('Väg 53', 'Eskilstuna - Malmköping', 1, 'Normalt'),
        ],
        [station('Höksta', 16.4, 59.4, 1.2, -0.6, -1.5)],
      ),
      59.37,
      16.51,
    );
    expect(r.warns, isTrue);
    expect(r.severe, isTrue);
    expect(r.headline, 'Mycket besvärligt på vägarna');
    expect(r.stretches.map((s) => s.road), [
      'Väg56'.replaceAll('Väg56', 'Väg 56'),
      'E20',
    ]);
    expect(r.stretches.last.place, 'Eskilstuna – Kungsör');
    expect(r.stretches.last.warning, 'Halka');
    expect(r.measured, 'Vägbanan −1°, luften +1° (Höksta)');
  });

  test('halkrisk från stationen: kallt och fuktigt, eller nederbörd', () {
    // Vägbanan −1°, daggpunkt −0,5°: rimfrost.
    final frost = RoadReport.parse(
      response([], [station('Höksta', 16.4, 59.4, 2, -1, -0.5)]),
      59.37,
      16.51,
    );
    expect(frost.warns, isTrue);
    expect(frost.headline, 'Risk för halka: vägbanan −1°');
    // Vägbanan +3°: ingen risk, inte heller med regn.
    final mild = RoadReport.parse(
      response([], [
        station('Höksta', 16.4, 59.4, 4, 3, 2, precipitation: 'rain'),
      ]),
      59.37,
      16.51,
    );
    expect(mild.warns, isFalse);
    // Vägbanan 0° och snö.
    final snow = RoadReport.parse(
      response([], [
        station('Höksta', 16.4, 59.4, 0, 0, -3, precipitation: 'snow'),
      ]),
      59.37,
      16.51,
    );
    expect(snow.warns, isTrue);
  });

  // Trafikverket svarar bara på svenska: kända texter översätts, okända
  // visas som de kom.
  test('engelska: väglagets texter', () {
    Language.force('en');
    addTearDown(() => Language.force('sv'));
    final r = RoadReport.parse(
      jsonEncode({
        'RESPONSE': {
          'RESULT': [
            {
              'RoadCondition': [
                {
                  ...road('E 4', 'Luleå - Piteå', 2, 'Besvärligt (risk för)'),
                  'Warning': ['Risk för halka'],
                  'Cause': ['Fallande temperatur', 'Frost', 'Något nytt'],
                },
              ],
            },
            {'WeatherMeasurepoint': []},
          ],
        },
      }),
      65.58,
      22.15,
    );
    final s = r.stretches.single;
    expect(r.headline, 'Risk of slippery roads');
    expect(s.text, 'Difficult (risk)');
    expect(s.warning, 'Risk of slippery roads');
    expect(s.cause, 'Falling temperature, Frost, Något nytt');
  });
  // Sträckorna från orten skrivs från den, och kommer först bland lika svåra.
  // 2026-11-07: "Besvärligt (risk för) · Risk för halka" på varje rad.
  // Nivån står bara kvar när den säger något orsaken inte gör.
  test('sträckans rad: "risk för" bara utan orsak', () {
    final r = RoadReport.parse(
      response([
        road(
          'E 20',
          'Eskilstuna - Kungsör',
          2,
          'Besvärligt (risk för)',
          warning: 'Risk för halka',
        ),
        road('56', 'Kungsör - Stora Sundby', 2, 'Besvärligt (risk för)'),
        road(
          '53',
          'Malmköping - Eskilstuna',
          3,
          'Mycket besvärligt',
          warning: 'Halka',
        ),
        road('230', 'Eskilstuna - Torshälla', 4, 'Is- och snövägbana'),
      ], []),
      59.37,
      16.51,
    );
    final labels = {for (final s in r.stretches) s.road: s.label};
    expect(labels['E20'], isNull);
    expect(labels['56'], 'Risk för besvärligt väglag');
    expect(labels['53'], 'Mycket besvärligt väglag');
    expect(labels['230'], 'Is- och snövägbana');
  });

  test('sträckorna sedda från orten', () {
    final r = RoadReport.parse(
      response([
        road('E 20', 'Eskilstuna - Kungsör', 2, 'Besvärligt (risk för)'),
        road('56', 'Kungsör - Stora Sundby', 2, 'Besvärligt (risk för)'),
        road('E 20', 'Strängnäs - Eskilstuna', 2, 'Besvärligt (risk för)'),
        road('230', 'Eskilstuna norra - Torshälla', 2, 'Besvärligt (risk för)'),
        road('53', 'Malmköping - Eskilstuna', 3, 'Mycket besvärligt'),
      ], []),
      59.37,
      16.51,
    );
    expect(
      [for (final s in r.stretchesFrom('Eskilstuna')) s.place],
      [
        'Eskilstuna – Malmköping',
        'Eskilstuna – Kungsör',
        'Eskilstuna – Strängnäs',
        'Eskilstuna norra – Torshälla',
        'Kungsör – Stora Sundby',
      ],
    );
    // Från Torshälla vänds bara den egna; okänd ort ändrar ingenting.
    expect(
      r.stretchesFrom('Torshälla').map((s) => s.place),
      contains('Torshälla – Eskilstuna norra'),
    );
    expect(
      [for (final s in r.stretchesFrom('Göteborg')) s.place],
      [for (final s in r.stretches) s.place],
    );
  });

  // 2026-11-03 kl. 14: Väg 56 Västerås–Kvicksund stod kvar som "risk för"
  // sedan 06:26, med vägbanorna +4–8° runt Eskilstuna.
  test('gammal "risk för" döljs när vägbanorna är varma', () {
    Map since(Map r, String t) => {...r, 'StartTime': t};
    String raw(double surface, {String precipitation = 'no'}) => response(
      [
        since(
          road(
            'Väg 56',
            'Västerås Västjädra - Kvicksund',
            2,
            'Besvärligt (risk för)',
            warning: 'Risk för halka',
          ),
          '2026-11-03T06:26:28.717+01:00',
        ),
        road('E 20', 'Eskilstuna - Arboga', 3, 'Mycket besvärligt'),
      ],
      [
        station(
          'Gröndal',
          16.5,
          59.37,
          8,
          surface,
          2,
          precipitation: precipitation,
        ),
        station('Höksta', 16.4, 59.4, 8, 7.6, 2),
      ],
    );
    final warm = RoadReport.parse(raw(3.8), 59.37, 16.51);
    expect(warm.stretches.map((s) => s.road), ['E20']);
    // Utan "Mycket besvärligt" försvinner rutan helt.
    final onlyRisk = RoadReport.parse(
      response(
        [
          road(
            'Väg 56',
            'Västerås Västjädra - Kvicksund',
            2,
            'Besvärligt (risk för)',
          ),
        ],
        [station('Gröndal', 16.5, 59.37, 8, 3.8, 2)],
      ),
      59.37,
      16.51,
    );
    expect(onlyRisk.warns, isFalse);
    // Kall vägbana eller nederbörd: kvar, med tiden.
    final cold = RoadReport.parse(raw(2.4), 59.37, 16.51);
    expect(cold.stretches, hasLength(2));
    expect(
      cold.stretches.last.since,
      DateTime.parse('2026-11-03T06:26:28.717+01:00').toLocal(),
    );
    final wet = RoadReport.parse(raw(5, precipitation: 'rain'), 59.37, 16.51);
    expect(wet.stretches, hasLength(2));
  });

  // Workern med fi=1 i Helsingfors: Fintraffics väglag i Trafikverkets form
  // (worker/src/roads_fi.js), med källorna i SOURCES.
  test('Finland: Fintraffics väglag och källan under', () {
    final r = RoadReport.parse(
      jsonEncode({
        'RESPONSE': {
          'RESULT': [
            {
              'RoadCondition': [
                {
                  'RoadNumber': 'Vt 1',
                  'LocationText': 'Helsinki - Kehä III',
                  'ConditionCode': 3,
                  'ConditionText': 'Mycket besvärligt',
                  'Cause': 'Snö',
                },
                {
                  'RoadNumber': 'Kt 45',
                  'LocationText': 'Helsinki - Kehä I',
                  'ConditionCode': 2,
                  'ConditionText': 'Besvärligt',
                  'Cause': 'Fläckvis is',
                },
              ],
            },
            {
              'WeatherMeasurepoint': [
                station(
                  'Helsinki Lapinlahti',
                  24.898,
                  60.167,
                  -2.3,
                  -1.2,
                  -2.3,
                  precipitation: 'snow',
                ),
              ],
            },
          ],
          'SOURCES': ['Fintraffic'],
        },
      }),
      60.17,
      24.94,
    );
    expect(r.stretches.length, 2);
    expect(r.stretches.first.cause, 'Snö');
    expect(r.stretches.last.cause, 'Fläckvis is');
    expect(r.warns, isTrue);
    expect(r.sources, ['Fintraffic']);
    expect(r.sourceLines, [
      'Källa: Fintraffic / digitraffic.fi, licens CC BY 4.0',
    ]);

    Language.force('fi');
    addTearDown(() => Language.force('sv'));
    final fi = RoadReport.parse(
      response([
        {
          'RoadNumber': 'Kt 45',
          'LocationText': 'Helsinki - Kehä I',
          'ConditionCode': 2,
          'ConditionText': 'Besvärligt',
          'Cause': 'Fläckvis is',
        },
      ], []),
      60.17,
      24.94,
    );
    expect(fi.stretches.single.cause, 'Paikoin jäätä');
  });

  test(
    'vid gränsen båda källorna; utan SOURCES (äldre Worker) Trafikverket',
    () {
      final both = RoadReport.parse(
        jsonEncode({
          'RESPONSE': {
            'RESULT': [],
            'SOURCES': ['Trafikverket', 'Fintraffic'],
          },
        }),
        65.84,
        24.15,
      );
      expect(both.sourceLines, [
        'Källa: Trafikverket',
        'Källa: Fintraffic / digitraffic.fi, licens CC BY 4.0',
      ]);
      final old = RoadReport.parse(response([], []), 59.37, 16.51);
      expect(old.sourceLines, ['Källa: Trafikverket']);
    },
  );

  // Workern med fi=1 i Danmark: Vejdirektoratets stationer, där stationen
  // själv säger hur vägbanan är (Surface.State, worker/src/roads_dk.js).
  test('Danmark: stationen ser is, rubriken säger det, källan länkar', () {
    Map dk(String name, double surface, {String? state}) => {
      ...station(name, 10.82, 56.43, 0.4, surface, -1.0),
      'Observation': {
        'Air': {
          'Temperature': {'Value': 0.4},
          'Dewpoint': {'Value': -1.0},
        },
        'Surface': {
          'Temperature': {'Value': surface},
          'State': ?state,
        },
        'Weather': {'Precipitation': 'no'},
      },
    };
    String answer(List<Map> stations) => jsonEncode({
      'RESPONSE': {
        'RESULT': [
          {'WeatherMeasurepoint': stations},
        ],
        'SOURCES': ['Vejdirektoratet'],
      },
    });
    // Vägbanan +1,3° och torrare än daggpunkten: ingen uträknad risk, men
    // stationen ser is.
    final r = RoadReport.parse(
      answer([dk('Enslev', 1.3, state: 'Is'), dk('Auning', 1.8)]),
      56.43,
      10.82,
    );
    expect(r.warns, isTrue);
    expect(r.headline, 'Is på vägbanan (Enslev)');
    expect(r.sourceLinks.single.url, 'https://www.vd.dk');
    expect(r.sourceLines, ['Källa: Vejdirektoratet (vd.dk), licens CC BY 4.0']);
    // Utan tillstånd och utan risk: ingen ruta.
    final dry = RoadReport.parse(answer([dk('Auning', 1.8)]), 56.43, 10.82);
    expect(dry.warns, isFalse);

    Language.force('da');
    addTearDown(() => Language.force('sv'));
    final da = RoadReport.parse(
      answer([dk('Enslev', -0.5, state: 'Snömodd')]),
      56.43,
      10.82,
    );
    expect(da.headline, 'Sjap på vejen (Enslev)');
  });

  // Workern med fi=1 i Norge: Statens vegvesens stationer, en del säger
  // själva hur vägbanan är (worker/src/roads_no.js).
  test(
    'Norge: stationen ser snö, rubriken säger det, källan är Statens vegvesen',
    () {
      final answer = jsonEncode({
        'RESPONSE': {
          'RESULT': [
            {
              'WeatherMeasurepoint': [
                {
                  ...station(
                    'E6 Saltfjellet',
                    15.32,
                    66.56,
                    -11.4,
                    -10.6,
                    -14.4,
                  ),
                  'Observation': {
                    'Air': {
                      'Temperature': {'Value': -11.4},
                      'Dewpoint': {'Value': -14.4},
                    },
                    'Surface': {
                      'Temperature': {'Value': -10.6},
                      'State': 'Snö',
                    },
                    'Weather': {'Precipitation': 'no'},
                  },
                },
              ],
            },
          ],
          'SOURCES': ['Vegvesen'],
        },
      });
      final r = RoadReport.parse(answer, 66.56, 15.32);
      expect(r.warns, isTrue);
      expect(r.headline, 'Snö på vägbanan (E6 Saltfjellet)');
      expect(r.sourceLines, ['Källa: Statens vegvesen, licens NLOD']);
      expect(r.sourceLinks.single.url, isNull);

      Language.force('nb');
      addTearDown(() => Language.force('sv'));
      expect(RoadReport.parse(answer, 66.56, 15.32).sourceLines, [
        'Kilde: Statens vegvesen, lisens NLOD',
      ]);
    },
  );

  test('mätraden tar närmaste station som mäter vägbanan', () {
    // Rovaniemi 2026-12-12: Revontuli närmast men utan givare i vägen.
    final air = station('Rovaniemi Revontuli', 25.728, 66.505, -8.2, 0, -9);
    (air['Observation'] as Map).remove('Surface');
    final r = RoadReport.parse(
      response([], [
        air,
        station('Rovaniemi Santa Claus', 25.785, 66.538, -8.6, -7.7, -10.1),
      ]),
      66.5,
      25.73,
    );
    expect(r.stations.first.name, 'Rovaniemi Revontuli');
    expect(r.measured, 'Vägbanan −8°, luften −9° (Rovaniemi Santa Claus)');
  });

  // Bara stationer (Danmark, Norge): rutan går inte att öppna, så källan
  // måste stå i själva rutan (2026-12-12).
  testWidgets('källraden står i rutan, också när den inte går att öppna', (
    tester,
  ) async {
    final answer = jsonEncode({
      'RESPONSE': {
        'RESULT': [
          {
            'WeatherMeasurepoint': [
              {
                ...station('E39 Eidsvåg', 5.32, 60.39, -3.5, -3.7, -3.5),
                'Observation': {
                  'Air': {
                    'Temperature': {'Value': -3.5},
                  },
                  'Surface': {
                    'Temperature': {'Value': -3.7},
                    'State': 'Is',
                  },
                  'Weather': {'Precipitation': 'no'},
                },
              },
            ],
          },
        ],
        'SOURCES': ['Vegvesen'],
      },
    });
    final report = RoadReport.parse(answer, 60.39, 5.32);
    const sky = Palette(
      skyTop: Color(0xFF5DB2EE),
      skyBottom: Color(0xFFFDE5C9),
      dark: false,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoadNow(report, 'Bergen', DateTime(2026, 12, 12, 14), sky),
        ),
      ),
    );
    expect(find.text('Is på vägbanan (E39 Eidsvåg)'), findsOneWidget);
    expect(find.text('Källa: Statens vegvesen, licens NLOD'), findsOneWidget);
  });
}
