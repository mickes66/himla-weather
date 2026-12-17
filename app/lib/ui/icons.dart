import 'dart:math';

import 'package:flutter/material.dart';

import '../art/art.dart';
import '../art/base.dart';
import '../data/calendar.dart';
import 'look.dart';

export '../art/art.dart' show paintWeatherIcon, paintMoonSurface, drawSun;
export '../art/base.dart' show litMoon;

// Appens ikoner som widgetar. Väderikonerna och dagens bilder ritas av
// grafiken i lib/art (art.dart väljer vilken); symbolerna här nedan (vind,
// paraply, termometer …) är fria som resten av koden.

/// Väderikonen för en [Look].
class WeatherIcon extends StatelessWidget {
  const WeatherIcon(this.look, {super.key, this.size = 48});

  final Look look;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _WeatherIconPainter(look)),
  );
}

class _WeatherIconPainter extends CustomPainter {
  _WeatherIconPainter(this.look);

  final Look look;

  @override
  void paint(Canvas canvas, Size size) => paintWeatherIcon(canvas, size, look);

  @override
  bool shouldRepaint(_WeatherIconPainter old) =>
      old.look.cover != look.cover ||
      old.look.fall != look.fall ||
      old.look.night != look.night ||
      old.look.thunder != look.thunder ||
      old.look.fog != look.fog;
}

/// Bilden till dagens extra i nu-rutan (högtider, himlen, väderhändelser).
class DayIconView extends StatelessWidget {
  const DayIconView(this.icon, {super.key, this.size = 22});

  final DayIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _DayIconPainter(icon)),
  );
}

class _DayIconPainter extends CustomPainter {
  _DayIconPainter(this.icon);

  final DayIcon icon;

  @override
  void paint(Canvas canvas, Size size) => paintDayIcon(canvas, size, icon);

  @override
  bool shouldRepaint(_DayIconPainter old) => old.icon != icon;
}

/// Små ikoner för detaljerna, i samma stil.
enum Glyph {
  wind,
  umbrella,
  sunrise,
  thermometer,
  pollen,
  warning,
  warningStrong,
  tyre,
  apple,
  aurora,
  mushroom,
  drop,
  feelsLike,
  uv,
}

class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {super.key, this.size = 32});

  final Glyph glyph;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _GlyphPainter(glyph)),
  );
}

/// Symbolen [glyph] i rutan [size] (även dagens blomma, lib/art).
void paintGlyph(Canvas canvas, Size size, Glyph glyph) =>
    _GlyphPainter(glyph).paint(canvas, size);

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph);

  final Glyph glyph;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    switch (glyph) {
      case Glyph.wind:
        // Tre vindlinjer med lockar.
        const box = Rect.fromLTRB(8, 10, 94, 96);
        for (final p in [
          Path()
            ..moveTo(10, 36)
            ..lineTo(44, 36)
            ..cubicTo(62, 36, 62, 12, 46, 12)
            ..cubicTo(37, 12, 35, 22, 40, 26),
          Path()
            ..moveTo(10, 56)
            ..lineTo(74, 56)
            ..cubicTo(92, 56, 92, 32, 76, 32)
            ..cubicTo(68, 32, 66, 41, 70, 45),
          Path()
            ..moveTo(10, 76)
            ..lineTo(50, 76)
            ..cubicTo(68, 76, 68, 98, 52, 98)
            ..cubicTo(44, 98, 42, 89, 47, 86),
        ]) {
          outlinedStroke(
            canvas,
            p,
            6,
            box,
            const Color(0xFFD7F1FF),
            const Color(0xFF8CCBEF),
          );
        }
      case Glyph.umbrella:
        // Handtaget under, sedan en mjuk, bågad duk med glans.
        canvas.drawPath(
          Path()
            ..moveTo(50, 40)
            ..lineTo(50, 82)
            ..cubicTo(50, 93, 36, 93, 36, 84),
          linePaint(outlineColor, 5),
        );
        final canopy = Path()
          ..moveTo(8, 54)
          ..cubicTo(8, 16, 92, 16, 92, 54)
          ..quadraticBezierTo(81, 45, 71, 54)
          ..quadraticBezierTo(60.5, 45, 50, 54)
          ..quadraticBezierTo(39.5, 45, 29, 54)
          ..quadraticBezierTo(19, 45, 8, 54)
          ..close();
        canvas.drawPath(
          canopy,
          fillPaint(
            const Rect.fromLTRB(8, 20, 92, 54),
            const Color(0xFFFFA99A),
            const Color(0xFFF0645E),
          ),
        );
        canvas.drawPath(
          Path()
            ..moveTo(50, 26)
            ..quadraticBezierTo(38, 36, 29, 52)
            ..moveTo(50, 26)
            ..quadraticBezierTo(62, 36, 71, 52),
          linePaint(Colors.white.withValues(alpha: 0.55), 2.6),
        );
        // Glansen följer dukens kant, en bit innanför.
        canvas.drawPath(
          Path()
            ..moveTo(17.5, 43.5)
            ..quadraticBezierTo(21.5, 38, 29, 35.3),
          linePaint(Colors.white.withValues(alpha: 0.85), 3.4),
        );
        canvas.drawPath(canopy, linePaint());
      case Glyph.sunrise:
        // Halv sol över en horisont.
        canvas.save();
        canvas.clipRect(const Rect.fromLTRB(0, 0, 100, 70));
        drawSun(canvas, const Offset(50, 70), 22);
        canvas.restore();
        outlinedStroke(
          canvas,
          Path()
            ..moveTo(10, 72)
            ..lineTo(90, 72),
          5,
          const Rect.fromLTRB(10, 60, 90, 80),
          const Color(0xFFFFE3A3),
          const Color(0xFFF7B04A),
        );
        outlinedStroke(
          canvas,
          Path()
            ..moveTo(28, 86)
            ..lineTo(72, 86),
          4,
          const Rect.fromLTRB(28, 80, 72, 92),
          const Color(0xFFD7F1FF),
          const Color(0xFF8CCBEF),
        );
      case Glyph.pollen:
        // En liten blomma: stjälk och blad, fem rundade kronblad, mitt.
        outlinedStroke(
          canvas,
          Path()
            ..moveTo(50, 58)
            ..quadraticBezierTo(48, 76, 52, 94),
          4,
          const Rect.fromLTRB(40, 58, 60, 94),
          const Color(0xFFB8E68C),
          const Color(0xFF6CBF4A),
        );
        final leaf = Path()
          ..moveTo(51, 82)
          ..quadraticBezierTo(62, 66, 76, 72)
          ..quadraticBezierTo(66, 86, 51, 82)
          ..close();
        canvas.drawPath(
          leaf,
          fillPaint(
            const Rect.fromLTRB(51, 66, 76, 86),
            const Color(0xFFC6EE9E),
            const Color(0xFF6CBF4A),
          ),
        );
        canvas.drawPath(leaf, linePaint(outlineColor, 3));
        var petals = Path();
        for (var k = 0; k < 5; k++) {
          final a = k * 2 * pi / 5 - pi / 2;
          petals = Path.combine(
            PathOperation.union,
            petals,
            Path()..addOval(
              Rect.fromCircle(
                center: const Offset(50, 34) + Offset(cos(a), sin(a)) * 15,
                radius: 12,
              ),
            ),
          );
        }
        canvas.drawPath(
          petals,
          fillPaint(
            const Rect.fromLTRB(26, 8, 74, 60),
            const Color(0xFFFFE98A),
            const Color(0xFFF9C23C),
          ),
        );
        canvas.drawPath(petals, linePaint());
        canvas.drawCircle(
          const Offset(50, 34),
          9,
          fillPaint(
            const Rect.fromLTRB(41, 25, 59, 43),
            const Color(0xFFFFB347),
            const Color(0xFFF08A24),
          ),
        );
        canvas.drawCircle(const Offset(50, 34), 9, linePaint(outlineColor, 3));
        glossArc(canvas, const Offset(50, 34), 5, alpha: 0.7);
      case Glyph.warning || Glyph.warningStrong:
        // En varningstriangel med rundade hörn, gul (orange när det är
        // mycket besvärligt), utropstecken och ett blänk längs vänsterkanten.
        final strong = glyph == Glyph.warningStrong;
        final triangle = roundedPolygon(const [
          Offset(50, 10),
          Offset(93, 88),
          Offset(7, 88),
        ], 12);
        canvas.drawPath(
          triangle,
          fillPaint(
            const Rect.fromLTRB(7, 10, 93, 88),
            strong ? const Color(0xFFFFC27A) : const Color(0xFFFFE680),
            strong ? const Color(0xFFF08A24) : const Color(0xFFFFC53D),
          ),
        );
        canvas.drawLine(
          const Offset(41, 30),
          const Offset(25, 59),
          linePaint(Colors.white.withValues(alpha: 0.75), 4.5),
        );
        canvas.drawPath(triangle, linePaint());
        canvas.drawLine(
          const Offset(50, 38),
          const Offset(50, 60),
          linePaint(outlineColor, 8),
        );
        canvas.drawCircle(
          const Offset(50, 74),
          5,
          Paint()..color = outlineColor,
        );
      case Glyph.tyre:
        // Ett bildäck: mörkt gummi med mönster, ljus fälg i mitten.
        const c = Offset(50, 50);
        canvas.drawCircle(
          c,
          40,
          fillPaint(
            const Rect.fromLTRB(10, 10, 90, 90),
            const Color(0xFF5B6478),
            const Color(0xFF2E3546),
          ),
        );
        for (var k = 0; k < 12; k++) {
          final a = k * pi / 6;
          final d = Offset(cos(a), sin(a));
          canvas.drawLine(
            c + d * 30,
            c + d * 37,
            linePaint(const Color(0xFF8A93A8), 3),
          );
        }
        canvas.drawCircle(c, 40, linePaint());
        canvas.drawCircle(
          c,
          20,
          fillPaint(
            const Rect.fromLTRB(30, 30, 70, 70),
            const Color(0xFFEEF2F7),
            const Color(0xFFB2C1D3),
          ),
        );
        canvas.drawCircle(c, 20, linePaint());
        canvas.drawCircle(c, 5, Paint()..color = outlineColor);
        glossArc(canvas, c, 33, alpha: 0.45);
      case Glyph.apple:
        // Ett rött äpple med stjälk och grönt blad.
        final body = Path.combine(
          PathOperation.union,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(37, 58), radius: 28),
          ),
          Path()..addOval(
            Rect.fromCircle(center: const Offset(63, 58), radius: 28),
          ),
        );
        canvas.drawPath(
          body,
          fillPaint(
            const Rect.fromLTRB(9, 30, 91, 86),
            const Color(0xFFFF8A80),
            const Color(0xFFD83A3A),
          ),
        );
        canvas.drawPath(body, linePaint());
        canvas.drawLine(
          const Offset(50, 34),
          const Offset(54, 14),
          linePaint(const Color(0xFF7A5230), 4.5),
        );
        final leaf = Path()
          ..moveTo(55, 22)
          ..quadraticBezierTo(68, 8, 82, 16)
          ..quadraticBezierTo(70, 30, 55, 22)
          ..close();
        canvas.drawPath(
          leaf,
          fillPaint(
            const Rect.fromLTRB(55, 8, 82, 30),
            const Color(0xFFC6EE9E),
            const Color(0xFF6CBF4A),
          ),
        );
        canvas.drawPath(leaf, linePaint(outlineColor, 3));
        glossArc(canvas, const Offset(35, 56), 18, alpha: 0.8);
      case Glyph.aurora:
        // Norrsken: två böljande band, grönt och lila, och en liten stjärna.
        for (final (y, top, bottom) in [
          (34.0, const Color(0xFFB8F5C8), const Color(0xFF2FBF85)),
          (58.0, const Color(0xFFD9C8FF), const Color(0xFF8A6FE0)),
        ]) {
          final band = Path()
            ..moveTo(10, y + 6)
            ..cubicTo(30, y - 14, 50, y + 22, 90, y - 4)
            ..lineTo(90, y + 12)
            ..cubicTo(50, y + 38, 30, y + 2, 10, y + 22)
            ..close();
          canvas.drawPath(
            band,
            fillPaint(Rect.fromLTRB(10, y - 14, 90, y + 38), top, bottom),
          );
          canvas.drawPath(band, linePaint(outlineColor, 3));
        }
        final star = Path()
          ..moveTo(78, 14)
          ..quadraticBezierTo(78, 22, 86, 22)
          ..quadraticBezierTo(78, 22, 78, 30)
          ..quadraticBezierTo(78, 22, 70, 22)
          ..quadraticBezierTo(78, 22, 78, 14)
          ..close();
        canvas.drawPath(star, Paint()..color = const Color(0xFFFFE680));
      case Glyph.mushroom:
        // En karljohan: brun hatt, ljus fot.
        final stem = RRect.fromRectAndRadius(
          const Rect.fromLTRB(36, 48, 64, 90),
          const Radius.circular(12),
        );
        canvas.drawRRect(
          stem,
          fillPaint(
            const Rect.fromLTRB(36, 48, 64, 90),
            const Color(0xFFFBF2DE),
            const Color(0xFFDCC9A0),
          ),
        );
        canvas.drawRRect(stem, linePaint());
        final cap = Path()
          ..moveTo(10, 56)
          ..cubicTo(12, 16, 88, 16, 90, 56)
          ..quadraticBezierTo(50, 66, 10, 56)
          ..close();
        canvas.drawPath(
          cap,
          fillPaint(
            const Rect.fromLTRB(10, 20, 90, 62),
            const Color(0xFFD9A06A),
            const Color(0xFF8D5A2B),
          ),
        );
        canvas.drawPath(cap, linePaint());
        glossArc(canvas, const Offset(40, 42), 16, alpha: 0.7);
      case Glyph.thermometer:
        drawThermometer(canvas);
      case Glyph.uv:
        // En hel sol med strålar.
        drawSun(canvas, const Offset(50, 50), 25);
      case Glyph.feelsLike:
        // Termometern till höger, blåst som sveper förbi till vänster.
        canvas.save();
        canvas.translate(16, 0);
        drawThermometer(canvas);
        canvas.restore();
        for (final p in [
          Path()
            ..moveTo(6, 34)
            ..lineTo(30, 34)
            ..cubicTo(42, 34, 42, 18, 32, 18),
          Path()
            ..moveTo(6, 54)
            ..lineTo(40, 54),
          Path()
            ..moveTo(6, 74)
            ..lineTo(28, 74)
            ..cubicTo(40, 74, 40, 90, 30, 90),
        ]) {
          outlinedStroke(
            canvas,
            p,
            5,
            const Rect.fromLTRB(6, 18, 42, 90),
            const Color(0xFFD7F1FF),
            const Color(0xFF8CCBEF),
          );
        }
      case Glyph.drop:
        // En rund vattendroppe med glans.
        final drop = Path()
          ..moveTo(50, 8)
          ..cubicTo(62, 28, 82, 46, 82, 64)
          ..cubicTo(82, 82, 68, 94, 50, 94)
          ..cubicTo(32, 94, 18, 82, 18, 64)
          ..cubicTo(18, 46, 38, 28, 50, 8)
          ..close();
        canvas.drawPath(
          drop,
          fillPaint(
            const Rect.fromLTRB(18, 8, 82, 94),
            const Color(0xFFA8DCFF),
            const Color(0xFF4F9BE8),
          ),
        );
        canvas.drawArc(
          const Rect.fromLTRB(28, 50, 62, 84),
          pi * 0.62,
          pi * 0.5,
          false,
          linePaint(Colors.white.withValues(alpha: 0.85), 4),
        );
        glossArc(canvas, const Offset(38, 54), 5, alpha: 0.8);
        canvas.drawPath(drop, linePaint());
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.glyph != glyph;
}
