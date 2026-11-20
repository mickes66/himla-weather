import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/moon.dart';
import '../../ui/look.dart';
import '../base.dart';
import 'shapes.dart';

// Fri, platt himmel (samma funktion som lib/art/himla): sol eller måne,
// stjärnor, moln som glider, regn, snö, dimma och åskans ljus. Inga figurer
// eller mark. Toningen bakom ritar SkyBackground själv. LGPL-3.0.

/// Himlen och vädret för SkyBackground (lib/ui/sky_scene.dart).
CustomPainter skyPainter(
  Palette p,
  Look look,
  ValueNotifier<double> time,
  double moonPhase,
  Season season,
  SkyLayer layer,
  Offset bodyAt, {
  Offset Function()? origin,
  required Size screen,
  bool figures = true,
}) => _FlatSky(p, look, time, moonPhase, layer, bodyAt);

double _frac(double x) => x - x.floorToDouble();

class _FlatSky extends CustomPainter {
  _FlatSky(
    this.p,
    this.look,
    this.time,
    this.moonPhase,
    this.layer,
    this.bodyAt,
  ) : super(repaint: time);

  final Palette p;
  final Look look;
  final ValueNotifier<double> time;
  final double moonPhase;
  final SkyLayer layer;
  final Offset bodyAt;

  @override
  void paint(Canvas canvas, Size size) {
    // Framför-lagret har bara figurer, och de fria har inga.
    if (layer == SkyLayer.front) return;
    final t = time.value;
    canvas.clipRect(Offset.zero & size);
    final wet = look.fall != Fall.none || look.thunder;
    final clearish = look.cover == Cover.clear || look.cover == Cover.partly;
    final body = Offset(bodyAt.dx * size.width, bodyAt.dy);
    if (!look.night && !wet && clearish && !look.fog) {
      drawSun(canvas, body, 26, turn: t * 0.05);
    }
    if (look.night && !wet && look.cover != Cover.overcast && !look.fog) {
      _stars(canvas, size, t, look.cover == Cover.clear ? 50 : 20);
      if (clearish) {
        canvas.drawCircle(
          body,
          24,
          fillOf(Colors.white.withValues(alpha: 0.1)),
        );
        canvas.drawPath(
          litMoon(body, 24, moonPhase),
          fillOf(const Color(0xFFE8EAF6)),
        );
      }
    }
    if ((look.cover != Cover.clear || wet) && !look.fog) {
      _clouds(canvas, size, t, wet);
    }
    if (look.fog) _fog(canvas, size, t);
    switch (look.fall) {
      case Fall.drizzle:
        _rain(canvas, size, t, 40);
      case Fall.rain:
        _rain(canvas, size, t, 90);
      case Fall.sleet:
        _rain(canvas, size, t, 40);
        _snow(canvas, size, t, 30);
      case Fall.snow:
        _snow(canvas, size, t, 60);
      case Fall.none:
        if (look.thunder) _rain(canvas, size, t, 50);
    }
    if (look.thunder && _frac(t / 7) < 0.03) {
      canvas.drawRect(
        Offset.zero & size,
        fillOf(Colors.white.withValues(alpha: 0.22)),
      );
    }
  }

  void _stars(Canvas canvas, Size size, double t, int n) {
    final r = Random(7);
    for (var i = 0; i < n; i++) {
      final at = Offset(
        r.nextDouble() * size.width,
        r.nextDouble() * size.height * 0.55,
      );
      final twinkle = 0.55 + 0.45 * sin(t * 1.3 + i);
      canvas.drawCircle(
        at,
        0.8 + r.nextDouble() * 1.2,
        fillOf(Colors.white.withValues(alpha: 0.8 * twinkle)),
      );
    }
  }

  void _clouds(Canvas canvas, Size size, double t, bool wet) {
    final n = switch (look.cover) {
      Cover.clear => 2,
      Cover.partly => 3,
      Cover.mostly => 5,
      Cover.overcast => 7,
    };
    final base = look.thunder
        ? const Color(0xFF607D8B)
        : wet || look.cover == Cover.overcast
        ? cloudGrey
        : Colors.white;
    final color = base.withValues(alpha: p.dark ? 0.35 : 0.8);
    final r = Random(3);
    for (var i = 0; i < n; i++) {
      final w = 110 + r.nextDouble() * 90;
      final x0 = r.nextDouble();
      final speed = 0.004 + r.nextDouble() * 0.004;
      final x = (_frac(x0 + t * speed) * 1.4 - 0.2) * size.width;
      final y = 20 + r.nextDouble() * size.height * 0.28;
      canvas.drawPath(
        cloudPath(Rect.fromLTWH(x - w / 2, y, w, w * 0.45)),
        fillOf(color),
      );
    }
  }

  void _fog(Canvas canvas, Size size, double t) {
    final paint = fillOf(
      (p.dark ? const Color(0xFF8090A0) : Colors.white).withValues(alpha: 0.3),
    );
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.12 + i * 0.1);
      final dx = sin(t * 0.1 + i) * 30;
      canvas.drawRRect(
        RRect.fromLTRBR(
          -40 + dx,
          y,
          size.width + 40 + dx,
          y + 26,
          const Radius.circular(13),
        ),
        paint,
      );
    }
  }

  void _rain(Canvas canvas, Size size, double t, int n) {
    final paint = strokeOf(
      (p.dark ? const Color(0xFF7DB3FF) : rainBlue).withValues(alpha: 0.55),
      1.6,
    );
    final r = Random(11);
    for (var i = 0; i < n; i++) {
      final x0 = r.nextDouble(), y0 = r.nextDouble();
      final speed = 0.8 + r.nextDouble() * 0.4;
      final y = _frac(y0 + t * speed) * (size.height + 40) - 20;
      final x = x0 * size.width - y * 0.12;
      canvas.drawLine(Offset(x, y), Offset(x - 2, y + 14), paint);
    }
  }

  void _snow(Canvas canvas, Size size, double t, int n) {
    final paint = fillOf(Colors.white.withValues(alpha: 0.85));
    final r = Random(13);
    for (var i = 0; i < n; i++) {
      final x0 = r.nextDouble(), y0 = r.nextDouble();
      final speed = 0.05 + r.nextDouble() * 0.04;
      final y = _frac(y0 + t * speed) * (size.height + 20) - 10;
      final x = x0 * size.width + sin(t * 0.8 + i) * 10;
      canvas.drawCircle(Offset(x, y), 1.8 + r.nextDouble() * 1.8, paint);
    }
  }

  @override
  bool shouldRepaint(_FlatSky old) =>
      old.p != p ||
      old.look.cover != look.cover ||
      old.look.fall != look.fall ||
      old.look.night != look.night ||
      old.look.thunder != look.thunder ||
      old.look.fog != look.fog ||
      old.moonPhase != moonPhase ||
      old.layer != layer ||
      old.bodyAt != bodyAt;
}
