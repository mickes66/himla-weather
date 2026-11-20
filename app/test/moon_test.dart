import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/moon.dart';

void main() {
  // Kända faser 2026 (UTC): fullmåne 26 okt, nymåne 9 nov, första
  // kvarteret 17 nov (från almanackan, några timmars marginal).
  test('fullmåne, nymåne och kvarter stämmer med almanackan', () {
    expect(
      moonPhaseName(moonPhase(DateTime.utc(2026, 10, 26, 4, 12))),
      'Fullmåne',
    );
    expect(moonPhaseName(moonPhase(DateTime.utc(2026, 11, 9, 7, 2))), 'Nymåne');
    expect(
      moonPhaseName(moonPhase(DateTime.utc(2026, 11, 17, 11, 48))),
      'Första kvarteret',
    );
  });

  test('fasen ligger alltid i 0…1', () {
    for (final d in [
      DateTime.utc(1990),
      DateTime.utc(2000, 1, 6),
      DateTime.utc(2050, 6, 1),
    ]) {
      final f = moonPhase(d);
      expect(f, inInclusiveRange(0, 1));
    }
  });

  test('årstiden, omvänd på södra halvklotet', () {
    expect(seasonOf(DateTime(2026, 10, 24)), Season.autumn);
    expect(seasonOf(DateTime(2026, 1, 10)), Season.winter);
    expect(seasonOf(DateTime(2026, 4, 1)), Season.spring);
    expect(seasonOf(DateTime(2026, 7, 1)), Season.summer);
    expect(seasonOf(DateTime(2026, 10, 24), lat: -34), Season.spring);
    expect(seasonOf(DateTime(2026, 1, 10), lat: -34), Season.summer);
  });

  // Facit från MET Norways månapi (sunrise/3.0/moon), som avrundar till
  // hela minuter; vår korta serie får skilja ett par minuter.
  group('månens upp- och nedgång', () {
    void near(DateTime? got, String want) {
      expect(got, isNotNull);
      final diff = got!.difference(DateTime.parse(want)).inSeconds.abs();
      expect(diff, lessThan(180), reason: '$got mot $want');
    }

    test('Eskilstuna en dag med båda', () {
      final r = moonRiseSet(
        DateTime.parse('2026-10-26T00:00:00+01:00'),
        59.37,
        16.51,
      );
      near(r.rise, '2026-10-26T15:33:00+01:00');
      near(r.set, '2026-10-26T07:42:00+01:00');
    });

    test('Eskilstuna nästa uppgång först dagen efter', () {
      final r = moonRiseSet(
        DateTime.parse('2026-11-03T00:00:00+01:00'),
        59.37,
        16.51,
      );
      expect(r.rise, isNull);
      near(r.set, '2026-11-03T14:29:00+01:00');
    });

    test('Malmö sommar, nedgång strax efter midnatt', () {
      final r = moonRiseSet(
        DateTime.parse('2027-06-10T00:00:00+02:00'),
        55.6,
        13.0,
      );
      near(r.set, '2027-06-10T01:00:00+02:00');
      near(r.rise, '2027-06-10T11:36:00+02:00');
    });

    test('Kiruna: varken upp eller ner på ett dygn', () {
      final r = moonRiseSet(
        DateTime.parse('2026-10-29T00:00:00+01:00'),
        67.86,
        20.23,
      );
      expect(r.rise, isNull);
      expect(r.set, isNull);
    });
  });

  test('månens varv: uppe nu ger senaste uppgången och nästa nedgång', () {
    // 26 okt 20:00 i Eskilstuna: uppe sedan 15:33, ner 27 okt runt 08:50.
    final pass = moonPass(
      DateTime.parse('2026-10-26T20:00:00+01:00'),
      59.37,
      16.51,
    );
    expect(pass.up, isTrue);
    expect(
      pass.rise!
          .difference(DateTime.parse('2026-10-26T15:33:00+01:00'))
          .inMinutes
          .abs(),
      lessThan(3),
    );
    expect(
      pass.set!.isAfter(DateTime.parse('2026-10-27T07:00:00+01:00')),
      isTrue,
    );
    expect(
      pass.set!.isBefore(DateTime.parse('2026-10-27T11:00:00+01:00')),
      isTrue,
    );
  });

  test('månens varv: nere nu ger nästa uppgång och nedgången efter', () {
    final pass = moonPass(
      DateTime.parse('2026-10-26T12:00:00+01:00'),
      59.37,
      16.51,
    );
    expect(pass.up, isFalse);
    expect(
      pass.rise!
          .difference(DateTime.parse('2026-10-26T15:33:00+01:00'))
          .inMinutes
          .abs(),
      lessThan(3),
    );
    expect(pass.set!.isAfter(pass.rise!), isTrue);
  });

  // Facit: USNO (aa.usno.navy.mil/api/moon/phases), UTC.
  group('exakt nymåne och fullmåne', () {
    void near(({bool full, DateTime at}) got, bool full, DateTime want) {
      expect(got.full, full);
      expect(
        got.at.difference(want).inMinutes.abs(),
        lessThan(45),
        reason: '${got.at.toUtc()} mot $want',
      );
    }

    test('nästa efter ett datum', () {
      near(
        nextMoonEvent(DateTime.utc(2026, 10, 20)),
        true,
        DateTime.utc(2026, 10, 26, 4, 12),
      );
      near(
        nextMoonEvent(DateTime.utc(2026, 10, 27)),
        false,
        DateTime.utc(2026, 11, 9, 7, 2),
      );
      near(
        nextMoonEvent(DateTime.utc(2026, 11, 10)),
        true,
        DateTime.utc(2026, 11, 24, 14, 53),
      );
      near(
        nextMoonEvent(DateTime.utc(2026, 10, 4)),
        false,
        DateTime.utc(2026, 10, 10, 15, 50),
      );
    });

    test('strax efter ett ögonblick ger nästa, inte det som varit', () {
      final e = nextMoonEvent(DateTime.utc(2026, 10, 26, 6));
      expect(e.at.isAfter(DateTime.utc(2026, 10, 26, 6)), isTrue);
      expect(e.full, isFalse);
    });
  });

  test('extraraden bara på själva dagen (lokal tid)', () {
    // Fullmåne 26 okt 05:12 svensk tid, nymåne 9 nov 08:02.
    expect(moonToday(DateTime(2026, 10, 26, 20))?.text, 'Fullmåne idag');
    expect(moonToday(DateTime(2026, 10, 26, 1))?.text, 'Fullmåne idag');
    expect(moonToday(DateTime(2026, 10, 25, 22)), isNull);
    expect(moonToday(DateTime(2026, 10, 27, 0, 30)), isNull);
    expect(moonToday(DateTime(2026, 11, 9, 12))?.text, 'Nymåne idag');
    expect(moonToday(DateTime(2026, 11, 8, 12)), isNull);
  });

  test('solstånd och dagjämning stämmer med USNO (2026)', () {
    void near(DateTime got, DateTime want) => expect(
      got.difference(want).inMinutes.abs(),
      lessThan(30),
      reason: '$got mot $want',
    );
    near(
      sunEventTime(2026, SunEvent.springEquinox),
      DateTime.utc(2026, 3, 20, 14, 46),
    );
    near(
      sunEventTime(2026, SunEvent.summerSolstice),
      DateTime.utc(2026, 6, 21, 8, 24),
    );
    near(
      sunEventTime(2026, SunEvent.autumnEquinox),
      DateTime.utc(2026, 9, 23, 0, 5),
    );
    near(
      sunEventTime(2026, SunEvent.winterSolstice),
      DateTime.utc(2026, 12, 21, 20, 50),
    );
  });

  test('supermåne: 24 nov och 24 dec 2026, inte 26 okt', () {
    expect(isSuperMoon(nextMoonEvent(DateTime.utc(2026, 10, 20)).at), isFalse);
    expect(isSuperMoon(nextMoonEvent(DateTime.utc(2026, 11, 20)).at), isTrue);
    expect(isSuperMoon(nextMoonEvent(DateTime.utc(2026, 12, 20)).at), isTrue);
  });
}
