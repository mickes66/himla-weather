import 'package:flutter/gestures.dart' show kDoubleTapMinTime;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/moon.dart';
import 'package:vader/data/sun_calendar.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/sun_sheet.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    Language.force('sv');
  });

  test('månens fyra faser i december 2024 (almanackans tider, UTC)', () {
    final got = moonQuarters(
      DateTime(2024, 11, 30),
      DateTime(2024, 12, 31, 12),
    );
    final want = [
      (0, DateTime.utc(2024, 12, 1, 6, 21)),
      (2, DateTime.utc(2024, 12, 8, 15, 26)),
      (4, DateTime.utc(2024, 12, 15, 9, 2)),
      (6, DateTime.utc(2024, 12, 22, 22, 18)),
      (0, DateTime.utc(2024, 12, 30, 22, 27)),
    ];
    expect(got.map((m) => m.index), want.map((w) => w.$1));
    for (final (i, (_, at)) in want.indexed) {
      final off = got[i].at.toUtc().difference(at).inMinutes.abs();
      expect(off, lessThan(45), reason: '${got[i].at} mot $at');
    }
  });

  test('nymåne och fullmåne som nextMoonEvent', () {
    for (final m in moonQuarters(DateTime(2026, 12, 1), DateTime(2027, 6, 1))) {
      if (m.index.isOdd || m.index == 2 || m.index == 6) continue;
      final e = nextMoonEvent(m.at.subtract(const Duration(days: 1)));
      expect(e.full, m.index == 4);
      expect(e.at.difference(m.at).inMinutes.abs(), lessThan(5));
    }
  });

  group('kalendern i Eskilstuna från 9 december 2026', () {
    final rows = sunCalendar(DateTime(2026, 12, 9, 20), 59.37, 16.51);
    final days = rows.whereType<CalDay>().toList();
    CalDay on(int y, int m, int d) =>
        days.firstWhere((r) => r.date == DateTime(y, m, d));

    test('förra månaden till och med samma månad nästa år', () {
      expect((rows.first as CalMonth).first, DateTime(2026, 11, 1));
      expect(days.first.date, DateTime(2026, 11, 1));
      expect(days.last.date, DateTime(2027, 12, 31));
      expect(rows.whereType<CalMonth>().length, 14);
      // Rubriken står direkt före månadens första dag.
      for (final (i, r) in rows.indexed) {
        if (r is CalMonth) expect((rows[i + 1] as CalDay).date, r.first);
      }
    });

    test('dagarna kortas till solståndet, sedan blir de längre', () {
      expect(on(2026, 12, 9).change, lessThan(0));
      expect(on(2026, 12, 21).sunEvent?.kind, SunEvent.winterSolstice);
      expect(on(2027, 1, 5).change, greaterThan(0));
      expect(on(2027, 6, 21).sunEvent?.kind, SunEvent.summerSolstice);
      final light = on(2026, 12, 21).sun.daylight!;
      expect(light.inMinutes, inInclusiveRange(6 * 60, 6 * 60 + 30));
    });

    test('månens faser hamnar på sin dag', () {
      final marks = [
        for (final d in days)
          for (final m in d.moons) (d.date, m.index),
      ];
      // Ungefär fyra i månaden, i ordning nymåne, kvarter, full, kvarter.
      expect(marks.length, inInclusiveRange(55, 58));
      for (final (i, m) in marks.indexed.skip(1)) {
        expect(m.$2, (marks[i - 1].$2 + 2) % 8);
      }
    });
  });

  test('södra halvklotet: decembers solstånd är sommarens', () {
    final rows = sunCalendar(DateTime(2026, 12, 9), -33.87, 151.21);
    final day = rows.whereType<CalDay>().firstWhere(
      (r) => r.date.month == 12 && r.sunEvent != null,
    );
    expect(day.sunEvent!.kind, SunEvent.summerSolstice);
  });

  test('polarnatt i Kiruna: ingen ändring att visa', () {
    final rows = sunCalendar(DateTime(2026, 12, 9), 67.86, 20.23);
    final day = rows.whereType<CalDay>().firstWhere(
      (r) => r.date == DateTime(2026, 12, 20),
    );
    expect(day.sun.polarNight, isTrue);
    expect(day.change, isNull);
  });

  testWidgets('trycket på rutan öppnar kalendern på idag', (tester) async {
    tester.view.physicalSize = const Size(412, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const sky = Palette(
      skyTop: Color(0xFF5DB2EE),
      skyBottom: Color(0xFFFDE5C9),
      dark: false,
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sv'),
        supportedLocales: const [Locale('sv')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SunCalendarTap(
            DateTime(2026, 12, 9, 20),
            sky,
            lat: 59.37,
            lon: 16.51,
            child: const SizedBox(width: 200, height: 200, child: Text('ruta')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ruta'));
    await tester.pumpAndSettle();
    expect(find.text(tr.sunCalAbout), findsOneWidget);
    // Solståndet om tolv dagar syns, förra månaden ligger uppåt.
    expect(find.textContaining(tr.sunCalWinterSolstice), findsOneWidget);
    expect(find.text('November 2026'), findsNothing);

    // Rulla tillbaka till förra månaden; ett dubbeltryck tar en till idag.
    tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        )
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    await tester.tap(find.text(tr.detSunMoon));
    await tester.pump(kDoubleTapMinTime);
    await tester.tap(find.text(tr.detSunMoon));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsNothing);
    expect(find.textContaining(tr.sunCalWinterSolstice), findsOneWidget);
  });
}
