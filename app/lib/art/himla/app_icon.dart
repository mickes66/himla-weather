import 'dart:math';

import 'package:flutter/material.dart';

import 'weather_icons.dart';

/// Förslag på appikon, ritade med appens egna figurer (sol, moln, måne) på
/// appens himlar. Allt i en 100-ruta; det viktiga ligger inom 18–82 så att
/// det syns i Androids runda och fyrkantiga masker.
enum IconArt {
  solOchMoln,
  dagOchNatt,
  glasrutan,
  gladaMolnet,
  gladOgon,
  gladRegnbage,
  gladDagNatt,
  gladRegn,
  ogon14(face: 1.4),
  ogon17(face: 1.7),
  ogonRegnbage(face: 1.5),
  ogonRegnbageSned(face: 1.5),
  e1(face: 1.8, cheeks: false),
  e2(face: 2.1, cheeks: false),
  e3(face: 1.9, cheeks: false, open: false),
  e4(face: 1.9, cheeks: false, glint: false),
  e5(face: 0),
  f1(face: 1.8, cheeks: false),
  f2(face: 1.8, cheeks: false),
  f3(face: 1.8, cheeks: false),
  f4(face: 1.8, cheeks: false),
  g1(face: 1.8, cheeks: false),
  g2(face: 1.8, cheeks: false),
  g3(face: 1.8, cheeks: false),
  g4(face: 1.8, cheeks: false),
  g5(face: 1.8, cheeks: false),
  h1(face: 1.8, cheeks: false),
  h2(face: 1.8, cheeks: false),
  h3(face: 1.8, cheeks: false),
  i1(face: 1.8, cheeks: false),
  i2(face: 1.8, cheeks: false),
  i3(face: 1.8, cheeks: false),
  j1(face: 1.8, cheeks: false),
  j2(face: 1.8, cheeks: false),
  k1(face: 1.8, cheeks: false),
  k2(face: 1.8, cheeks: false),
  k3(face: 1.8, cheeks: false),
  k4(face: 1.8, cheeks: false),
  l1(face: 1.8, cheeks: false),
  l2(face: 1.8, cheeks: false),
  l3(face: 1.8, cheeks: false),
  m1(face: 1.8, cheeks: false),
  m2(face: 1.8, cheeks: false),
  // Mörka varianter av M1 (önskemål om en ikon som passar mörka teman):
  // samma moln och droppe, bara himlen byts.
  n1(face: 1.8, cheeks: false),
  n2(face: 1.8, cheeks: false),
  n3(face: 1.8, cheeks: false),
  n4(face: 1.8, cheeks: false);

  const IconArt({
    this.face = 1,
    this.cheeks = true,
    this.open = true,
    this.glint = true,
  });

  /// Hur stort ansiktet är (ögon, mun, kinder); 0 = inget ansikte.
  final double face;

  /// Rosa kinder, öppna ögon (annars glada bågar) och glans i ögonen.
  final bool cheeks, open, glint;
}

const _outline = Color(0xFF3D6A96);

class IconArtPainter extends CustomPainter {
  IconArtPainter(
    this.art, {
    this.background = true,
    this.foreground = true,
    this.bleed = false,
  });

  final IconArt art;
  final bool background, foreground;

  /// Himlen fortsätter utanför 100-rutan (Androids bakgrundslager är större
  /// än det som syns).
  final bool bleed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    if (background) _background(canvas);
    if (foreground) _foreground(canvas);
    canvas.restore();
  }

  static const _box = Rect.fromLTWH(0, 0, 100, 100);

  void _daySky(Canvas canvas) => canvas.drawRect(
    bleed ? const Rect.fromLTRB(-40, -40, 140, 140) : _box,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF5DB2EE), Color(0xFFB9DDF6), Color(0xFFFDE5C9)],
        stops: [0, 0.6, 1],
      ).createShader(_box),
  );

  /// Mjuka vita moln långt bort, utan kontur (som himlen i appen).
  void _farClouds(
    Canvas canvas,
    List<(double, double, double)> at, {
    double alpha = 0.55,
    Color color = Colors.white,
  }) {
    final paint = Paint()..color = color.withValues(alpha: alpha);
    for (final (x, y, s) in at) {
      for (final (dx, dy, r) in [
        (-1.0, 0.3, 0.55),
        (0.0, 0.0, 0.8),
        (1.1, 0.35, 0.5),
      ]) {
        canvas.drawCircle(
          Offset(x + dx * s * 8, y + dy * s * 8),
          r * s * 8,
          paint,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y + s * 4),
            width: s * 22,
            height: s * 6,
          ),
          Radius.circular(s * 3),
        ),
        paint,
      );
    }
  }

  void _glow(Canvas canvas, Offset c, double r) => canvas.drawCircle(
    c,
    r,
    Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFE680).withValues(alpha: 0.7),
          const Color(0xFFFFE680).withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: r)),
  );

  void _sparkle(Canvas canvas, Offset c, double r) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFF3EEFF));
  }

  /// Appens stjärnklara natt (N1, N3; N4 utan stjärnor) eller en ljusare
  /// kvällsblå (N2).
  void _nightSky(Canvas canvas) {
    canvas.drawRect(
      bleed ? const Rect.fromLTRB(-40, -40, 140, 140) : _box,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: art == IconArt.n2
              ? const [Color(0xFF1B2D5C), Color(0xFF34407A)]
              : const [Color(0xFF060C22), Color(0xFF221D45)],
        ).createShader(_box),
    );
    if (art == IconArt.n4) return;
    for (final (x, y, r) in [
      (14.0, 16.0, 1.6),
      (88.0, 14.0, 1.2),
      (82.0, 58.0, 1.4),
      (10.0, 62.0, 1.1),
      (40.0, 12.0, 0.9),
    ]) {
      _sparkle(canvas, Offset(x, y), r);
    }
  }

  void _background(Canvas canvas) {
    if (art == IconArt.n1 ||
        art == IconArt.n2 ||
        art == IconArt.n3 ||
        art == IconArt.n4) {
      _nightSky(canvas);
    } else {
      _daySky(canvas);
    }
    switch (art) {
      case IconArt.n1 || IconArt.n2 || IconArt.n3 || IconArt.n4:
        _farClouds(canvas, [(84, 86, 1.0)], alpha: 0.12);
      case IconArt.solOchMoln ||
          IconArt.gladaMolnet ||
          IconArt.gladOgon ||
          IconArt.gladRegn ||
          IconArt.ogon14 ||
          IconArt.ogon17 ||
          IconArt.f1 ||
          IconArt.f2 ||
          IconArt.f3:
        _farClouds(canvas, [(20, 22, 0.9), (84, 86, 1.0)]);
      case IconArt.f4:
        _farClouds(canvas, [(82, 20, 0.9), (16, 88, 0.9)]);
      // Det lilla molnet uppe till vänster som regnar en droppe (droppen i
      // förgrunden), och ett långt bort nere till höger.
      case IconArt.g1 || IconArt.g2:
        _farClouds(canvas, [(22, 22, 0.9), (84, 86, 1.0)]);
      case IconArt.g3 || IconArt.g5:
        _farClouds(canvas, [(22, 22, 0.9)], alpha: 0.85);
        _farClouds(canvas, [(84, 86, 1.0)]);
      // Regnmolnet grått (H1 ljusare, H2 mörkare); H3 ritar det tecknat i
      // förgrunden.
      case IconArt.h1:
        _farClouds(
          canvas,
          [(22, 22, 0.9)],
          alpha: 0.95,
          color: const Color(0xFFB4BFCF),
        );
        _farClouds(canvas, [(84, 86, 1.0)]);
      case IconArt.h2:
        _farClouds(
          canvas,
          [(22, 22, 0.9)],
          alpha: 0.95,
          color: const Color(0xFF8E9AAE),
        );
        _farClouds(canvas, [(84, 86, 1.0)]);
      case IconArt.h3 ||
          IconArt.i1 ||
          IconArt.i2 ||
          IconArt.i3 ||
          IconArt.j1 ||
          IconArt.j2 ||
          IconArt.k1 ||
          IconArt.k2 ||
          IconArt.k3 ||
          IconArt.k4 ||
          IconArt.l1 ||
          IconArt.l2 ||
          IconArt.l3 ||
          IconArt.m1 ||
          IconArt.m2:
        _farClouds(canvas, [(84, 86, 1.0)]);
      case IconArt.g4:
        _farClouds(canvas, [(24, 22, 1.15)], alpha: 0.85);
        _farClouds(canvas, [(84, 86, 1.0)]);
      case IconArt.gladRegnbage ||
          IconArt.ogonRegnbage ||
          IconArt.ogonRegnbageSned ||
          IconArt.e1 ||
          IconArt.e2 ||
          IconArt.e3 ||
          IconArt.e4 ||
          IconArt.e5:
        _farClouds(canvas, [(84, 86, 1.0)]);
      case IconArt.glasrutan:
        _farClouds(canvas, [(16, 16, 0.8), (88, 90, 0.9)]);
      case IconArt.dagOchNatt || IconArt.gladDagNatt:
        // Natten tar den nedre högra halvan, med en mjuk båge emellan.
        final night = Path()
          ..moveTo(100, 8)
          ..quadraticBezierTo(46, 46, 8, 100)
          ..lineTo(100, 100)
          ..close();
        canvas.drawPath(
          night,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF221D45), Color(0xFF060C22)],
            ).createShader(_box),
        );
        for (final (x, y, r) in [
          (86.0, 40.0, 2.4),
          (90.0, 70.0, 1.8),
          (50.0, 88.0, 2.0),
          (70.0, 92.0, 1.4),
          (80.0, 54.0, 1.2),
        ]) {
          _sparkle(canvas, Offset(x, y), r);
        }
    }
  }

  void _foreground(Canvas canvas) {
    switch (art) {
      case IconArt.solOchMoln:
        _glow(canvas, const Offset(60, 40), 30);
        drawSun(canvas, const Offset(60, 40), 15);
        drawCloud(canvas, const Rect.fromLTRB(20, 46, 78, 80), CloudTone.light);
      case IconArt.dagOchNatt:
        _glow(canvas, const Offset(34, 34), 26);
        drawSun(canvas, const Offset(34, 34), 12);
        drawMoon(canvas, const Offset(66, 66), 14);
      case IconArt.glasrutan:
        _glow(canvas, const Offset(64, 38), 30);
        drawSun(canvas, const Offset(64, 38), 15);
        final glass = RRect.fromRectAndRadius(
          const Rect.fromLTRB(20, 22, 80, 80),
          const Radius.circular(13),
        );
        canvas.drawRRect(
          glass,
          Paint()..color = Colors.white.withValues(alpha: 0.26),
        );
        canvas.drawRRect(
          glass,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = Colors.white.withValues(alpha: 0.85),
        );
        drawCloud(canvas, const Rect.fromLTRB(16, 52, 64, 82), CloudTone.light);
      case IconArt.ogon14 || IconArt.ogon17:
        _glow(canvas, const Offset(64, 36), 28);
        drawSun(canvas, const Offset(64, 36), 14);
        const r = Rect.fromLTRB(16, 40, 84, 82);
        drawCloud(canvas, r, CloudTone.light);
        _face(canvas, r, open: true, scale: art.face);
      case IconArt.ogonRegnbage ||
          IconArt.e1 ||
          IconArt.e2 ||
          IconArt.e3 ||
          IconArt.e4 ||
          IconArt.e5:
        _rainbow(canvas, const Offset(50, 64), 40);
        _glow(canvas, const Offset(64, 34), 26);
        drawSun(canvas, const Offset(64, 34), 13);
        const r = Rect.fromLTRB(16, 42, 84, 84);
        drawCloud(canvas, r, CloudTone.light);
        if (art.face > 0) {
          _face(
            canvas,
            r,
            open: art.open,
            scale: art.face,
            cheeks: art.cheeks,
            glint: art.glint,
          );
        }
      case IconArt.ogonRegnbageSned:
        _rainbow(canvas, const Offset(40, 62), 32);
        _glow(canvas, const Offset(68, 32), 26);
        drawSun(canvas, const Offset(68, 32), 13);
        const r = Rect.fromLTRB(16, 42, 84, 84);
        drawCloud(canvas, r, CloudTone.light);
        _face(canvas, r, open: true, scale: art.face);
      case IconArt.g1 || IconArt.g2 || IconArt.g3 || IconArt.g4 || IconArt.g5:
        _glow(canvas, const Offset(64, 36), 28);
        drawSun(canvas, const Offset(64, 36), 15);
        const r = Rect.fromLTRB(16, 40, 84, 82);
        drawCloud(canvas, r, CloudTone.light);
        _artFace(canvas, r);
        final (at, h) = switch (art) {
          IconArt.g1 => (const Offset(22, 32.5), 8.0),
          IconArt.g2 => (const Offset(22.5, 34), 10.0),
          IconArt.g3 => (const Offset(22.5, 33.5), 9.0),
          // En lucka mellan det lilla molnets underkant (~28) och droppen.
          IconArt.g5 => (const Offset(22.5, 37), 9.0),
          _ => (const Offset(24.5, 35.5), 10.0),
        };
        drawDrop(canvas, at, h);
      case IconArt.h1 || IconArt.h2 || IconArt.h3:
        _glow(canvas, const Offset(64, 36), 28);
        drawSun(canvas, const Offset(64, 36), 15);
        if (art == IconArt.h3) {
          // Ett litet tecknat moln, ritat i full storlek och förminskat så
          // att konturen blir tunnare i samma takt.
          canvas.save();
          canvas.translate(10, 14);
          canvas.scale(0.36);
          drawCloud(canvas, const Rect.fromLTRB(0, 0, 70, 42), CloudTone.grey);
          canvas.restore();
        }
        const r = Rect.fromLTRB(16, 40, 84, 82);
        drawCloud(canvas, r, CloudTone.white);
        _artFace(canvas, r);
        drawDrop(canvas, const Offset(22.5, 33.5), 9);
      // Skuggan nere till höger speglar blänket uppe till vänster.
      case IconArt.l1 ||
          IconArt.l2 ||
          IconArt.l3 ||
          IconArt.m1 ||
          IconArt.m2 ||
          IconArt.n1 ||
          IconArt.n2 ||
          IconArt.n3 ||
          IconArt.n4:
        if (art == IconArt.n3) {
          drawMoon(canvas, const Offset(64, 34), 15);
        } else {
          _glow(canvas, const Offset(64, 36), 28);
          drawSun(canvas, const Offset(64, 36), 15);
        }
        const r = Rect.fromLTRB(16, 40, 84, 82);
        drawCloud(
          canvas,
          r,
          CloudTone.white,
          shade: switch (art) {
            IconArt.l1 => CloudShade.arc,
            IconArt.l2 => CloudShade.rim,
            IconArt.m1 ||
            IconArt.n1 ||
            IconArt.n2 ||
            IconArt.n3 ||
            IconArt.n4 => CloudShade.rimRight,
            IconArt.m2 => CloudShade.rimRightWide,
            _ => CloudShade.rimStrong,
          },
        );
        _artFace(canvas, r);
        drawDrop(canvas, const Offset(31, 28.5), 20, gloss: DropGloss.edge);
      // Triaden med 3D-moln och blänk som följer droppens form.
      case IconArt.k1 || IconArt.k2 || IconArt.k3 || IconArt.k4:
        _glow(canvas, const Offset(64, 36), 28);
        drawSun(canvas, const Offset(64, 36), 15);
        const r = Rect.fromLTRB(16, 40, 84, 82);
        drawCloud(
          canvas,
          r,
          CloudTone.white,
          underside: art == IconArt.k4 ? 0.7 : 0.4,
        );
        _artFace(canvas, r);
        drawDrop(
          canvas,
          const Offset(31, 28.5),
          20,
          gloss: switch (art) {
            IconArt.k2 => DropGloss.edgeDot,
            IconArt.k3 => DropGloss.filled,
            _ => DropGloss.edge,
          },
        );
      // Tre symboler i en triangel: sol, glatt moln och en droppe.
      case IconArt.i1 || IconArt.i2 || IconArt.i3 || IconArt.j1 || IconArt.j2:
        _glow(canvas, const Offset(64, 36), 28);
        drawSun(canvas, const Offset(64, 36), 15);
        const r = Rect.fromLTRB(16, 40, 84, 82);
        drawCloud(canvas, r, CloudTone.white);
        _artFace(canvas, r);
        final (at, h) = switch (art) {
          IconArt.i1 => (const Offset(31, 30), 14.0),
          IconArt.i2 => (const Offset(32, 29), 17.0),
          IconArt.j1 => (const Offset(31, 28.5), 20.0),
          IconArt.j2 => (const Offset(30.5, 28), 23.0),
          _ => (const Offset(29, 32), 15.0),
        };
        drawDrop(
          canvas,
          at,
          h,
          gloss: art == IconArt.j1 || art == IconArt.j2
              ? DropGloss.arc
              : DropGloss.none,
        );
      case IconArt.f1:
        _glow(canvas, const Offset(64, 36), 28);
        drawSun(canvas, const Offset(64, 36), 15);
        const r = Rect.fromLTRB(16, 40, 84, 82);
        drawCloud(canvas, r, CloudTone.light);
        _artFace(canvas, r);
      case IconArt.f2:
        _glow(canvas, const Offset(62, 28), 26);
        drawSun(canvas, const Offset(62, 28), 14);
        // Droppen faller fritt under molnet: tätt intill kanten såg den ut
        // som en svettdroppe.
        const r = Rect.fromLTRB(12, 34, 74, 72);
        drawCloud(canvas, r, CloudTone.light);
        _artFace(canvas, r);
        drawDrop(canvas, const Offset(68, 84), 14);
      case IconArt.f3:
        _glow(canvas, const Offset(66, 28), 24);
        drawSun(canvas, const Offset(66, 28), 12);
        const r = Rect.fromLTRB(16, 32, 84, 70);
        drawCloud(canvas, r, CloudTone.light);
        _artFace(canvas, r);
        drawDrop(canvas, const Offset(40, 82), 13);
        drawDrop(canvas, const Offset(60, 84), 13);
      case IconArt.f4:
        _glow(canvas, const Offset(32, 30), 26);
        drawSun(canvas, const Offset(32, 30), 14);
        const r = Rect.fromLTRB(22, 36, 84, 74);
        drawCloud(canvas, r, CloudTone.light);
        _artFace(canvas, r);
        drawDrop(canvas, const Offset(66, 85), 14);
      case IconArt.gladaMolnet || IconArt.gladOgon:
        _glow(canvas, const Offset(64, 36), 28);
        drawSun(canvas, const Offset(64, 36), 14);
        const r = Rect.fromLTRB(16, 40, 84, 82);
        drawCloud(canvas, r, CloudTone.light);
        _face(canvas, r, open: art == IconArt.gladOgon);
      case IconArt.gladRegnbage:
        _rainbow(canvas, const Offset(50, 66), 38);
        const r = Rect.fromLTRB(16, 42, 84, 84);
        drawCloud(canvas, r, CloudTone.light);
        _face(canvas, r);
      case IconArt.gladDagNatt:
        _glow(canvas, const Offset(28, 28), 22);
        drawSun(canvas, const Offset(28, 28), 10);
        drawMoon(canvas, const Offset(73, 76), 10);
        const r = Rect.fromLTRB(16, 36, 72, 70);
        drawCloud(canvas, r, CloudTone.light);
        _face(canvas, r);
      case IconArt.gladRegn:
        _glow(canvas, const Offset(66, 28), 24);
        drawSun(canvas, const Offset(66, 28), 12);
        const r = Rect.fromLTRB(16, 30, 84, 70);
        drawCloud(canvas, r, CloudTone.light);
        _face(canvas, r);
        drawDrop(canvas, const Offset(34, 80), 11);
        drawDrop(canvas, const Offset(50, 86), 11);
        drawDrop(canvas, const Offset(66, 80), 11);
    }
  }

  /// Ansiktet som [art] beskriver det.
  void _artFace(Canvas canvas, Rect r) => _face(
    canvas,
    r,
    open: art.open,
    scale: art.face,
    cheeks: art.cheeks,
    glint: art.glint,
  );

  /// En mjuk regnbåge i pastell med kontur, bakom molnet.
  void _rainbow(Canvas canvas, Offset c, double r) {
    const colors = [
      Color(0xFFFF9A9A),
      Color(0xFFFFC27A),
      Color(0xFFFFE680),
      Color(0xFF9FE0A0),
      Color(0xFF8FC8FF),
      Color(0xFFC3A8FF),
    ];
    const band = 4.2;
    final outer = r, inner = r - band * colors.length;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = band + 0.4;
    for (final (i, color) in colors.indexed) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: outer - band * (i + 0.5)),
        pi,
        pi,
        false,
        arc..color = color,
      );
    }
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = _outline;
    for (final rr in [outer, inner]) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: rr),
        pi,
        pi,
        false,
        edge,
      );
    }
    for (final dx in [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(c.dx + dx * inner, c.dy),
        Offset(c.dx + dx * outer, c.dy),
        edge,
      );
    }
  }

  /// Glada stängda ögon (eller öppna med glans), rosa kinder och ett litet
  /// leende, placerat efter molnets ruta [b].
  void _face(
    Canvas canvas,
    Rect b, {
    bool open = false,
    double scale = 1,
    bool cheeks = true,
    bool glint = true,
  }) {
    final k = b.width / 68 * scale;
    // Ögonen glider isär lite när ansiktet blir större.
    final spread = 0.115 + 0.03 * (scale - 1);
    Offset at(double x, double y) =>
        Offset(b.left + b.width * x, b.top + b.height * y);
    final line = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * k
      ..strokeCap = StrokeCap.round;
    for (final x in [0.485 - spread, 0.485 + spread]) {
      final eye = at(x, 0.62 - 0.035 * (scale - 1));
      if (open) {
        canvas.drawOval(
          Rect.fromCenter(center: eye, width: 4.6 * k, height: 5.6 * k),
          Paint()..color = _outline,
        );
        if (glint) {
          canvas.drawCircle(
            eye + Offset(0.9 * k, -1.2 * k),
            1.1 * k,
            Paint()..color = Colors.white,
          );
        }
      } else {
        canvas.drawArc(
          Rect.fromCenter(center: eye, width: 7 * k, height: 6 * k),
          pi,
          pi,
          false,
          line,
        );
      }
    }
    final cheek = Paint()
      ..color = const Color(0xFFFF9FB2).withValues(alpha: 0.75);
    for (final x in [
      if (cheeks) ...[0.485 - spread - 0.085, 0.485 + spread + 0.085],
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: at(x, 0.62 + 0.106 * scale),
          width: 6.5 * k,
          height: 4 * k,
        ),
        cheek,
      );
    }
    canvas.drawArc(
      Rect.fromCenter(
        center: at(0.485, 0.62 + 0.07 * scale),
        width: 6 * k,
        height: 5 * k,
      ),
      0.15 * pi,
      0.7 * pi,
      false,
      line,
    );
  }

  @override
  bool shouldRepaint(IconArtPainter old) => old.art != art;
}

/// Appikonen (M1, eller N4 med natthimmel när [dark]): bakgrund och/eller
/// förgrund; [bleed] låter himlen gå ut över kanten (Androids lager).
CustomPainter appIconPainter({
  bool dark = false,
  bool background = true,
  bool foreground = true,
  bool bleed = false,
}) => IconArtPainter(
  dark ? IconArt.n4 : IconArt.m1,
  background: background,
  foreground: foreground,
  bleed: bleed,
);
