import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/data/pollen.dart';
import 'package:vader/data/repository.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/home_page.dart';
import 'package:vader/ui/layouts.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/notifications_page.dart';
import 'package:vader/ui/places_page.dart';
import 'package:vader/ui/settings_page.dart';
import 'package:vader/ui/welcome.dart';

/// Stor text i telefonen (130 % och största, 200 %) på en liten telefon
/// (360 dp bred), som AI-testaren "gunnar" 2026-11-29: inget får flöda
/// över, kapas eller brytas mitt i ordet ("Välkomm-en").
void main() {
  void textScale(WidgetTester tester, double scale) {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  // Riktiga typsnitt: testets eget (Ahem) har andra bredder.
  Future<void> loadFonts() async {
    final nunito = FontLoader('Nunito');
    for (final w in [300, 400, 600, 700, 800]) {
      nunito.addFont(
        File('assets/fonts/Nunito-$w.ttf')
            .readAsBytes()
            .then((b) => b.buffer.asByteData()),
      );
    }
    await nunito.load();
  }

  /// Texterna där ett ord inte får plats på raden och bryts mitt i, och
  /// texterna som behöver mer höjd än de får (kapas nertill, utan att
  /// Flutter säger något).
  List<String> badText(WidgetTester tester) {
    final found = <String>[];
    void visit(RenderObject o) {
      if (o is RenderParagraph && o.hasSize) {
        final text = o.text.toPlainText();
        if (o.softWrap &&
            o.getMinIntrinsicWidth(double.infinity) > o.size.width + 0.5) {
          found.add('bryts mitt i ordet: "$text"');
        }
        if (o.getMinIntrinsicHeight(o.size.width) > o.size.height + 0.5) {
          found.add('kapas: "$text"');
        }
      }
      o.visitChildren(visit);
    }

    tester.binding.rootElement!.renderObject!.visitChildren(visit);
    return found;
  }

  // Bilder att titta på: SCREENSHOT_DIR=/tmp/bilder.
  final dir = Platform.environment['SCREENSHOT_DIR'];
  final shot = GlobalKey();
  Future<void> save(WidgetTester tester, String name) async {
    if (dir == null) return;
    await tester.runAsync(() async {
      final b =
          shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Widget app(Widget home) => RepaintBoundary(
    key: shot,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Nunito'),
      locale: const Locale('sv'),
      supportedLocales: const [Locale('sv')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  );

  // Inom fixturens dagar (23 okt–2 nov 2026), en dag med regn.
  final now = DateTime(2026, 10, 24, 11);

  for (final scale in [1.3, 2.0]) {
    final pct = (scale * 100).round();
    // Dagens timremsa utfälld (0) och ett dygn längre fram i dygnsdelar (5).
    for (final open in [0, 5]) {
      testWidgets('startsidan med $pct % text, dygn $open utfällt', (
        tester,
      ) async {
        textScale(tester, scale);
        await tester.runAsync(() async {
          await loadFonts();
          await initializeDateFormatting();
        });
        final forecast = Forecast.parse(
          File('test/fixtures/eskilstuna.json').readAsStringSync(),
          now.subtract(const Duration(minutes: 20)),
          59.38,
          16.45,
        );
        // Hög, så att hela sidan byggs utan att skrolla; bredden är det som
        // räknas.
        tester.view.physicalSize = const Size(360, 3200);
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
              openDay: open,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await save(tester, 'stor-text-$pct-startsida-$open');
        expect(tester.takeException(), isNull);
        expect(badText(tester), isEmpty);
      });
    }

    testWidgets('välkomstsidorna med $pct % text', (tester) async {
      textScale(tester, scale);
      await tester.runAsync(loadFonts);
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const WelcomePage()));
      for (var page = 1; page <= 3; page++) {
        await tester.pump(const Duration(seconds: 1));
        await save(tester, 'stor-text-$pct-valkomst-$page');
        expect(tester.takeException(), isNull);
        expect(badText(tester), isEmpty, reason: 'sida $page');
        await tester.drag(find.byType(PageView), const Offset(-400, 0));
        await tester.pump(const Duration(seconds: 1));
      }
    });

    for (final (name, page) in [
      ('inställningar', const SettingsPage(sky: sky)),
      ('notiser', const NotificationsPage(sky: sky)),
      ('platser', const PlacesPage(sky: sky)),
    ]) {
      testWidgets('$name med $pct % text', (tester) async {
        textScale(tester, scale);
        await tester.runAsync(loadFonts);
        // Notisernas inställningar från telefonen: allt påslaget, så att
        // alla rader syns.
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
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
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('vader/position'),
          (call) async => call.method == 'follow' ? false : null,
        );
        tester.view.physicalSize = const Size(360, 3200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(page));
        await tester.pumpAndSettle();
        await save(tester, 'stor-text-$pct-$name');
        expect(tester.takeException(), isNull);
        expect(badText(tester), isEmpty);
      });
    }
  }
}

const sky = Palette(
  skyTop: Color(0xFF5DB2EE),
  skyBottom: Color(0xFFFDE5C9),
  dark: false,
);
