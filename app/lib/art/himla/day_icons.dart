import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/calendar.dart';
import '../../ui/icons.dart' show Glyph, paintGlyph;
import '../base.dart';
import 'weather_icons.dart';

// Bilderna till dagens extra i nu-rutan (högtider, himlen, väderhändelser),
// i samma tecknade stil som väderikonerna: 100×100-ruta, mjuk toning,
// mörkblå kontur, glans.
// Inte fri: se LICENSE-ARTWORK.

/// Dagens bild [icon] i rutan [size] (DayIconView i lib/ui/icons.dart).
void paintDayIcon(Canvas canvas, Size size, DayIcon icon) =>
    _DayIconPainter(icon).paint(canvas, size);

class _DayIconPainter extends CustomPainter {
  _DayIconPainter(this.icon);

  final DayIcon icon;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    switch (icon) {
      case DayIcon.tomte:
        _tomte(canvas);
      case DayIcon.fireworks:
        _fireworks(canvas);
      case DayIcon.heart:
        _heart(canvas, const Color(0xFFFF9AAA), const Color(0xFFE8435A));
      case DayIcon.egg:
        _egg(canvas);
      case DayIcon.bonfire:
        _bonfire(canvas);
      case DayIcon.flagSe:
        _flag(canvas, (_flagBlue, _flagBlueDark), _flagYellow);
      case DayIcon.flagNo:
        _flag(canvas, (_flagRed, _flagRedDark), Colors.white, _flagNavy);
      case DayIcon.flagDk:
        _flag(canvas, (_flagRed, _flagRedDark), Colors.white);
      case DayIcon.flagFi:
        _flag(canvas, (Colors.white, const Color(0xFFE3ECF6)), _flagFinBlue);
      case DayIcon.maypole:
        _maypole(canvas);
      case DayIcon.candle:
        _candle(canvas, const Rect.fromLTRB(38, 42, 62, 94));
      case DayIcon.advent:
        for (final x in [8.0, 30.0, 52.0, 74.0]) {
          _candle(canvas, Rect.fromLTRB(x, 46, x + 18, 94), flame: 0.7);
        }
      case DayIcon.semla:
        _semla(canvas);
      case DayIcon.bun:
        _bun(canvas);
      case DayIcon.waffle:
        _waffle(canvas);
      case DayIcon.flower:
        paintGlyph(canvas, const Size(100, 100), Glyph.pollen);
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
        drawSun(canvas, const Offset(50, 50), 27);
      case DayIcon.meteor:
        _meteor(canvas);
      case DayIcon.solarEclipse:
        drawSun(canvas, const Offset(46, 54), 26);
        final moon = Rect.fromCircle(center: const Offset(58, 46), radius: 24);
        canvas.drawOval(
          moon,
          fillPaint(moon, const Color(0xFF4A5170), const Color(0xFF262B44)),
        );
        canvas.drawOval(moon, linePaint());
      case DayIcon.lunarEclipse:
        final moon = Rect.fromCircle(center: const Offset(50, 50), radius: 34);
        canvas.drawOval(
          moon,
          fillPaint(moon, const Color(0xFFF0A27E), const Color(0xFFB5452F)),
        );
        for (final (c, r) in [
          (const Offset(40, 40), 6.0),
          (const Offset(60, 58), 8.0),
          (const Offset(44, 66), 4.5),
        ]) {
          canvas.drawCircle(
            c,
            r,
            Paint()..color = const Color(0xFF9A3A28).withValues(alpha: 0.5),
          );
        }
        glossArc(canvas, const Offset(50, 50), 26, alpha: 0.5);
        canvas.drawOval(moon, linePaint());
      case DayIcon.snowflake:
        drawFlake(canvas, const Offset(50, 50), 40);
      case DayIcon.frost:
        _frostLeaf(canvas);
      case DayIcon.warm:
        canvas.save();
        canvas.translate(12, 0);
        drawThermometer(canvas, top: 16);
        canvas.restore();
        drawSun(canvas, const Offset(26, 28), 13);
      case DayIcon.cold:
        canvas.save();
        canvas.translate(12, 0);
        drawThermometer(
          canvas,
          top: 58,
          light: const Color(0xFFA8DCFF),
          dark: const Color(0xFF4F9BE8),
        );
        canvas.restore();
        drawFlake(canvas, const Offset(26, 30), 17);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DayIconPainter old) => old.icon != icon;
}

/// Tomtenisse: röd luva med vit kant och tofs, rosa ansikte, vitt skägg.
void _tomte(Canvas canvas) {
  final hat = Path()
    ..moveTo(24, 46)
    ..cubicTo(26, 22, 48, 6, 74, 12)
    ..quadraticBezierTo(66, 26, 76, 46)
    ..close();
  canvas.drawPath(
    hat,
    fillPaint(
      const Rect.fromLTRB(24, 6, 76, 46),
      const Color(0xFFFF7A7A),
      const Color(0xFFD93838),
    ),
  );
  canvas.drawPath(hat, linePaint());
  final face = Rect.fromCircle(center: const Offset(50, 58), radius: 17);
  canvas.drawOval(
    face,
    fillPaint(face, const Color(0xFFFFE2CF), const Color(0xFFF7BEA0)),
  );
  canvas.drawOval(face, linePaint());
  final beard = Path()
    ..moveTo(28, 58)
    ..cubicTo(30, 74, 38, 94, 50, 96)
    ..cubicTo(62, 94, 70, 74, 72, 58)
    ..quadraticBezierTo(64, 70, 50, 70)
    ..quadraticBezierTo(36, 70, 28, 58)
    ..close();
  canvas.drawPath(
    beard,
    fillPaint(
      const Rect.fromLTRB(28, 58, 72, 96),
      Colors.white,
      const Color(0xFFDCE7F2),
    ),
  );
  canvas.drawPath(beard, linePaint());
  final brim = RRect.fromRectAndRadius(
    const Rect.fromLTRB(20, 40, 80, 52),
    const Radius.circular(6),
  );
  canvas.drawRRect(brim, Paint()..color = Colors.white);
  canvas.drawRRect(brim, linePaint());
  for (final x in [43.0, 57.0]) {
    canvas.drawCircle(Offset(x, 59), 2.4, Paint()..color = outlineColor);
  }
  for (final x in [38.0, 62.0]) {
    canvas.drawCircle(
      Offset(x, 65),
      3.6,
      Paint()..color = const Color(0xFFFF9C9C).withValues(alpha: 0.7),
    );
  }
  canvas.drawCircle(
    const Offset(50, 65),
    3.6,
    Paint()..color = const Color(0xFFF28B7A),
  );
  canvas.drawCircle(const Offset(75, 12), 7, Paint()..color = Colors.white);
  canvas.drawCircle(const Offset(75, 12), 7, linePaint());
}

/// Fyrverkeri: två raketer som smäller, med ljusspår upp från marken,
/// strålar med gnistor i ändarna och några blinkande stjärnor.
void _fireworks(Canvas canvas) {
  // Spåren upp: prickade bågar.
  for (final (from, to) in const [
    (Offset(30, 98), Offset(38, 46)),
    (Offset(86, 98), Offset(74, 34)),
  ]) {
    for (var k = 0; k < 6; k++) {
      final t = k / 6;
      final p = Offset.lerp(from, to, t)! + Offset(sin(t * pi) * 4, 0);
      canvas.drawCircle(
        p,
        1.6 + t * 1.4,
        Paint()
          ..color = const Color(0xFFFFD54D).withValues(alpha: 0.4 + t * 0.5),
      );
    }
  }
  void burst(Offset c, double r, int rays, List<(Color, Color)> colors) {
    for (var k = 0; k < rays; k++) {
      final a = k * 2 * pi / rays - pi / 2;
      final d = Offset(cos(a), sin(a));
      final (light, dark) = colors[k % colors.length];
      final from = c + d * (r * 0.3), to = c + d * (r * 0.82);
      canvas.drawLine(
        from,
        to,
        Paint()
          ..strokeWidth = r * 0.13
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [light.withValues(alpha: 0.2), dark],
          ).createShader(Rect.fromPoints(from, to)),
      );
      canvas.drawCircle(c + d * r, r * 0.11, Paint()..color = dark);
      canvas.drawCircle(c + d * r, r * 0.11, linePaint(outlineColor, 1.6));
    }
    canvas.drawCircle(c, r * 0.16, Paint()..color = const Color(0xFFFFF3A8));
  }

  burst(const Offset(38, 40), 30, 12, const [
    (Color(0xFFFFB3C7), Color(0xFFFF4F86)),
    (Color(0xFFFFE680), Color(0xFFFFA51E)),
  ]);
  burst(const Offset(76, 26), 18, 10, const [
    (Color(0xFFB3E0FF), Color(0xFF3F8EE8)),
    (Color(0xFFD9C8FF), Color(0xFF8A6AE8)),
  ]);
  // Blinkande fyruddiga stjärnor.
  for (final (c, r) in const [
    (Offset(80, 60), 6.0),
    (Offset(12, 14), 5.0),
    (Offset(58, 78), 4.0),
  ]) {
    final star = softStar(c, r, 4, 1.0, 0.32);
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFD54D));
  }
}

/// Ett hjärta (Alla hjärtans dag, och formen till våffeldagen).
Path _heartPath() => Path()
  ..moveTo(50, 90)
  ..cubicTo(12, 64, 6, 34, 28, 22)
  ..cubicTo(40, 16, 48, 24, 50, 32)
  ..cubicTo(52, 24, 60, 16, 72, 22)
  ..cubicTo(94, 34, 88, 64, 50, 90)
  ..close();

void _heart(Canvas canvas, Color top, Color bottom) {
  final p = _heartPath();
  canvas.drawPath(
    p,
    fillPaint(const Rect.fromLTRB(8, 16, 92, 90), top, bottom),
  );
  glossArc(canvas, const Offset(32, 40), 12);
  canvas.drawPath(p, linePaint());
}

/// Påskägg: gult med rosa sicksack och prickar.
void _egg(Canvas canvas) {
  const r = Rect.fromLTRB(24, 8, 76, 94);
  final egg = Path()..addOval(r);
  canvas.drawPath(
    egg,
    fillPaint(r, const Color(0xFFFFEC9E), const Color(0xFFFFC04D)),
  );
  canvas.save();
  canvas.clipPath(egg);
  final zig = Path()..moveTo(20, 54);
  for (var x = 20.0; x <= 80; x += 8) {
    zig.lineTo(x + 4, 46);
    zig.lineTo(x + 8, 54);
  }
  canvas.drawPath(zig, linePaint(const Color(0xFFFF6F9A), 5));
  for (final c in const [Offset(40, 30), Offset(58, 26), Offset(50, 72)]) {
    canvas.drawCircle(c, 4.5, Paint()..color = const Color(0xFF7CC4FF));
  }
  canvas.restore();
  glossArc(canvas, const Offset(40, 36), 14);
  canvas.drawPath(egg, linePaint());
}

/// Valborgsbrasa: två korslagda vedträn och en låga.
void _bonfire(Canvas canvas) {
  for (final turn in [0.32, -0.32]) {
    canvas.save();
    canvas.translate(50, 84);
    canvas.rotate(turn);
    final log = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-36, -7, 36, 7),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      log,
      fillPaint(
        log.outerRect,
        const Color(0xFFC98A55),
        const Color(0xFF8D5A2B),
      ),
    );
    canvas.drawRRect(log, linePaint());
    canvas.restore();
  }
  final flame = Path()
    ..moveTo(50, 8)
    ..cubicTo(60, 28, 78, 40, 74, 62)
    ..cubicTo(72, 76, 60, 82, 50, 82)
    ..cubicTo(40, 82, 28, 76, 26, 62)
    ..cubicTo(24, 46, 38, 40, 40, 26)
    ..cubicTo(46, 34, 48, 22, 50, 8)
    ..close();
  canvas.drawPath(
    flame,
    fillPaint(
      const Rect.fromLTRB(24, 8, 76, 82),
      const Color(0xFFFFE36E),
      const Color(0xFFFF6A2E),
    ),
  );
  final inner = Path()
    ..moveTo(50, 44)
    ..cubicTo(58, 54, 62, 62, 60, 70)
    ..cubicTo(58, 78, 42, 78, 40, 70)
    ..cubicTo(38, 62, 46, 56, 50, 44)
    ..close();
  canvas.drawPath(inner, Paint()..color = const Color(0xFFFFF3A8));
  canvas.drawPath(flame, linePaint());
}

const _flagBlue = Color(0xFF3F86E0), _flagBlueDark = Color(0xFF1F5DAF);
const _flagYellow = Color(0xFFFECC02);
const _flagRed = Color(0xFFF0505F), _flagRedDark = Color(0xFFC0182F);
const _flagNavy = Color(0xFF1F3F8F);
const _flagFinBlue = Color(0xFF2457A8);

/// Flagga med nordiskt kors på stång: duken ([field], toning uppifrån),
/// korset och, för Norge, ett smalare kors i korset ([inner]).
void _flag(Canvas canvas, (Color, Color) field, Color cross, [Color? inner]) {
  canvas.drawLine(
    const Offset(20, 8),
    const Offset(20, 94),
    linePaint(outlineColor, 5),
  );
  canvas.drawCircle(const Offset(20, 8), 4.5, Paint()..color = outlineColor);
  final cloth = RRect.fromRectAndRadius(
    const Rect.fromLTRB(22, 14, 90, 60),
    const Radius.circular(5),
  );
  canvas.drawRRect(cloth, fillPaint(cloth.outerRect, field.$1, field.$2));
  canvas.save();
  canvas.clipRRect(cloth);
  // Korset något åt stången till, som på de nordiska flaggorna.
  void drawCross(double half, Color color) {
    final paint = Paint()..color = color;
    canvas.drawRect(Rect.fromLTRB(45 - half, 14, 45 + half, 60), paint);
    canvas.drawRect(Rect.fromLTRB(22, 37 - half, 90, 37 + half), paint);
  }

  if (inner != null) {
    drawCross(8, cross);
    drawCross(4.5, inner);
  } else {
    drawCross(5.5, cross);
  }
  canvas.restore();
  canvas.drawRRect(cloth, linePaint());
}

/// Midsommarstång: stång med tvärslå och två lövkransar.
void _maypole(Canvas canvas) {
  const green = (Color(0xFFB8E68C), Color(0xFF5FAF3F));
  outlinedStroke(
    canvas,
    Path()
      ..moveTo(50, 8)
      ..lineTo(50, 94),
    6,
    const Rect.fromLTRB(44, 8, 56, 94),
    green.$1,
    green.$2,
  );
  outlinedStroke(
    canvas,
    Path()
      ..moveTo(22, 30)
      ..lineTo(78, 30),
    6,
    const Rect.fromLTRB(22, 24, 78, 36),
    green.$1,
    green.$2,
  );
  for (final x in [24.0, 76.0]) {
    final ring = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, 52), radius: 13));
    outlinedStroke(
      canvas,
      ring,
      6,
      Rect.fromCircle(center: Offset(x, 52), radius: 13),
      green.$1,
      green.$2,
    );
    canvas.drawCircle(
      Offset(x, 39),
      4,
      Paint()..color = const Color(0xFFFFD84D),
    );
    canvas.drawCircle(
      Offset(x - 9, 61),
      3.4,
      Paint()..color = const Color(0xFF7CB8FF),
    );
    canvas.drawCircle(
      Offset(x + 9, 61),
      3.4,
      Paint()..color = const Color(0xFFFF8FB1),
    );
  }
  canvas.drawCircle(
    const Offset(50, 8),
    5,
    Paint()..color = const Color(0xFFFFD84D),
  );
}

/// Ett ljus med låga (Lucia, alla helgon, advent).
void _candle(Canvas canvas, Rect body, {double flame = 1}) {
  final b = RRect.fromRectAndRadius(body, Radius.circular(body.width * 0.25));
  canvas.drawRRect(b, fillPaint(body, Colors.white, const Color(0xFFEDE3D6)));
  canvas.drawRRect(b, linePaint());
  final cx = body.center.dx, top = body.top;
  final h = 30 * flame, w = 10 * flame;
  canvas.drawCircle(
    Offset(cx, top - h * 0.45),
    h * 0.6,
    Paint()..color = const Color(0xFFFFE680).withValues(alpha: 0.35),
  );
  final f = Path()
    ..moveTo(cx, top - h)
    ..cubicTo(cx + w, top - h * 0.5, cx + w * 0.8, top - 4, cx, top - 3)
    ..cubicTo(cx - w * 0.8, top - 4, cx - w, top - h * 0.5, cx, top - h)
    ..close();
  canvas.drawPath(
    f,
    fillPaint(
      Rect.fromLTRB(cx - w, top - h, cx + w, top),
      const Color(0xFFFFF3A8),
      const Color(0xFFFF9A2E),
    ),
  );
  canvas.drawPath(f, linePaint(outlineColor, 2.6));
}

/// Semla: bulle, grädde och lock med florsocker.
void _semla(Canvas canvas) {
  const bun = (Color(0xFFF6CF94), Color(0xFFD6914C));
  final bottom = Path()
    ..moveTo(12, 58)
    ..lineTo(88, 58)
    ..cubicTo(88, 80, 72, 90, 50, 90)
    ..cubicTo(28, 90, 12, 80, 12, 58)
    ..close();
  canvas.drawPath(
    bottom,
    fillPaint(const Rect.fromLTRB(12, 58, 88, 90), bun.$1, bun.$2),
  );
  canvas.drawPath(bottom, linePaint());
  // Gräddtoppar: rundade bubblor i en rad.
  final cream = Path();
  for (final (x, r) in const [
    (24.0, 9.0),
    (37.0, 11.0),
    (50.0, 12.0),
    (63.0, 11.0),
    (76.0, 9.0),
  ]) {
    cream.addOval(Rect.fromCircle(center: Offset(x, 54), radius: r));
  }
  cream.addRect(const Rect.fromLTRB(16, 54, 84, 60));
  // Dubbelt så bred kontur under och vit fyllning över: bara ytterkanten
  // syns, inte bubblornas inre bågar.
  canvas.drawPath(cream, linePaint(outlineColor, outlineWidth * 2));
  canvas.drawPath(cream, Paint()..color = Colors.white);
  final lid = Path()
    ..moveTo(22, 46)
    ..cubicTo(22, 20, 78, 20, 78, 46)
    ..quadraticBezierTo(50, 40, 22, 46)
    ..close();
  canvas.drawPath(
    lid,
    fillPaint(const Rect.fromLTRB(22, 20, 78, 46), bun.$1, bun.$2),
  );
  canvas.drawPath(lid, linePaint());
  for (final c in const [
    Offset(38, 30),
    Offset(50, 27),
    Offset(62, 31),
    Offset(46, 36),
    Offset(58, 38),
  ]) {
    canvas.drawCircle(c, 2.6, Paint()..color = Colors.white);
  }
}

/// Kanelbulle: snurrad bulle med pärlsocker.
void _bun(Canvas canvas) {
  final r = Rect.fromCircle(center: const Offset(50, 54), radius: 36);
  canvas.drawOval(
    r,
    fillPaint(r, const Color(0xFFF2C185), const Color(0xFFC07A3C)),
  );
  final swirl = Path()..moveTo(50, 54);
  for (var a = 0.0; a < pi * 5; a += 0.2) {
    final rr = 2 + a * 1.9;
    swirl.lineTo(50 + cos(a) * rr, 54 + sin(a) * rr * 0.85);
  }
  canvas.drawPath(swirl, linePaint(const Color(0xFF8D5A2B), 4));
  for (final c in const [
    Offset(36, 36),
    Offset(62, 34),
    Offset(70, 56),
    Offset(34, 66),
    Offset(56, 74),
  ]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 6, height: 5),
        const Radius.circular(1.5),
      ),
      Paint()..color = Colors.white,
    );
  }
  canvas.drawOval(r, linePaint());
}

/// Våffla: hjärtformad med rutor och en klick grädde.
void _waffle(Canvas canvas) {
  final p = _heartPath();
  canvas.drawPath(
    p,
    fillPaint(
      const Rect.fromLTRB(8, 16, 92, 90),
      const Color(0xFFFFDA8A),
      const Color(0xFFE5A33C),
    ),
  );
  canvas.save();
  canvas.clipPath(p);
  final grid = linePaint(const Color(0xFFC98431), 3);
  for (var x = 14.0; x < 92; x += 11) {
    canvas.drawLine(Offset(x, 10), Offset(x, 94), grid);
  }
  for (var y = 22.0; y < 94; y += 11) {
    canvas.drawLine(Offset(6, y), Offset(94, y), grid);
  }
  canvas.restore();
  canvas.drawPath(p, linePaint());
  canvas.drawCircle(const Offset(58, 44), 10, Paint()..color = Colors.white);
  canvas.drawCircle(const Offset(58, 44), 10, linePaint(outlineColor, 2.6));
  canvas.drawCircle(
    const Offset(61, 40),
    4,
    Paint()..color = const Color(0xFFE8435A),
  );
}

/// Vappuballonger: en blå bakom och en röd framför, med snören.
void _balloons(Canvas canvas) {
  void balloon(
    Offset c,
    double rx,
    double ry,
    Color top,
    Color bottom,
    Offset end,
  ) {
    final r = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
    final string = Path()
      ..moveTo(c.dx, c.dy + ry + 4)
      ..quadraticBezierTo(c.dx - 8, c.dy + ry + 18, end.dx, end.dy);
    canvas.drawPath(string, linePaint(outlineColor, 2.4));
    final knot = Path()
      ..moveTo(c.dx - 4, c.dy + ry + 5)
      ..lineTo(c.dx + 4, c.dy + ry + 5)
      ..lineTo(c.dx, c.dy + ry - 1)
      ..close();
    canvas.drawPath(knot, Paint()..color = bottom);
    canvas.drawPath(knot, linePaint(outlineColor, 2.4));
    canvas.drawOval(r, fillPaint(r, top, bottom));
    glossArc(canvas, c.translate(-rx * 0.15, -ry * 0.15), rx * 0.6);
    canvas.drawOval(r, linePaint());
  }

  balloon(
    const Offset(34, 36),
    18,
    22,
    const Color(0xFF8FD0FF),
    const Color(0xFF3F86E0),
    const Offset(44, 94),
  );
  balloon(
    const Offset(62, 32),
    21,
    25,
    const Color(0xFFFF9AAA),
    const Color(0xFFE8435A),
    const Offset(46, 94),
  );
}

/// Runebergstårta: en låg, rund bakelse med glasyrring och hallonsylt.
void _tart(Canvas canvas) {
  const top = Rect.fromLTRB(18, 36, 82, 58);
  final body = Path()
    ..moveTo(18, 47)
    ..lineTo(22, 78)
    ..arcTo(const Rect.fromLTRB(22, 68, 78, 88), pi, -pi, false)
    ..lineTo(82, 47)
    ..arcTo(top, 0, pi, false)
    ..close();
  canvas.drawPath(
    body,
    fillPaint(
      const Rect.fromLTRB(18, 36, 82, 88),
      const Color(0xFFF2C185),
      const Color(0xFFB8702F),
    ),
  );
  // Strösslet av mandel och smulor på sidan.
  for (final c in const [
    Offset(32, 66),
    Offset(46, 74),
    Offset(62, 70),
    Offset(70, 62),
  ]) {
    canvas.drawCircle(c, 2.4, Paint()..color = const Color(0xFF8D5A2B));
  }
  canvas.drawPath(body, linePaint());
  canvas.drawOval(top, Paint()..color = const Color(0xFFE9A85E));
  canvas.drawOval(
    const Rect.fromLTRB(27, 40, 73, 54),
    linePaint(Colors.white, 6),
  );
  canvas.drawOval(
    const Rect.fromLTRB(38, 42, 62, 52),
    Paint()..color = const Color(0xFFD62848),
  );
  canvas.drawCircle(
    const Offset(45, 45),
    2,
    Paint()..color = const Color(0xFFFF8FA3),
  );
  canvas.drawOval(top, linePaint());
}

/// Mortensaftens and: stekt fågel på ett fat, klubborna framåt.
void _roast(Canvas canvas) {
  const plate = Rect.fromLTRB(4, 70, 96, 92);
  canvas.drawOval(
    plate,
    fillPaint(plate, Colors.white, const Color(0xFFD5E2F0)),
  );
  canvas.drawOval(plate, linePaint());
  const brown = (Color(0xFFF2B56B), Color(0xFFB0602A));
  const body = Rect.fromLTRB(12, 28, 88, 82);
  canvas.drawOval(body, fillPaint(body, brown.$1, brown.$2));
  glossArc(canvas, const Offset(40, 46), 18, alpha: 0.6);
  canvas.drawOval(body, linePaint());
  // Klubborna ligger på fågeln och pekar snett uppåt, med benknoppar.
  for (final (c, turn) in [
    (const Offset(32, 66), -0.5),
    (const Offset(68, 66), 0.5),
  ]) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(turn);
    canvas.drawLine(
      const Offset(0, -10),
      const Offset(0, -24),
      linePaint(outlineColor, 8),
    );
    canvas.drawLine(
      const Offset(0, -10),
      const Offset(0, -24),
      linePaint(Colors.white, 3.5),
    );
    for (final x in [-3.5, 3.5]) {
      canvas.drawCircle(Offset(x, -26), 4, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(x, -26), 4, linePaint(outlineColor, 2.4));
    }
    const leg = Rect.fromLTRB(-11, -14, 11, 12);
    canvas.drawOval(leg, fillPaint(leg, brown.$1, brown.$2));
    canvas.drawOval(leg, linePaint());
    canvas.restore();
  }
}

/// Slips (fars dag).
void _tie(Canvas canvas) {
  final knot = Path()
    ..moveTo(40, 12)
    ..lineTo(60, 12)
    ..lineTo(56, 26)
    ..lineTo(44, 26)
    ..close();
  final body = Path()
    ..moveTo(44, 26)
    ..lineTo(56, 26)
    ..lineTo(64, 74)
    ..lineTo(50, 92)
    ..lineTo(36, 74)
    ..close();
  const blue = (Color(0xFF7DB3FF), Color(0xFF3B6FD0));
  canvas.drawPath(
    body,
    fillPaint(const Rect.fromLTRB(36, 26, 64, 92), blue.$1, blue.$2),
  );
  canvas.save();
  canvas.clipPath(body);
  for (var y = 30.0; y < 96; y += 14) {
    canvas.drawLine(
      Offset(30, y + 8),
      Offset(70, y - 8),
      linePaint(Colors.white.withValues(alpha: 0.55), 4),
    );
  }
  canvas.restore();
  canvas.drawPath(body, linePaint());
  canvas.drawPath(
    knot,
    fillPaint(const Rect.fromLTRB(40, 12, 60, 26), blue.$1, blue.$2),
  );
  canvas.drawPath(knot, linePaint());
}

/// Väckarklocka (sommartid och vintertid).
void _clock(Canvas canvas) {
  for (final x in [26.0, 74.0]) {
    final bell = Rect.fromCircle(center: Offset(x, 22), radius: 11);
    canvas.drawArc(
      bell,
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFFFF7A7A),
    );
    canvas.drawArc(bell, pi, pi, true, linePaint());
  }
  final face = Rect.fromCircle(center: const Offset(50, 56), radius: 36);
  canvas.drawOval(
    face,
    fillPaint(face, const Color(0xFFFF9A8A), const Color(0xFFE8504A)),
  );
  final inner = Rect.fromCircle(center: const Offset(50, 56), radius: 28);
  canvas.drawOval(inner, Paint()..color = Colors.white);
  canvas.drawOval(face, linePaint());
  for (var k = 0; k < 4; k++) {
    final a = k * pi / 2;
    final d = Offset(cos(a), sin(a));
    canvas.drawLine(
      const Offset(50, 56) + d * 22,
      const Offset(50, 56) + d * 26,
      linePaint(outlineColor, 3.4),
    );
  }
  canvas.drawLine(
    const Offset(50, 56),
    const Offset(50, 38),
    linePaint(outlineColor, 4),
  );
  canvas.drawLine(
    const Offset(50, 56),
    const Offset(63, 62),
    linePaint(outlineColor, 4),
  );
  canvas.drawCircle(const Offset(50, 56), 3.6, Paint()..color = outlineColor);
}

/// Stjärnfall: en mjuk stjärna med svans.
void _meteor(Canvas canvas) {
  for (final (dy, len) in [(-7.0, 40.0), (0.0, 54.0), (7.0, 40.0)]) {
    final start = Offset(62, 38 + dy);
    final end = start + Offset(-len * 0.8, len * 0.6);
    canvas.drawLine(
      start,
      end,
      Paint()
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [const Color(0xFFB3E0FF), const Color(0x00B3E0FF)],
        ).createShader(Rect.fromPoints(start, end)),
    );
  }
  final star = softStar(const Offset(66, 34), 22, 5, 1.0, 0.5);
  canvas.drawPath(
    star,
    fillPaint(
      const Rect.fromLTRB(44, 12, 88, 56),
      const Color(0xFFFFF0A0),
      const Color(0xFFFFC233),
    ),
  );
  canvas.drawPath(star, linePaint());
}

/// Ett frostigt löv (höstens första frostnatt).
void _frostLeaf(Canvas canvas) {
  final leaf = Path()
    ..moveTo(18, 84)
    ..cubicTo(14, 40, 44, 14, 86, 14)
    ..cubicTo(88, 56, 60, 88, 18, 84)
    ..close();
  canvas.drawPath(
    leaf,
    fillPaint(
      const Rect.fromLTRB(14, 14, 88, 88),
      const Color(0xFFDDF1FF),
      const Color(0xFF8CC4EE),
    ),
  );
  canvas.drawPath(
    Path()
      ..moveTo(18, 84)
      ..quadraticBezierTo(48, 52, 80, 20),
    linePaint(Colors.white, 3.4),
  );
  for (final c in const [
    Offset(40, 40),
    Offset(62, 36),
    Offset(36, 62),
    Offset(58, 60),
    Offset(70, 48),
  ]) {
    canvas.drawCircle(c, 2.8, Paint()..color = Colors.white);
  }
  canvas.drawPath(leaf, linePaint());
}
