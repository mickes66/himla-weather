import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/data/pollen.dart';
import 'package:vader/data/repository.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/home_page.dart';
import 'package:vader/ui/home_tiles_page.dart';
import 'package:vader/ui/layouts.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/notifications_page.dart';
import 'package:vader/ui/places_page.dart';
import 'package:vader/ui/settings_page.dart';

/// Allt man trycker på är minst 48×48 dp (Androids riktlinje) och har ett
/// namn för skärmläsaren. Chipsen var 38 dp, ortnamnet 46 och "Läs mer"
/// 34 (AI-testrundan 2026-11-29).
void main() {
  const sky = Palette(
    skyTop: Color(0xFF5DB2EE),
    skyBottom: Color(0xFFFDE5C9),
    dark: false,
  );
  Widget app(Widget home) => MaterialApp(
    locale: const Locale('sv'),
    supportedLocales: const [Locale('sv')],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );

  setUp(() {
    final messenger = TestWidgetsFlutterBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('vader/rain'),
      (call) async => call.method == 'settings'
          ? {
              'rain': true,
              'stop': true,
              'quiet': true,
              'quietFrom': 22 * 60,
              'quietTo': 7 * 60,
              'light': true,
              'lead': 15,
              'tyres': true,
              'allowed': true,
            }
          : null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('vader/position'),
      (call) async => call.method == 'follow' ? false : null,
    );
  });

  for (final (name, page) in [
    ('inställningar', const SettingsPage(sky: sky)),
    ('notiser', const NotificationsPage(sky: sky)),
    ('platser', const PlacesPage(sky: sky)),
    ('startsidans rutor', const HomeTilesPage(sky: sky)),
  ]) {
    testWidgets('$name: stora nog att trycka på', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(412, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(page));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  testWidgets('startsidan: stora nog att trycka på', (tester) async {
    final handle = tester.ensureSemantics();
    await initializeDateFormatting();
    final now = DateTime(2026, 10, 24, 11);
    final forecast = Forecast.parse(
      File('test/fixtures/eskilstuna.json').readAsStringSync(),
      now.subtract(const Duration(minutes: 20)),
      59.38,
      16.45,
    );
    tester.view.physicalSize = const Size(412, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        HomePage(
          layout: Layout.bentoGlass,
          preview: forecast,
          previewPlace: 'Eskilstuna',
          previewNow: now,
          previewPollen: Pollen({}, {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
