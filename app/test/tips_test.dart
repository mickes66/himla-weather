import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/aurora.dart';
import 'package:vader/data/blend.dart';
import 'package:vader/data/country.dart';
import 'package:vader/data/sun.dart';
import 'package:vader/data/tips.dart';

/// Timmar från tre dygn före [now] till fem dygn efter; [temp], [rain],
/// [cloud] och [snow] ger värdet för varje timme.
List<Hour> hours(
  DateTime now, {
  double Function(DateTime)? temp,
  double Function(DateTime)? rain,
  double Function(DateTime)? cloud,
  double snow = 0,
}) {
  final start = DateTime(now.year, now.month, now.day - 3);
  return [
    for (var i = 0; i < 24 * 9; i++)
      () {
        final t = start.add(Duration(hours: i));
        return Hour(
          time: t,
          models: 13,
          temperature: temp?.call(t) ?? 8,
          tempLow: 7,
          tempHigh: 9,
          precipitation: rain?.call(t) ?? 0,
          rainChance: (rain?.call(t) ?? 0) > 0 ? 0.9 : 0,
          wind: 3,
          gusts: 6,
          windFrom: 200,
          cloud: cloud?.call(t) ?? 80,
          snowShare: snow,
        );
      }(),
  ];
}

SunTimes sunFor(DateTime t) => SunTimes(
  DateTime(t.year, t.month, t.day, 7),
  DateTime(t.year, t.month, t.day, 18),
);

/// Ett dygn i dagslistan med lägsta temperaturen [low].
Day day(DateTime date, double low) => Day(
  date: date,
  models: 13,
  high: low + 6,
  highLow: low + 5,
  highHigh: low + 7,
  low: low,
  precipitation: 0,
  rainChance: 0,
  wind: 3,
  gusts: 6,
  cloud: 20,
  snowShare: 0,
  hours: const [],
);

List<Tip> tips(
  DateTime now,
  List<Hour> h, {
  List<Day> days = const [],
  Set<TipKind> enabled = const {...TipKind.values},
  AuroraForecast? aurora,
  double lat = 59.37,
  TyreRegion? tyres = TyreRegion.se,
}) => dailyTips(
  hours: h,
  days: days,
  now: now,
  lat: lat,
  sunFor: sunFor,
  enabled: enabled,
  aurora: aurora,
  tyres: tyres,
);

void main() {
  setUpAll(() => initializeDateFormatting());

  test('vinterdäck: minusgrader inatt i oktober', () {
    final now = DateTime(2026, 10, 25, 15);
    final t = tips(
      now,
      hours(now, temp: (t) => t.hour < 7 && t.day == 26 ? -2 : 6),
    );
    expect(t.single.kind, TipKind.car);
    expect(
      t.single.text,
      startsWith('Minusgrader imorgon bitti, dags att byta till vinterdäck?'),
    );
    // Utan frost inget tips, och inget när bilen är avstängd.
    expect(tips(now, hours(now)), isEmpty);
    expect(
      tips(now, hours(now, temp: (_) => -2), enabled: {TipKind.garden}),
      isEmpty,
    );
  });

  test('sommardäck: inga frostnätter i april', () {
    final now = DateTime(2027, 4, 10, 12);
    // (Beskärningstipset gäller också i april; här bara bilen.)
    List<Tip> car(List<Hour> h) => tips(now, h, enabled: {TipKind.car});
    expect(car(hours(now)).single.text, startsWith('Inga frostnätter i sikte'));
    expect(car(hours(now, temp: (t) => t.hour == 4 ? -1 : 6)), isEmpty);
  });

  test('däcken följer landet där man är', () {
    List<Tip> car(DateTime now, List<Hour> h, TyreRegion? r) =>
        tips(now, h, enabled: {TipKind.car}, tyres: r);
    final october = DateTime(2026, 10, 25, 15);
    final frost = hours(october, temp: (t) => t.hour < 7 ? -2 : 6);
    expect(
      car(october, frost, TyreRegion.se).single.text,
      endsWith('vinterdäck krävs 1 december–31 mars när det är vinterväglag.'),
    );
    expect(
      car(october, frost, TyreRegion.no).single.text,
      endsWith(
        'Från 1 november är dubbdäck tillåtna, och däcken ska ha '
        'minst 3 mm mönster.',
      ),
    );
    expect(
      car(october, frost, TyreRegion.dk).single.text,
      contains('Vinterdäck krävs inte'),
    );
    // Ett annat land: tipset utan regler, men inte på södra halvklotet.
    expect(
      car(october, frost, null).single.text,
      'Minusgrader imorgon bitti, dags att byta till vinterdäck?',
    );
    expect(
      tips(october, frost, enabled: {TipKind.car}, tyres: null, lat: -33.9),
      isEmpty,
    );
    // Norra Norge redan i september, resten av Norden från oktober.
    final september = DateTime(2026, 9, 20, 15);
    final early = hours(september, temp: (t) => t.hour < 7 ? -2 : 6);
    expect(
      car(september, early, TyreRegion.noNorth).single.text,
      contains('Från 16 oktober'),
    );
    expect(car(september, early, TyreRegion.no), isEmpty);
    // Sommardäcken: Finland redan i slutet av mars, Sverige från april.
    final march = DateTime(2027, 3, 20, 12);
    expect(
      car(march, hours(march), TyreRegion.fi).single.text,
      endsWith(
        'Från 1 april ska dubbdäcken vara av, om inte vädret eller '
        'väglaget kräver dem.',
      ),
    );
    expect(car(march, hours(march), TyreRegion.se), isEmpty);
  });

  test('beskärning en torr dag på vårvintern, inte när det regnar', () {
    final now = DateTime(2027, 3, 10, 9);
    expect(tips(now, hours(now)).single.kind, TipKind.garden);
    expect(tips(now, hours(now, rain: (_) => 1)), isEmpty);
  });

  test('frost för plantorna i maj', () {
    final now = DateTime(2027, 5, 12, 16);
    final t = tips(now, hours(now, temp: (t) => t.hour == 4 ? 0.4 : 10));
    expect(
      t.map((x) => x.text),
      contains(startsWith('Frostrisk inatt, ner mot 0°')),
    );
  });

  test('norrsken: klar natt och tillräckligt högt Kp för breddgraden', () {
    final now = DateTime(2026, 10, 25, 19);
    final strong = AuroraForecast([
      (DateTime.utc(2026, 10, 25, 18), 5.33),
      (DateTime.utc(2026, 10, 25, 21), 5.0),
    ]);
    final clear = hours(now, cloud: (_) => 10);
    expect(
      tips(now, clear, aurora: strong).single.text,
      startsWith('Chans till norrsken inatt'),
    );
    // Molnigt, eller för lågt Kp i Eskilstuna (men räcker i Kiruna).
    expect(tips(now, hours(now), aurora: strong), isEmpty);
    final weak = AuroraForecast([(DateTime.utc(2026, 10, 25, 18), 3.0)]);
    expect(tips(now, clear, aurora: weak), isEmpty);
    expect(tips(now, clear, aurora: weak, lat: 67.86), hasLength(1));
  });

  test('svampväder efter regn och milt i september', () {
    final now = DateTime(2026, 9, 10, 12);
    final rainy = hours(
      now,
      temp: (_) => 13,
      rain: (t) =>
          t.isBefore(now) && t.isAfter(now.subtract(const Duration(days: 2)))
          ? 0.5
          : 0,
    );
    const only = {TipKind.mushroom};
    expect(
      tips(now, rainy, enabled: only).single.text,
      startsWith('Bra svampväder: 24 mm regn'),
    );
    expect(tips(now, hours(now, temp: (_) => 13), enabled: only), isEmpty);
  });

  test('vinterdäck: frosten längre fram i veckan', () {
    // Söndag 25 oktober; frost natten mellan onsdag och torsdag.
    final now = DateTime(2026, 10, 25, 15);
    List<Hour> h() =>
        hours(now, temp: (t) => t.hour < 7 && t.day == 29 ? -2 : 6);
    expect(
      tips(now, h()).single.text,
      startsWith('Minusgrader torsdag morgon, dags att byta'),
    );
    Language.force('en');
    addTearDown(() => Language.force('sv'));
    expect(
      tips(now, h()).single.text,
      startsWith(
        'Sub-zero temperatures Thursday morning, time to switch to winter '
        'tyres?',
      ),
    );
  });

  test('engelska', () {
    Language.force('en');
    addTearDown(() => Language.force('sv'));
    final now = DateTime(2026, 10, 25, 15);
    expect(
      tips(
        now,
        hours(now, temp: (t) => t.hour < 7 && t.day == 26 ? -2 : 6),
      ).single.text,
      startsWith(
        'Sub-zero temperatures tomorrow morning, time to switch to winter',
      ),
    );
    final mushrooms = DateTime(2026, 9, 10, 12);
    expect(
      tips(
        mushrooms,
        hours(
          mushrooms,
          temp: (_) => 12,
          rain: (t) => t.isBefore(mushrooms) ? 0.5 : 0,
        ),
        enabled: {TipKind.mushroom},
      ).single.text,
      startsWith('Good mushroom weather: 36 mm of rain in the last few days'),
    );
  });

  // 2026-11-02 23:42: −0,5° fredag 05–08, dagslistan visar Fre 0°.
  test('vinterdäck: risk för minusgrader när dagslistan visar 0°', () {
    final now = DateTime(2026, 11, 2, 23, 42);
    final h = hours(
      now,
      temp: (t) => t.day == 6 && t.hour >= 5 && t.hour < 8 ? -0.5 : 3,
    );
    String text(double low) =>
        tips(now, h, days: [day(DateTime(2026, 11, 6), low)]).single.text;
    expect(text(-0.4), startsWith('Risk för minusgrader fredag morgon, dags'));
    expect(text(-1.2), startsWith('Minusgrader fredag morgon, dags'));
  });

  test('vinterdäck: kväll och idag', () {
    final now = DateTime(2026, 11, 2, 12);
    String at(int day, int hour) => tips(
      now,
      hours(now, temp: (t) => t.day == day && t.hour == hour ? -2 : 3),
    ).single.text;
    expect(at(2, 21), startsWith('Minusgrader ikväll,'));
    expect(at(3, 4), startsWith('Minusgrader imorgon bitti,'));
    expect(at(3, 22), startsWith('Minusgrader imorgon kväll,'));
    expect(at(5, 19), startsWith('Minusgrader torsdag kväll,'));
    // Snö mitt på dagen: bara dagen.
    final snow = tips(
      now,
      hours(now, rain: (t) => t.day == 4 && t.hour == 13 ? 1.5 : 0, snow: 1),
    ).single.text;
    expect(snow, startsWith('Snö onsdag,'));
  });
}
