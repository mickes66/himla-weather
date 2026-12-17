import 'dart:math';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/art/art.dart' show appIconPainter;
import 'package:vader/data/language.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/data/app_settings.dart';
import 'package:vader/data/app_update.dart';
import 'package:vader/data/changelog.dart';
import 'package:vader/ui/welcome.dart';
import 'package:vader/ui/whats_new.dart';
import 'package:vader/data/calendar.dart';
import 'package:vader/data/moon.dart';
import 'package:vader/data/open_meteo.dart' show models;
import 'package:vader/data/nowcast.dart';
import 'package:vader/data/pollen.dart';
import 'package:vader/data/repository.dart';
import 'package:vader/ui/home_page.dart';
import 'package:vader/ui/hourly_sheet.dart';
import 'package:vader/ui/sun_sheet.dart';
import 'package:vader/data/blend.dart' show Hour;
import 'package:vader/ui/horizon.dart';
import 'package:vader/ui/icons.dart';
import 'package:vader/ui/layouts.dart';
import 'package:vader/data/sun.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/about.dart';
import 'package:vader/data/places.dart';
import 'package:vader/data/roads.dart';
import 'package:vader/data/tips.dart';
import 'package:vader/data/warnings.dart';
import 'package:vader/ui/tips_tile.dart';
import 'package:vader/ui/places_page.dart';
import 'package:vader/ui/notifications_page.dart';
import 'package:vader/ui/settings_page.dart';
import 'package:vader/ui/home_tiles_page.dart';
import 'package:vader/data/favourites.dart';
import 'package:vader/ui/favourites_page.dart';
import 'package:vader/data/home_tiles.dart';

import 'package:vader/ui/sky_scene.dart';

/// Bilder av skärmen med testdatan, för att se hur appen ser ut utan
/// telefon. Körs bara när SCREENSHOT_DIR är satt:
///   SCREENSHOT_DIR=/tmp/bilder TZ=Europe/Stockholm flutter test test/screenshot
///
/// Språkkollen: varje bild skriver ut texterna som kapas ("KLIPPT …"), och
/// text som inte får plats fäller testet. scripts/sprakkoll.sh kör alla
/// språk i flera textstorlekar och sammanfattar.
void main() {
  final dir = Platform.environment['SCREENSHOT_DIR'];
  // Telefonens textstorlek: SCREENSHOT_SCALE=1.15 (Androids steg 0,85, 1,
  // 1,15, 1,3 och uppåt).
  final scale = double.tryParse(Platform.environment['SCREENSHOT_SCALE'] ?? '');
  if (scale != null) {
    setUp(() {
      TestWidgetsFlutterBinding
              .instance
              .platformDispatcher
              .textScaleFactorTestValue =
          scale;
    });
  }
  // Skärmbilder på ett annat språk: SCREENSHOT_LANG=en.
  final lang = Platform.environment['SCREENSHOT_LANG'];
  // 12-timmarsklocka på engelska: SCREENSHOT_CLOCK=12.
  if (lang != null) {
    Language.force(
      lang,
      clock: Platform.environment['SCREENSHOT_CLOCK'] == '12'
          ? ClockFormat.h12
          : ClockFormat.h24,
    );
  }

  Future<void> loadFonts() async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/.local/share/flutter'}'
        '/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto');
    for (final f in [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]) {
      roboto.addFont(
        File('$fonts/$f').readAsBytes().then((b) => b.buffer.asByteData()),
      );
    }
    await roboto.load();
    final nunito = FontLoader('Nunito');
    for (final w in [300, 400, 600, 700, 800]) {
      nunito.addFont(
        File('assets/fonts/Nunito-$w.ttf')
            .readAsBytes()
            .then((b) => b.buffer.asByteData()),
      );
    }
    await nunito.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        File('$fonts/MaterialIcons-Regular.otf')
            .readAsBytes()
            .then((b) => b.buffer.asByteData()),
      );
    await icons.load();
  }

  final today = DateTime.now();
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final night = (null as DateTime?, null as int?);
  final day = tomorrow.add(const Duration(days: 4, hours: 13));
  final rain = tomorrow.add(const Duration(hours: 11));
  for (final (name, brightness, height, now, open, layout) in [
    ('nu', Brightness.dark, 915.0, night.$1, night.$2, Layout.sky),
    ('i-morgon-11', Brightness.light, 915.0, rain, null, Layout.sky),
    ('torsdag-13', Brightness.light, 915.0, day, null, Layout.sky),
    ('i-morgon-11-hela', Brightness.light, 2600.0, rain, 0, Layout.sky),
    // Ett dygn längre fram utfällt i förmiddag, eftermiddag, kväll, natt.
    ('perioder', Brightness.light, 1700.0, rain, 5, Layout.bentoGlass),
    ('detaljer', Brightness.light, 2600.0, rain, null, Layout.bentoGlass),
    (
      'julafton',
      Brightness.dark,
      915.0,
      DateTime(2026, 12, 24, 16),
      null,
      Layout.bentoGlass,
    ),
    (
      'fullmane',
      Brightness.dark,
      915.0,
      DateTime(2026, 10, 26, 20),
      null,
      Layout.bentoGlass,
    ),
    (
      'detaljer-16',
      Brightness.light,
      2600.0,
      tomorrow.add(const Duration(hours: 16)),
      null,
      Layout.bentoGlass,
    ),
    (
      'detaljer-20',
      Brightness.dark,
      2600.0,
      tomorrow.add(const Duration(hours: 20)),
      null,
      Layout.bentoGlass,
    ),
    // Gränssnitten bredvid varandra: dag med sol, regn och natt.
    (
      'layout-bento-pollenexempel',
      Brightness.light,
      1900.0,
      rain,
      null,
      Layout.bento,
    ),
    ('layout-bento-meny', Brightness.light, 915.0, day, null, Layout.bento),
    ('layout-bento-svept', Brightness.light, 915.0, rain, null, Layout.bento),
    // Första skärmen med glas, bild för bild (löven flyger framför rutorna).
    for (var f = 0; f < 60; f++)
      (
        'film-glas-${f.toString().padLeft(2, '0')}',
        Brightness.light,
        915.0,
        day,
        null,
        Layout.bentoGlass,
      ),
    // Första skärmen: bento mot bento med glas och figurer framför.
    for (final l in [Layout.bento, Layout.bentoGlass]) ...[
      ('forsta-${l.name}-sol', Brightness.light, 915.0, day, null, l),
      ('forsta-${l.name}-regn', Brightness.light, 915.0, rain, null, l),
      ('forsta-${l.name}-natt', Brightness.dark, 915.0, night.$1, null, l),
    ],
    for (final l in Layout.values) ...[
      ('layout-${l.name}-sol', Brightness.light, 1500.0, day, null, l),
      ('layout-${l.name}-regn', Brightness.light, 1500.0, rain, null, l),
      ('layout-${l.name}-natt', Brightness.dark, 1500.0, night.$1, null, l),
    ],
  ]) {
    testWidgets('bild $name', skip: dir == null, (tester) async {
      final skyTime = name.startsWith('film-')
          ? 20 + int.parse(name.substring(name.length - 2)) / 6
          : null;
      await tester.runAsync(() async {
        await loadFonts();
        await initializeDateFormatting();
      });
      // Fixturen (23 okt–2 nov 2026) flyttad till idag, som glasbilderna:
      // annars fanns inga timmar framåt efter november (TODO 2026-11-30).
      var raw = fixtureFromToday(
        File('test/fixtures/eskilstuna.json').readAsStringSync(),
      );
      if (name.startsWith('detaljer')) {
        // Fixturen är från innan fukten hämtades: lägg till en rå höstdag.
        final json = jsonDecode(raw) as Map<String, dynamic>;
        final hourly = json['hourly'] as Map<String, dynamic>;
        final n = (hourly['time'] as List).length;
        for (final m in models) {
          hourly['relative_humidity_2m_$m'] = List.filled(n, 88);
          hourly['dew_point_2m_$m'] = List.filled(n, 4.2);
        }
        raw = jsonEncode(json);
      }
      final forecast = Forecast.parse(raw, DateTime.now(), 59.38, 16.45);
      // Pixel 8 Pro: 412 dp bred.
      tester.view.physicalSize = Size(412 * 3, height * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: 'Nunito',
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF3B79D6),
                brightness: brightness,
              ),
            ),
            locale: Locale(Language.current),
            supportedLocales: [for (final l in Language.all) Locale(l)],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: HomePage(
              layout: layout,
              preview: forecast,
              previewPlace: 'Eskilstuna',
              previewNow: now,
              previewSkyTime: skyTime,
              // Pollen nu i oktober är noll; exemplet visar en vårdag.
              previewPollen: name.contains('pollen')
                  ? Pollen({
                      DateTime(rain.year, rain.month, rain.day): {
                        'birch_pollen': 450.0,
                        'alder_pollen': 40.0,
                        'grass_pollen': 4.0,
                      },
                    }, uvDemo(now ?? DateTime.now()))
                  : Pollen({}, uvDemo(now ?? DateTime.now())),
              openDay: open,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (name.contains('svept')) {
        // Regnradarns ruta kan skjuta timremsan under kanten: rulla fram den.
        await tester.scrollUntilVisible(
          find.byType(HorizonStrip),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        // Svep timremsan åt vänster: fler timmar fram.
        await tester.drag(
          find
              .descendant(
                of: find.byType(HorizonStrip).first,
                matching: find.byType(Scrollable),
              )
              .first,
          const Offset(-1400, 0),
        );
        await tester.pumpAndSettle();
      }
      if (name.contains('meny')) {
        await tester.tap(find.byIcon(Icons.menu_rounded));
        await tester.pumpAndSettle();
      }
      // Bildfilerna avkodas utanför testets låtsade tid: vänta in dem.
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        clipped(tester, boundary);
        final image = await boundary.toImage(pixelRatio: 3);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/vader-$name.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }

  testWidgets('bild dagikoner', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    const items = <(DayIcon, String)>[
      (DayIcon.tomte, 'God Jul!'),
      (DayIcon.fireworks, 'Gott nytt år!'),
      (DayIcon.heart, 'Alla hjärtans dag'),
      (DayIcon.semla, 'Fettisdagen'),
      (DayIcon.waffle, 'Våffeldagen'),
      (DayIcon.egg, 'Glad Påsk!'),
      (DayIcon.bonfire, 'Valborg'),
      (DayIcon.flower, 'Mors dag'),
      (DayIcon.flagSe, 'Nationaldagen'),
      (DayIcon.flagNo, '17. mai'),
      (DayIcon.flagDk, 'Grundlovsdag'),
      (DayIcon.flagFi, 'Itsenäisyyspäivä'),
      (DayIcon.balloon, 'Vappu'),
      (DayIcon.tart, 'Runebergstårta'),
      (DayIcon.duck, 'Mortensaften'),
      (DayIcon.maypole, 'Midsommar'),
      (DayIcon.bun, 'Kanelbullens dag'),
      (DayIcon.candle, 'Lucia, alla helgon'),
      (DayIcon.tie, 'Fars dag'),
      (DayIcon.advent, 'Advent'),
      (DayIcon.clock, 'Sommar-/vintertid'),
      (DayIcon.sun, 'Solstånd'),
      (DayIcon.meteor, 'Perseiderna'),
      (DayIcon.solarEclipse, 'Solförmörkelse'),
      (DayIcon.lunarEclipse, 'Månförmörkelse'),
      (DayIcon.snowflake, 'Första snön'),
      (DayIcon.frost, 'Första frosten'),
      (DayIcon.warm, 'Varmaste dagen'),
      (DayIcon.cold, 'Kallaste natten'),
    ];
    Widget grid(Color bg, Color ink) => Container(
      color: bg,
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 12,
        runSpacing: 16,
        children: [
          for (final (icon, text) in items)
            SizedBox(
              width: 112,
              child: Column(
                children: [
                  DayIconView(icon, size: 80),
                  const SizedBox(height: 6),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    tester.view.physicalSize = const Size(640 * 2, 1240 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              grid(const Color(0xFFF4F1EA), const Color(0xFF22304A)),
              Expanded(child: grid(const Color(0xFF1B2140), Colors.white)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      clipped(tester, boundary);
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/dagikoner.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });

  testWidgets('bild ikoner', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    const looks = [
      Look(Cover.clear, Fall.none),
      Look(Cover.partly, Fall.none),
      Look(Cover.mostly, Fall.none),
      Look(Cover.overcast, Fall.none),
      Look(Cover.partly, Fall.rain),
      Look(Cover.overcast, Fall.drizzle),
      Look(Cover.overcast, Fall.rain),
      Look(Cover.overcast, Fall.sleet),
      Look(Cover.overcast, Fall.snow),
      Look(Cover.partly, Fall.snow),
      Look(Cover.overcast, Fall.rain, thunder: true),
      Look(Cover.overcast, Fall.none, fog: true),
    ];
    Widget row(Color bg, bool night) => Container(
      color: bg,
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final l in looks)
            SizedBox(
              width: 96,
              child: Column(
                children: [
                  WeatherIcon(
                    Look(
                      l.cover,
                      l.fall,
                      night: night,
                      thunder: l.thunder,
                      fog: l.fog,
                    ),
                    size: 88,
                  ),
                  Text(
                    l.text,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: night ? Colors.white : const Color(0xFF22304A),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    tester.view.physicalSize = const Size(660 * 2, 1100 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              row(const Color(0xFF79B7E4), false),
              row(const Color(0xFFF7FAFD), false),
              row(const Color(0xFF1B2347), true),
              Container(
                color: const Color(0xFFF7FAFD),
                padding: const EdgeInsets.all(12),
                // Glyferna har blivit fler än en rad rymmer: radbryts.
                child: Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  children: [
                    for (final g in Glyph.values) GlyphIcon(g, size: 72),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      clipped(tester, boundary);
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/vader-ikoner.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });

  // Himlarna, stilla: en telefon per väder.
  final skies = [
    ('Sol', const Look(Cover.clear, Fall.none), 12),
    ('Klar natt', const Look(Cover.clear, Fall.none, night: true), 22),
    ('Moln', const Look(Cover.mostly, Fall.none), 12),
    ('Regn', const Look(Cover.overcast, Fall.rain), 12),
    ('Regn, natt', const Look(Cover.overcast, Fall.rain, night: true), 22),
    ('Snö', const Look(Cover.overcast, Fall.snow), 12),
    ('Åska', const Look(Cover.overcast, Fall.rain, thunder: true), 12),
    ('Dimma', const Look(Cover.overcast, Fall.none, fog: true), 12),
  ];
  final sun = SunTimes(DateTime(2026, 10, 24, 7), DateTime(2026, 10, 24, 17));
  Palette paletteFor(Look look, int hour) =>
      Palette.sky(look, DateTime(2026, 10, 24, hour), sun);

  Future<void> capture(
    WidgetTester tester,
    Widget child,
    Size size,
    String file,
  ) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Directionality(textDirection: TextDirection.ltr, child: child),
      ),
    );
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      clipped(tester, boundary);
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(file).writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  testWidgets('bild himlar', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    await capture(
      tester,
      Row(
        children: [
          for (final (name, look, hour) in skies)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: SizedBox(
                width: 200,
                height: 420,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: SkyBackground(
                        palette: paletteFor(look, hour),
                        look: look,
                        animate: false,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        name,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: paletteFor(look, hour).ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      const Size(8 * 206, 420),
      '$dir/vader-himlar.png',
    );
  });

  // Rörelsen: bilder var 1/12 sekund i 2,5 sekunder, för GIF.
  for (final (name, look, hour) in [
    skies[0],
    skies[2],
    skies[3],
    skies[4],
    skies[5],
    skies[6],
    skies[7],
    skies[1],
  ]) {
    testWidgets('bild rörelse $name', skip: dir == null, (tester) async {
      final slug = name.toLowerCase().replaceAll(RegExp('[^a-zåäö]+'), '-');
      for (var f = 0; f < 30; f++) {
        await capture(
          tester,
          SizedBox(
            width: 220,
            height: 440,
            child: SkyBackground(
              palette: paletteFor(look, hour),
              look: look,
              animate: false,
              // Åskan: börja strax före en blixt (var tolfte sekund);
              // natten strax före ett stjärnfall (var tjugofemte).
              stillAt:
                  (name == 'Åska'
                      ? 11.6
                      : name == 'Klar natt'
                      ? 24.6
                      : 5) +
                  f / 12,
            ),
          ),
          const Size(220, 440),
          '$dir/ram-$slug-${f.toString().padLeft(2, '0')}.png',
        );
      }
    });
  }

  testWidgets('bild månfaser', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    const look = Look(Cover.clear, Fall.none, night: true);
    await capture(
      tester,
      Row(
        children: [
          for (var i = 0; i < 8; i++)
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SkyBackground(
                      palette: paletteFor(look, 22),
                      look: look,
                      animate: false,
                      moonPhase: i / 8,
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        moonPhaseName(i / 8),
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      const Size(8 * 150, 150),
      '$dir/vader-manfaser.png',
    );
  });

  // Årstiderna ovanpå vädret.
  final seasons = [
    ('Höst', Season.autumn, const Look(Cover.partly, Fall.none), 12),
    ('Vinter', Season.winter, const Look(Cover.clear, Fall.none), 12),
    ('Vår', Season.spring, const Look(Cover.partly, Fall.none), 12),
    ('Sommar', Season.summer, const Look(Cover.clear, Fall.none), 12),
    (
      'Höst, natt',
      Season.autumn,
      const Look(Cover.clear, Fall.none, night: true),
      22,
    ),
    (
      'Vinter, snöfall',
      Season.winter,
      const Look(Cover.overcast, Fall.snow),
      12,
    ),
    (
      'Vinter, natt',
      Season.winter,
      const Look(Cover.clear, Fall.none, night: true),
      22,
    ),
  ];

  testWidgets('bild årstider', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    await capture(
      tester,
      Row(
        children: [
          for (final (name, season, look, hour) in seasons)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: SizedBox(
                width: 220,
                height: 460,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: SkyBackground(
                        palette: paletteFor(look, hour),
                        look: look,
                        animate: false,
                        season: season,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        name,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: paletteFor(look, hour).ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      Size(seasons.length * 226.0, 460),
      '$dir/vader-arstider.png',
    );
  });

  for (final (name, season, look, hour) in [
    seasons[0],
    seasons[2],
    seasons[3],
    seasons[1],
  ]) {
    testWidgets('bild årstid $name', skip: dir == null, (tester) async {
      final slug = name.toLowerCase().replaceAll(RegExp('[^a-zåäö]+'), '-');
      for (var f = 0; f < 36; f++) {
        await capture(
          tester,
          SizedBox(
            width: 220,
            height: 460,
            child: SkyBackground(
              palette: paletteFor(look, hour),
              look: look,
              animate: false,
              season: season,
              stillAt: 3 + f / 12,
            ),
          ),
          const Size(220, 460),
          '$dir/ram-arstid-$slug-${f.toString().padLeft(2, '0')}.png',
        );
      }
    });
  }

  // Våren i 45 sekunder i telefonens bredd: fåglarna på sina egna varv.
  testWidgets('bild vår lång', skip: dir == null, (tester) async {
    const look = Look(Cover.partly, Fall.none);
    for (var f = 0; f < 225; f++) {
      await capture(
        tester,
        SizedBox(
          width: 412,
          height: 600,
          child: SkyBackground(
            palette: paletteFor(look, 12),
            look: look,
            animate: false,
            season: Season.spring,
            stillAt: f / 5,
          ),
        ),
        const Size(412, 600),
        '$dir/lang-var-${f.toString().padLeft(3, '0')}.png',
      );
    }
  });

  // Glasvarianten i olika väder och årstider (vädret låtsas, eftersom
  // testdatan bara har en vecka i oktober).
  final noon = DateTime(today.year, today.month, today.day + 1, 13);
  final evening = DateTime(today.year, today.month, today.day + 1, 22);
  // Skymningshimlen strax före och efter solnedgången (Eskilstuna, oktober).
  final dusk = DateTime(today.year, today.month, today.day + 1, 15, 45);
  final afterDusk = DateTime(today.year, today.month, today.day + 1, 16, 40);
  // Gryningen strax före soluppgången (07:44 i november): README-bilden.
  final dawn = DateTime(today.year, today.month, today.day + 1, 7, 32);
  for (final (name, look, season, at, sky) in [
    (
      '01-sol-host',
      const Look(Cover.clear, Fall.none),
      Season.autumn,
      noon,
      14.0,
    ),
    (
      '02-sol-var',
      const Look(Cover.partly, Fall.none),
      Season.spring,
      noon,
      // Fågeln till höger om graderna, inte över dem (hemsidans vårhimmel).
      6.6,
    ),
    (
      '03-halvklart-sommar',
      const Look(Cover.partly, Fall.none),
      Season.summer,
      noon,
      14.0,
    ),
    (
      '04-mulet',
      const Look(Cover.overcast, Fall.none),
      Season.autumn,
      noon,
      14.0,
    ),
    (
      '05-regn',
      const Look(Cover.overcast, Fall.rain),
      Season.autumn,
      noon,
      14.0,
    ),
    (
      '06-aska',
      const Look(Cover.overcast, Fall.rain, thunder: true),
      Season.summer,
      noon,
      12.05,
    ),
    (
      '07-sno-vinter',
      const Look(Cover.overcast, Fall.snow),
      Season.winter,
      noon,
      14.0,
    ),
    (
      '08-dimma',
      const Look(Cover.overcast, Fall.none, fog: true),
      Season.autumn,
      noon,
      14.0,
    ),
    (
      '09-klar-natt',
      const Look(Cover.clear, Fall.none, night: true),
      Season.autumn,
      evening,
      14.0,
    ),
    (
      '10-regn-natt',
      const Look(Cover.overcast, Fall.rain, night: true),
      Season.autumn,
      evening,
      14.0,
    ),
    (
      '11-sol-morkt',
      const Look(Cover.partly, Fall.none),
      Season.autumn,
      noon,
      14.0,
    ),
    (
      '12-natt-ljust',
      const Look(Cover.clear, Fall.none, night: true),
      Season.autumn,
      evening,
      14.0,
    ),
    (
      '13-vagar-vinter',
      const Look(Cover.overcast, Fall.snow),
      Season.winter,
      noon,
      14.0,
    ),
    (
      '14-skymning-sol',
      const Look(Cover.clear, Fall.none),
      Season.autumn,
      dusk,
      14.0,
    ),
    (
      '15-skymning-mane',
      const Look(Cover.clear, Fall.none, night: true),
      Season.autumn,
      afterDusk,
      14.0,
    ),
    (
      '16-halvklart-gryning',
      const Look(Cover.partly, Fall.none),
      Season.autumn,
      dawn,
      14.0,
    ),
  ]) {
    // Regnradarn i två av bilderna: en skur om en kvart, och regn nu som
    // slutar om en knapp halvtimme.
    final radar = switch (name) {
      '03-halvklart-sommar' ||
      '16-halvklart-gryning' => [0.0, 0, 0, 0.3, 1.2, 2.8, 1.5, 0.4],
      '05-regn' => [1.8, 2.4, 3.1, 2.2, 1.0, 0.4],
      _ => null,
    };
    final nowcast = radar == null
        ? null
        : Nowcast(at, [
            for (var i = 0; i < 24; i++)
              (
                at.add(Duration(minutes: 5 * i)),
                i < radar.length ? radar[i].toDouble() : 0.0,
              ),
          ], temperature: 10);
    // Danska, norska och finska bilder: en ort i landet och varningar från
    // dess vädertjänst på dess språk (rubrikerna som Workerns
    // SECTION_TITLES), och inget vägväder (Trafikverket, bara Sverige).
    final local = _localPictures[lang];
    // Vägvädret med påhittad halka i vinterbilden.
    final roads = name.contains('vagar') && local == null
        ? RoadReport(
            [
              RoadStretch(
                road: 'Väg 56',
                place: 'Kvicksund – Eskilstuna',
                code: 3,
                text: 'Mycket besvärligt',
                cause: 'Snöfall',
                since: at.subtract(const Duration(hours: 2, minutes: 9)),
              ),
              RoadStretch(
                road: 'E20',
                place: 'Eskilstuna – Kungsör',
                code: 2,
                text: 'Besvärligt (risk för)',
                warning: 'Halka',
              ),
              // Som Trafikverket skrev dem 2026-11-02: vänds från orten.
              for (final (road, place) in [
                ('Väg 56', 'Kungsör – Stora Sundby'),
                ('E20', 'Strängnäs – Eskilstuna'),
                ('Väg 230', 'Torshälla – Eskilstuna'),
                ('Väg 53', 'Malmköping – Eskilstuna'),
              ])
                RoadStretch(
                  road: road,
                  place: place,
                  code: 2,
                  text: 'Besvärligt (risk för)',
                  warning: 'Risk för halka',
                  cause: 'Frost, Dimma',
                ),
            ],
            [
              RoadStation(
                name: 'Höksta',
                km: 6,
                air: 0.6,
                surface: -1.2,
                dewpoint: -0.4,
                wet: true,
                snow: true,
              ),
            ],
          )
        : null;
    // SMHI-varningar med påhittad text: gul för snö i vinterbilden, orange
    // för vind i den mörka. På engelska med SMHI:s engelska rubriker och
    // länsnamn (som i test/fixtures/smhi_varningar.json).
    // SMHI har bara svenska och engelska: appen visar engelskan på alla
    // språk utom svenska (smhiLanguage), så bilderna gör det också.
    final en = smhiLanguage(lang ?? 'sv') == 'en';
    final area = en ? 'Södermanland County' : 'Södermanlands län';
    final warnings = local != null
        ? _localWarnings(local, name, at)
        : switch (name) {
            '13-vagar-vinter' => [
              Warning(
                id: '1',
                level: WarningLevel.yellow,
                event: en ? 'Snowfall' : 'Snöfall',
                area: area,
                start: at.subtract(const Duration(hours: 2)),
                end: at.add(const Duration(hours: 20)),
                sections: [
                  (
                    'HAPPENS',
                    en ? 'What happens?' : 'Vad händer?',
                    en
                        ? 'Snow during the afternoon and evening, 10–15 cm. Roads '
                              'will be slippery and traffic may come to a standstill.'
                        : 'Under eftermiddagen och kvällen snöar det, 10–15 cm. Det '
                              'blir halt på vägarna och kan bli stopp i trafiken.',
                  ),
                  (
                    'AFFECT',
                    en ? 'What should I think about?' : 'Vad ska jag tänka på?',
                    en
                        ? 'Plan for longer travel times and take it easy on the '
                              'roads. Public transport may be delayed.'
                        : 'Planera för längre restid och ta det lugnt på vägarna. '
                              'Kollektivtrafiken kan bli försenad.',
                  ),
                  ('WHERE', en ? 'Where?' : 'Var?', '$area.'),
                ],
              ),
            ],
            '11-sol-morkt' => [
              Warning(
                id: '2',
                level: WarningLevel.orange,
                event: en ? 'Very strong wind' : 'Mycket hård vind',
                area: area,
                start: at.add(const Duration(hours: 5)),
                end: at.add(const Duration(hours: 12)),
                sections: [
                  (
                    'HAPPENS',
                    en ? 'What happens?' : 'Vad händer?',
                    en
                        ? 'This evening the wind rises to storm force in gusts, '
                              '25–30 m/s. Trees may fall and power cuts are likely.'
                        : 'I kväll ökar vinden till storm i byarna, 25–30 m/s. '
                              'Träd kan blåsa omkull och det kan bli strömavbrott.',
                  ),
                  (
                    'AFFECT',
                    en ? 'What should I think about?' : 'Vad ska jag tänka på?',
                    en
                        ? 'Secure loose objects such as garden furniture and '
                              'trampolines. Stay out of the forest and expect '
                              'delays to trains and ferries.'
                        : 'Säkra lösa föremål som utemöbler och studsmattor. '
                              'Undvik skogen och räkna med förseningar för tåg och '
                              'färjor.',
                  ),
                  (
                    'WHERE',
                    en ? 'Where?' : 'Var?',
                    en
                        ? 'Södermanland County, mainly along the coast.'
                        : 'Södermanlands län, främst längs kusten.',
                  ),
                ],
              ),
            ],
            _ => null,
          };
    testWidgets('bild glas $name', skip: dir == null, (tester) async {
      // Inställningen Ljust/mörkt för rutorna i två av bilderna.
      AppSettings.notifier.value = AppSettings(
        appearance: name.endsWith('morkt')
            ? Appearance.dark
            : name.endsWith('ljust')
            ? Appearance.light
            : Appearance.sky,
      );
      addTearDown(() => AppSettings.notifier.value = const AppSettings());
      await tester.runAsync(() async {
        await loadFonts();
        await initializeDateFormatting();
      });
      // Testdatan flyttad till i dag och anpassad till vädret i bilden, så
      // att himlen, texten, timraden och dygnen stämmer med varandra.
      final forecast = Forecast.parse(
        fixtureFor(
          fixtureFromToday(
            File('test/fixtures/eskilstuna.json').readAsStringSync(),
          ),
          look,
          season,
        ),
        // "Uppdaterad" strax före bildens klockslag, inte när testet körs.
        at.subtract(const Duration(minutes: 4)),
        59.38,
        16.45,
      );
      tester.view.physicalSize = const Size(412 * 3, 915 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Nunito'),
            locale: Locale(Language.current),
            supportedLocales: [for (final l in Language.all) Locale(l)],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: HomePage(
              layout: Layout.bentoGlass,
              preview: forecast,
              previewPlace: local?.place ?? 'Eskilstuna',
              previewNow: at,
              previewLook: Look(
                look.cover,
                look.fall,
                night: look.night,
                thunder: look.thunder,
                fog: look.fog,
              ),
              previewSeason: season,
              previewSkyTime: sky,
              // Vårdagen med pollen (björk, al, gräs) för pollenbladet på
              // hemsidan; de andra bilderna utan, som utanför säsongen.
              previewPollen: Pollen(
                name == '02-sol-var'
                    ? {
                        for (final (i, birch, alder, grass) in const [
                          (0, 450.0, 40.0, 4.0),
                          (1, 1200.0, 25.0, 8.0),
                          (2, 300.0, 12.0, 35.0),
                        ])
                          DateTime(at.year, at.month, at.day + i): {
                            'birch_pollen': birch,
                            'alder_pollen': alder,
                            'grass_pollen': grass,
                          },
                      }
                    : {},
                uvFor(look, season),
              ),
              previewNowcast: nowcast,
              previewRoads: roads,
              previewWarnings: warnings,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> shot(String file) => tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        clipped(tester, boundary);
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/$file.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await shot('glas-$name');
      // Rutorna (vind, UV, sol och måne …) längre ner, för hemsidan.
      if (name == '01-sol-host') {
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -1150),
        );
        await tester.pumpAndSettle();
        await shot('glas-$name-rutor');
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 1150));
        await tester.pumpAndSettle();
      }
      // Pollen per dygn efter ett tryck på pollenrutan, för hemsidan.
      if (name == '02-sol-var') {
        final tile = find.text(tr.pollen);
        await tester.scrollUntilVisible(
          tile,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(tile.first);
        await tester.pumpAndSettle();
        await shot('glas-$name-pollen');
      }
      // Hela varningen efter ett tryck på rutan.
      if (warnings != null) {
        await tester.tap(find.text(tr.readMore));
        await tester.pumpAndSettle();
        await shot('glas-$name-varning');
      }
      // Alla vägsträckor efter ett tryck på "+ n sträckor till".
      if (roads != null && roads.stretches.length > 3) {
        if (warnings != null) {
          await tester.tapAt(const Offset(20, 40));
          await tester.pumpAndSettle();
        }
        // "+ 4 sträckor till" på alla språk.
        final more = find.textContaining(RegExp(r'^\+ \d'));
        await tester.ensureVisible(more);
        await tester.pumpAndSettle();
        await shot('glas-$name-vagar');
        await tester.tap(more);
        await tester.pumpAndSettle();
        await shot('glas-$name-vagar-blad');
      }
    });
  }

  // Appikonen: förgrund (sol bakom moln, inom den säkra zonen 66 %) och
  // bakgrund (himmel) för en adaptiv ikon, plus en vanlig ikon för äldre
  // Android. Skalas till varje täthet med magick efteråt.
  // Inställningarna med låtsade värden från Android-sidan.
  for (final (page, name, dark) in [
    for (final page in ['installningar', 'notiser', 'startsidan', 'favoriter'])
      for (final (name, dark) in [('ljus', false), ('mork', true)])
        (page, name, dark),
  ]) {
    testWidgets('bild $page $name', skip: dir == null, (tester) async {
      await tester.runAsync(loadFonts);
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
      // Följ med i bakgrunden av: raden längst ner på Notiser syns.
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('vader/position'),
        (call) async => call.method == 'follow' ? false : null,
      );
      tester.view.physicalSize = const Size(412 * 3, 1640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      // Startsidans rutor: en dold, så att det syns hur en dold ruta ser ut.
      if (page == 'startsidan') {
        final before = AppSettings.current;
        AppSettings.notifier.value = before.copyWith(
          hiddenTiles: {HomeTile.models},
        );
        addTearDown(() => AppSettings.notifier.value = before);
      }
      if (page == 'favoriter') {
        final before = AppSettings.current;
        AppSettings.notifier.value = before.copyWith(
          favourites: {Favourite.sun, Favourite.cold, Favourite.snow},
        );
        addTearDown(() => AppSettings.notifier.value = before);
      }
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Nunito'),
            home: switch (page) {
              'notiser' => NotificationsPage(
                sky: Palette(
                  skyTop: Colors.black,
                  skyBottom: Colors.black,
                  dark: dark,
                ),
              ),
              'favoriter' => FavouritesPage(
                sky: Palette(
                  skyTop: Colors.black,
                  skyBottom: Colors.black,
                  dark: dark,
                ),
              ),
              'startsidan' => HomeTilesPage(
                sky: Palette(
                  skyTop: Colors.black,
                  skyBottom: Colors.black,
                  dark: dark,
                ),
              ),
              _ => SettingsPage(
                sky: Palette(
                  skyTop: Colors.black,
                  skyBottom: Colors.black,
                  dark: dark,
                ),
              ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Notisinställningarna läses asynkront (kanalen ovan): vänta in dem,
      // annars blev rubriken Notiser tom i bilden.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        clipped(tester, boundary);
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/$page-$name.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }

  // Timvyerna (rutorna Vind, Nederbörd …), mörka; med SCREENSHOT_CLOCK=12
  // syns att timkolumnen klarar "12 PM".
  for (final kind in Hourly.values) {
    testWidgets('bild timvy ${kind.name}', skip: dir == null, (tester) async {
      await tester.runAsync(loadFonts);
      await initializeDateFormatting();
      final raw = File('test/fixtures/eskilstuna.json').readAsStringSync();
      final forecast = Forecast.parse(raw, DateTime.now(), 59.38, 16.45);
      final from = forecast.hours[30].time;
      final hours = forecast.hours
          .where((h) => !h.time.isBefore(from))
          .take(24)
          .toList();
      tester.view.physicalSize = const Size(412 * 3, 915 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Nunito'),
            home: Builder(
              builder: (c) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => showHourly(
                    c,
                    kind,
                    hours,
                    Palette(
                      skyTop: Colors.black,
                      skyBottom: Colors.black,
                      dark: true,
                    ),
                    uv: {
                      for (final h in hours)
                        DateTime(
                          h.time.year,
                          h.time.month,
                          h.time.day,
                          h.time.hour,
                        ): h.time.hour >= 8 && h.time.hour < 17
                            ? 2.5
                            : 0,
                    },
                  ),
                );
                return const Scaffold(backgroundColor: Color(0xFF12172C));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        clipped(tester, boundary);
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/timvy-${kind.name}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }

  // Kalendern bakom Sol och måne, ljus och mörk, i Eskilstuna och i
  // Kiruna (mörkertid).
  for (final (name, lat, lon, dark) in [
    ('ljus', 59.37, 16.51, false),
    ('mork', 59.37, 16.51, true),
    ('kiruna', 67.86, 20.23, true),
  ]) {
    testWidgets('bild solkalender $name', skip: dir == null, (tester) async {
      await tester.runAsync(loadFonts);
      await initializeDateFormatting();
      tester.view.physicalSize = const Size(412 * 3, 915 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Nunito'),
            home: Builder(
              builder: (c) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => showSunCalendar(
                    c,
                    DateTime(2026, 12, 9, 20),
                    Palette(
                      skyTop: dark ? Colors.black : const Color(0xFF5DB2EE),
                      skyBottom: dark ? Colors.black : const Color(0xFFFDE5C9),
                      dark: dark,
                    ),
                    lat: lat,
                    lon: lon,
                  ),
                );
                return Scaffold(
                  backgroundColor: dark
                      ? const Color(0xFF12172C)
                      : const Color(0xFF5DB2EE),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        clipped(tester, boundary);
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/solkalender-$name.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }

  // Rutorna "Nytt i" (två versioner sedan sist) och "Ny version finns".
  for (final (name, dialog) in [
    (
      'nytt',
      (BuildContext c) => showWhatsNew(
        c,
        parseChangelog(File('assets/CHANGELOG.md').readAsStringSync())
            .take(2)
            .toList(),
      ),
    ),
    (
      'uppdatering',
      (BuildContext c) => showUpdate(c, const NewVersion('1.3.0-alpha')),
    ),
  ]) {
    testWidgets('bild $name', skip: dir == null, (tester) async {
      await tester.runAsync(loadFonts);
      await initializeDateFormatting();
      tester.view.physicalSize = const Size(412 * 3, 915 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: 'Nunito',
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF3B79D6),
              ),
            ),
            home: Builder(
              builder: (c) {
                WidgetsBinding.instance.addPostFrameCallback((_) => dialog(c));
                return const Scaffold(backgroundColor: Color(0xFF79B7E4));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        clipped(tester, boundary);
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }

  // Välkomsten, sida för sida (himlen rör sig, så pump i stället för
  // pumpAndSettle).
  testWidgets('bild valkomst', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    await initializeDateFormatting();
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: 'Nunito',
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF3B79D6),
            ),
          ),
          home: const WelcomePage(),
        ),
      ),
    );
    for (var page = 1; page <= 3; page++) {
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        clipped(tester, boundary);
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/valkomst-$page.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pump(const Duration(seconds: 1));
    }
  });

  // Appikonens bilder (scripts/appikon.py sorterar in dem): Androids lager,
  // den gamla ikonen, iPhone, sidan Om appen och README-rubriken.
  testWidgets('bild appikon export', skip: dir == null, (tester) async {
    // Den mörka ikonen har samma förgrund; bara himlen och den gamla ikonen
    // behövs (bg-dark, legacy-dark).
    final out = Directory('$dir/appikon')..createSync(recursive: true);
    Widget layer(double size, {required bool bg, bool dark = false}) =>
        SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _Framed(
              appIconPainter(
                dark: dark,
                background: bg,
                foreground: !bg,
                bleed: bg,
              ),
              inset: size / 6,
            ),
          ),
        );
    for (final (name, px) in [
      ('mdpi', 108.0),
      ('hdpi', 162.0),
      ('xhdpi', 216.0),
      ('xxhdpi', 324.0),
      ('xxxhdpi', 432.0),
    ]) {
      await capture(
        tester,
        layer(px / 2, bg: true),
        Size(px / 2, px / 2),
        '${out.path}/bg-$name.png',
      );
      await capture(
        tester,
        layer(px / 2, bg: false),
        Size(px / 2, px / 2),
        '${out.path}/fg-$name.png',
      );
      await capture(
        tester,
        layer(px / 2, bg: true, dark: true),
        Size(px / 2, px / 2),
        '${out.path}/bg-dark-$name.png',
      );
    }
    for (final (name, px) in [
      ('mdpi', 48.0),
      ('hdpi', 72.0),
      ('xhdpi', 96.0),
      ('xxhdpi', 144.0),
      ('xxxhdpi', 192.0),
    ]) {
      for (final (dark, file) in [(false, 'legacy'), (true, 'legacy-dark')]) {
        await capture(
          tester,
          ClipRRect(
            borderRadius: BorderRadius.circular(px / 2 * 0.23),
            child: SizedBox.square(
              dimension: px / 2,
              child: CustomPaint(painter: appIconPainter(dark: dark)),
            ),
          ),
          Size(px / 2, px / 2),
          '${out.path}/$file-$name.png',
        );
      }
    }
    // Play-butikens ikon, 512 × 512: hel kvadrat utan egen kant eller rundade
    // hörn (Play rundar själv), som ikonen på telefonen.
    await capture(
      tester,
      SizedBox.square(
        dimension: 256,
        child: CustomPaint(painter: appIconPainter()),
      ),
      const Size(256, 256),
      '${out.path}/play-512.png',
    );
    // Rundad ruta med kant och genomskinliga hörn: sidan Om appen och
    // README-rubriken.
    Widget framed(double size) => ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2237),
      child: Container(
        width: size,
        height: size,
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.2237),
          border: Border.all(
            color: const Color(0xFF3D6A96),
            width: size * 0.035,
          ),
        ),
        child: CustomPaint(painter: appIconPainter()),
      ),
    );
    await capture(
      tester,
      framed(96),
      const Size(96, 96),
      '${out.path}/om-appen.png',
    );
    await tester.runAsync(loadFonts);
    for (final (name, ink) in [
      ('light', Color(0xFF22304A)),
      ('dark', Color(0xFFE6EDF6)),
    ]) {
      await capture(
        tester,
        SizedBox(
          width: 320,
          height: 236,
          child: Column(
            children: [
              framed(160),
              const SizedBox(height: 12),
              Text(
                'Himla Väder',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  color: ink,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const Size(320, 236),
        '${out.path}/readme-$name.png',
      );
    }
    // iPhone: hel ruta (iOS rundar själv) med kant längs iOS-formen.
    for (final px in [
      20,
      29,
      40,
      58,
      60,
      76,
      80,
      87,
      120,
      152,
      167,
      180,
      1024,
    ]) {
      final size = px / 2;
      await capture(
        tester,
        Container(
          width: size,
          height: size,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.2237),
            border: Border.all(
              color: const Color(0xFF3D6A96),
              width: size * 0.035,
            ),
          ),
          child: CustomPaint(painter: appIconPainter()),
        ),
        Size(size, size),
        '${out.path}/ios-$px.png',
      );
    }
  });

  // Sidan Om appen med ikonen.
  testWidgets('bild om appen', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    tester.view.physicalSize = const Size(412 * 3, 1500 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Nunito'),
          home: const AboutPage(
            sky: Palette(
              skyTop: Color(0xFF5DB2EE),
              skyBottom: Color(0xFFFDE5C9),
              dark: false,
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/om-appen.png'),
        key.currentContext!,
      );
    });
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      clipped(tester, boundary);
      final image = await boundary.toImage(pixelRatio: 1);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/om-appen.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });

  // Sidan Platser med några sparade platser.
  testWidgets('bild platser', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    Places.notifier.value = const Places([
      SavedPlace('Hem', 59.37, 16.51, detail: 'Eskilstuna'),
      SavedPlace('Stugan', 60.1, 15.2, detail: 'Dalarnas län, Sverige'),
      SavedPlace('Jobb', 59.33, 18.07, detail: 'Stockholm'),
    ], 1);
    addTearDown(() => Places.notifier.value = const Places([], null));
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'Nunito'),
          home: const PlacesPage(
            sky: Palette(
              skyTop: Color(0xFF5DB2EE),
              skyBottom: Color(0xFFFDE5C9),
              dark: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      clipped(tester, boundary);
      final image = await boundary.toImage(pixelRatio: 1);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/platser.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });

  // Tips-rutan med ett tips av varje slag, ljust och mörkt.
  testWidgets('bild tips', skip: dir == null, (tester) async {
    await tester.runAsync(loadFonts);
    final until = DateTime(2026, 12, 31);
    final tips = [
      Tip(
        'a',
        TipKind.car,
        tr.tipWinterTyres('frost', tr.tipWhen('tonight', '')),
        until,
      ),
      Tip('b', TipKind.garden, tr.tipPruneSpring, until),
      Tip('c', TipKind.aurora, tr.tipAurora(5), until),
      Tip('d', TipKind.mushroom, tr.tipMushrooms(24), until),
    ];
    Widget tile(bool dark) {
      final p = Palette(
        skyTop: Colors.black,
        skyBottom: Colors.black,
        dark: dark,
      );
      return Container(
        width: 384,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1A2236) : const Color(0xFFEFF7E8),
          borderRadius: BorderRadius.circular(24),
        ),
        child: TipsTile(tips, p),
      );
    }

    await capture(
      tester,
      Material(
        type: MaterialType.transparency,
        child: Container(
          color: const Color(0xFF8FB8E0),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [tile(false), const SizedBox(width: 14), tile(true)],
          ),
        ),
      ),
      // Högre i större text: rutan växer med texten i appen.
      Size(810, 540 * max(1.0, scale ?? 1.0)),
      '$dir/tips.png',
    );
  });

  // Tipsens symboler en och en på genomskinlig bakgrund, 144 px, för
  // hemsidans tipsrutor (site/static/img/ikoner/tips-*.webp).
  for (final (name, glyph) in [
    ('dack', Glyph.tyre),
    ('apple', Glyph.apple),
    ('norrsken', Glyph.aurora),
    ('svamp', Glyph.mushroom),
  ]) {
    testWidgets('bild tipsikon $name', skip: dir == null, (tester) async {
      await capture(
        tester,
        Center(child: GlyphIcon(glyph, size: 72)),
        const Size(72, 72),
        '$dir/tips-$name.png',
      );
    });
  }

  // Bladet Känns som med ett blåsigt dygn, ljust och mörkt, i stor text
  // (som på Pixeln).
  for (final (name, dark) in [('ljust', false), ('morkt', true)]) {
    testWidgets('bild kanns som $name', skip: dir == null, (tester) async {
      await tester.runAsync(loadFonts);
      await tester.runAsync(() => initializeDateFormatting('sv'));
      tester.view.physicalSize = const Size(412 * 2, 900 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final start = DateTime(2026, 10, 29, 15);
      final hours = [
        for (var i = 0; i < 24; i++)
          () {
            // Eftermiddag 9°, natt ner mot 1°, blåsten avtar mot natten
            // och friskar i på morgonen.
            final t = 5 + 4 * cos((i + 1) * pi / 12);
            final w = 3 + 5 * (0.5 + 0.5 * cos(i * pi / 9)).toDouble();
            return Hour(
              time: start.add(Duration(hours: i)),
              models: 10,
              temperature: t,
              tempLow: t - 1,
              tempHigh: t + 1,
              precipitation: 0,
              rainChance: 0.1,
              wind: w,
              gusts: w * 1.6,
              windFrom: 230,
              cloud: 0.6,
              snowShare: 0,
              humidity: 80,
            );
          }(),
      ];
      final p = Palette(
        skyTop: const Color(0xFF5DB2EE),
        skyBottom: const Color(0xFFFDE5C9),
        dark: dark,
      );
      final key = GlobalKey();
      late BuildContext ctx;
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Nunito'),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: Builder(
              builder: (context) {
                ctx = context;
                return Container(
                  color: dark
                      ? const Color(0xFF152040)
                      : const Color(0xFF8FC4EE),
                );
              },
            ),
          ),
        ),
      );
      showHourly(ctx, Hourly.feelsLike, hours, p);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        clipped(tester, boundary);
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/kanns-som-$name.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }

  // Väderikonerna till widgetbilderna (scripts/widgetbilder/ikoner, 288 px).
  testWidgets('bild widgetikoner', skip: dir == null, (tester) async {
    final out = Directory('$dir/widgetikoner')..createSync(recursive: true);
    for (final (name, look) in const [
      ('sun', Look(Cover.partly, Fall.none)),
      ('moon', Look(Cover.partly, Fall.none, night: true)),
      ('rain', Look(Cover.overcast, Fall.rain)),
      ('dayrain', Look(Cover.mostly, Fall.rain)),
    ]) {
      await capture(
        tester,
        WeatherIcon(look, size: 144),
        const Size(144, 144),
        '${out.path}/$name.png',
      );
    }
  });

  testWidgets('bild appikon', skip: dir == null, (tester) async {
    const sky = BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF5DB2EE), Color(0xFFFDE5C9)],
      ),
    );
    const look = Look(Cover.partly, Fall.none);
    await capture(
      tester,
      const SizedBox.square(
        dimension: 512,
        child: DecoratedBox(decoration: sky),
      ),
      const Size(512, 512),
      '$dir/ikon-bakgrund.png',
    );
    await capture(
      tester,
      const SizedBox.square(
        dimension: 512,
        child: Center(child: WeatherIcon(look, size: 300)),
      ),
      const Size(512, 512),
      '$dir/ikon-forgrund.png',
    );
    await capture(
      tester,
      SizedBox.square(
        dimension: 512,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(112),
          child: const DecoratedBox(
            decoration: sky,
            child: Center(child: WeatherIcon(look, size: 400)),
          ),
        ),
      ),
      const Size(512, 512),
      '$dir/ikon-vanlig.png',
    );
  });
}

/// UV-index för exemplen: en solig dag med topp runt 4 kl. 13, i dag och
/// imorgon.
Map<DateTime, double> uvDemo(DateTime now) => {
  for (final d in [0, 1])
    for (var h = 6; h <= 19; h++)
      DateTime(now.year, now.month, now.day + d, h):
          4.2 * exp(-(h - 13) * (h - 13) / 8),
};

/// Ritar [inner] med 100-rutan inflyttad [inset] från kanterna (Androids
/// synliga del av ett 108 dp-lager är mitten 72 dp).
class _Framed extends CustomPainter {
  _Framed(this.inner, {required this.inset});

  final CustomPainter inner;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(inset, inset);
    inner.paint(canvas, Size.square(size.width - 2 * inset));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Framed old) => true;
}

/// Skriver ut texterna i [root] som kapas eller tonas bort ("…", en rad som
/// inte räcker), för språkkollen. Ibland med flit (en hopfälld text med "Läs
/// mer"), så testet fäller inte på dem.
void clipped(WidgetTester tester, RenderObject root) {
  final found = <String>{};
  void visit(RenderObject o) {
    if (o is RenderParagraph) {
      final full = o.getMaxIntrinsicWidth(double.infinity);
      final oneLine = o.maxLines == 1 || !o.softWrap;
      if (o.didExceedMaxLines || (oneLine && full > o.size.width + 0.5)) {
        found.add(
          '"${o.text.toPlainText()}" '
          '(${full.round()} > ${o.size.width.round()})',
        );
      }
    }
    o.visitChildren(visit);
  }

  visit(root);
  final lang = Platform.environment['SCREENSHOT_LANG'] ?? Language.current;
  for (final text in found) {
    // ignore: avoid_print
    print('KLIPPT [$lang] ${tester.testDescription}: $text');
  }
}

/// Testdatan (en vecka i oktober) flyttad så att den börjar i går: varje
/// klockslag lika många dygn framåt (som kalenderdagar, så att sommartiden
/// inte flyttar timmarna). Utan det är alla timmar passerade och timraden
/// och dygnen tomma i bilderna.
String fixtureFromToday(String raw) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final hourly = json['hourly'] as Map<String, dynamic>;
  final times = (hourly['time'] as List).cast<String>();
  final first = DateTime.parse(times.first);
  final now = DateTime.now();
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day - 1,
  ).difference(DateTime.utc(first.year, first.month, first.day)).inDays;
  String two(int n) => n.toString().padLeft(2, '0');
  hourly['time'] = [
    for (final t in times)
      () {
        final d = DateTime.parse(t);
        final m = DateTime(d.year, d.month, d.day + days, d.hour, d.minute);
        return '${m.year}-${two(m.month)}-${two(m.day)}T${two(m.hour)}:${two(m.minute)}';
      }(),
  ];
  return jsonEncode(json);
}

/// Testdatan (en regnig och blåsig oktobervecka) ändrad så att den stämmer
/// med vädret i bilden: uppehåll och lite vind när himlen är klar eller
/// halvklar, tätt molntäcke när det är mulet, snö i stället för regn när
/// det snöar, och temperaturen efter årstiden. Regnbilderna behåller regnet.
String fixtureFor(String raw, Look look, Season season) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final hourly = json['hourly'] as Map<String, dynamic>;
  final shift = switch (season) {
    Season.summer => 11.0,
    Season.spring => 3.0,
    Season.winter => -10.0,
    _ => 0.0,
  };
  final dry = look.fall == Fall.none;
  final cloud = switch (look.cover) {
    Cover.clear => 5,
    Cover.partly => 40,
    _ => 95,
  };
  List<Object?> map(String key, Object? Function(num v) f) => [
    for (final v in hourly[key] as List) v == null ? null : f(v as num),
  ];
  // Fukten fanns inte när testdatan hämtades: en rimlig höstdag.
  final n = (hourly['time'] as List).length;
  for (final m in models) {
    hourly.putIfAbsent(
      'relative_humidity_2m_$m',
      () => List.filled(n, dry ? 68 : 92),
    );
    hourly.putIfAbsent('dew_point_2m_$m', () => List.filled(n, 3.5));
  }
  for (final key in hourly.keys.toList()) {
    if (key.startsWith('temperature_2m_')) {
      hourly[key] = map(key, (v) => v + shift);
    } else if (key.startsWith('cloud_cover_')) {
      hourly[key] = map(key, (v) => dry ? cloud : v);
    } else if (key.startsWith('precipitation_')) {
      hourly[key] = map(key, (v) => dry ? 0 : v);
    } else if (key.startsWith('snowfall_')) {
      final rain = key.replaceFirst('snowfall_', 'precipitation_');
      hourly[key] = look.fall == Fall.snow
          ? [
              for (final v in hourly[rain] as List)
                v == null ? null : (v as num) * 0.7,
            ]
          : map(key, (v) => 0);
    } else if (dry && key.startsWith('wind_')) {
      if (!key.startsWith('wind_direction')) {
        hourly[key] = map(key, (v) => v * 0.35);
      }
    }
  }
  return jsonEncode(json);
}

/// UV-index per timme i dag för bilderna med sol: en båge kring middagen,
/// högre på sommaren. Tom för mulet, nederbörd och natt.
Map<DateTime, double> uvFor(Look look, Season season) {
  if (look.night || look.fall != Fall.none || look.cover == Cover.overcast) {
    return const {};
  }
  final peak = switch (season) {
    Season.summer => 6.0,
    Season.spring => 4.0,
    Season.winter => 0.5,
    _ => 2.0,
  };
  final now = DateTime.now();
  return {
    for (var h = 0; h < 24; h++)
      DateTime(now.year, now.month, now.day, h): max(
        0,
        peak * cos((h - 13) / 12 * pi * 1.6),
      ).toDouble(),
  };
}

/// Ort och varningar för skärmbilderna på danska, norska och finska.
typedef _Local = ({
  String place,
  String source,
  String area,
  String happens,
  String advice,
  String snow,
  String snowText,
  String snowAdvice,
  String wind,
  String windText,
  String windAdvice,
});

const _localPictures = <String, _Local>{
  'da': (
    place: 'København',
    source: 'DMI',
    area: 'København og Nordsjælland',
    happens: 'Hvad sker der?',
    advice: 'Hvad skal jeg være opmærksom på?',
    snow: 'Kraftigt snefald',
    snowText:
        'Sne i eftermiddag og i aften, 10–15 cm. Vejene bliver glatte, og '
        'trafikken kan gå i stå.',
    snowAdvice:
        'Regn med længere rejsetid, og kør forsigtigt. Den kollektive '
        'trafik kan blive forsinket.',
    wind: 'Kraftig vind',
    windText:
        'I aften tiltager vinden til storm i stødene, 25–30 m/s. Træer kan '
        'vælte, og der kan komme strømafbrydelser.',
    windAdvice:
        'Fastgør løse genstande som havemøbler og trampoliner. Hold dig ude '
        'af skoven, og regn med forsinkelser på tog og færger.',
  ),
  'nb': (
    place: 'Oslo',
    source: 'MET Norway',
    area: 'Oslo',
    happens: 'Hva skjer?',
    advice: 'Hva bør jeg tenke på?',
    snow: 'Snø',
    snowText:
        'Snø i ettermiddag og i kveld, 10–15 cm. Veiene blir glatte, og '
        'trafikken kan stoppe opp.',
    snowAdvice:
        'Beregn lengre reisetid og kjør forsiktig. Kollektivtrafikken kan '
        'bli forsinket.',
    wind: 'Kraftige vindkast',
    windText:
        'I kveld øker vinden til storm i kastene, 25–30 m/s. Trær kan blåse '
        'ned, og det kan bli strømbrudd.',
    windAdvice:
        'Sikre løse gjenstander som hagemøbler og trampoliner. Hold deg unna '
        'skogen og regn med forsinkelser for tog og ferger.',
  ),
  'fi': (
    place: 'Helsinki',
    source: 'FMI',
    area: 'Helsinki',
    happens: 'Mitä tapahtuu?',
    advice: 'Mihin kannattaa varautua?',
    snow: 'Runsas lumisade',
    snowText:
        'Iltapäivällä ja illalla sataa lunta 10–15 cm. Tiet ovat liukkaita, '
        'ja liikenne voi pysähtyä.',
    snowAdvice:
        'Varaa matkoihin lisää aikaa ja aja varovasti. Joukkoliikenne voi '
        'myöhästyä.',
    wind: 'Kova tuuli',
    windText:
        'Illalla tuuli voimistuu puuskissa myrskylukemiin, 25–30 m/s. Puita '
        'voi kaatua ja sähkökatkot ovat todennäköisiä.',
    windAdvice:
        'Kiinnitä irtotavarat, kuten puutarhakalusteet ja trampoliinit. '
        'Vältä metsää ja varaudu junien ja lauttojen myöhästymisiin.',
  ),
};

/// Samma två varningar som i de svenska bilderna (gul snö, orange vind),
/// från landets vädertjänst.
List<Warning>? _localWarnings(_Local l, String name, DateTime at) =>
    switch (name) {
      '13-vagar-vinter' => [
        Warning(
          id: '1',
          source: l.source,
          level: WarningLevel.yellow,
          event: l.snow,
          area: l.area,
          start: at.subtract(const Duration(hours: 2)),
          end: at.add(const Duration(hours: 20)),
          sections: [
            ('HAPPENS', l.happens, l.snowText),
            ('ADVICE', l.advice, l.snowAdvice),
          ],
        ),
      ],
      '11-sol-morkt' => [
        Warning(
          id: '2',
          source: l.source,
          level: WarningLevel.orange,
          event: l.wind,
          area: l.area,
          start: at.add(const Duration(hours: 5)),
          end: at.add(const Duration(hours: 12)),
          sections: [
            ('HAPPENS', l.happens, l.windText),
            ('ADVICE', l.advice, l.windAdvice),
          ],
        ),
      ],
      _ => null,
    };
