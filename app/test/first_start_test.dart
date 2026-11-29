import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/places.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/home_page.dart';

void main() {
  // Första start utan sparat väder och utan känd position: appen visade
  // Eskilstunas väder tills telefonen hittat sig, också i London och Umeå
  // (AI-testrundan 2026-11-29). Nu: "Hittar din plats…".
  testWidgets('första start letar efter platsen i stället för Eskilstuna', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    Places.notifier.value = const Places([], null);
    final answer = Completer<Map<String, Object?>?>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('vader/position'),
      (call) => switch (call.method) {
        'last' => Future.value(null),
        'current' => answer.future,
        _ => Future.value(null),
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
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Hittar din plats…'), findsOneWidget);
    expect(find.textContaining('Eskilstuna'), findsNothing);
    // Telefonen svarar inte alls: Eskilstuna som förut, och sidan slutar
    // leta.
    answer.complete(null);
    await tester.pump();
    await tester.pump();
    expect(find.text('Hittar din plats…'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
