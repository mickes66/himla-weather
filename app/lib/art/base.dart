import 'dart:math';

import 'package:flutter/material.dart';

// Det som både appens egen grafik (lib/art/himla) och de fria delarna
// (symbolerna i lib/ui/icons.dart) ritar med: konturen, toningar, glans,
// former. Fritt (LGPL-3.0) som resten av koden; se LICENSE-ARTWORK.
//
// Allt ritas i en 100×100-ruta och skalas, så ikonerna är skarpa i alla
// storlekar och syns både på himlen och på det ljusa arket.

/// Vad himlen ritar: allt, bara himlen och vädret (bakom innehållet), eller
/// bara figurerna (fåglar, löv, blomblad) som flyger framför innehållet.
enum SkyLayer { all, back, front }

const outlineColor = Color(0xFF3D6A96);
const outlineWidth = 3.6;

Paint linePaint([Color color = outlineColor, double width = outlineWidth]) =>
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

Paint fillPaint(Rect r, Color top, Color bottom) => Paint()
  ..shader = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [top, bottom],
  ).createShader(r);

/// En stråle eller linje med kontur: först en bred linje i konturfärgen,
/// sedan en smalare i fyllningen ovanpå.
void outlinedStroke(
  Canvas canvas,
  Path path,
  double width,
  Rect box,
  Color top,
  Color bottom,
) {
  canvas.drawPath(path, linePaint(outlineColor, width + outlineWidth * 1.4));
  canvas.drawPath(
    path,
    linePaint(Colors.white, width)
      ..shader = LinearGradient(colors: [top, bottom]).createShader(box),
  );
}

/// En mjuk stjärna: punkterna växlar mellan [outer] och [inner] (gånger r)
/// och hörnen rundas genom att gå via mittpunkterna.
Path softStar(
  Offset c,
  double r,
  int points,
  double outer,
  double inner, {
  double turn = 0,
}) {
  final pts = [
    for (var k = 0; k < points * 2; k++)
      c +
          Offset(
                cos(k * pi / points - pi / 2 + turn),
                sin(k * pi / points - pi / 2 + turn),
              ) *
              (r * (k.isEven ? outer : inner)),
  ];
  Offset mid(int i) => (pts[i % pts.length] + pts[(i + 1) % pts.length]) / 2;
  final p = Path()..moveTo(mid(0).dx, mid(0).dy);
  for (var i = 1; i <= pts.length; i++) {
    final q = pts[i % pts.length];
    p.quadraticBezierTo(q.dx, q.dy, mid(i).dx, mid(i).dy);
  }
  return p..close();
}

/// En månghörning med rundade hörn (radien [round] längs varje sida).
Path roundedPolygon(List<Offset> pts, double round) {
  final n = pts.length;
  Offset toward(Offset a, Offset b) {
    final d = b - a;
    final len = d.distance;
    return a + d / len * min(round, len / 2);
  }

  final p = Path();
  for (var i = 0; i < n; i++) {
    final prev = pts[(i - 1 + n) % n], cur = pts[i], next = pts[(i + 1) % n];
    final a = toward(cur, prev), b = toward(cur, next);
    i == 0 ? p.moveTo(a.dx, a.dy) : p.lineTo(a.dx, a.dy);
    p.quadraticBezierTo(cur.dx, cur.dy, b.dx, b.dy);
  }
  return p..close();
}

/// Glansbåge uppe till vänster på något runt.
void glossArc(Canvas canvas, Offset c, double r, {double alpha = 0.85}) =>
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      pi * 1.12,
      pi * 0.36,
      false,
      linePaint(Colors.white.withValues(alpha: alpha), max(2.2, r * 0.2)),
    );

/// Den upplysta delen av månen vid fasen [f] (0 nymåne, 0,5 fullmåne), som
/// den ser ut från norra halvklotet: tilltagande lyser till höger. En
/// halv skiva plus eller minus en ellips vars bredd följer fasen.
Path litMoon(Offset c, double r, double f) {
  final disc = Path()..addOval(Rect.fromCircle(center: c, radius: r));
  final waxing = f < 0.5;
  final halfRect = waxing
      ? Rect.fromLTRB(c.dx, c.dy - r, c.dx + r, c.dy + r)
      : Rect.fromLTRB(c.dx - r, c.dy - r, c.dx, c.dy + r);
  final half = Path.combine(
    PathOperation.intersect,
    disc,
    Path()..addRect(halfRect),
  );
  final rx = r * cos(2 * pi * f).abs();
  final ellipse = Path()
    ..addOval(Rect.fromCenter(center: c, width: 2 * rx, height: 2 * r));
  final crescent = (1 - cos(2 * pi * f)) / 2 < 0.5;
  return Path.combine(
    crescent ? PathOperation.difference : PathOperation.union,
    half,
    ellipse,
  );
}

/// Termometern i 100×100-rutan (även i "Känns som").
void drawThermometer(
  Canvas canvas, {
  double top = 34,
  Color light = const Color(0xFFFF9B8A),
  Color dark = const Color(0xFFEA4D4D),
}) {
  final glass = Path.combine(
    PathOperation.union,
    Path()..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(39, 8, 61, 72),
        const Radius.circular(11),
      ),
    ),
    Path()..addOval(Rect.fromCircle(center: const Offset(50, 78), radius: 16)),
  );
  canvas.drawPath(
    glass,
    fillPaint(
      const Rect.fromLTRB(34, 8, 66, 94),
      const Color(0xFFF4FAFF),
      const Color(0xFFD9EAF8),
    ),
  );
  final mercury = Path.combine(
    PathOperation.union,
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(45.5, top, 54.5, 76),
        const Radius.circular(4.5),
      ),
    ),
    Path()
      ..addOval(Rect.fromCircle(center: const Offset(50, 78), radius: 10.5)),
  );
  canvas.drawPath(
    mercury,
    fillPaint(Rect.fromLTRB(40, top, 60, 89), light, dark),
  );
  glossArc(canvas, const Offset(50, 78), 6, alpha: 0.7);
  canvas.drawPath(glass, linePaint());
}

/// En mjuk, sexuddig snöflinga: rundade armar med kontur och små grenar.
void drawFlake(Canvas canvas, Offset c, double r) {
  final arms = Path();
  for (var k = 0; k < 6; k++) {
    final a = k * pi / 3 + pi / 6;
    final d = Offset(cos(a), sin(a));
    final end = c + d * r;
    arms
      ..moveTo(c.dx, c.dy)
      ..lineTo(end.dx, end.dy);
    final mid = c + d * (r * 0.6);
    for (final s in [-1.0, 1.0]) {
      final b = a + s * pi / 3.6;
      final twig = mid + Offset(cos(b), sin(b)) * (r * 0.34);
      arms
        ..moveTo(mid.dx, mid.dy)
        ..lineTo(twig.dx, twig.dy);
    }
  }
  outlinedStroke(
    canvas,
    arms,
    r * 0.24,
    Rect.fromCircle(center: c, radius: r),
    const Color(0xFFE6F6FF),
    const Color(0xFF9FD5FA),
  );
  canvas.drawCircle(c, r * 0.22, Paint()..color = Colors.white);
}
