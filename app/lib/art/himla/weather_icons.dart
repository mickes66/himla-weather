import 'dart:math';

import 'package:flutter/material.dart';

import '../../ui/look.dart';
import '../base.dart';

// Himla Väders väderikoner, sol, måne, moln och droppar, ritade i en glad,
// mjuk och tecknad stil: mjuka fyllningar med lätt toning, en mörkblå
// kontur med rundade hörn, glans på det runda. Inte fri: se LICENSE-ARTWORK.

/// Blixten i åskikonen (i 100-rutan, x 35–64, y 50–97), med rundade hörn.
/// Himlen ritar samma blixt i stort.
Path boltShape() => roundedPolygon(const [
  Offset(48, 50),
  Offset(35, 74),
  Offset(47, 74),
  Offset(40, 97),
  Offset(64, 67),
  Offset(52, 67),
  Offset(60, 50),
], 2.6);

/// En tjock skära som lyser till höger: nattens symbol i de små ikonerna,
/// samma oavsett fas så att den aldrig förväxlas med solen.
Path crescentMoon(Offset c, double r) => Path.combine(
  PathOperation.difference,
  Path()..addOval(Rect.fromCircle(center: c, radius: r)),
  Path()..addOval(
    Rect.fromCircle(center: c + Offset(-r * 0.7, -r * 0.2), radius: r * 0.82),
  ),
);

/// Kratrar och mörka "hav" på månskivan, i delar av radien.
const _maria = [(-0.28, -0.3, 0.3), (0.28, -0.02, 0.24), (-0.06, 0.38, 0.2)];
const _craters = [
  (0.6, -0.3, 0.14),
  (0.52, 0.4, 0.12),
  (0.78, 0.08, 0.08),
  (-0.55, 0.12, 0.09),
  (0.14, -0.6, 0.08),
];

/// Månens yta i den upplysta delen [lit]: lila (som i Breezy) med mörkare hav och
/// små kratrar med ljus kant, klippt till [lit].
void paintMoonSurface(Canvas canvas, Path lit, Offset c, double r) {
  final box = Rect.fromCircle(center: c, radius: r);
  canvas.drawPath(
    lit,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE6DCFF), Color(0xFFA48CEB)],
      ).createShader(box),
  );
  canvas.save();
  canvas.clipPath(lit);
  for (final (dx, dy, k) in _maria) {
    canvas.drawCircle(
      c + Offset(dx, dy) * r,
      k * r,
      Paint()..color = const Color(0xFF7A62C9).withValues(alpha: 0.38),
    );
  }
  for (final (dx, dy, k) in _craters) {
    final at = c + Offset(dx, dy) * r;
    canvas.drawCircle(at, k * r, Paint()..color = const Color(0xFF8A72D8));
    canvas.drawArc(
      Rect.fromCircle(center: at, radius: k * r),
      -pi * 0.1,
      pi * 0.8,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(0.8, k * r * 0.35)
        ..color = Colors.white.withValues(alpha: 0.7),
    );
  }
  canvas.restore();
}

/// Nattens lila skära med kratrar och kontur (som i ikonerna).
void drawMoon(Canvas canvas, Offset c, double r) {
  final shape = crescentMoon(c, r);
  paintMoonSurface(canvas, shape, c, r);
  canvas.drawPath(shape, linePaint());
}

/// Solen: en mjuk krans med tolv strålar i en enda varm toning. [turn]
/// vrider kransen (radianer), för himlen där den roterar sakta.
void drawSun(Canvas canvas, Offset c, double r, {double turn = 0}) {
  final disc = Rect.fromCircle(center: c, radius: r);
  final shape = softStar(c, r, 12, 1.62, 1.16, turn: turn);
  canvas.drawPath(
    shape,
    Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFD84D), Color(0xFFF7A323)],
      ).createShader(Rect.fromCircle(center: c, radius: r * 1.7)),
  );
  canvas.drawPath(shape, linePaint());
  canvas.drawOval(
    disc.deflate(r * 0.06),
    fillPaint(disc, const Color(0xFFFFE680), const Color(0xFFFFC53D)),
  );
  glossArc(canvas, c, r * 0.62, alpha: 0.8);
}

/// Väderikonen för [look] i rutan [size] (WeatherIcon i lib/ui/icons.dart
/// och bilderna för hemskärmens widgetar).
void paintWeatherIcon(Canvas canvas, Size size, Look look) =>
    _IconPainter(look).paint(canvas, size);

/// Skugga nere till höger på ett moln (se [drawCloud]).
/// rimRight/rimRightWide: bredare skugga på högra sidans sväng, lika smal
/// längs botten som rim.
enum CloudShade { none, arc, rim, rimStrong, rimRight, rimRightWide }

/// Molnens toner: ljusblått (standard i ikonerna), grått, mörkt (åska) och
/// vitt (appikonen, mot blå himmel).
enum CloudTone { light, grey, dark, white }

/// Molnformerna per rektangel i 100-rutan (se `drawCloud`).
final _cloudShapes = <Rect, Path>{};

/// Molnet: tre bubblor på en rundad botten, som en enda form med kontur
/// och en vit glansbåge på den stora bubblan. [b] i 100-rutan.
///
/// [underside] (0–1): tecknad 3D, en mörkare undersida under en ljus ovansida.
/// [shade]: skugga nere till höger som speglar blänket uppe till vänster —
/// en båge på högra bubblan eller en smal kant längs nedre högra konturen
/// (appikonens vita moln).
void drawCloud(
  Canvas canvas,
  Rect b,
  CloudTone tone, {
  double underside = 0,
  CloudShade shade = CloudShade.none,
}) {
  final w = b.width, h = b.height;
  final big = Rect.fromCircle(
    center: Offset(b.left + w * 0.45, b.top + h * 0.42),
    radius: h * 0.42,
  );
  // Formen räknas ut en gång per rektangel (molnen ritas i samma få
  // rutor i alla ikoner) och återanvänds.
  final shape = _cloudShapes.putIfAbsent(b, () {
    var shape = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(b.left, b.top + h * 0.5, b.right, b.bottom),
          Radius.circular(h * 0.25),
        ),
      );
    for (final o in [
      Rect.fromCircle(
        center: Offset(b.left + w * 0.22, b.top + h * 0.6),
        radius: h * 0.28,
      ),
      big,
      Rect.fromCircle(
        center: Offset(b.left + w * 0.74, b.top + h * 0.56),
        radius: h * 0.3,
      ),
    ]) {
      shape = Path.combine(PathOperation.union, shape, Path()..addOval(o));
    }
    return shape;
  });
  final (top, bottom) = switch (tone) {
    CloudTone.light => (const Color(0xFFC4E9FB), const Color(0xFF93CFF1)),
    CloudTone.grey => (const Color(0xFFDCE4EE), const Color(0xFFB2C1D3)),
    CloudTone.dark => (const Color(0xFFA9B6C9), const Color(0xFF7D8DA6)),
    // En gnutta ton upptill så att det vita blänket syns, och skugga nedåt
    // så att molnet inte blir platt.
    CloudTone.white => (const Color(0xFFEDF4FC), const Color(0xFFD9E5F2)),
  };
  canvas.drawPath(shape, fillPaint(b, top, bottom));
  if (underside > 0) {
    // Undersidan i skugga: formen igen, uppflyttad och ljus, klippt till
    // molnet, lämnar ett mörkare band längs botten.
    canvas.save();
    canvas.clipPath(shape);
    canvas.drawPath(
      shape,
      Paint()
        ..color = Color.lerp(
          bottom,
          const Color(0xFF9DB3D1),
          underside,
        )!.withValues(alpha: 0.9),
    );
    canvas.drawPath(
      shape.shift(Offset(0, -h * 0.16)),
      fillPaint(b, top, Color.lerp(top, bottom, 0.5)!),
    );
    canvas.restore();
  }
  const shadow = Color(0xFF9DB3D1);
  switch (shade) {
    case CloudShade.none:
      break;
    case CloudShade.arc:
      final right = Offset(b.left + w * 0.74, b.top + h * 0.56);
      final r = h * 0.3 - h * 0.09;
      canvas.drawArc(
        Rect.fromCircle(center: right, radius: r),
        -pi * 0.12,
        pi * 0.5,
        false,
        linePaint(shadow, max(2.2, r * 0.32)),
      );
    case CloudShade.rim ||
        CloudShade.rimStrong ||
        CloudShade.rimRight ||
        CloudShade.rimRightWide:
      // Formen igen, flyttad upp åt vänster, ovanpå en skuggfärgad yta,
      // klippt till molnet: kvar blir en smal skära längs nedre högra kanten
      // (åt vänster = bredd på högra sidan, uppåt = bredd längs botten).
      final (dx, dy) = switch (shade) {
        CloudShade.rimStrong => (0.11, 0.11),
        CloudShade.rimRight => (0.12, 0.07),
        CloudShade.rimRightWide => (0.16, 0.07),
        _ => (0.07, 0.07),
      };
      canvas.save();
      canvas.clipPath(shape);
      canvas.drawPath(shape, Paint()..color = shadow);
      canvas.drawPath(
        shape.shift(Offset(-h * dx, -h * dy)),
        fillPaint(b, top, bottom),
      );
      canvas.restore();
  }
  glossArc(
    canvas,
    big.center,
    big.width / 2 - h * 0.11,
    alpha: tone == CloudTone.dark
        ? 0.55
        : tone == CloudTone.white
        ? 1
        : 0.9,
  );
  canvas.drawPath(shape, linePaint());
}

/// Droppens blänk: ingen, en båge på bulan, ett streck längs kanten (med
/// eller utan en liten prick) eller en fylld skära längs kanten.
enum DropGloss { none, arc, edge, edgeDot, filled }

/// En droppe, lite lutad.
///
/// [gloss]: ett vitt blänk (appikonen, där droppen är stor).
void drawDrop(
  Canvas canvas,
  Offset c,
  double h, {
  DropGloss gloss = DropGloss.none,
}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(0.25);
  final w = h * 0.66;
  final p = Path()
    ..moveTo(0, -h / 2)
    ..cubicTo(w * 0.18, -h * 0.18, w / 2, h * 0.04, w / 2, h * 0.17)
    ..arcToPoint(Offset(-w / 2, h * 0.17), radius: Radius.circular(w / 2))
    ..cubicTo(-w / 2, h * 0.04, -w * 0.18, -h * 0.18, 0, -h / 2)
    ..close();
  final box = Rect.fromLTWH(-w / 2, -h / 2, w, h);
  canvas.drawPath(
    p,
    fillPaint(box, const Color(0xFF8FD6FF), const Color(0xFF3A8FE8)),
  );
  final white = Colors.white.withValues(alpha: 0.9);
  // Längs vänsterkanten, som droppens form: från spetsen ner mot bulan.
  final edge = Path()
    ..moveTo(-w * 0.06, -h * 0.25)
    ..quadraticBezierTo(-w * 0.36, h * 0.0, -w * 0.25, h * 0.25);
  switch (gloss) {
    case DropGloss.none:
      break;
    case DropGloss.arc:
      canvas.drawArc(
        Rect.fromCircle(center: Offset(0, h * 0.17), radius: w * 0.3),
        pi * 0.95,
        pi * 0.45,
        false,
        linePaint(white, max(1.6, w * 0.16)),
      );
    case DropGloss.edge:
      // Längs vänsterkonturen själv, klippt till droppen så att blänket går
      // ända ut mot konturen: tunt mot spetsen, bredast nere vid kroppen där
      // ytan är rundast, och rundat i nedre änden.
      final side = Path()
        ..moveTo(-w / 2, h * 0.17)
        ..cubicTo(-w / 2, h * 0.04, -w * 0.18, -h * 0.18, 0, -h / 2);
      final metric = side.computeMetrics().first;
      final from = metric.length * 0.03, to = metric.length * 0.72;
      const n = 24;
      final outer = <Offset>[], inner = <Offset>[];
      for (var i = 0; i <= n; i++) {
        final u = i / n; // 0 nere vid kroppen, 1 mot spetsen
        final t = metric.getTangentForOffset(from + (to - from) * u)!;
        final normal = Offset(-t.vector.dy, t.vector.dx); // in i droppen
        // Konturens innerkant ligger ~1,3 in; därifrån rundat upp till det
        // bredaste en bit upp från kroppen, sedan jämnt tunnare mot spetsen
        // (droppen är smal där).
        final rise = sin(pi / 2 * min(1.0, u / 0.22));
        final fall = pow(1 - max(0.0, u - 0.22) / 0.78, 1.4);
        final width = 1.3 + w * 0.22 * rise * fall;
        outer.add(t.position - normal * 2);
        inner.add(t.position + normal * width);
      }
      canvas.save();
      canvas.clipPath(p);
      canvas.drawPath(
        Path()..addPolygon([...outer, ...inner.reversed], true),
        Paint()..color = white,
      );
      canvas.restore();
    case DropGloss.edgeDot:
      canvas.drawPath(edge, linePaint(white, max(1.6, w * 0.13)));
      canvas.drawCircle(
        Offset(-w * 0.1, h * 0.37),
        w * 0.065,
        Paint()..color = white,
      );
    case DropGloss.filled:
      canvas.drawPath(
        Path()
          ..moveTo(-w * 0.04, -h * 0.3)
          ..quadraticBezierTo(-w * 0.42, h * 0.02, -w * 0.3, h * 0.28)
          ..quadraticBezierTo(-w * 0.2, h * 0.04, -w * 0.04, -h * 0.3)
          ..close(),
        Paint()..color = white,
      );
  }
  canvas.drawPath(p, linePaint(outlineColor, 2.6));
  canvas.restore();
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.look);

  final Look look;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final l = look;
    final showers = l.cover == Cover.clear || l.cover == Cover.partly;
    final wet = l.fall != Fall.none || l.thunder;

    if (l.fog && !wet) {
      drawCloud(canvas, const Rect.fromLTRB(22, 14, 82, 50), CloudTone.light);
      _fog(canvas, [62, 74, 86]);
    } else if (wet) {
      if (showers) _sky(canvas, const Offset(66, 30), 15);
      drawCloud(
        canvas,
        const Rect.fromLTRB(10, 20, 80, 62),
        l.thunder
            ? CloudTone.dark
            : showers
            ? CloudTone.light
            : CloudTone.grey,
      );
      if (l.thunder) {
        _bolt(canvas);
        if (l.fall != Fall.none) {
          drawDrop(canvas, const Offset(26, 78), 13);
          drawDrop(canvas, const Offset(70, 80), 13);
        }
      } else {
        switch (l.fall) {
          case Fall.drizzle:
            drawDrop(canvas, const Offset(34, 78), 11);
            drawDrop(canvas, const Offset(58, 84), 11);
          case Fall.rain:
            drawDrop(canvas, const Offset(26, 76), 15);
            drawDrop(canvas, const Offset(46, 86), 15);
            drawDrop(canvas, const Offset(66, 76), 15);
          case Fall.snow:
            _flake(canvas, const Offset(26, 78), 9.5);
            _flake(canvas, const Offset(48, 88), 9.5);
            _flake(canvas, const Offset(68, 76), 9.5);
          case Fall.sleet:
            drawDrop(canvas, const Offset(32, 78), 14);
            _flake(canvas, const Offset(58, 82), 9.5);
          case Fall.none:
            break;
        }
      }
    } else {
      switch (l.cover) {
        case Cover.clear:
          _sky(canvas, const Offset(50, 50), l.night ? 26 : 25, big: true);
        case Cover.partly:
          _sky(canvas, const Offset(62, 38), l.night ? 19 : 16);
          drawCloud(
            canvas,
            const Rect.fromLTRB(8, 40, 76, 84),
            CloudTone.light,
          );
        case Cover.mostly:
          _sky(canvas, const Offset(68, 30), l.night ? 15 : 13);
          drawCloud(
            canvas,
            const Rect.fromLTRB(38, 24, 92, 60),
            CloudTone.grey,
          );
          drawCloud(
            canvas,
            const Rect.fromLTRB(6, 42, 76, 86),
            CloudTone.light,
          );
        // Mulet: bara grått, inget blått.
        case Cover.overcast:
          drawCloud(
            canvas,
            const Rect.fromLTRB(36, 20, 94, 58),
            CloudTone.dark,
          );
          drawCloud(canvas, const Rect.fromLTRB(6, 38, 78, 84), CloudTone.grey);
      }
    }
    canvas.restore();
  }

  /// Solen eller (på natten) månen.
  void _sky(Canvas canvas, Offset c, double r, {bool big = false}) =>
      look.night ? _moon(canvas, c, r, sparkles: big) : drawSun(canvas, c, r);

  /// Månen: en lila skära med kratrar (fasen visas på himlen och i
  /// solrutan, inte i de små ikonerna).
  void _moon(Canvas canvas, Offset c, double r, {bool sparkles = false}) {
    drawMoon(canvas, c, r);
    if (sparkles) {
      _sparkle(canvas, c + Offset(r * 1.15, -r * 0.6), r * 0.3);
      _sparkle(canvas, c + Offset(-r * 1.05, r * 0.75), r * 0.2);
    }
  }

  /// En liten fyruddig stjärna.
  void _sparkle(Canvas canvas, Offset c, double r) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFE6DCFF));
  }

  void _flake(Canvas canvas, Offset c, double r) => drawFlake(canvas, c, r);

  /// Blixten, med rundade hörn.
  void _bolt(Canvas canvas) {
    final p = boltShape();
    canvas.drawPath(
      p,
      fillPaint(
        const Rect.fromLTRB(35, 50, 64, 97),
        const Color(0xFFFFEC6E),
        const Color(0xFFFFB21E),
      ),
    );
    canvas.drawPath(p, linePaint(outlineColor, 3));
  }

  void _fog(Canvas canvas, List<double> ys) {
    for (final (i, y) in ys.indexed) {
      final inset = i.isOdd ? 12.0 : 0.0;
      outlinedStroke(
        canvas,
        Path()
          ..moveTo(16 + inset, y)
          ..lineTo(84 - inset / 2, y),
        4.5,
        const Rect.fromLTRB(14, 0, 86, 100),
        const Color(0xFFE3ECF5),
        const Color(0xFFB9CADB),
      );
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.look.cover != look.cover ||
      old.look.fall != look.fall ||
      old.look.night != look.night ||
      old.look.thunder != look.thunder ||
      old.look.fog != look.fog;
}
