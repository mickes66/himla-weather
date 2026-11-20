import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/calendar.dart';
import 'shapes.dart';

// Fria, platta bilder till dagens extra (samma funktion som lib/art/himla):
// enkla former i en 100×100-ruta. LGPL-3.0.

/// Dagens bild [icon] i rutan [size].
void paintDayIcon(Canvas canvas, Size size, DayIcon icon) {
  canvas.save();
  canvas.scale(size.width / 100);
  switch (icon) {
    case DayIcon.tomte:
      _tomte(canvas);
    case DayIcon.fireworks:
      _fireworks(canvas);
    case DayIcon.heart:
      canvas.drawPath(_heart(), fillOf(const Color(0xFFE53950)));
    case DayIcon.egg:
      _egg(canvas);
    case DayIcon.bonfire:
      _bonfire(canvas);
    case DayIcon.flagSe:
      _flag(canvas, const Color(0xFF1F6FC5), const Color(0xFFFECC02));
    case DayIcon.flagNo:
      _flag(
        canvas,
        const Color(0xFFD7263D),
        Colors.white,
        const Color(0xFF1F3F8F),
      );
    case DayIcon.flagDk:
      _flag(canvas, const Color(0xFFD7263D), Colors.white);
    case DayIcon.flagFi:
      _flag(canvas, Colors.white, const Color(0xFF2457A8));
    case DayIcon.maypole:
      _maypole(canvas);
    case DayIcon.candle:
      _candle(canvas, const Rect.fromLTRB(40, 44, 60, 94));
    case DayIcon.advent:
      for (final x in [10.0, 32.0, 54.0, 76.0]) {
        _candle(canvas, Rect.fromLTRB(x, 50, x + 14, 94));
      }
    case DayIcon.semla:
      _semla(canvas);
    case DayIcon.bun:
      _bun(canvas);
    case DayIcon.waffle:
      _waffle(canvas);
    case DayIcon.flower:
      _flower(canvas);
    case DayIcon.tie:
      _tie(canvas);
    case DayIcon.balloon:
      _balloons(canvas);
    case DayIcon.tart:
      _tart(canvas);
    case DayIcon.duck:
      _roast(canvas);
    case DayIcon.clock:
      _clock(canvas);
    case DayIcon.sun:
      drawSun(canvas, const Offset(50, 50), 24);
    case DayIcon.meteor:
      _meteor(canvas);
    case DayIcon.solarEclipse:
      drawSun(canvas, const Offset(50, 50), 24);
      canvas.drawCircle(
        const Offset(56, 46),
        22,
        fillOf(const Color(0xFF37474F)),
      );
    case DayIcon.lunarEclipse:
      canvas.drawCircle(
        const Offset(50, 50),
        30,
        fillOf(const Color(0xFFB5543A)),
      );
    case DayIcon.snowflake:
      drawSnowStar(canvas, const Offset(50, 50), 32);
    case DayIcon.frost:
      _frost(canvas);
    case DayIcon.warm:
      canvas.save();
      canvas.translate(14, 0);
      drawFlatThermometer(canvas, top: 18);
      canvas.restore();
      drawSun(canvas, const Offset(28, 28), 11);
    case DayIcon.cold:
      canvas.save();
      canvas.translate(14, 0);
      drawFlatThermometer(canvas, top: 58, color: const Color(0xFF1E88E5));
      canvas.restore();
      drawSnowStar(canvas, const Offset(28, 30), 14);
  }
  canvas.restore();
}

Path _heart() => Path()
  ..moveTo(50, 86)
  ..cubicTo(14, 62, 8, 40, 20, 26)
  ..cubicTo(32, 12, 48, 20, 50, 32)
  ..cubicTo(52, 20, 68, 12, 80, 26)
  ..cubicTo(92, 40, 86, 62, 50, 86)
  ..close();

void _tomte(Canvas canvas) {
  canvas.drawPath(
    Path()..addPolygon(const [
      Offset(24, 70),
      Offset(58, 10),
      Offset(76, 70),
    ], true),
    fillOf(const Color(0xFFD32F2F)),
  );
  canvas.drawRRect(
    RRect.fromLTRBR(18, 64, 82, 80, const Radius.circular(8)),
    fillOf(Colors.white),
  );
  canvas.drawCircle(const Offset(58, 12), 7, fillOf(Colors.white));
}

void _fireworks(Canvas canvas) {
  const colors = [Color(0xFFE53935), Color(0xFFFFB300), Color(0xFF1E88E5)];
  for (var k = 0; k < 12; k++) {
    final a = k * pi / 6;
    final d = Offset(cos(a), sin(a));
    canvas.drawLine(
      const Offset(50, 50) + d * 14,
      const Offset(50, 50) + d * 38,
      strokeOf(colors[k % 3], 5),
    );
  }
  canvas.drawCircle(const Offset(50, 50), 6, fillOf(const Color(0xFFFFB300)));
}

void _egg(Canvas canvas) {
  const box = Rect.fromLTRB(26, 12, 74, 88);
  canvas.drawOval(box, fillOf(const Color(0xFFFFD54F)));
  canvas.save();
  canvas.clipPath(Path()..addOval(box));
  canvas.drawRect(
    const Rect.fromLTRB(20, 46, 80, 58),
    fillOf(const Color(0xFF43A047)),
  );
  canvas.restore();
}

void _bonfire(Canvas canvas) {
  final logs = strokeOf(const Color(0xFF795548), 9);
  canvas.drawLine(const Offset(22, 88), const Offset(78, 72), logs);
  canvas.drawLine(const Offset(22, 72), const Offset(78, 88), logs);
  canvas.drawPath(
    Path()
      ..moveTo(50, 12)
      ..cubicTo(70, 34, 76, 52, 66, 70)
      ..lineTo(34, 70)
      ..cubicTo(24, 52, 32, 36, 50, 12)
      ..close(),
    fillOf(const Color(0xFFFF7043)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(50, 38)
      ..cubicTo(60, 50, 62, 60, 58, 70)
      ..lineTo(42, 70)
      ..cubicTo(38, 60, 42, 50, 50, 38)
      ..close(),
    fillOf(const Color(0xFFFFCA28)),
  );
}

/// En nordisk korsflagga: [field], korset [cross] och (Norge) ett smalare
/// kors [inner] i mitten.
void _flag(Canvas canvas, Color field, Color cross, [Color? inner]) {
  const box = Rect.fromLTRB(10, 24, 90, 76);
  canvas.drawRRect(
    RRect.fromRectAndRadius(box, const Radius.circular(4)),
    fillOf(field),
  );
  if (field == Colors.white) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(4)),
      strokeOf(const Color(0xFFCFD8DC), 1.5),
    );
  }
  canvas.drawRect(const Rect.fromLTRB(32, 24, 44, 76), fillOf(cross));
  canvas.drawRect(const Rect.fromLTRB(10, 44, 90, 56), fillOf(cross));
  if (inner != null) {
    canvas.drawRect(const Rect.fromLTRB(35, 24, 41, 76), fillOf(inner));
    canvas.drawRect(const Rect.fromLTRB(10, 47, 90, 53), fillOf(inner));
  }
}

void _maypole(Canvas canvas) {
  final green = strokeOf(const Color(0xFF43A047), 6);
  canvas.drawLine(const Offset(50, 10), const Offset(50, 92), green);
  canvas.drawLine(const Offset(24, 30), const Offset(76, 30), green);
  canvas.drawCircle(const Offset(28, 46), 9, green);
  canvas.drawCircle(const Offset(72, 46), 9, green);
}

void _candle(Canvas canvas, Rect body) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(body, const Radius.circular(3)),
    fillOf(const Color(0xFFFFF3E0)),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(body, const Radius.circular(3)),
    strokeOf(const Color(0xFFCFD8DC), 1.5),
  );
  final c = Offset(body.center.dx, body.top - 10);
  final w = min(10.0, body.width * 0.5);
  canvas.drawOval(
    Rect.fromCenter(center: c, width: w, height: w * 1.8),
    fillOf(const Color(0xFFFFB300)),
  );
}

void _semla(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(16, 66)
      ..arcToPoint(
        const Offset(84, 66),
        radius: const Radius.circular(34),
        clockwise: false,
      )
      ..close(),
    fillOf(const Color(0xFFC8874A)),
  );
  canvas.drawRRect(
    RRect.fromLTRBR(14, 46, 86, 62, const Radius.circular(8)),
    fillOf(Colors.white),
  );
  canvas.drawOval(
    const Rect.fromLTRB(26, 28, 74, 48),
    fillOf(const Color(0xFFC8874A)),
  );
}

void _bun(Canvas canvas) {
  canvas.drawCircle(const Offset(50, 54), 32, fillOf(const Color(0xFFD9A066)));
  canvas.drawArc(
    const Rect.fromLTRB(32, 36, 68, 72),
    0,
    pi * 1.5,
    false,
    strokeOf(const Color(0xFFA86A32), 5),
  );
  for (final at in const [Offset(40, 32), Offset(62, 38), Offset(70, 60)]) {
    canvas.drawCircle(at, 2.5, fillOf(Colors.white));
  }
}

void _waffle(Canvas canvas) {
  final heart = _heart();
  canvas.drawPath(heart, fillOf(const Color(0xFFF2C14E)));
  canvas.save();
  canvas.clipPath(heart);
  final grid = strokeOf(const Color(0xFFD49A2A), 3);
  for (var v = 10.0; v < 100; v += 14) {
    canvas.drawLine(Offset(v, 0), Offset(v, 100), grid);
    canvas.drawLine(Offset(0, v), Offset(100, v), grid);
  }
  canvas.restore();
}

void _flower(Canvas canvas) {
  for (var k = 0; k < 5; k++) {
    final a = k * 2 * pi / 5 - pi / 2;
    canvas.drawCircle(
      const Offset(50, 50) + Offset(cos(a), sin(a)) * 20,
      15,
      fillOf(const Color(0xFFF48FB1)),
    );
  }
  canvas.drawCircle(const Offset(50, 50), 11, fillOf(const Color(0xFFFFCA28)));
}

void _tie(Canvas canvas) {
  canvas.drawPath(
    Path()..addPolygon(const [
      Offset(42, 10),
      Offset(58, 10),
      Offset(54, 24),
      Offset(64, 78),
      Offset(50, 92),
      Offset(36, 78),
      Offset(46, 24),
    ], true),
    fillOf(const Color(0xFF3949AB)),
  );
}

void _balloons(Canvas canvas) {
  final string = strokeOf(const Color(0xFF90A4AE), 2);
  canvas.drawLine(const Offset(36, 58), const Offset(48, 94), string);
  canvas.drawLine(const Offset(64, 52), const Offset(52, 94), string);
  canvas.drawOval(
    const Rect.fromLTRB(16, 14, 54, 60),
    fillOf(const Color(0xFFE53935)),
  );
  canvas.drawOval(
    const Rect.fromLTRB(46, 8, 82, 54),
    fillOf(const Color(0xFF1E88E5)),
  );
}

void _tart(Canvas canvas) {
  canvas.drawPath(
    Path()..addPolygon(const [
      Offset(14, 76),
      Offset(86, 76),
      Offset(86, 40),
      Offset(30, 40),
    ], true),
    fillOf(const Color(0xFFFFF3E0)),
  );
  canvas.drawRect(
    const Rect.fromLTRB(14, 56, 86, 62),
    fillOf(const Color(0xFFE57373)),
  );
  canvas.drawRect(
    const Rect.fromLTRB(14, 76, 86, 82),
    fillOf(const Color(0xFFD9A066)),
  );
  canvas.drawCircle(const Offset(66, 32), 7, fillOf(const Color(0xFFE53935)));
}

void _roast(Canvas canvas) {
  canvas.drawOval(
    const Rect.fromLTRB(8, 56, 92, 90),
    fillOf(const Color(0xFFECEFF1)),
  );
  canvas.drawOval(
    const Rect.fromLTRB(22, 34, 78, 76),
    fillOf(const Color(0xFFB0693A)),
  );
}

void _clock(Canvas canvas) {
  canvas.drawCircle(const Offset(50, 50), 36, fillOf(const Color(0xFFECEFF1)));
  canvas.drawCircle(
    const Offset(50, 50),
    36,
    strokeOf(const Color(0xFF546E7A), 5),
  );
  final hands = strokeOf(const Color(0xFF37474F), 5);
  canvas.drawLine(const Offset(50, 50), const Offset(50, 26), hands);
  canvas.drawLine(const Offset(50, 50), const Offset(66, 58), hands);
}

void _meteor(Canvas canvas) {
  canvas.drawLine(
    const Offset(20, 20),
    const Offset(62, 62),
    strokeOf(const Color(0xFFFFE082), 8),
  );
  canvas.drawCircle(const Offset(66, 66), 12, fillOf(const Color(0xFFFFB300)));
}

void _frost(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(50, 10)
      ..quadraticBezierTo(88, 50, 50, 90)
      ..quadraticBezierTo(12, 50, 50, 10)
      ..close(),
    fillOf(const Color(0xFF66BB6A)),
  );
  for (final at in const [Offset(42, 36), Offset(58, 54), Offset(44, 70)]) {
    drawSnowStar(canvas, at, 6);
  }
}
