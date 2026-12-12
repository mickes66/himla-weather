import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/app_settings.dart';
import 'package:vader/data/pollen.dart';
import 'package:vader/data/repository.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/home_page.dart';
import 'package:vader/ui/layouts.dart';

/// Tromsø 2026-12-12: mörka ikoner i statusfältet över polarnatten (förra
/// ortens ljusa himmel från Platser låg kvar), och "-11" med gradtecknet
/// på en egen rad i dagslistan.
void main() {
  Widget app(Widget home) => MaterialApp(
    locale: const Locale('sv'),
    supportedLocales: const [Locale('sv')],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettings.notifier.value = const AppSettings(language: 'sv');
  });

  /// Eskilstunas prognos, [colder] grader kallare.
  Forecast forecast(DateTime now, {double colder = 0}) {
    final json = jsonDecode(
      File('test/fixtures/eskilstuna.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;
    for (final key in hourly.keys.toList()) {
      if (!key.startsWith('temperature_2m')) continue;
      hourly[key] = [
        for (final t in hourly[key] as List) t == null ? null : t - colder,
      ];
    }
    return Forecast.parse(
      jsonEncode(json),
      now.subtract(const Duration(minutes: 20)),
      59.38,
      16.45,
    );
  }

  Future<void> show(
    WidgetTester tester,
    DateTime now,
    Layout layout, {
    double colder = 0,
  }) async {
    await initializeDateFormatting();
    tester.view.physicalSize = const Size(412, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        HomePage(
          layout: layout,
          preview: forecast(now, colder: colder),
          previewPlace: 'Eskilstuna',
          previewNow: now,
          previewPollen: Pollen({}, {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Brightness? icons(WidgetTester tester) => tester
      .widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      )
      .map((r) => r.value.statusBarIconBrightness)
      .nonNulls
      .lastOrNull;

  testWidgets('vita ikoner över natten och dagens blå himmel', (tester) async {
    await show(tester, DateTime(2026, 10, 24, 23), Layout.bentoGlass);
    expect(icons(tester), Brightness.light);
    await show(tester, DateTime(2026, 10, 24, 11), Layout.bentoGlass);
    expect(icons(tester), Brightness.light);
  });

  testWidgets('mörka ikoner över pastellens ljusa himmel', (tester) async {
    await show(tester, DateTime(2026, 10, 24, 11), Layout.pastel);
    expect(icons(tester), Brightness.dark);
  });

  testWidgets('tvåsiffriga minusgrader bryts inte i dagslistan', (
    tester,
  ) async {
    await show(
      tester,
      DateTime(2026, 10, 24, 11),
      Layout.bentoGlass,
      colder: 30,
    );
    final temps = find.byWidgetPredicate(
      (w) => w is Text && RegExp(r'^-\d\d°$').hasMatch(w.data ?? ''),
    );
    expect(temps, findsWidgets);
    for (final e in temps.evaluate()) {
      final text = e.widget as Text;
      final paragraph = e.renderObject! as RenderBox;
      final size = text.style?.fontSize ?? 15;
      expect(
        paragraph.size.height,
        lessThan(size * 2),
        reason: '${text.data} på mer än en rad',
      );
    }
  });
}
