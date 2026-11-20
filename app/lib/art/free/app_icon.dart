import 'package:flutter/material.dart';

import 'shapes.dart';

// Fri, neutral appikon (samma funktion som lib/art/himla): en vit platt sky
// framför en sol på blå (eller mörkblå) botten. LGPL-3.0. Den som bygger en
// egen app av koden byter helst namn och ikon (se README).

/// Appikonen: bakgrund och/eller förgrund; [bleed] låter botten gå ut över
/// kanten (Androids lager).
CustomPainter appIconPainter({
  bool dark = false,
  bool background = true,
  bool foreground = true,
  bool bleed = false,
}) => _FlatAppIcon(dark, background, foreground, bleed);

class _FlatAppIcon extends CustomPainter {
  _FlatAppIcon(this.dark, this.background, this.foreground, this.bleed);

  final bool dark, background, foreground, bleed;

  static const _box = Rect.fromLTWH(0, 0, 100, 100);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    if (background) {
      canvas.drawRect(
        bleed ? const Rect.fromLTRB(-40, -40, 140, 140) : _box,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const [Color(0xFF22305A), Color(0xFF3F5285)]
                : const [Color(0xFF42A5F5), Color(0xFFBBDEFB)],
          ).createShader(_box),
      );
    }
    if (foreground) {
      drawSun(canvas, const Offset(62, 40), 14);
      canvas.drawPath(
        cloudPath(const Rect.fromLTRB(20, 38, 76, 72)),
        fillOf(Colors.white),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FlatAppIcon old) =>
      old.dark != dark ||
      old.background != background ||
      old.foreground != foreground ||
      old.bleed != bleed;
}
