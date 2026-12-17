import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vader/art/art.dart' as art;
import 'package:vader/art/base.dart';
import 'package:vader/art/free/free.dart' as free;
import 'package:vader/data/calendar.dart';
import 'package:vader/data/favourites.dart';
import 'package:vader/data/moon.dart';
import 'package:vader/ui/look.dart';

// Grafiken (lib/art): allt ritas utan fel, både den som appen använder
// (art.dart) och de fria ersättningarna (lib/art/free), som annars bara
// körs i byggen med scripts/free-art.sh.

/// Alla väderlägen.
final looks = [
  for (final cover in Cover.values)
    for (final fall in Fall.values)
      for (final night in [false, true])
        for (final thunder in [false, true])
          for (final fog in [false, true])
            Look(cover, fall, night: night, thunder: thunder, fog: fog),
];

void draw(void Function(Canvas) paint) {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  recorder.endRecording().dispose();
}

typedef Art = ({
  void Function(Canvas, Size, Look) weather,
  void Function(Canvas, Size, DayIcon) day,
  void Function(Canvas, Size, FavouriteIcon) favourite,
  void Function(Canvas, Path, Offset, double) moon,
  void Function(Canvas, Offset, double, {double turn}) sun,
  CustomPainter Function({
    bool dark,
    bool background,
    bool foreground,
    bool bleed,
  })
  appIcon,
  CustomPainter Function(
    Palette,
    Look,
    ValueNotifier<double>,
    double,
    Season,
    SkyLayer,
    Offset, {
    Offset Function()? origin,
    required Size screen,
    bool figures,
  })
  sky,
});

void main() {
  const Art used = (
    weather: art.paintWeatherIcon,
    day: art.paintDayIcon,
    favourite: art.paintFavouriteIcon,
    moon: art.paintMoonSurface,
    sun: art.drawSun,
    appIcon: art.appIconPainter,
    sky: art.skyPainter,
  );
  const Art replacement = (
    weather: free.paintWeatherIcon,
    day: free.paintDayIcon,
    favourite: free.paintFavouriteIcon,
    moon: free.paintMoonSurface,
    sun: free.drawSun,
    appIcon: free.appIconPainter,
    sky: free.skyPainter,
  );
  for (final (name, a) in [('appens', used), ('den fria', replacement)]) {
    test('$name grafik ritar allt', () {
      const size = Size(100, 100);
      for (final look in looks) {
        draw((c) => a.weather(c, size, look));
      }
      for (final icon in DayIcon.values) {
        draw((c) => a.day(c, size, icon));
      }
      for (final icon in FavouriteIcon.values) {
        draw((c) => a.favourite(c, size, icon));
      }
      draw((c) => a.sun(c, const Offset(50, 50), 20, turn: 1));
      for (final f in [0.0, 0.25, 0.5, 0.75]) {
        const c0 = Offset(50, 50);
        draw((c) => a.moon(c, litMoon(c0, 30, f), c0, 30));
      }
      for (final dark in [false, true]) {
        for (final bleed in [false, true]) {
          draw((c) => a.appIcon(dark: dark, bleed: bleed).paint(c, size));
        }
      }
      const screen = Size(412, 900);
      final time = ValueNotifier<double>(13.7);
      for (final look in looks) {
        for (final season in Season.values) {
          for (final layer in SkyLayer.values) {
            for (final dark in [false, true]) {
              final p = Palette(
                skyTop: const Color(0xFF5DB2EE),
                skyBottom: const Color(0xFFFDE5C9),
                dark: dark,
              );
              draw(
                (c) => a
                    .sky(
                      p,
                      look,
                      time,
                      0.3,
                      season,
                      layer,
                      const Offset(0.64, 66),
                      screen: screen,
                    )
                    .paint(c, screen),
              );
            }
          }
        }
      }
      time.dispose();
    });
  }
}
