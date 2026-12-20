import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/favourites.dart';
import '../../ui/icons.dart' show Glyph, paintGlyph;
import '../base.dart';
import 'weather_icons.dart' show boltShape, drawSun;

/// Favoritvädrens små bilder, efter raden i sammanfattningen och i listan i
/// Inställningar. Formspråket som väderikonerna, i en ruta på 100.
void paintFavouriteIcon(Canvas canvas, Size size, FavouriteIcon icon) {
  canvas.save();
  canvas.scale(size.width / 100);
  switch (icon) {
    case FavouriteIcon.coolSun:
      _coolSun(canvas);
    case FavouriteIcon.iceCream:
      _iceCream(canvas);
    case FavouriteIcon.flake:
      drawFlake(canvas, const Offset(50, 50), 42);
    case FavouriteIcon.snowman:
      _snowman(canvas);
    case FavouriteIcon.winterSun:
      _winterSun(canvas);
    case FavouriteIcon.windWalker:
      _windWalker(canvas);
    case FavouriteIcon.flyingBeanie:
      _flyingBeanie(canvas);
    case FavouriteIcon.sleepingCat:
      _sleepingCat(canvas);
    case FavouriteIcon.boots:
      _boots(canvas);
    case FavouriteIcon.bolts:
      _bolts(canvas);
    case FavouriteIcon.teaCup:
      _teaCup(canvas);
    case FavouriteIcon.happySun:
      _happySun(canvas);
    case FavouriteIcon.beamingSun:
      _beamingSun(canvas);
    case FavouriteIcon.swim:
      _swim(canvas);
    case FavouriteIcon.beanie:
      _beanie(canvas);
    case FavouriteIcon.mittens:
      _mittens(canvas);
    case FavouriteIcon.coldWalk:
      _coldWalk(canvas);
    case FavouriteIcon.happyHeart:
      _happyHeart(canvas);
    case FavouriteIcon.happyDrop:
      _happyDrop(canvas);
    case FavouriteIcon.kite:
      _kite(canvas);
    case FavouriteIcon.window:
      _window(canvas);
    case FavouriteIcon.happyThunder:
      _happyThunder(canvas);
    case FavouriteIcon.catWindow:
      _catWindow(canvas);
    case FavouriteIcon.umbrella:
      paintGlyph(canvas, const Size(100, 100), Glyph.umbrella);
    case FavouriteIcon.wind:
      paintGlyph(canvas, const Size(100, 100), Glyph.wind);
    case FavouriteIcon.warmth:
      _thermo(canvas, warm: true);
    case FavouriteIcon.cold:
      _thermo(canvas, warm: false);
  }
  canvas.restore();
}

/// Fyllning med toning och kontur.
void _shape(
  Canvas c,
  Path p,
  Color top,
  Color bottom, {
  double line = outlineWidth,
}) {
  c.drawPath(p, fillPaint(p.getBounds(), top, bottom));
  c.drawPath(p, linePaint(outlineColor, line));
}

Path _oval(double x, double y, double rx, [double? ry]) => Path()
  ..addOval(
    Rect.fromCenter(
      center: Offset(x, y),
      width: rx * 2,
      height: (ry ?? rx) * 2,
    ),
  );

Path _rr(double l, double t, double r, double b, double rad) =>
    Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(rad)));

void _coolSun(Canvas c) {
  drawSun(c, const Offset(50, 50), 29);
  final dark = Paint()..color = const Color(0xFF27324F);
  // Solglasögonen.
  for (final x in [37.5, 62.5]) {
    final lens = Path()
      ..moveTo(x - 11, 40)
      ..lineTo(x + 11, 40)
      ..cubicTo(x + 11, 54, x + 6, 57, x, 57)
      ..cubicTo(x - 6, 57, x - 11, 54, x - 11, 40)
      ..close();
    c.drawPath(lens, dark);
    c.drawPath(lens, linePaint(const Color(0xFF27324F), 2.6));
    c.drawLine(
      Offset(x - 5.5, 50),
      Offset(x - 0.5, 43.5),
      linePaint(Colors.white.withValues(alpha: 0.75), 3),
    );
  }
  c.drawLine(
    const Offset(24, 41),
    const Offset(76, 41),
    linePaint(const Color(0xFF27324F), 4),
  );
  c.drawPath(
    Path()
      ..moveTo(39, 64)
      ..quadraticBezierTo(50, 74, 61, 64),
    linePaint(const Color(0xFF8A4B12), 3.4),
  );
}

void _iceCream(Canvas c) {
  final cone = roundedPolygon(const [
    Offset(29, 53),
    Offset(71, 53),
    Offset(50, 97),
  ], 3);
  c.drawPath(
    cone,
    fillPaint(
      cone.getBounds(),
      const Color(0xFFFFD08A),
      const Color(0xFFE39A45),
    ),
  );
  c.save();
  c.clipPath(cone);
  for (final d in [-24.0, -10.0, 4.0, 18.0, 32.0]) {
    c.drawLine(
      Offset(28 + d, 50),
      Offset(58 + d, 98),
      linePaint(const Color(0xFFB56F28), 2.2),
    );
    c.drawLine(
      Offset(72 - d, 50),
      Offset(42 - d, 98),
      linePaint(const Color(0xFFB56F28), 2.2),
    );
  }
  c.restore();
  c.drawPath(cone, linePaint());
  _shape(
    c,
    _oval(50, 24, 18),
    const Color(0xFFFFF6D6),
    const Color(0xFFFFDF8C),
  );
  glossArc(c, const Offset(50, 24), 11);
  // Den nedre kulan med en kant som smält lite.
  _shape(
    c,
    Path()
      ..moveTo(25, 52)
      ..cubicTo(22, 24, 78, 24, 75, 52)
      ..cubicTo(75, 60, 66, 60, 65, 55)
      ..cubicTo(64, 66, 54, 66, 53, 57)
      ..cubicTo(50, 60, 45, 60, 43, 56)
      ..cubicTo(40, 62, 26, 62, 25, 52)
      ..close(),
    const Color(0xFFFFB9CB),
    const Color(0xFFF27A9B),
  );
  glossArc(c, const Offset(47, 48), 14);
}

/// Snögubben från vinterbakgrunden (sky.dart), med en tänd snölykta av
/// snöbollar bredvid sig. Ansiktet är lite större än där, för textstorleken.
void _snowman(Canvas c) {
  const top = Colors.white, low = Color(0xFFCFDFF3), coal = Color(0xFF26262E);
  const scarf = Color(0xFFE5532D), scarfDark = Color(0xFFB83E22);
  const x = 33.0;
  final dot = Paint()..color = coal;
  for (final (y, r) in [(75.0, 21.0), (50.5, 16.5), (30.5, 14.5)]) {
    _shape(
      c,
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
      top,
      low,
      line: 3.4,
    );
  }
  for (final y in [53.6, 60.0]) {
    c.drawCircle(Offset(x, y), 2.1, dot);
  }
  for (final dx in [-5.5, 5.5]) {
    c.drawCircle(Offset(x + dx, 26.5), 2.5, dot);
  }
  c.drawPath(
    Path()
      ..moveTo(x - 5.5, 36)
      ..quadraticBezierTo(x + 1, 41.5, x + 7.5, 35),
    linePaint(coal, 2.2),
  );
  // Morotsnäsan, in mot meningen.
  _shape(
    c,
    Path()
      ..moveTo(x, 28.5)
      ..lineTo(x - 15, 33)
      ..lineTo(x, 34.5)
      ..close(),
    const Color(0xFFFFB35C),
    const Color(0xFFF08A2C),
    line: 1.8,
  );
  // Halsduken med en flik.
  c.save();
  c.translate(x + 9, 45);
  c.rotate(-0.16);
  _shape(c, _rr(-4, 0, 4, 19, 2), scarf, scarfDark, line: 2.4);
  c.restore();
  _shape(
    c,
    _rr(x - 15, 41, x + 15, 49, 4),
    const Color(0xFFF27150),
    scarf,
    line: 2.4,
  );
  // Hatten, lite på sned.
  c.save();
  c.translate(x + 1, 19);
  c.rotate(0.1);
  const hat = Color(0xFF3A3A48), hatDark = Color(0xFF1C1C24);
  _shape(c, _rr(-10.5, -17, 10.5, 0, 2.4), hat, hatDark, line: 2.6);
  c.drawRect(const Rect.fromLTRB(-9.2, -6.5, 9.2, -2), Paint()..color = scarf);
  _shape(c, _rr(-17, -2.5, 17, 2.5, 2.5), hat, hatDark, line: 2.6);
  c.restore();

  // Skenet runt lyktan.
  const glow = Rect.fromLTRB(45, 45, 107, 107);
  c.drawOval(
    glow,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xE6FFD65C), Color(0x80FFD65C), Color(0x00FFD65C)],
        stops: [0.4, 0.66, 1],
      ).createShader(glow),
  );
  final inside = roundedPolygon(const [
    Offset(76, 56),
    Offset(95, 94),
    Offset(57, 94),
  ], 4);
  c.drawPath(inside, linePaint(outlineColor, 5));
  c.drawPath(inside, Paint()..color = const Color(0xFFFFC23D));
  for (final at in const [
    Offset(60, 88.5),
    Offset(92, 88.5),
    Offset(76, 88.5),
    Offset(68, 74),
    Offset(84, 74),
    Offset(76, 59.5),
  ]) {
    _shape(
      c,
      Path()..addOval(Rect.fromCircle(center: at, radius: 7.6)),
      top,
      low,
      line: 2.4,
    );
  }
}

/// Solen en kall dag: glad, med mössan på.
void _winterSun(Canvas c) {
  drawSun(c, const Offset(50, 63), 23);
  _face(c, const Offset(50, 67), 0.95, ink: const Color(0xFF8A4B12));
  c.save();
  c.translate(50, 53);
  c.scale(0.62);
  c.translate(-50, -89);
  _beanie(c);
  c.restore();
}

/// Ett vindstreck: rakt från [from] till [to] på höjden [y], och med [curl]
/// en rund båge på slutet (uppåt om den är negativ).
void _gust(Canvas c, double y, double from, double to, [double curl = 0]) {
  final path = Path()
    ..moveTo(from, y)
    ..lineTo(to, y);
  if (curl != 0) {
    path.arcTo(
      Rect.fromCircle(center: Offset(to, y + curl), radius: curl.abs()),
      curl < 0 ? pi / 2 : -pi / 2,
      (curl < 0 ? -1 : 1) * pi * 1.3,
      false,
    );
  }
  c.drawPath(path, linePaint(const Color(0xFF5FADF0), 2.5));
}

/// Mössan som blåste av: upp och ner på väg bort åt höger.
void _flyingBeanie(Canvas c) {
  _gust(c, 25, 10, 31, -8.5);
  _gust(c, 44, 3, 29);
  _gust(c, 62, 10, 36);
  _gust(c, 80, 5, 58, 7.5);
  c.save();
  c.translate(67, 47);
  c.rotate(pi - 0.5);
  c.scale(0.62);
  c.translate(-50, -52);
  _beanie(c);
  c.restore();
}

/// Någon som lutar sig mot vinden och skrattar, med halsduken rakt ut.
void _windWalker(Canvas c) {
  // Strecken går förbi hela vägen, bakom den som går.
  _gust(c, 25, 6, 83, -8.5);
  _gust(c, 43, 2, 20);
  _gust(c, 61, 6, 87, 7.5);
  _gust(c, 79, 10, 30);
  c.save();
  c.translate(8, 8);
  c.scale(0.92);
  const coat = Color(0xFFFFD65C), coatDark = Color(0xFFF2A52B);
  const jeans = Color(0xFF6C7FBE), jeansDark = Color(0xFF3A4A80);
  // Benen mitt i steget.
  for (final (leg, boot) in [
    (
      Path()
        ..moveTo(57, 72)
        ..lineTo(70, 89),
      const Offset(69, 91),
    ),
    (
      Path()
        ..moveTo(50, 72)
        ..lineTo(43, 89),
      const Offset(40, 91),
    ),
  ]) {
    outlinedStroke(
      c,
      leg,
      8,
      const Rect.fromLTRB(40, 70, 74, 92),
      jeans,
      jeansDark,
    );
    _shape(
      c,
      _rr(boot.dx - 8, boot.dy - 4, boot.dx + 6, boot.dy + 5, 4),
      const Color(0xFFFF8A80),
      const Color(0xFFD83A3A),
      line: 3,
    );
  }
  // Överkroppen och huvudet lutar framåt.
  c.save();
  c.translate(54, 74);
  c.rotate(-0.34);
  outlinedStroke(
    c,
    Path()
      ..moveTo(6, -29)
      ..cubicTo(16, -36, 22, -18, 32, -25)
      ..cubicTo(36, -28, 39, -27, 42, -24),
    6,
    const Rect.fromLTRB(4, -36, 44, -16),
    const Color(0xFFFF8A80),
    const Color(0xFFD83A3A),
  );
  _shape(
    c,
    Path()
      ..moveTo(-9, -31)
      ..lineTo(9, -31)
      ..quadraticBezierTo(15, -14, 16, 2)
      ..quadraticBezierTo(0, 8, -15, 2)
      ..quadraticBezierTo(-14, -16, -9, -31)
      ..close(),
    coat,
    coatDark,
  );
  // Armen framåt.
  outlinedStroke(
    c,
    Path()
      ..moveTo(3, -22)
      ..quadraticBezierTo(0, -9, -14, -12),
    6.5,
    const Rect.fromLTRB(-18, -24, 6, -8),
    coat,
    coatDark,
  );
  _shape(
    c,
    _rr(-11, -35, 11, -27, 4),
    const Color(0xFFFF8A80),
    const Color(0xFFD83A3A),
    line: 2.8,
  );
  const at = Offset(-1, -51);
  _shape(
    c,
    Path()..addOval(Rect.fromCircle(center: at, radius: 18)),
    const Color(0xFFFFDDB8),
    const Color(0xFFF5B98A),
  );
  // Ansiktet, vänt mot vinden.
  for (final x in [-9.5, 3.5]) {
    c.drawPath(
      Path()
        ..moveTo(x - 3.6, -49)
        ..quadraticBezierTo(x, -54.5, x + 3.6, -49),
      linePaint(_ink, 2.8),
    );
  }
  final mouth = Path()
    ..moveTo(-10, -45)
    ..lineTo(2, -45)
    ..cubicTo(2, -35.5, -10, -35.5, -10, -45)
    ..close();
  c.drawPath(mouth, Paint()..color = const Color(0xFFD9534A));
  c.drawPath(mouth, linePaint(_ink, 2));
  c.drawCircle(
    const Offset(9, -45.5),
    3.4,
    Paint()..color = const Color(0xFFFF8A80).withValues(alpha: 0.75),
  );
  // Mössan.
  _shape(
    c,
    Path()
      ..moveTo(-18, -56)
      ..cubicTo(-17, -76, 15, -78, 17, -56)
      ..close(),
    const Color(0xFF8C7BE0),
    const Color(0xFF5A49B8),
  );
  _shape(
    c,
    _rr(-20.5, -61, 19, -53, 4),
    const Color(0xFFB0A2F5),
    const Color(0xFF6A58C8),
    line: 3,
  );
  _shape(c, _oval(2, -74, 5.5), Colors.white, const Color(0xFFD5E4F3), line: 3);
  c.restore();
  c.restore();
}

/// En katt som sover gott på en kudde.
void _sleepingCat(Canvas c) {
  _shape(
    c,
    _rr(4, 70, 96, 94, 12),
    const Color(0xFF9D8DF0),
    const Color(0xFF5A49B8),
  );
  const light = Color(0xFFFFC078), dark = Color(0xFFF0913A);
  const stripe = Color(0xFFC9651B);
  // Kroppen, ihoprullad.
  final body = Path()
    ..moveTo(32, 76)
    ..cubicTo(38, 46, 46, 31, 62, 32)
    ..cubicTo(84, 34, 94, 56, 89, 74)
    ..cubicTo(87, 80, 34, 80, 32, 76)
    ..close();
  _shape(c, body, light, dark);
  for (final (a, b) in const [
    (Offset(60, 33), Offset(60, 43)),
    (Offset(72, 37), Offset(69, 46)),
    (Offset(82, 46), Offset(76, 53)),
  ]) {
    c.drawLine(a, b, linePaint(stripe, 4));
  }
  // Svansen runt om.
  outlinedStroke(
    c,
    Path()
      ..moveTo(84, 70)
      ..cubicTo(78, 78, 62, 78, 50, 75),
    7.5,
    const Rect.fromLTRB(46, 66, 90, 80),
    light,
    dark,
  );
  // Huvudet med öronen.
  for (final ear in const [
    [Offset(13, 53), Offset(13, 32), Offset(28, 43)],
    [Offset(34, 43), Offset(47, 31), Offset(50, 53)],
  ]) {
    _shape(c, roundedPolygon(ear, 3), light, dark);
  }
  _shape(c, _oval(31, 59, 22, 18), const Color(0xFFFFCB8C), dark);
  c.drawLine(const Offset(31, 43), const Offset(31, 49), linePaint(stripe, 4));
  for (final x in [22.0, 40.0]) {
    c.drawPath(
      Path()
        ..moveTo(x - 4.5, 57)
        ..quadraticBezierTo(x, 62.5, x + 4.5, 57),
      linePaint(_ink, 3),
    );
  }
  c.drawCircle(
    const Offset(31, 64.5),
    2.5,
    Paint()..color = const Color(0xFFE2574C),
  );
  for (final side in [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(31, 66.5)
        ..quadraticBezierTo(31 + side * 2, 71, 31 + side * 6, 69),
      linePaint(_ink, 2.2),
    );
  }
  // Zzz.
  for (final (x, y, s) in [(62.0, 22.0, 9.0), (79.0, 14.0, 11.0)]) {
    c.drawPath(
      Path()
        ..moveTo(x, y - s)
        ..lineTo(x + s, y - s)
        ..lineTo(x, y)
        ..lineTo(x + s, y),
      linePaint(const Color(0xFF5FADF0), 4),
    );
  }
}

void _bolts(Canvas c) {
  void one(Offset at, double s) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(s);
    c.translate(-49.5, -73.5);
    _shape(
      c,
      boltShape(),
      const Color(0xFFFFEC6E),
      const Color(0xFFFFA81E),
      line: outlineWidth / s,
    );
    c.restore();
  }

  one(const Offset(80, 38), 1.15);
  one(const Offset(34, 52), 1.8);
}

void _teaCup(Canvas c) {
  // Ångan.
  for (final x in [36.0, 56.0]) {
    final steam = Path()
      ..moveTo(x, 34)
      ..cubicTo(x - 9, 26, x + 9, 18, x, 8);
    outlinedStroke(
      c,
      steam,
      4,
      steam.getBounds().inflate(4),
      Colors.white,
      const Color(0xFFDCE8F4),
    );
  }
  // Fatet, örat och koppen.
  _shape(c, _oval(48, 88, 42, 8.5), Colors.white, const Color(0xFFC9DDF3));
  c.drawOval(
    const Rect.fromLTRB(68, 50, 93, 74),
    linePaint(outlineColor, 11.5),
  );
  c.drawOval(
    const Rect.fromLTRB(68, 50, 93, 74),
    linePaint(const Color(0xFF8CCBE0), 4.8),
  );
  _shape(
    c,
    Path()
      ..moveTo(14, 46)
      ..lineTo(80, 46)
      ..cubicTo(80, 70, 70, 88, 56, 88)
      ..lineTo(38, 88)
      ..cubicTo(24, 88, 14, 70, 14, 46)
      ..close(),
    const Color(0xFFB7E4EF),
    const Color(0xFF5FAFCC),
  );
  _shape(
    c,
    _oval(47, 46, 33, 8),
    const Color(0xFFC77A35),
    const Color(0xFFE5A55A),
  );
  // Tepåsens snöre och lapp.
  c.drawLine(
    const Offset(34, 50),
    const Offset(32, 62),
    linePaint(Colors.white, 2.6),
  );
  _shape(
    c,
    _rr(25, 61, 38, 75, 2),
    Colors.white,
    const Color(0xFFFFE3A0),
    line: 2.6,
  );
}

/// Termometern för Värme och Kyla: hög och röd med en liten sol, eller låg
/// och blå med en snöflinga.
void _thermo(Canvas c, {required bool warm}) {
  const tube = Rect.fromLTRB(22, 5, 46, 76);
  final glass = Path.combine(
    PathOperation.union,
    Path()..addRRect(RRect.fromRectAndRadius(tube, const Radius.circular(12))),
    Path()..addOval(Rect.fromCircle(center: const Offset(34, 76), radius: 19)),
  );
  c.drawPath(
    glass,
    fillPaint(glass.getBounds(), Colors.white, const Color(0xFFD5E4F3)),
  );
  final top = warm ? const Color(0xFFFF8A6B) : const Color(0xFF8FD0FF);
  final bottom = warm ? const Color(0xFFE23D3D) : const Color(0xFF2F7FDB);
  final mercury = Path.combine(
    PathOperation.union,
    Path()..addRRect(
      RRect.fromLTRBR(29, warm ? 18 : 48, 39, 80, const Radius.circular(5)),
    ),
    Path()
      ..addOval(Rect.fromCircle(center: const Offset(34, 76), radius: 12.5)),
  );
  c.drawPath(mercury, fillPaint(mercury.getBounds(), top, bottom));
  c.drawPath(glass, linePaint());
  c.drawArc(
    Rect.fromCircle(center: const Offset(34, 76), radius: 7.5),
    3.4,
    1.1,
    false,
    linePaint(Colors.white.withValues(alpha: 0.85), 3),
  );
  if (warm) {
    drawSun(c, const Offset(73, 30), 14);
  } else {
    drawFlake(c, const Offset(74, 32), 21);
  }
}

/// En hög stövel snett framifrån, tån nedåt höger.
void _boot(Canvas canvas, Color top, Color bottom) {
  final boot = Path()
    ..moveTo(19, 11)
    ..cubicTo(19, 30, 22, 44, 21, 56)
    ..cubicTo(20, 63, 18, 67, 19, 73)
    ..cubicTo(20, 78, 25, 79, 30, 81)
    ..cubicTo(38, 85, 43, 91, 53, 91)
    ..cubicTo(64, 91, 69, 84, 66, 77)
    ..cubicTo(63, 70, 53, 68, 49, 62)
    ..cubicTo(45, 56, 46, 30, 47, 11)
    ..close();
  const box = Rect.fromLTRB(18, 8, 68, 91);
  canvas.drawPath(boot, fillPaint(box, top, bottom));
  canvas.save();
  canvas.clipPath(boot);
  // Sulan följer underkanten.
  canvas.drawPath(
    Path()
      ..moveTo(16, 73)
      ..cubicTo(20, 78, 25, 79, 30, 81)
      ..cubicTo(38, 85, 43, 91, 53, 91)
      ..cubicTo(64, 91, 69, 84, 68, 79),
    linePaint(const Color(0xFFE9D9A8), 12),
  );
  // Skuggan längs skaftets högra sida.
  canvas.drawPath(
    Path()
      ..moveTo(45, 14)
      ..cubicTo(43, 34, 42, 54, 47, 62),
    linePaint(const Color(0xFF1F6B3A).withValues(alpha: 0.35), 8),
  );
  canvas.restore();
  // Glansen på skaftet och tån.
  canvas.drawPath(
    Path()
      ..moveTo(26, 24)
      ..cubicTo(27, 34, 28, 42, 28, 50),
    linePaint(Colors.white.withValues(alpha: 0.75), 4),
  );
  canvas.drawPath(
    Path()
      ..moveTo(49, 72)
      ..quadraticBezierTo(55, 73, 58, 77),
    linePaint(Colors.white.withValues(alpha: 0.75), 3.4),
  );
  canvas.drawPath(boot, linePaint());
  // Öppningen: mörk insida och en kant runt om.
  const mouth = Rect.fromLTRB(19, 5, 47, 17);
  canvas.drawOval(mouth, Paint()..color = const Color(0xFF1F5A37));
  canvas.drawOval(mouth, linePaint());
}

void _dropAt(Canvas canvas, Offset c, double s, double angle) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(angle);
  canvas.scale(s);
  final d = Path()
    ..moveTo(0, -9)
    ..cubicTo(3, -3, 7, 0, 7, 4)
    ..cubicTo(7, 8, 4, 10, 0, 10)
    ..cubicTo(-4, 10, -7, 8, -7, 4)
    ..cubicTo(-7, 0, -3, -3, 0, -9)
    ..close();
  canvas.drawPath(
    d,
    fillPaint(
      const Rect.fromLTRB(-7, -9, 7, 10),
      const Color(0xFFA8DCFF),
      const Color(0xFF4F9BE8),
    ),
  );
  canvas.drawPath(d, linePaint(outlineColor, 2.8 / s));
  canvas.restore();
}

/// Stövlarna i pölen: den ena klampar ner så att det skvätter.
void _boots(Canvas canvas) {
  canvas.save();
  // Ritad med tårna åt höger och speglad: de ska peka in mot meningen.
  canvas.translate(100, 0);
  canvas.scale(-1, 1);
  const waterTop = Color(0xFFBDE6FF), waterBottom = Color(0xFF4F9BE8);
  // Pölen.
  const pool = Rect.fromLTRB(2, 74, 98, 98);
  canvas.drawOval(pool, fillPaint(pool, waterTop, waterBottom));
  canvas.drawOval(pool, linePaint());
  const light = Color(0xFF5DAE58), dark = Color(0xFF1F6E3E);
  // Den bortre stöveln är på väg upp, med tån i vädret.
  canvas.save();
  canvas.translate(65, 37);
  canvas.rotate(-0.2);
  canvas.scale(0.8);
  canvas.translate(-40, -50);
  _boot(canvas, light, dark);
  canvas.restore();
  // Skvätten bakom foten: vattnet slår upp på båda sidor.
  final splash = Path()
    ..moveTo(10, 88)
    ..cubicTo(4, 80, 3, 72, 3, 60)
    ..cubicTo(9, 66, 12, 70, 15, 76)
    ..lineTo(56, 80)
    ..cubicTo(62, 78, 68, 72, 76, 66)
    ..cubicTo(76, 78, 70, 88, 60, 92)
    ..close();
  canvas.drawPath(
    splash,
    fillPaint(
      const Rect.fromLTRB(3, 60, 76, 92),
      const Color(0xFFDDF3FF),
      const Color(0xFF7DBDF2),
    ),
  );
  canvas.drawPath(splash, linePaint());
  // Den främre klampar ner.
  canvas.save();
  canvas.translate(-3, 15);
  canvas.scale(0.84);
  _boot(canvas, light, dark);
  canvas.restore();
  // Vattnet framför foten, och ringarna utanför.
  final front = Path()
    ..moveTo(10, 84)
    ..quadraticBezierTo(17, 78, 22, 85)
    ..quadraticBezierTo(29, 82, 34, 89)
    ..quadraticBezierTo(41, 85, 47, 90)
    ..quadraticBezierTo(54, 83, 60, 86)
    ..cubicTo(58, 95, 46, 97, 36, 96)
    ..cubicTo(22, 96, 11, 93, 10, 84)
    ..close();
  canvas.drawPath(
    front,
    fillPaint(
      const Rect.fromLTRB(10, 80, 60, 97),
      const Color(0xFFDDF3FF),
      const Color(0xFF7DBDF2),
    ),
  );
  canvas.drawPath(front, linePaint(outlineColor, 3));
  // Två ringar som går ut från foten.
  for (final (r, w) in [
    (const Rect.fromLTRB(12, 78, 92, 95), 2.6),
    (const Rect.fromLTRB(12, 79, 80, 91.5), 2.2),
  ]) {
    canvas.drawArc(
      r,
      -pi * 0.06,
      pi * 0.36,
      false,
      linePaint(Colors.white.withValues(alpha: 0.9), w),
    );
  }
  _dropAt(canvas, const Offset(5.5, 45), 0.62, -0.3);
  _dropAt(canvas, const Offset(91, 78 - 8), 0.6, 0.5);
  canvas.restore();
}

const _ink = Color(0xFF27324F);

/// Ögon, kinder och ett leende kring [c]; [s] = storleken.
void _face(Canvas c, Offset at, double s, {Color ink = _ink, Color? cheeks}) {
  for (final x in [-1.0, 1.0]) {
    c.drawCircle(at + Offset(x * 9 * s, -3 * s), 3.1 * s, Paint()..color = ink);
    c.drawCircle(
      at + Offset(x * 15.5 * s, 5 * s),
      3.8 * s,
      Paint()
        ..color = cheeks ?? const Color(0xFFFF8A80).withValues(alpha: 0.75),
    );
  }
  c.drawPath(
    Path()
      ..moveTo(at.dx - 8 * s, at.dy + 6 * s)
      ..quadraticBezierTo(at.dx, at.dy + 15 * s, at.dx + 8 * s, at.dy + 6 * s),
    linePaint(ink, 3.4 * s),
  );
}

void _happySun(Canvas c) {
  drawSun(c, const Offset(50, 50), 29);
  _face(c, const Offset(50, 50), 1.1, ink: const Color(0xFF8A4B12));
}

/// En sol som strålar: fristående strålar, blundande ögon och ett skratt.
void _beamingSun(Canvas c) {
  const at = Offset(50, 50), box = Rect.fromLTRB(4, 4, 96, 96);
  for (var i = 0; i < 10; i++) {
    final a = 2 * pi / 10 * i - pi / 2;
    final dir = Offset(cos(a), sin(a));
    // Varannan stråle kort.
    final ray = Path()
      ..moveTo(at.dx + dir.dx * 37, at.dy + dir.dy * 37)
      ..lineTo(
        at.dx + dir.dx * (i.isEven ? 45 : 41),
        at.dy + dir.dy * (i.isEven ? 45 : 41),
      );
    outlinedStroke(
      c,
      ray,
      6.5,
      box,
      const Color(0xFFFFD84F),
      const Color(0xFFFFA62B),
    );
  }
  _shape(
    c,
    _oval(50, 50, 29),
    const Color(0xFFFFE87A),
    const Color(0xFFFFB52E),
  );
  glossArc(c, at, 22);
  const ink = Color(0xFF8A4B12);
  for (final x in [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(50 + x * 11 - 5, 48)
        ..quadraticBezierTo(50 + x * 11, 40.5, 50 + x * 11 + 5, 48),
      linePaint(ink, 3.4),
    );
    c.drawCircle(
      Offset(50 + x * 18.5, 55),
      4,
      Paint()..color = const Color(0xFFFF8A80).withValues(alpha: 0.75),
    );
  }
  final mouth = Path()
    ..moveTo(40, 55)
    ..lineTo(60, 55)
    ..cubicTo(60, 71, 40, 71, 40, 55)
    ..close();
  c.drawPath(mouth, Paint()..color = const Color(0xFFD9534A));
  c.drawPath(mouth, linePaint(ink, 3));
}

/// Ett dopp: solen till höger över tre rader vågor.
void _swim(Canvas c) {
  drawSun(c, const Offset(72, 24), 15.5);
  for (final (y, light, dark) in [
    (58.0, const Color(0xFFC6ECFF), const Color(0xFF8CCBF7)),
    (73.0, const Color(0xFF9AD3FB), const Color(0xFF5FADF0)),
    (88.0, const Color(0xFF6BB5F2), const Color(0xFF3F86DB)),
  ]) {
    final wave = Path()..moveTo(8, y);
    for (var x = 8.0; x < 90; x += 28) {
      wave.cubicTo(x + 9, y - 12, x + 19, y + 12, x + 28, y);
    }
    outlinedStroke(
      c,
      wave,
      6.5,
      Rect.fromLTRB(4, y - 8, 96, y + 8),
      light,
      dark,
    );
  }
}

void _beanie(Canvas c) {
  const top = Color(0xFF8C7BE0), bottom = Color(0xFF5A49B8);
  final dome = Path()
    ..moveTo(15, 74)
    ..cubicTo(13, 36, 30, 22, 50, 22)
    ..cubicTo(70, 22, 87, 36, 85, 74)
    ..close();
  c.drawPath(dome, fillPaint(dome.getBounds(), top, bottom));
  c.save();
  c.clipPath(dome);
  // Ett stickat mönster: ett ljust band med prickar.
  c.drawPath(
    Path()
      ..moveTo(12, 52)
      ..quadraticBezierTo(50, 42, 88, 52),
    linePaint(const Color(0xFFFFD65C), 8),
  );
  c.restore();
  c.drawPath(dome, linePaint());
  _shape(c, _oval(50, 16, 12.5), Colors.white, const Color(0xFFD5E4F3));
  _shape(
    c,
    _rr(8, 66, 92, 89, 10),
    const Color(0xFFB0A2F5),
    const Color(0xFF6A58C8),
  );
  for (final x in [24.0, 37.0, 50.0, 63.0, 76.0]) {
    c.drawLine(
      Offset(x, 72),
      Offset(x, 83),
      linePaint(Colors.white.withValues(alpha: 0.5), 3.2),
    );
  }
}

void _mittens(Canvas c) {
  void one(Offset at, double turn, double flip) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(turn);
    c.scale(flip, 1);
    final hand = Path()
      ..moveTo(-15, 18)
      ..lineTo(-17, -14)
      ..cubicTo(-18, -38, 15, -38, 15, -14)
      ..lineTo(15, -6)
      ..cubicTo(19, -14, 31, -13, 29, -3)
      ..cubicTo(27, 6, 20, 11, 15, 18)
      ..close();
    _shape(c, hand, const Color(0xFFFF8A80), const Color(0xFFD83A3A));
    drawFlake(c, const Offset(-1, -10), 8.5);
    _shape(c, _rr(-19, 15, 18, 30, 6), Colors.white, const Color(0xFFD5E4F3));
    c.restore();
  }

  one(const Offset(70, 46), 0.22, -1);
  one(const Offset(31, 58), -0.16, 1);
}

/// Andedräkten som ett litet moln till vänster om [at].
void _breath(Canvas c, Offset at, double s) {
  var cloud = Path();
  for (final (x, y, r) in [
    (-9.0, 0.0, 5.0),
    (-17.0, -5.0, 8.0),
    (-19.0, 4.0, 7.0),
    (-27.0, 0.0, 6.5),
  ]) {
    cloud = Path.combine(
      PathOperation.union,
      cloud,
      Path()..addOval(
        Rect.fromCircle(center: at + Offset(x * s, y * s), radius: r * s),
      ),
    );
  }
  c.drawPath(
    cloud,
    fillPaint(cloud.getBounds(), Colors.white, const Color(0xFFDDEFFC)),
  );
  c.drawPath(cloud, linePaint(const Color(0xFF8CBBE6), 2.4));
  c.drawCircle(
    at + Offset(0.5 * s, 0.5 * s),
    2 * s,
    Paint()..color = const Color(0xFF8CBBE6),
  );
}

/// Någon på promenad i kylan, med andedräkten framför sig. Varken sol eller
/// snö runt om: bilden ska stämma i båda.
void _coldWalk(Canvas c) {
  const coat = Color(0xFFFF8A80), coatDark = Color(0xFFD83A3A);
  for (final (leg, boot) in [
    (
      Path()
        ..moveTo(67, 72)
        ..lineTo(76, 88),
      const Offset(76, 91),
    ),
    (
      Path()
        ..moveTo(58, 72)
        ..lineTo(50, 88),
      const Offset(48, 91),
    ),
  ]) {
    outlinedStroke(
      c,
      leg,
      8,
      const Rect.fromLTRB(46, 70, 80, 92),
      const Color(0xFF6C7FBE),
      const Color(0xFF3A4A80),
    );
    _shape(
      c,
      _rr(boot.dx - 8, boot.dy - 4, boot.dx + 6, boot.dy + 5, 4),
      const Color(0xFFB98A5E),
      const Color(0xFF7A5230),
      line: 3,
    );
  }
  _shape(
    c,
    Path()
      ..moveTo(53, 44)
      ..lineTo(71, 44)
      ..quadraticBezierTo(79, 60, 80, 76)
      ..quadraticBezierTo(62, 82, 45, 76)
      ..quadraticBezierTo(46, 58, 53, 44)
      ..close(),
    coat,
    coatDark,
  );
  outlinedStroke(
    c,
    Path()
      ..moveTo(65, 53)
      ..quadraticBezierTo(62, 66, 49, 64),
    6.5,
    const Rect.fromLTRB(45, 50, 68, 70),
    coat,
    coatDark,
  );
  _shape(
    c,
    Path()..addOval(Rect.fromCircle(center: const Offset(62, 27), radius: 18)),
    const Color(0xFFFFDDB8),
    const Color(0xFFF5B98A),
  );
  _shape(
    c,
    _rr(50, 41, 74, 49.5, 4),
    const Color(0xFFFFE08A),
    const Color(0xFFF2A52B),
    line: 2.8,
  );
  for (final x in [52.5, 65.5]) {
    c.drawPath(
      Path()
        ..moveTo(x - 3.6, 31)
        ..quadraticBezierTo(x, 25.5, x + 3.6, 31),
      linePaint(_ink, 2.8),
    );
  }
  c.drawCircle(
    const Offset(72, 32.5),
    3.6,
    Paint()..color = const Color(0xFFFF8A80).withValues(alpha: 0.8),
  );
  c.drawOval(
    Rect.fromCenter(center: const Offset(55, 36), width: 6, height: 5.4),
    Paint()..color = const Color(0xFFB8413A),
  );
  _breath(c, const Offset(38.5, 38), 1.12);
  _shape(
    c,
    Path()
      ..moveTo(45, 21)
      ..cubicTo(46, 2, 78, 1, 80, 21)
      ..close(),
    const Color(0xFF7DBDF5),
    const Color(0xFF3F86DB),
  );
  _shape(
    c,
    _rr(42, 15, 82, 22.5, 4),
    const Color(0xFFC6ECFF),
    const Color(0xFF8CCBF7),
    line: 3,
  );
  _shape(
    c,
    _oval(63, 4.5, 5.2),
    const Color(0xFFC6ECFF),
    const Color(0xFF8CCBF7),
    line: 3,
  );
}

/// Ett glatt hjärta: två favoriter på en gång. Ett, inte två, som såg
/// romantiskt ut (användaren 2026-12-20).
void _happyHeart(Canvas c) {
  const s = 1.3;
  c.save();
  c.translate(50, 53);
  c.scale(s);
  final heart = Path()
    ..moveTo(0, 30)
    ..cubicTo(-14, 18, -33, 6, -33, -11)
    ..cubicTo(-33, -33, -7, -35, 0, -16)
    ..cubicTo(7, -35, 33, -33, 33, -11)
    ..cubicTo(33, 6, 14, 18, 0, 30)
    ..close();
  _shape(
    c,
    heart,
    const Color(0xFFFF9FB4),
    const Color(0xFFE23D62),
    line: outlineWidth / s,
  );
  c.drawPath(
    Path()
      ..moveTo(-25, -10)
      ..quadraticBezierTo(-24, -19, -16, -21),
    linePaint(Colors.white.withValues(alpha: 0.85), 3.4),
  );
  // Ljusa kinder: de vanliga syns inte på det röda.
  _face(
    c,
    const Offset(0, -3),
    0.92,
    ink: const Color(0xFF5A1730),
    cheeks: const Color(0xFFFFD0D0).withValues(alpha: 0.6),
  );
  c.restore();
}

void _happyDrop(Canvas c) {
  final drop = Path()
    ..moveTo(50, 5)
    ..cubicTo(62, 26, 85, 44, 85, 63)
    ..cubicTo(85, 83, 69, 95, 50, 95)
    ..cubicTo(31, 95, 15, 83, 15, 63)
    ..cubicTo(15, 44, 38, 26, 50, 5)
    ..close();
  _shape(c, drop, const Color(0xFFBDE6FF), const Color(0xFF4F9BE8));
  c.drawPath(
    Path()
      ..moveTo(25, 62)
      ..quadraticBezierTo(27, 50, 35, 42),
    linePaint(Colors.white.withValues(alpha: 0.85), 4.5),
  );
  _face(c, const Offset(52, 66), 1.15);
}

/// Draken i luften: linan går spikrak från mitten, där stagen korsas, ner
/// till den som håller i den.
void _kite(Canvas c) {
  const tip = Offset(53, 4), tail = Offset(64, 53);
  const mid = Offset(57, 21.8);
  const left = Offset(35.5, 26.6), right = Offset(78.5, 17);
  // Svansen med rosetter.
  c.drawPath(
    Path()
      ..moveTo(tail.dx, tail.dy)
      ..cubicTo(60, 66, 78, 62, 75, 73)
      ..cubicTo(72, 83, 90, 78, 87, 88)
      ..cubicTo(86, 92, 89, 95, 94, 96),
    linePaint(outlineColor, 3.4),
  );
  for (final (at, color) in [
    (const Offset(68, 63.5), const Color(0xFFFF7A6B)),
    (const Offset(77, 78), const Color(0xFFFFD65C)),
    (const Offset(88, 92), const Color(0xFF6FBF73)),
  ]) {
    for (final side in [-1.0, 1.0]) {
      final bow = roundedPolygon([
        at,
        at + Offset(side * 8.5, -5),
        at + Offset(side * 8.5, 5),
      ], 2);
      c.drawPath(bow, Paint()..color = color);
      c.drawPath(bow, linePaint(outlineColor, 2.4));
    }
  }
  final kite = roundedPolygon(const [tip, right, tail, left], 3);
  c.save();
  c.clipPath(kite);
  for (final (a, b, color) in [
    (tip, left, const Color(0xFFFFD65C)),
    (tip, right, const Color(0xFFFF8A80)),
    (tail, left, const Color(0xFF6BB5F2)),
    (tail, right, const Color(0xFF7CCB80)),
  ]) {
    c.drawPath(
      Path()
        ..moveTo(mid.dx, mid.dy)
        ..lineTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..close(),
      Paint()..color = color,
    );
  }
  c.drawLine(tip, tail, linePaint(outlineColor, 2.8));
  c.drawLine(left, right, linePaint(outlineColor, 2.8));
  c.restore();
  c.drawPath(kite, linePaint());
  c.drawLine(mid, const Offset(6, 95), linePaint(const Color(0xFFE2574C), 2));
  c.drawCircle(mid, 2.6, Paint()..color = const Color(0xFFE2574C));
}

/// Fönstret inifrån: blixten ute i mörkret och gardiner på sidorna.
void _window(
  Canvas c, {
  Offset bolt = const Offset(50, 46),
  double boltSize = 1.5,
}) {
  const glass = Rect.fromLTRB(17, 13, 83, 80);
  c.drawRect(
    glass,
    fillPaint(glass, const Color(0xFF3A4A80), const Color(0xFF6C7FBE)),
  );
  c.save();
  c.translate(bolt.dx, bolt.dy);
  c.scale(boltSize);
  c.translate(-49.5, -73.5);
  _shape(
    c,
    boltShape(),
    const Color(0xFFFFEC6E),
    const Color(0xFFFFA81E),
    line: 3.3 / boltSize,
  );
  c.restore();
  const wood = Color(0xFFF6F9FD);
  c.drawRect(glass, linePaint(outlineColor, 11));
  c.drawRect(glass, linePaint(wood, 5));
  for (final side in [-1.0, 1.0]) {
    c.save();
    c.translate(50, 0);
    c.scale(side, 1);
    _shape(
      c,
      Path()
        ..moveTo(44, 8)
        ..lineTo(14, 8)
        ..cubicTo(16, 34, 24, 50, 36, 58)
        ..lineTo(36, 80)
        ..lineTo(44, 80)
        ..close(),
      const Color(0xFFFF9C8F),
      const Color(0xFFD9534A),
      line: 3,
    );
    c.restore();
  }
  _shape(c, _rr(5, 79, 95, 91, 4), Colors.white, const Color(0xFFD5E4F3));
}

/// Ett glatt åskmoln med två blixtar.
void _happyThunder(Canvas c) {
  for (final (at, size) in [
    (const Offset(36, 79), 1.05),
    (const Offset(66, 77), 0.85),
  ]) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(size);
    c.translate(-49.5, -73.5);
    _shape(
      c,
      boltShape(),
      const Color(0xFFFFEC6E),
      const Color(0xFFFFA81E),
      line: outlineWidth / size,
    );
    c.restore();
  }
  var cloud = Path()
    ..addRRect(RRect.fromLTRBR(6, 36, 94, 66, const Radius.circular(15)));
  for (final (x, y, r) in [
    (28.0, 37.0, 17.0),
    (55.0, 29.0, 23.0),
    (77.0, 42.0, 14.0),
  ]) {
    cloud = Path.combine(
      PathOperation.union,
      cloud,
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
    );
  }
  _shape(c, cloud, const Color(0xFFB9C4E6), const Color(0xFF7081BC));
  c.drawPath(
    Path()
      ..moveTo(39, 22)
      ..quadraticBezierTo(43, 13, 52, 12),
    linePaint(Colors.white.withValues(alpha: 0.8), 4),
  );
  _face(c, const Offset(50, 45), 1.15);
}

/// Katten i fönstret, bakifrån, som tittar på blixten.
void _catWindow(Canvas c) {
  _window(c, bolt: const Offset(55, 40), boltSize: 1.1);
  // Liten, så att blixten syns.
  c.save();
  c.translate(37, 85);
  c.scale(0.68);
  c.translate(-41, -84);
  const light = Color(0xFFFFC078), dark = Color(0xFFF0913A);
  const stripe = Color(0xFFC9651B);
  final body = Path()
    ..moveTo(26, 84)
    ..cubicTo(25, 66, 33, 58, 41, 58)
    ..cubicTo(49, 58, 57, 66, 56, 84)
    ..close();
  _shape(c, body, light, dark, line: 3);
  for (final ear in const [
    [Offset(30, 48), Offset(29, 35), Offset(40, 42)],
    [Offset(42, 42), Offset(53, 35), Offset(52, 48)],
  ]) {
    _shape(c, roundedPolygon(ear, 2), light, dark, line: 3);
  }
  _shape(c, _oval(41, 51, 12.5, 11), light, dark, line: 3);
  for (final x in [36.5, 41.0, 45.5]) {
    c.drawLine(Offset(x, 43.5), Offset(x, 48), linePaint(stripe, 2.4));
  }
  for (final y in [68.0, 75.0]) {
    c.drawLine(Offset(37, y), Offset(45, y), linePaint(stripe, 2.6));
  }
  // Svansen hänger ner över fönsterbrädan.
  outlinedStroke(
    c,
    Path()
      ..moveTo(51, 81)
      ..cubicTo(64, 80, 66, 86, 64, 96),
    5.4,
    const Rect.fromLTRB(48, 78, 68, 98),
    light,
    dark,
  );
  c.restore();
}
