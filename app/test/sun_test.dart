import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/sun.dart';

void main() {
  // Eskilstuna och Kiruna.
  SunTimes esk(DateTime t) => sunTimes(t, 59.37, 16.51);
  SunTimes kiruna(DateTime t) => sunTimes(t, 67.86, 20.23);
  List<DateTime> hours(DateTime day, int from, int to) => [
    for (var h = from; h < to; h++) DateTime(day.year, day.month, day.day, h),
  ];

  group('periodIsNight', () {
    test('en vintereftermiddag med sol före tre är dag', () {
      final day = DateTime(2026, 12, 8);
      // Solen går ner före 15, mittimmen (14:55 den 8 december).
      expect(
        esk(DateTime(2026, 12, 8, 15)).isNight(DateTime(2026, 12, 8, 15)),
        isTrue,
      );
      expect(periodIsNight(hours(day, 12, 18), esk, daySide: true), isFalse);
      expect(periodIsNight(hours(day, 6, 12), esk, daySide: true), isFalse);
    });

    test('kvällen är dag bara om solen är uppe till nio', () {
      final midsummer = DateTime(2026, 6, 20);
      final august = DateTime(2026, 8, 20);
      expect(
        periodIsNight(hours(midsummer, 18, 24), esk, daySide: false),
        isFalse,
      );
      // Solen går ner runt 20:30, så kvällen blir natt fast den börjar ljus.
      expect(periodIsNight(hours(august, 18, 24), esk, daySide: false), isTrue);
    });

    test('mörkertid i Kiruna ger natt hela dagen', () {
      final day = DateTime(2026, 12, 20);
      expect(periodIsNight(hours(day, 6, 12), kiruna, daySide: true), isTrue);
      expect(periodIsNight(hours(day, 12, 18), kiruna, daySide: true), isTrue);
    });

    test('dagarna då mörkertiden och midnattssolen börjar och slutar', () {
      // Ett helt år i Kiruna och Longyearbyen: varje dag har antingen båda
      // tiderna eller ingen (förut kraschade dagen då bara den ena fanns).
      for (final (lat, lon) in [(67.86, 20.23), (78.22, 15.65)]) {
        for (
          var d = DateTime(2026, 1, 1);
          d.year == 2026;
          d = DateTime(d.year, d.month, d.day + 1)
        ) {
          final sun = sunTimes(d, lat, lon);
          expect(sun.rise == null, sun.set == null, reason: '$d');
        }
      }
      expect(kiruna(DateTime(2026, 12, 20)).polarNight, isTrue);
      expect(kiruna(DateTime(2026, 6, 21)).rise, isNull);
      expect(kiruna(DateTime(2026, 6, 21)).polarNight, isFalse);
    });
  });
}
