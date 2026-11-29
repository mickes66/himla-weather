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

/// Byte till en sparad ort långt bort: den förra ortens väder ska inte stå
/// kvar under det nya namnet medan det nya hämtas (Berlins väder under
/// "München", AI-testrundan 2026-11-29).
void main() {
  testWidgets('förra ortens väder försvinner vid byte till en ort långt bort', (
    tester,
  ) async {
    await initializeDateFormatting();
    SharedPreferences.setMockInitialValues({
      'forecast': jsonEncode({
        'body': File('test/fixtures/eskilstuna.json').readAsStringSync(),
        'fetched': DateTime.now().toIso8601String(),
        'lat': 59.38,
        'lon': 16.45,
      }),
    });
    Places.notifier.value = const Places([
      SavedPlace('Hem', 59.38, 16.45),
      SavedPlace('Berlin', 52.52, 13.40),
    ], 0);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('vader/position'),
      (call) async => null,
    );
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('sv'),
        supportedLocales: [Locale('sv')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: HomePage(),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Hem'), findsOneWidget);
    await Places.now.select(1);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Inte Hems väder med namnet Berlin: laddningen (eller felet) i stället.
    expect(find.text('Berlin'), findsNothing);
    expect(find.text('Hem'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
