import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/app_settings.dart';
import 'package:vader/data/home_tiles.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/pollen.dart';
import 'package:vader/data/repository.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/home_page.dart';
import 'package:vader/ui/home_tiles_page.dart';
import 'package:vader/ui/layouts.dart';
import 'package:vader/ui/look.dart';

/// Raderna som text, för att jämföra: "sol|vind+uv" osv.
String rows(List<HomeTile> tiles) => tileRows(tiles)
    .map(
      (r) => switch (r) {
        PairRow(:final a, :final b) => '${a.name}+${b.name}',
        WideRow(:final tile) => tile.name,
        SunRow(:final sun, :final beside, :final sunFirst) =>
          sunFirst
              ? '${sun.name}|${beside.map((t) => t.name).join('/')}'
              : '${beside.map((t) => t.name).join('/')}|${sun.name}',
      },
    )
    .join(', ');

void main() {
  const h = HomeTile.values;
  final [wind, uv, sun, rain, models, humidity, feelsLike, pollen] = h;

  group('raderna', () {
    // Standardordningen ger startsidan som den såg ut förut.
    test('standardordningen', () {
      expect(rows(h), 'wind/uv|sun, rain+models, humidity+feelsLike, pollen');
    });

    test('Sol och måne först står till vänster med de två efter', () {
      expect(rows([sun, rain, models, wind, uv]), 'sun|rain/models, wind+uv');
    });

    test('en liten före Sol och måne fylls på med en efter', () {
      expect(rows([rain, sun, wind, uv]), 'rain/wind|sun, uv');
    });

    test('en ensam liten ruta får hela bredden, inga hål', () {
      expect(rows([wind, uv, rain]), 'wind+uv, rain');
      expect(rows([wind, pollen, uv]), 'wind, pollen, uv');
    });

    test('Sol och måne ensam får hela bredden', () {
      expect(rows([sun]), 'sun');
      expect(rows([sun, pollen]), 'sun, pollen');
    });

    test('alla dolda: inga rader', () {
      expect(rows([]), '');
    });
  });

  group('sparat', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    tearDown(() => Language.force('sv'));

    test('okända tas bort och nya rutor hamnar sist', () {
      expect(tileOrder(['pollen', 'gammal', 'wind', 'wind']), [
        pollen,
        wind,
        uv,
        sun,
        rain,
        models,
        humidity,
        feelsLike,
      ]);
      expect(tileOrder(null), h);
    });

    test('ordningen och de dolda sparas och läses', () async {
      SharedPreferences.setMockInitialValues({'set.language': 'sv'});
      await AppSettings.load();
      await AppSettings.current
          .copyWith(tiles: [pollen, ...h.take(7)], hiddenTiles: {uv})
          .save();
      AppSettings.notifier.value = const AppSettings();
      await AppSettings.load();
      expect(AppSettings.current.tiles.first, pollen);
      expect(AppSettings.current.hiddenTiles, {uv});
      expect(AppSettings.current.shownTiles, isNot(contains(uv)));
      await const AppSettings(language: 'sv').save();
    });
  });

  group('sidan och startsidan', () {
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
      SharedPreferences.setMockInitialValues({});
      AppSettings.notifier.value = const AppSettings(language: 'sv');
    });

    testWidgets('ögat döljer en ruta och Återställ visar den igen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const HomeTilesPage(sky: sky)));
      await tester.tap(find.bySemanticsLabel('Dölj Luftfuktighet'));
      await tester.pumpAndSettle();
      expect(AppSettings.current.hiddenTiles, {humidity});
      expect(find.text('Dold'), findsOneWidget);
      await tester.tap(find.text('Återställ'));
      await tester.pumpAndSettle();
      expect(AppSettings.current.hiddenTiles, isEmpty);
    });

    testWidgets(
      'startsidan visar inte en dold ruta, långt tryck öppnar sidan',
      (tester) async {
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
        AppSettings.notifier.value = AppSettings.current.copyWith(
          hiddenTiles: {humidity},
        );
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
        expect(find.text('Luftfuktighet'), findsNothing);
        expect(find.text('Känns som'), findsOneWidget);
        await tester.longPress(find.text('Känns som'));
        await tester.pumpAndSettle();
        expect(find.byType(HomeTilesPage), findsOneWidget);
      },
    );
  });
}
