import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/data/pollen.dart';
import 'package:vader/data/repository.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/about.dart';
import 'package:vader/ui/home_page.dart';
import 'package:vader/ui/hourly_sheet.dart';
import 'package:vader/ui/insets.dart';
import 'package:vader/ui/layouts.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/sun_sheet.dart';

const sky = Palette(
  skyTop: Color(0xFF1B2A4E),
  skyBottom: Color(0xFF2E3F6B),
  dark: true,
);

/// Med tre knappar längst ner (48 dp) låg halva sista raden i timbladet
/// bakom dem (darkan, 2026-12-19). Nu ska sista raden gå att rulla upp
/// ovanför knapparna.
void main() {
  const size = Size(412, 915);
  final now = DateTime(2026, 10, 24, 11);
  late Forecast forecast;

  setUpAll(() async {
    await initializeDateFormatting();
    forecast = Forecast.parse(
      File('test/fixtures/eskilstuna.json').readAsStringSync(),
      now.subtract(const Duration(minutes: 20)),
      59.38,
      16.45,
    );
  });

  Future<void> show(WidgetTester tester, Widget home, double bar) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(top: 40, bottom: bar);
    tester.view.viewPadding = FakeViewPadding(top: 40, bottom: bar);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sv'),
        supportedLocales: const [Locale('sv')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Rullar den lodräta listan till slutet och ger underkanten av det sista
  /// i den.
  Future<double> lastBottom(WidgetTester tester) async {
    final list = find.byType(ListView).last;
    final scroll = tester.state<ScrollableState>(
      find.descendant(of: list, matching: find.byType(Scrollable)).first,
    );
    // Två gånger: höjden är en gissning tills de sista raderna är byggda.
    for (var i = 0; i < 4; i++) {
      scroll.position.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    final sliver = find
        .descendant(of: list, matching: find.byType(SliverList))
        .first;
    var bottom = 0.0;
    tester.renderObject(sliver).visitChildren((o) {
      final box = o as RenderBox;
      final y = box.localToGlobal(Offset(0, box.size.height)).dy;
      if (y > bottom) bottom = y;
    });
    return bottom;
  }

  Widget opener(void Function(BuildContext) open) => Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        onPressed: () => open(context),
        child: const Text('öppna'),
      ),
    ),
  );

  final hours = {
    'vinden': (BuildContext c) => showHourly(
      c,
      Hourly.wind,
      forecast.hours.where((h) => !h.time.isBefore(now)).take(24).toList(),
      sky,
    ),
  };

  for (final bar in [0.0, 24.0, 48.0]) {
    for (final MapEntry(key: name, value: open) in hours.entries) {
      testWidgets('$name: sista raden ovanför fältet på $bar', (tester) async {
        await show(tester, opener(open), bar);
        await tester.tap(find.text('öppna'));
        await tester.pumpAndSettle();
        expect(await lastBottom(tester), lessThanOrEqualTo(915 - bar - 16));
      });
    }

    testWidgets('solkalendern: sista raden ovanför fältet på $bar', (
      tester,
    ) async {
      await show(
        tester,
        Scaffold(
          body: SunCalendarTap(
            DateTime(2026, 12, 9, 20),
            sky,
            lat: 59.37,
            lon: 16.51,
            child: const SizedBox(width: 200, height: 200, child: Text('ruta')),
          ),
        ),
        bar,
      );
      await tester.tap(find.text('ruta'));
      await tester.pumpAndSettle();
      expect(await lastBottom(tester), lessThanOrEqualTo(915 - bar - 16));
    });

    testWidgets('Om appen: sista raden ovanför fältet på $bar', (tester) async {
      await show(tester, const AboutPage(sky: sky), bar);
      expect(await lastBottom(tester), lessThanOrEqualTo(915 - bar - 16));
    });

    testWidgets('startsidan: sista rutan ovanför fältet på $bar', (
      tester,
    ) async {
      await show(
        tester,
        HomePage(
          layout: Layout.bentoGlass,
          preview: forecast,
          previewPlace: 'Eskilstuna',
          previewNow: now,
          previewPollen: Pollen({}, {}),
        ),
        bar,
      );
      expect(await lastBottom(tester), lessThanOrEqualTo(915 - bar - 16));
    });
  }

  testWidgets('utan navigeringsfält är luften 32 som förut', (tester) async {
    late double room;
    await show(
      tester,
      Builder(
        builder: (c) {
          room = bottomRoom(c);
          return const SizedBox();
        },
      ),
      0,
    );
    expect(room, 32);
  });

  // Nya blad och sidor ska också använda bottomRoom.
  test('ingen lista har fast luft på 32 längst ner', () {
    // De gamla layouterna som appen inte visar, och rader inne i en lista.
    const allowed = {'layouts.dart', 'places_page.dart'};
    final fixed = RegExp(
      r'EdgeInsets\.(only\(bottom: 32\)|fromLTRB\([^()]*, 32\))',
    );
    expect([
      for (final f in Directory('lib/ui').listSync().whereType<File>())
        if (!allowed.contains(f.uri.pathSegments.last) &&
            fixed.hasMatch(f.readAsStringSync()))
          f.path,
    ], isEmpty);
  });
}
