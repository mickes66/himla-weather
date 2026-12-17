import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/data/pollen.dart';
import 'package:vader/data/repository.dart';
import 'package:vader/data/sun.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/days.dart';
import 'package:vader/ui/details.dart';
import 'package:vader/ui/icons.dart';
import 'package:vader/ui/look.dart';

/// Mørketid i Tromsø (AI-testaren ingrid 2026-11-29): dagarna fick sol som
/// ikon och UV-rutan en topptid, fast solen inte går upp.
void main() {
  const p = Palette(
    skyTop: Color(0xFF1B2A4E),
    skyBottom: Color(0xFF2E3F6B),
    dark: true,
  );
  Widget app(Widget child) => MaterialApp(
    locale: const Locale('sv'),
    supportedLocales: const [Locale('sv')],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
  final now = DateTime(2026, 10, 24, 11);

  testWidgets('dagarna har natt-ikon när solen inte går upp', (tester) async {
    await initializeDateFormatting();
    final f = Forecast.parse(
      File('test/fixtures/eskilstuna.json').readAsStringSync(),
      now,
      59.38,
      16.45,
    );
    Future<List<Look>> looks(SunTimes sun) async {
      await tester.pumpWidget(
        app(
          DaysList(
            days: f.days.take(3).toList(),
            palette: p,
            sunFor: (_) => sun,
            now: now,
            animate: false,
          ),
        ),
      );
      return [
        for (final w in tester.widgetList<WeatherIcon>(
          find.byType(WeatherIcon),
        ))
          w.look,
      ];
    }

    final polar = await looks(const SunTimes(null, null, polarNight: true));
    expect(polar, hasLength(3));
    expect(polar.every((l) => l.night), isTrue);
    final normal = await looks(
      SunTimes(DateTime(2026, 10, 24, 8), DateTime(2026, 10, 24, 17)),
    );
    expect(normal.any((l) => l.night), isFalse);
  });

  testWidgets('få timmar kvar idag börjar till vänster', (tester) async {
    await initializeDateFormatting();
    final late = DateTime(2026, 10, 24, 20, 40);
    final f = Forecast.parse(
      File('test/fixtures/eskilstuna.json').readAsStringSync(),
      late,
      59.38,
      16.45,
    );
    await tester.pumpWidget(
      app(
        DaysList(
          days: f.days.take(2).toList(),
          palette: p,
          sunFor: (_) => const SunTimes(null, null),
          now: late,
          animate: false,
          initiallyOpen: 0,
        ),
      ),
    );
    await tester.pumpAndSettle();
    // 20 till 23: fyra timmar av sex och en halv som får plats.
    expect(find.text('23'), findsOneWidget);
    expect(find.text('19'), findsNothing);
    expect(tester.getCenter(find.text('20')).dx, lessThan(100));
  });

  testWidgets('UV-rutan säger ingen sol när UV-index är nästan noll', (
    tester,
  ) async {
    final uv = {
      for (var h = 0; h < 24; h++)
        DateTime(now.year, now.month, now.day, h): h >= 10 && h <= 13
            ? 0.1
            : 0.0,
    };
    await tester.pumpWidget(app(UvBlock(Pollen({}, uv), now, p)));
    expect(find.textContaining('ingen sol att tala om'), findsOneWidget);
    expect(find.textContaining('högst runt'), findsNothing);
  });
}
