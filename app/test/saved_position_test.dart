import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/places.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/home_page.dart';

/// Efter en omstart har Android ingen senast känd position, och med bara
/// GPS inomhus kommer ingen ny. Då svarar telefonsidan med appens egen
/// sparade position (HimlaActivity.lastOrSaved, "saved": true): appen visar
/// den ortens väder och säger att den inte har någon position, i stället
/// för att byta till Eskilstuna (2026-12-02).
void main() {
  testWidgets('sparad position i stället för Eskilstuna', (tester) async {
    await initializeDateFormatting();
    SharedPreferences.setMockInitialValues({
      'forecast': jsonEncode({
        'body': File('test/fixtures/eskilstuna.json').readAsStringSync(),
        'fetched': DateTime.now().toIso8601String(),
        'lat': 57.71,
        'lon': 11.97,
      }),
    });
    Places.notifier.value = const Places([], null);
    final asked = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('vader/position'),
      (call) async {
        asked.add(call.method);
        return switch (call.method) {
          'last' => {
            'lat': 57.71,
            'lon': 11.97,
            'time': 1764600000000,
            'saved': true,
          },
          'current' => null,
          'locationOn' => true,
          'placeName' => {'present': true, 'name': 'Göteborg', 'country': 'SE'},
          _ => null,
        };
      },
    );
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('sv'),
        supportedLocales: [Locale('sv')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: HomePage(),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Ingen position, visar Göteborg'), findsOneWidget);
    expect(find.textContaining('Eskilstuna'), findsNothing);
    // Appen letar vidare efter en riktig position.
    expect(asked, contains('current'));
    await tester.pumpWidget(const SizedBox());
  });

  // Platsen avstängd: en rad som säger att man kan trycka, och trycket
  // öppnar telefonens platsinställningar (användaren 2026-12-02).
  testWidgets('avstängd plats: tryck här för att slå på', (tester) async {
    await initializeDateFormatting();
    SharedPreferences.setMockInitialValues({
      'forecast': jsonEncode({
        'body': File('test/fixtures/eskilstuna.json').readAsStringSync(),
        'fetched': DateTime.now().toIso8601String(),
        'lat': 57.71,
        'lon': 11.97,
      }),
    });
    Places.notifier.value = const Places([], null);
    final asked = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('vader/position'),
      (call) async {
        asked.add(call.method);
        return switch (call.method) {
          'last' => {
            'lat': 57.71,
            'lon': 11.97,
            'time': 1764600000000,
            'saved': true,
          },
          'locationOn' => false,
          'placeName' => {'present': true, 'name': 'Göteborg', 'country': 'SE'},
          _ => null,
        };
      },
    );
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('sv'),
        supportedLocales: [Locale('sv')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: HomePage(),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      find.text('Platsen är avstängd i telefonen, visar Göteborg'),
      findsOneWidget,
    );
    await tester.tap(find.text('Tryck här för att slå på platsen'));
    await tester.pump();
    expect(asked, contains('openLocationSettings'));
    await tester.pumpWidget(const SizedBox());
  });
}
