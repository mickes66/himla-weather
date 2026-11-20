import 'dart:math';

import 'package:flutter/material.dart';

// De fria ersättningarnas former och färger: platt och neutralt, utan
// kontur, glans eller ansikten, så att de inte förväxlas med Himla Väders
// egen grafik. Fritt (LGPL-3.0) som resten av koden. Allt i en 100×100-ruta.

const sunColor = Color(0xFFFFB300);
const moonColor = Color(0xFF9FA8DA);
const cloudLight = Color(0xFFCFD8DC);
const cloudGrey = Color(0xFFB0BEC5);
const cloudDark = Color(0xFF78909C);
const rainBlue = Color(0xFF42A5F5);
const snowBlue = Color(0xFF90CAF9);
const boltYellow = Color(0xFFFFCA28);
const fogGrey = Color(0xFFB0BEC5);

Paint fillOf(Color color) => Paint()..color = color;

Paint strokeOf(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Ett platt moln i [b]: två bubblor på en rundad botten.
Path cloudPath(Rect b) {
  final w = b.width, h = b.height;
  return Path()
    ..addRRect(
      RRect.fromLTRBR(
        b.left,
        b.top + h * 0.45,
        b.right,
        b.bottom,
        Radius.circular(h * 0.275),
      ),
    )
    ..addOval(
      Rect.fromCircle(
        center: Offset(b.left + w * 0.32, b.top + h * 0.52),
        radius: h * 0.32,
      ),
    )
    ..addOval(
      Rect.fromCircle(
        center: Offset(b.left + w * 0.6, b.top + h * 0.4),
        radius: h * 0.4,
      ),
    );
}

/// Solen: en skiva med åtta korta strålar; [turn] vrider strålarna.
void drawSun(Canvas canvas, Offset c, double r, {double turn = 0}) {
  final rays = strokeOf(sunColor, max(1.5, r * 0.16));
  for (var k = 0; k < 8; k++) {
    final a = k * pi / 4 + turn;
    final d = Offset(cos(a), sin(a));
    canvas.drawLine(c + d * (r * 1.3), c + d * (r * 1.65), rays);
  }
  canvas.drawCircle(c, r, fillOf(sunColor));
}

/// Nattens skära.
void drawCrescent(Canvas canvas, Offset c, double r) => canvas.drawPath(
  Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: c, radius: r)),
    Path()..addOval(
      Rect.fromCircle(center: c + Offset(-r * 0.55, -r * 0.2), radius: r * 0.8),
    ),
  ),
  fillOf(moonColor),
);

/// En regndroppe som ett kort, lutat streck kring [c].
void drawRainStreak(Canvas canvas, Offset c, double len) => canvas.drawLine(
  c + Offset(len * 0.22, -len / 2),
  c + Offset(-len * 0.22, len / 2),
  strokeOf(rainBlue, max(2.0, len * 0.36)),
);

/// En enkel snöflinga: tre korsade streck.
void drawSnowStar(Canvas canvas, Offset c, double r) {
  final paint = strokeOf(snowBlue, max(1.5, r * 0.32));
  for (var k = 0; k < 3; k++) {
    final a = k * pi / 3 + pi / 2;
    final d = Offset(cos(a), sin(a)) * r;
    canvas.drawLine(c - d, c + d, paint);
  }
}

/// Blixten.
Path boltPath() => Path()
  ..addPolygon(const [
    Offset(50, 50),
    Offset(36, 74),
    Offset(48, 74),
    Offset(42, 96),
    Offset(64, 66),
    Offset(52, 66),
    Offset(60, 50),
  ], true);

/// En platt termometer (sett i 100-rutan), fylld upp till [top].
void drawFlatThermometer(Canvas canvas, {double top = 34, Color? color}) {
  final c = color ?? const Color(0xFFE53935);
  canvas.drawRRect(
    RRect.fromLTRBR(42, 10, 58, 76, const Radius.circular(8)),
    fillOf(const Color(0xFFECEFF1)),
  );
  canvas.drawCircle(const Offset(50, 78), 14, fillOf(c));
  canvas.drawRRect(
    RRect.fromLTRBR(46, top, 54, 78, const Radius.circular(4)),
    fillOf(c),
  );
}
