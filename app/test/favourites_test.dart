import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/app_settings.dart';
import 'package:vader/data/blend.dart';
import 'package:vader/data/favourites.dart';
import 'package:vader/data/language.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/favourites_page.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/summary.dart';
import 'package:vader/ui/summary_text.dart';

/// En vinterdag (14 januari) och två dygns timmar från midnatt.
final day = DateTime(2027, 1, 14);

List<Hour> hours(
  DateTime from, {
  double Function(int h)? temperature,
  double Function(int h)? rain,
  double Function(int h)? gusts,
  double Function(int h)? cloud,
  double Function(int h)? thunder,
  double snow = 0,
  double chance = 0.8,
}) => [
  for (var i = 0; i < 48; i++)
    Hour(
      time: DateTime(from.year, from.month, from.day, i),
      models: 13,
      temperature: temperature?.call(i) ?? 8,
      tempLow: 0,
      tempHigh: 0,
      precipitation: rain?.call(i) ?? 0,
      rainChance: (rain?.call(i) ?? 0) > 0 ? chance : 0,
      wind: 3,
      gusts: gusts?.call(i) ?? 6,
      windFrom: 200,
      cloud: cloud?.call(i) ?? 95,
      snowShare: snow,
      thunderShare: thunder?.call(i) ?? 0,
    ),
];

bool winterNight(DateTime t) => t.hour < 9 || t.hour >= 15;
bool summerNight(DateTime t) => t.hour < 4 || t.hour >= 22;

List<FavouriteKind> kinds(
  List<Hour> hs, {
  int at = 8,
  bool Function(DateTime)? night,
  double? high,
}) => [
  for (final m in favouriteMatches(
    hs,
    DateTime(hs.first.time.year, hs.first.time.month, hs.first.time.day, at, 5),
    isNight: night ?? winterNight,
    high: high,
  ))
    m.kind,
];

double between(int h, int from, int to, double v) =>
    h >= from && h < to ? v : 0;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FavouriteLog.reset();
    Language.force('sv');
  });

  group('vädren', () {
    test('en vanlig grå dag: ingenting', () {
      expect(kinds(hours(day)), isEmpty);
    });

    test('sol räknas också en kall vinterdag, men inte över 24 grader', () {
      double clear(int h) => 10;
      expect(kinds(hours(day, cloud: clear, temperature: (_) => -4)), [
        FavouriteKind.sun,
      ]);
      expect(
        kinds(
          hours(day, cloud: clear, temperature: (_) => 24),
          night: summerNight,
        ),
        [FavouriteKind.sun],
      );
      expect(
        kinds(
          hours(day, cloud: clear, temperature: (_) => 27),
          night: summerNight,
        ),
        [FavouriteKind.sunWarmth, FavouriteKind.warmth],
      );
      // En mulen timme mitt på dagen: inte sol hela dagen.
      expect(kinds(hours(day, cloud: (h) => h == 12 ? 80 : 5)), isEmpty);
      // Solen på väg ner: raden är över.
      expect(kinds(hours(day, cloud: clear), at: 14), isEmpty);
    });

    test('ut och sola bara från 20 grader', () {
      List<int> ids(double t, bool Function(DateTime) night) =>
          favouriteMatches(
            hours(day, cloud: (_) => 5, temperature: (_) => t),
            day.add(const Duration(hours: 9)),
            isNight: night,
          ).single.lines.map((l) => l.id).toList();
      expect(ids(-4, winterNight), [3, 4]);
      expect(ids(14, summerNight), [2, 3]);
      expect(ids(21, summerNight), [1, 2, 3]);
    });

    test('kyla från 10 minus på dagen, med sol blir det ett par', () {
      expect(kinds(hours(day, temperature: (_) => -9)), isEmpty);
      expect(kinds(hours(day, temperature: (_) => -10)), [FavouriteKind.cold]);
      // Bara natten är kall.
      expect(
        kinds(hours(day, temperature: (h) => h % 24 < 6 ? -14 : -5)),
        isEmpty,
      );
      expect(kinds(hours(day, temperature: (_) => -12, cloud: (_) => 5)), [
        FavouriteKind.sunCold,
        FavouriteKind.cold,
        FavouriteKind.sun,
      ]);
    });

    test('värme 25 till 29, från 30 gäller värmerådet', () {
      List<FavouriteKind> at(double t, {int hour = 10}) =>
          kinds(hours(day, temperature: (_) => t), at: hour);
      expect(at(24), isEmpty);
      expect(at(25), [FavouriteKind.warmth]);
      expect(at(29), [FavouriteKind.warmth]);
      expect(at(30), isEmpty);
      expect(at(27, hour: 18), isEmpty);
    });

    test('snö: säker, flera timmar och klara minusgrader', () {
      double fall(int h) => between(h, 9, 15, 0.9);
      List<FavouriteKind> snow({double t = -4, double chance = 0.8}) => kinds(
        hours(day, rain: fall, snow: 1, temperature: (_) => t, chance: chance),
      );
      expect(snow(), [FavouriteKind.snow]);
      expect(snow(t: -1), isEmpty);
      expect(snow(chance: 0.3), isEmpty);
      // Två timmar räcker inte, och inte några flingor.
      expect(
        kinds(
          hours(
            day,
            rain: (h) => between(h, 9, 11, 2),
            snow: 1,
            temperature: (_) => -4,
          ),
        ),
        isEmpty,
      );
      expect(
        kinds(
          hours(
            day,
            rain: (h) => between(h, 9, 15, 0.2),
            snow: 1,
            temperature: (_) => -4,
          ),
        ),
        isEmpty,
      );
    });

    test('vinterparadiset säger ikväll, inatt eller båda', () {
      String line(int from, int to) => favouriteMatches(
        hours(
          day,
          rain: (h) => between(h, from, to, 1),
          snow: 1,
          temperature: (_) => -4,
        ),
        day.add(const Duration(hours: 17)),
        isNight: winterNight,
      ).single.lines.single.text;
      expect(line(19, 23), startsWith('Ikväll snöar'));
      expect(line(24, 29), startsWith('Inatt snöar'));
      expect(line(20, 28), startsWith('Ikväll och inatt snöar'));
    });

    test('regn: minst 10 mm i flera timmar', () {
      expect(kinds(hours(day, rain: (h) => between(h, 8, 13, 1))), isEmpty);
      expect(kinds(hours(day, rain: (h) => between(h, 8, 14, 2))), [
        FavouriteKind.rain,
      ]);
      List<int> ids(int to) => favouriteMatches(
        hours(day, rain: (h) => between(h, 8, to, 2)),
        day.add(const Duration(hours: 8)),
        isNight: winterNight,
      ).single.lines.map((l) => l.id).toList();
      // "Hela dagen" bara när det är det.
      expect(ids(14), [2, 4]);
      expect(ids(20), [1, 2, 3, 4]);
    });

    test('blåst från 20 m/s och åska när hälften ser den', () {
      expect(kinds(hours(day, gusts: (_) => 18)), isEmpty);
      expect(kinds(hours(day, gusts: (h) => between(h, 10, 16, 22))), [
        FavouriteKind.wind,
      ]);
      expect(
        kinds(hours(day, thunder: (h) => between(h, 14, 17, 0.4))),
        isEmpty,
      );
      final evening = favouriteMatches(
        hours(day, thunder: (h) => between(h, 19, 22, 0.6)),
        day.add(const Duration(hours: 16)),
        isNight: summerNight,
      ).single;
      expect(evening.kind, FavouriteKind.thunder);
      expect(evening.lines.map((l) => l.id), [1, 2, 3]);
      expect(evening.lines.first.text, contains('ikväll'));
    });

    test('på natten väntar raden', () {
      expect(kinds(hours(day, temperature: (_) => -15), at: 3), isEmpty);
    });
  });

  group('minnet', () {
    List<FavouriteMatch> cold(DateTime d) => favouriteMatches(
      hours(d, temperature: (_) => -12),
      d.add(const Duration(hours: 9)),
      isNight: winterNight,
    );
    FavouriteLine? pick(int d, {bool here = true, int hour = 9}) {
      final date = DateTime(2027, 1, 1 + d);
      return FavouriteLog.pick(here ? cold(date) : const [], {
        Favourite.cold,
      }, date.add(Duration(hours: hour)));
    }

    test('samma rad hela dagen', () {
      final first = pick(0);
      expect(first, isNotNull);
      expect(pick(0, hour: 15)!.text, first!.text);
    });

    test('ofta: glesare och glesare, ny rad varje gång', () {
      final shown = {
        for (var d = 0; d < 40; d++)
          if (pick(d) case final line?) d: line.id,
      };
      expect(shown, {0: 1, 7: 2, 21: 3, 35: 4});
    });

    test('första gången på länge: alltid', () {
      expect(pick(0), isNotNull);
      expect(pick(7), isNotNull);
      expect(pick(9), isNull);
      for (var d = 10; d < 24; d++) {
        expect(pick(d, here: false), isNull);
      }
      // Två veckor utan kyla: raden kommer direkt, och igen efter en vecka.
      expect(pick(24), isNotNull);
      expect(pick(25), isNull);
      expect(pick(31), isNotNull);
    });

    test('åskan får komma oftare', () {
      final days = <int>[];
      for (var d = 0; d < 8; d++) {
        final date = DateTime(2027, 7, 1 + d);
        final line = FavouriteLog.pick(
          favouriteMatches(
            hours(date, thunder: (h) => between(h, 14, 17, 0.7)),
            date.add(const Duration(hours: 9)),
            isNight: summerNight,
          ),
          {Favourite.thunder},
          date.add(const Duration(hours: 9)),
        );
        if (line != null) days.add(d);
      }
      expect(days, [0, 1, 4, 7]);
    });

    test('bara valda väder, och paret bara för den som valt båda', () {
      FavouriteLine? chosen(Set<Favourite> set) {
        FavouriteLog.reset();
        return FavouriteLog.pick(
          favouriteMatches(
            hours(day, temperature: (_) => -12, cloud: (_) => 5),
            day.add(const Duration(hours: 9)),
            isNight: winterNight,
          ),
          set,
          day.add(const Duration(hours: 9)),
        );
      }

      expect(chosen({}), isNull);
      expect(chosen({Favourite.rain}), isNull);
      expect(chosen({Favourite.sun})!.text, tr.favSun3);
      expect(chosen({Favourite.cold})!.text, tr.favCold1);
      expect(
        chosen({Favourite.sun, Favourite.cold})!.text,
        'Kallt och soligt idag, en härlig vinterdag!',
      );
    });

    test('minnet sparas', () async {
      final first = pick(0)!;
      await Future<void>.delayed(Duration.zero);
      FavouriteLog.reset();
      await FavouriteLog.load();
      expect(pick(0)!.id, first.id);
      expect(pick(3), isNull);
    });
  });

  test('raden går före tipset i sammanfattningen', () {
    final text = summary(
      hours(day, temperature: (_) => -12),
      day.add(const Duration(hours: 9)),
      isNight: winterNight,
      personal: (_) => 'Hej!',
    );
    expect(text, endsWith('. Hej!'));
  });

  for (final lang in Language.ready) {
    test('raderna är glada meningar utan tankstreck ($lang)', () {
      Language.force(lang);
      addTearDown(() => Language.force('sv'));
      for (final f in Favourite.values) {
        expect(favouriteName(f), isNotEmpty);
        for (final line in favouriteExamples(f)) {
          expect(line.text, isNot(contains(RegExp('[–—{}]'))));
          expect(line.text, matches(RegExp(r'[.!?]$')));
        }
      }
    });
  }

  testWidgets('raden får plats på alla språk, också med stor text', (
    tester,
  ) async {
    addTearDown(() => Language.force('sv'));
    for (final lang in Language.ready) {
      Language.force(lang);
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final f in Favourite.values) {
          for (final line in favouriteExamples(f)) {
            await tester.pumpWidget(
              MaterialApp(
                home: MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                  child: Center(
                    child: SizedBox(
                      width: 320,
                      child: SummaryText(
                        line.text,
                        icon: line.icon,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull, reason: line.text);
            expect(find.bySemanticsLabel(line.text), findsOneWidget);
          }
        }
      }
    }
  });

  testWidgets('hjärtat väljer vädret och exemplet följer med', (tester) async {
    addTearDown(() => AppSettings.notifier.value = const AppSettings());
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('sv'),
        supportedLocales: [Locale('sv')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: FavouritesPage(
          sky: Palette(
            skyTop: Colors.black,
            skyBottom: Colors.black,
            dark: false,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);
    await tester.tap(find.text('Regn'));
    await tester.pumpAndSettle();
    expect(AppSettings.current.favourites, {Favourite.rain});
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(
      tester.widget<SummaryText>(find.byType(SummaryText)).icon,
      FavouriteIcon.boots,
    );
    await tester.tap(find.text('Sol'));
    await tester.pumpAndSettle();
    expect(favouriteNames(AppSettings.current.favourites), 'Sol, regn');
    await AppSettings.load();
    expect(AppSettings.current.favourites, {Favourite.sun, Favourite.rain});
    await tester.tap(find.text('Regn'));
    await tester.pumpAndSettle();
    expect(AppSettings.current.favourites, {Favourite.sun});
  });
}
