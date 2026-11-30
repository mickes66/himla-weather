import 'dart:math';

import 'package:flutter/material.dart';

import '../data/nowcast.dart';
import 'icons.dart';
import 'look.dart';
import '../data/language.dart';

Clock get _clock => const Clock();

/// Regnet de närmaste två timmarna från radarn: en mening ("Lätt regn om
/// 15 min") och en stapel var 5:e minut.
class RainNow extends StatelessWidget {
  const RainNow(this.nowcast, this.now, this.p, {super.key});

  final Nowcast nowcast;
  final DateTime now;
  final Palette p;

  TextStyle _style(double size, FontWeight w, {bool soft = false}) => TextStyle(
    fontFamily: 'Nunito',
    fontSize: size,
    fontWeight: w,
    color: soft ? p.inkSoft : p.ink,
  );

  @override
  Widget build(BuildContext context) {
    final steps = nowcast.from(now);
    final text = nowcast.text(now) ?? tr.rainNoneTwoHours;
    // Utanför Norden ingen radar: samma ruta med prognosen.
    final title = nowcast.radar ? tr.rainRadar : tr.rainForecastTitle;
    return Semantics(
      label: '$title: $text',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const GlyphIcon(Glyph.umbrella),
              const SizedBox(width: 8),
              Text(title, style: _style(16, FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: _style(18, FontWeight.w700)),
          const SizedBox(height: 12),
          CustomPaint(
            size: const Size.fromHeight(96),
            painter: _BarsPainter(steps, now, p),
          ),
          const SizedBox(height: 6),
          Text(
            nowcast.radar
                ? tr.rainRadarSource(_clock.format(nowcast.updated))
                : nowcast.observed != null
                ? tr.rainObservedSource(
                    _clock.format(nowcast.observed!),
                    _clock.format(nowcast.updated),
                  )
                : tr.rainForecastSource(_clock.format(nowcast.updated)),
            style: _style(12, FontWeight.w600, soft: true),
          ),
        ],
      ),
    );
  }
}

/// Staplar på en mjuk skala (roten ur takten), så att lätt regn syns men
/// kraftigt inte slår i taket. Tunna linjer vid lätt och kraftigt, klockslag
/// under.
class _BarsPainter extends CustomPainter {
  _BarsPainter(this.steps, this.now, this.p);

  final List<(DateTime, double)> steps;
  final DateTime now;
  final Palette p;

  static const _top = 8.0; // mm/h högst upp
  static const _labels = 18.0; // plats för klockslagen under

  double _height(double rate, double h) => sqrt(min(rate, _top) / _top) * h;

  @override
  void paint(Canvas canvas, Size size) {
    if (steps.isEmpty) return;
    final h = size.height - _labels;
    final n = 24; // två timmar à 5 min
    final slot = size.width / n;
    final line = Paint()
      ..color = p.inkFaint
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, h), Offset(size.width, h), line);
    for (final (rate, name) in [(0.5, tr.rainLight), (4.0, tr.rainHeavy)]) {
      final y = h - _height(rate, h);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
      _text(canvas, name, Offset(size.width, y - 1), right: true, top: false);
    }
    final start = steps.first.$1;
    for (final (t, rate) in steps) {
      if (rate < nowcastRain) continue;
      final i = t.difference(start).inMinutes / 5;
      final bar = Rect.fromLTRB(
        i * slot + slot * 0.15,
        h - max(_height(rate, h), 3),
        (i + 1) * slot - slot * 0.15,
        h,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          bar,
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        Paint()..color = p.rain.withValues(alpha: rate < 0.5 ? 0.55 : 0.95),
      );
    }
    // "Nu" först, sedan varje hel och halv timme.
    _text(canvas, tr.now, Offset(0, h + 3));
    for (final (t, _) in steps.skip(3)) {
      if (t.minute % 30 != 0) continue;
      final i = t.difference(start).inMinutes / 5;
      _text(canvas, _clock.format(t), Offset(i * slot, h + 3), center: true);
    }
  }

  void _text(
    Canvas canvas,
    String s,
    Offset at, {
    bool right = false,
    bool center = false,
    bool top = true,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: p.inkSoft,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = right
        ? at.dx - tp.width
        : center
        ? at.dx - tp.width / 2
        : at.dx;
    tp.paint(canvas, Offset(dx, top ? at.dy : at.dy - tp.height));
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.steps != steps || old.now != now || old.p != p;
}
