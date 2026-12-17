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
    case FavouriteIcon.boots:
      _boots(canvas);
    case FavouriteIcon.candle:
      _candle(canvas);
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
    case FavouriteIcon.firTree:
      _firTree(canvas);
    case FavouriteIcon.hearts:
      _hearts(canvas);
    case FavouriteIcon.happyDrop:
      _happyDrop(canvas);
    case FavouriteIcon.kite:
      _kite(canvas);
    case FavouriteIcon.window:
      _window(canvas);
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

void _snowman(Canvas c) {
  const top = Colors.white, low = Color(0xFFC9DDF3), coal = Color(0xFF27324F);
  for (final (a, b, d, e) in [
    (27.0, 73.0, 7.0, 60.0),
    (73.0, 73.0, 93.0, 60.0),
  ]) {
    c.drawLine(
      Offset(a, b),
      Offset(d, e),
      linePaint(const Color(0xFF7A5230), 4),
    );
    final mid = Offset.lerp(Offset(a, b), Offset(d, e), 0.65)!;
    c.drawLine(
      mid,
      mid + const Offset(0, -9),
      linePaint(const Color(0xFF7A5230), 3.2),
    );
  }
  _shape(c, _oval(50, 79, 27, 18.5), top, low);
  // Stort huvud, så att ansiktet syns även i textstorlek.
  _shape(c, _oval(50, 40, 25, 23.5), top, low);
  c.drawCircle(const Offset(48, 82), 3.2, Paint()..color = coal);
  // Halsduken.
  _shape(
    c,
    _rr(59, 62, 70, 85, 3),
    const Color(0xFFFF8A80),
    const Color(0xFFD83A3A),
    line: 2.8,
  );
  _shape(
    c,
    _rr(29, 57, 71, 68, 5.5),
    const Color(0xFFFF8A80),
    const Color(0xFFD83A3A),
    line: 2.8,
  );
  // Ansiktet, med näsan in mot meningen.
  for (final x in [38.5, 57.0]) {
    c.drawCircle(Offset(x, 33), 3.7, Paint()..color = coal);
  }
  _shape(
    c,
    Path()
      ..moveTo(48, 39)
      ..lineTo(26, 46.5)
      ..quadraticBezierTo(23.5, 48.5, 26.5, 48.8)
      ..lineTo(48, 48.8)
      ..quadraticBezierTo(52.5, 44, 48, 39)
      ..close(),
    const Color(0xFFFFB35C),
    const Color(0xFFF08A2C),
    line: 2.4,
  );
  // Hatten.
  _shape(
    c,
    _rr(34, 2, 66, 20, 3),
    const Color(0xFF4C5C86),
    const Color(0xFF27324F),
  );
  _shape(
    c,
    _rr(25, 17, 75, 24.5, 3.7),
    const Color(0xFF4C5C86),
    const Color(0xFF27324F),
  );
}

void _candle(Canvas c) {
  const glow = Rect.fromLTRB(20, -4, 76, 52);
  c.drawOval(
    glow,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xCCFFD65C), Color(0x66FFD65C), Color(0x00FFD65C)],
        stops: [0.3, 0.6, 1],
      ).createShader(glow),
  );
  // Staken med handtag.
  c.drawOval(const Rect.fromLTRB(70, 66, 94, 88), linePaint(outlineColor, 11));
  c.drawOval(
    const Rect.fromLTRB(70, 66, 94, 88),
    linePaint(const Color(0xFFF2B84B), 4.6),
  );
  _shape(c, _rr(36, 42, 60, 84, 5), Colors.white, const Color(0xFFF0DFC8));
  c.drawLine(
    const Offset(43, 52),
    const Offset(43, 70),
    linePaint(Colors.white, 3.6),
  );
  _shape(
    c,
    Path()
      ..moveTo(12, 78)
      ..lineTo(84, 78)
      ..cubicTo(82, 92, 72, 96, 60, 96)
      ..lineTo(36, 96)
      ..cubicTo(24, 96, 14, 92, 12, 78)
      ..close(),
    const Color(0xFFFFD977),
    const Color(0xFFDD9420),
  );
  _shape(
    c,
    Path()
      ..moveTo(48, 4)
      ..cubicTo(60, 18, 62, 24, 60, 31)
      ..cubicTo(58, 40, 38, 40, 36, 31)
      ..cubicTo(34, 24, 38, 18, 48, 4)
      ..close(),
    const Color(0xFFFFF3A8),
    const Color(0xFFFF9A2E),
    line: 3,
  );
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
void _face(Canvas c, Offset at, double s, {Color ink = _ink}) {
  for (final x in [-1.0, 1.0]) {
    c.drawCircle(at + Offset(x * 9 * s, -3 * s), 3.1 * s, Paint()..color = ink);
    c.drawCircle(
      at + Offset(x * 15.5 * s, 5 * s),
      3.8 * s,
      Paint()..color = const Color(0xFFFF8A80).withValues(alpha: 0.75),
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

/// En gran med snö på grenarna.
void _firTree(Canvas c) {
  _shape(
    c,
    _rr(43, 78, 57, 96, 3),
    const Color(0xFFA8744A),
    const Color(0xFF7A5230),
  );
  for (final (top, bottom, half) in [
    (40.0, 84.0, 36.0),
    (22.0, 62.0, 28.0),
    (4.0, 40.0, 20.0),
  ]) {
    final tier = roundedPolygon([
      Offset(50, top),
      Offset(50 + half, bottom),
      Offset(50 - half, bottom),
    ], 5);
    c.drawPath(
      tier,
      fillPaint(
        tier.getBounds(),
        const Color(0xFF6FBF73),
        const Color(0xFF1F6E3E),
      ),
    );
    c.save();
    c.clipPath(tier);
    // Snön på toppen av varje våning, med en vågig kant.
    final w = half * 0.62, y = top + (bottom - top) * 0.52;
    c.drawPath(
      Path()
        ..moveTo(50 - w - 6, top - 4)
        ..lineTo(50 + w + 6, top - 4)
        ..lineTo(50 + w + 4, y)
        ..quadraticBezierTo(50 + w * 0.6, y + 8, 50 + w * 0.3, y)
        ..quadraticBezierTo(50, y + 9, 50 - w * 0.35, y)
        ..quadraticBezierTo(50 - w * 0.7, y + 8, 50 - w - 4, y)
        ..close(),
      fillPaint(tier.getBounds(), Colors.white, const Color(0xFFDCE8F4)),
    );
    c.restore();
    c.drawPath(tier, linePaint());
  }
}

/// Två hjärtan: två favoriter på en gång.
void _hearts(Canvas c) {
  void one(Offset at, double s, double turn) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(turn);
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
        ..moveTo(-23, -9)
        ..quadraticBezierTo(-22, -19, -14, -20),
      linePaint(Colors.white.withValues(alpha: 0.85), 4),
    );
    c.restore();
  }

  one(const Offset(70, 32), 0.72, 0.22);
  one(const Offset(38, 58), 1.05, -0.16);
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
void _window(Canvas c) {
  const glass = Rect.fromLTRB(17, 13, 83, 80);
  c.drawRect(
    glass,
    fillPaint(glass, const Color(0xFF3A4A80), const Color(0xFF6C7FBE)),
  );
  c.save();
  c.translate(50, 46);
  c.scale(1.5);
  c.translate(-49.5, -73.5);
  _shape(
    c,
    boltShape(),
    const Color(0xFFFFEC6E),
    const Color(0xFFFFA81E),
    line: 2.2,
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
