import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/blend.dart';
import 'package:vader/data/calendar.dart';
import 'package:vader/data/country.dart';
import 'package:vader/data/history.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/place_time.dart';
import 'package:vader/data/sky_events.dart';
import 'package:vader/data/sun.dart';

void main() {
  group('kalendern', () {
    const sweden = {Country.se};
    List<(DayIcon, String)> days(
      int y,
      int m,
      int d, {
      Set<Country> countries = sweden,
      Country? home = Country.se,
      bool themes = true,
    }) => calendarDays(
      DateTime(y, m, d, 12),
      countries,
      home: home,
      themes: themes,
    );
    String? text(int y, int m, int d) => days(y, m, d).firstOrNull?.$2;

    test('påsken', () {
      expect(easterSunday(2025), DateTime(2025, 4, 20));
      expect(easterSunday(2026), DateTime(2026, 4, 5));
      expect(easterSunday(2027), DateTime(2027, 3, 28));
      expect(text(2026, 4, 4), 'Glad Påsk!');
      expect(text(2026, 2, 17), 'Fettisdagen, dags för semla!');
    });

    test('rörliga dagar 2026', () {
      expect(text(2026, 6, 19), 'Glad Midsommar!');
      expect(text(2026, 5, 31), 'Mors dag');
      expect(text(2026, 11, 8), 'Fars dag');
      expect(text(2026, 10, 31), 'Alla helgons dag');
      expect(text(2026, 11, 29), 'Första advent');
      expect(text(2026, 12, 20), 'Fjärde advent');
      expect(text(2026, 3, 28), startsWith('Sommartid inatt'));
      expect(text(2026, 10, 24), startsWith('Vintertid inatt'));
    });

    test('fasta dagar och vanliga dagar', () {
      expect(days(2026, 12, 24), [(DayIcon.tomte, 'God Jul!')]);
      expect(text(2026, 12, 13), 'Glad Lucia!');
      expect(days(2026, 6, 6), [(DayIcon.flagSe, 'Sveriges nationaldag')]);
      expect(text(2026, 10, 26), isNull);
      expect(text(2026, 6, 20), isNull);
      // Grannländernas dagar syns inte i Sverige.
      expect(text(2026, 5, 17), isNull);
      expect(text(2026, 12, 6), 'Andra advent');
      expect(text(2026, 6, 23), isNull);
    });

    test('Norge 2026', () {
      List<(DayIcon, String)> no(int m, int d) =>
          days(2026, m, d, countries: {Country.no}, home: Country.no);
      expect(no(5, 17), [
        (DayIcon.flagNo, 'Norges nationaldag, grattis Norge!'),
      ]);
      // Mors dag andra söndagen i februari, fastlagssöndagen, sankthans.
      expect(no(2, 8), [(DayIcon.flower, 'Mors dag')]);
      expect(no(2, 15), [
        (DayIcon.semla, 'Fastlagssöndagen, dags för fastlagsbulle!'),
      ]);
      expect(no(6, 23).single.$1, DayIcon.bonfire);
      expect(no(11, 1), [(DayIcon.candle, 'Alla helgons dag')]);
      expect(no(11, 8), [(DayIcon.tie, 'Fars dag')]);
      expect(no(3, 25).single.$2, 'Våffeldagen');
      expect(no(6, 6), isEmpty);
      expect(no(6, 19), isEmpty);
      expect(no(5, 31), isEmpty);
    });

    test('Danmark 2026', () {
      List<(DayIcon, String)> dk(int m, int d) =>
          days(2026, m, d, countries: {Country.dk}, home: Country.dk);
      expect(dk(6, 5), [(DayIcon.flagDk, 'Grundlovsdag och fars dag')]);
      expect(dk(5, 10), [(DayIcon.flower, 'Mors dag')]);
      expect(dk(11, 10).single.$1, DayIcon.duck);
      expect(dk(2, 15).single.$1, DayIcon.semla);
      expect(dk(11, 1).single.$2, 'Alla helgons dag');
      expect(dk(11, 8), isEmpty);
      expect(dk(3, 25), isEmpty);
    });

    test('Finland 2026', () {
      List<(DayIcon, String)> fi(int m, int d) =>
          days(2026, m, d, countries: {Country.fi}, home: Country.fi);
      // Självständighetsdagen före andra advent (samma söndag 2026).
      expect(fi(12, 6), [
        (DayIcon.flagFi, 'Finlands självständighetsdag'),
        (DayIcon.advent, 'Andra advent'),
      ]);
      expect(fi(4, 30), [(DayIcon.balloon, 'Vappenafton, glad vappen!')]);
      expect(fi(5, 1), [(DayIcon.balloon, 'Glad vappen!')]);
      // Juhannus samma fredag som midsommar, men med brasan.
      expect(fi(6, 19), [(DayIcon.bonfire, 'Glad Midsommar!')]);
      expect(fi(5, 10), [(DayIcon.flower, 'Mors dag')]);
      expect(fi(2, 5).single.$1, DayIcon.tart);
      expect(fi(2, 17).single.$1, DayIcon.semla);
      expect(fi(10, 31).single.$2, 'Alla helgons dag');
      expect(fi(11, 8).single.$2, 'Fars dag');
      expect(fi(10, 4).single.$2, 'Kanelbullens dag');
      expect(fi(3, 25), isEmpty);
      expect(fi(5, 31), isEmpty);
    });

    test('landet skrivs ut när dagen inte hör till landet där man är', () {
      // I Sverige med Norge ikryssat.
      expect(
        days(2026, 2, 8, countries: {Country.se, Country.no}).single.$2,
        'Mors dag i Norge',
      );
      expect(
        days(2026, 5, 31, countries: {Country.se, Country.no}).single.$2,
        'Mors dag',
      );
      // En svensk i Danmark med Sverige ikryssat.
      List<(DayIcon, String)> inDenmark(int m, int d) => days(
        2026,
        m,
        d,
        countries: {Country.dk, Country.se},
        home: Country.dk,
      );
      expect(inDenmark(5, 10).single.$2, 'Mors dag');
      expect(inDenmark(5, 31).single.$2, 'Mors dag i Sverige');
      expect(inDenmark(6, 19).single, (
        DayIcon.maypole,
        'Midsommarafton i Sverige och Finland',
      ));
      // Två dagar samma datum: valborg och vappen.
      expect(
        days(2026, 4, 30, countries: {Country.se, Country.fi}).map((e) => e.$2),
        ['Valborg, vårbrasorna tänds ikväll', 'Vappenafton i Finland'],
      );
      // Okänt land och inga ikryssade: inga högtider.
      expect(days(2026, 12, 24, countries: {}, home: null), isEmpty);
      // Utan landet där man är: alla med landet utskrivet.
      expect(
        days(2026, 6, 19, home: null).single.$2,
        'Midsommarafton i Sverige och Finland',
      );
    });

    test('utanför Norden: jul, påsk och nyår', () {
      List<String> other(
        int y,
        int m,
        int d,
        GeneralCalendar g, {
        Set<Country> countries = const {},
      }) => calendarDays(
        DateTime(y, m, d, 12),
        countries,
        general: g,
      ).map((e) => e.$2).toList();
      const w = GeneralCalendar.western, o = GeneralCalendar.orthodox;
      expect(other(2026, 12, 24, w), ['God Jul!']);
      expect(other(2026, 12, 31, w), ['Nyårsafton, Gott Nytt År!']);
      expect(other(2026, 4, 5, w), ['Glad Påsk!']);
      expect(other(2026, 2, 14, w), ['Alla hjärtans dag']);
      // Inga nordiska dagar: lucia, advent, midsommar, nationaldagen.
      expect(other(2026, 12, 13, w), isEmpty);
      expect(other(2026, 11, 29, w), isEmpty);
      expect(other(2026, 6, 19, w), isEmpty);
      expect(other(2026, 6, 6, w), isEmpty);
      // Ortodox påsk: 12 april 2026 och 2 maj 2027.
      expect(orthodoxEaster(2026), DateTime(2026, 4, 12));
      expect(orthodoxEaster(2027), DateTime(2027, 5, 2));
      expect(other(2026, 4, 5, o), isEmpty);
      expect(other(2026, 4, 12, o), ['Glad Påsk!']);
      expect(other(2026, 12, 25, o), ['God Jul! Juldagen idag']);
      // Bara nyåret (Japan, Ryssland …).
      const n = GeneralCalendar.newYear;
      expect(other(2026, 12, 24, n), isEmpty);
      expect(other(2027, 1, 1, n), ['Gott Nytt År!']);
      // I Tyskland med Sverige ikryssat: julen en gång, och midsommar.
      expect(other(2026, 12, 24, w, countries: {Country.se}), ['God Jul!']);
      expect(other(2026, 6, 19, w, countries: {Country.se}), [
        'Midsommarafton i Sverige och Finland',
      ]);
    });

    test('sommar- och vintertid efter platsens tidszon', () {
      addTearDown(() => PlaceTime.use(null));
      String? clock(int y, int m, int d) =>
          calendarDays(DateTime(y, m, d, 12), const {}).firstOrNull?.$2;
      PlaceTime.use('America/New_York');
      expect(clock(2026, 3, 7), startsWith('Sommartid inatt'));
      expect(clock(2026, 3, 28), isNull);
      expect(clock(2026, 10, 31), startsWith('Vintertid inatt'));
      PlaceTime.use('Australia/Sydney');
      expect(clock(2026, 4, 4), startsWith('Vintertid inatt'));
      expect(clock(2026, 10, 3), startsWith('Sommartid inatt'));
      PlaceTime.use('Asia/Tokyo');
      expect(clock(2026, 3, 28), isNull);
      PlaceTime.use('Europe/Stockholm');
      expect(clock(2026, 3, 28), startsWith('Sommartid inatt'));
      expect(clock(2026, 10, 24), startsWith('Vintertid inatt'));
    });

    test('temadagarna går att stänga av', () {
      expect(text(2026, 2, 14), 'Alla hjärtans dag');
      expect(days(2026, 2, 14, themes: false), isEmpty);
      expect(days(2026, 3, 25, themes: false), isEmpty);
      expect(days(2026, 10, 4, themes: false), isEmpty);
      expect(days(2026, 12, 24, themes: false), isNotEmpty);
    });
  });

  group('himlen', () {
    SunTimes sun(DateTime t) => sunTimes(t, 59.37, 16.51);

    test('meteorregn bara toppnatten, med molnen', () {
      expect(
        meteorText(DateTime(2026, 8, 12, 20), 10),
        'Perseiderna inatt: stjärnfall, och det blir klart',
      );
      expect(meteorText(DateTime(2026, 8, 12, 20), 90), contains('molnigt'));
      expect(meteorText(DateTime(2026, 8, 13, 20), 10), isNull);
    });

    test('månförmörkelsen 28 aug 2026 syns i Eskilstuna före gryningen', () {
      final t = lunarEclipseText(DateTime(2026, 8, 27, 21), 59.37, 16.51, sun);
      expect(t, 'Delvis månförmörkelse inatt, som störst 06:13');
      expect(
        lunarEclipseText(DateTime(2026, 8, 20), 59.37, 16.51, sun),
        isNull,
      );
    });

    test('solförmörkelsen 12 aug 2026 ur USNO:s svar', () {
      expect(
        solarEclipseText(
          File('test/fixtures/usno_solformorkelse.json').readAsStringSync(),
        ),
        'Solförmörkelse idag: 81 % av solen täcks, som mest 19:56',
      );
    });

    test('solstånd på dagen', () {
      expect(
        sunEventText(DateTime(2026, 12, 21, 9), 59),
        startsWith('Vintersolstånd'),
      );
      expect(
        sunEventText(DateTime(2026, 6, 21, 9), 59),
        startsWith('Sommarsolstånd'),
      );
      expect(
        sunEventText(DateTime(2026, 9, 23, 9), 59),
        startsWith('Höstdagjämning'),
      );
      expect(sunEventText(DateTime(2026, 12, 22, 9), 59), isNull);
    });
  });

  group('väderrekord', () {
    // Historik: varje dag samma värden från 1 aug året innan.
    History history(DateTime from, DateTime to, (double, double, double) v) =>
        History({
          for (var d = from; d.isBefore(to); d = d.add(const Duration(days: 1)))
            DateTime(d.year, d.month, d.day): v,
        });

    List<Hour> day(DateTime date, double t, {double snow = 0, double p = 0}) =>
        [
          for (var h = 0; h < 34; h++)
            Hour(
              time: date.add(Duration(hours: h)),
              models: 10,
              temperature: t,
              tempLow: t,
              tempHigh: t,
              precipitation: p,
              rainChance: p > 0 ? 1 : 0,
              wind: 2,
              gusts: 4,
              windFrom: 180,
              cloud: 50,
              snowShare: snow,
            ),
        ];

    test('första sommardagen bara en gång', () {
      final now = DateTime(2026, 5, 20, 10);
      final h = history(DateTime(2025, 8, 1), DateTime(2026, 5, 20), (
        20,
        8,
        0,
      ));
      expect(
        weatherRecords(h, day(DateTime(2026, 5, 20), 26), now).single.$2,
        startsWith('Årets första sommardag'),
      );
      final hot = history(DateTime(2025, 8, 1), DateTime(2026, 5, 20), (
        25.5,
        8,
        0,
      ));
      expect(weatherRecords(hot, day(DateTime(2026, 5, 20), 26), now), isEmpty);
    });

    test('årets varmaste bara i juli–augusti, med spärr efter nytt rekord', () {
      final now = DateTime(2026, 7, 20, 10);
      // Hela året högst 28, i juli 29 fem dagar sedan: rekord nyss slaget.
      final days = history(DateTime(2025, 8, 1), DateTime(2026, 7, 20), (
        28,
        15,
        0,
      )).days;
      days[DateTime(2026, 7, 15)] = (29, 15, 0);
      final h = History(days);
      List<String> warm(History h, double t) => [
        for (final (_, text) in weatherRecords(
          h,
          day(DateTime(2026, 7, 20), t),
          now,
        ))
          if (text.startsWith('Årets')) text,
      ];
      expect(warm(h, 29.5), isEmpty);
      expect(warm(h, 30.2).single, startsWith('Årets första högsommardag'));
      // Utan nytt rekord de senaste två veckorna räcker det med lite över.
      final calm = history(DateTime(2025, 8, 1), DateTime(2026, 7, 20), (
        28,
        15,
        0,
      ));
      expect(
        warm(calm, 28.5).single,
        startsWith('Årets varmaste dag hittills'),
      );
      // I maj inget "varmaste", fast det är varmare än hittills.
      final may = history(DateTime(2025, 8, 1), DateTime(2026, 5, 20), (
        26,
        10,
        0,
      ));
      expect(
        weatherRecords(
          may,
          day(DateTime(2026, 5, 20), 27),
          DateTime(2026, 5, 20, 10),
        ),
        isEmpty,
      );
    });

    test('första frostnatten och första snön', () {
      final now = DateTime(2026, 10, 20, 10);
      final h = history(DateTime(2026, 1, 1), DateTime(2026, 10, 20), (
        10,
        3,
        0,
      ));
      expect(
        weatherRecords(
          h,
          day(DateTime(2026, 10, 20), -1),
          now,
        ).map((e) => e.$2),
        contains('Höstens första frostnatt inatt'),
      );
      expect(
        weatherRecords(
          h,
          day(DateTime(2026, 10, 20), 0.5, snow: 1, p: 1),
          now,
        ).map((e) => e.$2),
        contains('Första snön för säsongen!'),
      );
      final frosty = history(DateTime(2026, 1, 1), DateTime(2026, 10, 20), (
        10,
        -1,
        0,
      ));
      expect(
        weatherRecords(
          frosty,
          day(DateTime(2026, 10, 20), -1),
          now,
        ).map((e) => e.$2),
        isNot(contains('Höstens första frostnatt inatt')),
      );
    });
    test('en "första" som redan visats kommer inte igen samma säsong', () {
      // Prognosen sa minusgrader hela dagen den 19 november och appen visade
      // vinterns första isdag, men historiken blev +0,2° som högst den dagen.
      final now = DateTime(2026, 11, 23, 10);
      final h = history(DateTime(2026, 1, 1), DateTime(2026, 11, 23), (
        0.2,
        -1,
        0,
      ));
      final ice = day(DateTime(2026, 11, 23), -2);
      expect(
        weatherRecords(h, ice, now).map((e) => e.$2),
        contains('Vinterns första isdag, minusgrader hela dagen'),
      );
      final announced = <String, DateTime>{};
      final ice19 = day(DateTime(2026, 11, 19), -2);
      weatherRecords(
        h,
        ice19,
        DateTime(2026, 11, 19, 10),
        announce: (id, d) => announced[id] = d,
      );
      expect(announced, containsPair('iceDay', DateTime(2026, 11, 19)));
      expect(
        weatherRecords(h, ice, now, shown: announced).map((e) => e.$2),
        isNot(contains('Vinterns första isdag, minusgrader hela dagen')),
      );
      // Samma dag visas den fortfarande, och nästa vinter igen.
      expect(
        weatherRecords(
          h,
          ice19,
          DateTime(2026, 11, 19, 15),
          shown: announced,
        ).map((e) => e.$2),
        contains('Vinterns första isdag, minusgrader hela dagen'),
      );
      final next = history(DateTime(2026, 1, 1), DateTime(2027, 11, 23), (
        3,
        1,
        0,
      ));
      expect(
        weatherRecords(
          next,
          day(DateTime(2027, 11, 23), -2),
          DateTime(2027, 11, 23, 10),
          shown: announced,
        ).map((e) => e.$2),
        contains('Vinterns första isdag, minusgrader hela dagen'),
      );
    });
  });

  group('engelska', () {
    setUp(() => Language.force('en'));
    tearDown(() => Language.force('sv'));

    test('kalendern, himlen och rekorden', () {
      String? day(int m, int d) => calendarDays(DateTime(2026, m, d, 12), {
        Country.se,
      }, home: Country.se).firstOrNull?.$2;
      expect(day(11, 29), 'First Sunday of Advent');
      expect(day(12, 24), 'Merry Christmas!');
      expect(day(6, 19), 'Happy Midsummer!');
      expect(
        calendarDays(DateTime(2026, 5, 17, 12), {
          Country.se,
          Country.no,
        }, home: Country.se).single.$2,
        "Norway's Constitution Day",
      );
      expect(
        meteorText(DateTime(2026, 8, 12, 20), 10),
        'The Perseids tonight: shooting stars, and the sky will be clear',
      );
      expect(
        meteorText(DateTime(2026, 8, 12, 20), null),
        'The Perseids tonight: shooting stars',
      );
      SunTimes sun(DateTime t) => sunTimes(t, 59.37, 16.51);
      expect(
        lunarEclipseText(DateTime(2026, 8, 27, 21), 59.37, 16.51, sun),
        'Partial lunar eclipse overnight, at its peak 06:13',
      );
      expect(
        solarEclipseText(
          File('test/fixtures/usno_solformorkelse.json').readAsStringSync(),
        ),
        'Solar eclipse today: 81% of the sun is covered, at its peak 19:56',
      );
      expect(
        sunEventText(DateTime(2026, 12, 21, 9), 59),
        'Winter solstice, from now on the days get longer',
      );
    });
  });
}
