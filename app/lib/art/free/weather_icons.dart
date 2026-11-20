import 'package:flutter/material.dart';

import '../../ui/look.dart';
import 'shapes.dart';

// Fria, platta väderikoner (samma funktioner som lib/art/himla). LGPL-3.0.

/// Väderikonen för [look] i rutan [size].
void paintWeatherIcon(Canvas canvas, Size size, Look look) {
  canvas.save();
  canvas.scale(size.width / 100);
  final l = look;
  final showers = l.cover == Cover.clear || l.cover == Cover.partly;
  final wet = l.fall != Fall.none || l.thunder;

  void body(Offset c, double r) =>
      l.night ? drawCrescent(canvas, c, r) : drawSun(canvas, c, r * 0.8);
  void cloud(Rect b, Color color) =>
      canvas.drawPath(cloudPath(b), fillOf(color));

  if (l.fog && !wet) {
    cloud(const Rect.fromLTRB(20, 12, 80, 50), cloudLight);
    for (final (i, y) in const [62.0, 74.0, 86.0].indexed) {
      final inset = i.isOdd ? 12.0 : 0.0;
      canvas.drawLine(
        Offset(16 + inset, y),
        Offset(84 - inset / 2, y),
        strokeOf(fogGrey, 6),
      );
    }
  } else if (wet) {
    if (showers) body(const Offset(68, 28), 16);
    cloud(
      const Rect.fromLTRB(10, 20, 80, 62),
      l.thunder
          ? cloudDark
          : showers
          ? cloudLight
          : cloudGrey,
    );
    if (l.thunder) {
      canvas.drawPath(boltPath(), fillOf(boltYellow));
      if (l.fall != Fall.none) {
        drawRainStreak(canvas, const Offset(26, 80), 14);
        drawRainStreak(canvas, const Offset(74, 80), 14);
      }
    } else {
      switch (l.fall) {
        case Fall.drizzle:
          drawRainStreak(canvas, const Offset(36, 78), 10);
          drawRainStreak(canvas, const Offset(58, 84), 10);
        case Fall.rain:
          drawRainStreak(canvas, const Offset(28, 78), 15);
          drawRainStreak(canvas, const Offset(46, 86), 15);
          drawRainStreak(canvas, const Offset(64, 78), 15);
        case Fall.snow:
          drawSnowStar(canvas, const Offset(28, 78), 8);
          drawSnowStar(canvas, const Offset(48, 88), 8);
          drawSnowStar(canvas, const Offset(66, 77), 8);
        case Fall.sleet:
          drawRainStreak(canvas, const Offset(34, 80), 14);
          drawSnowStar(canvas, const Offset(58, 82), 8);
        case Fall.none:
          break;
      }
    }
  } else {
    switch (l.cover) {
      case Cover.clear:
        body(const Offset(50, 50), 30);
      case Cover.partly:
        body(const Offset(62, 38), 20);
        cloud(const Rect.fromLTRB(8, 42, 76, 84), cloudLight);
      case Cover.mostly:
        body(const Offset(70, 30), 15);
        cloud(const Rect.fromLTRB(38, 24, 92, 60), cloudGrey);
        cloud(const Rect.fromLTRB(6, 42, 76, 86), cloudLight);
      case Cover.overcast:
        cloud(const Rect.fromLTRB(36, 20, 94, 58), cloudDark);
        cloud(const Rect.fromLTRB(6, 38, 78, 84), cloudGrey);
    }
  }
  canvas.restore();
}

/// Månens upplysta del [lit]: platt, utan kratrar.
void paintMoonSurface(Canvas canvas, Path lit, Offset c, double r) =>
    canvas.drawPath(lit, fillOf(const Color(0xFFE8EAF6)));
