import 'dart:math';

import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/blend.dart';
import '../data/sun.dart';
import 'icons.dart';
import 'look.dart';
import '../data/language.dart';

const _timeH = 20.0,
    _iconH = 40.0,
    _curveH = 80.0,
    _barH = 40.0,
    _riskH = 22.0,
    _windH = 22.0;

/// Timmarna som en remsa att svepa i: tid, ikon, temperaturkurva, regn
/// (stapelns höjd = mängd, täthet = risk), risk och vind. Kurvan ritas fram
/// från vänster när [animate] är satt.
class HorizonStrip extends StatefulWidget {
  const HorizonStrip({
    super.key,
    required this.hours,
    required this.palette,
    required this.sunFor,
    this.animate = true,
    this.nowLabel = true,
    this.nowLook,
  });

  final List<Hour> hours;
  final Palette palette;
  final SunTimes Function(DateTime) sunFor;
  final bool animate, nowLabel;

  /// Vädret just nu (som i stora rutan) för Nu-kolumnen. Timmens eget
  /// räknas från timmens början, så Nu kunde visa sol efter solnedgången.
  final Look? nowLook;

  @override
  State<HorizonStrip> createState() => _HorizonStripState();
}

/// Kolumnerna görs så breda att sex och en halv timme syns: den halva
/// timmen vid kanten visar att remsan fortsätter. Under remsan visar en
/// smal list var i timmarna man är.
class _HorizonStripState extends State<HorizonStrip> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Kolumnerna är en sjundedel av bredden: över 130 % textstorlek fick
  // siffrorna inte plats. Timvyn (tryck på en ruta) visar samma timmar i
  // full storlek.
  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: LayoutBuilder(
      builder: (context, c) => _strip(
        (c.maxWidth - 8) / 6.5,
        MediaQuery.textScalerOf(context).scale(10) / 10,
      ),
    ),
  );

  /// [k]: telefonens textstorlek (högst 1,3); textraderna blir högre med
  /// den, annars kapades tiderna och procenten.
  Widget _strip(double col, double k) {
    final timeH = (_timeH * k).ceilToDouble(),
        riskH = (_riskH * k).ceilToDouble(),
        windH = (_windH * k).ceilToDouble();
    final curveTop = timeH + _iconH;
    final hours = widget.hours,
        palette = widget.palette,
        nowLabel = widget.nowLabel;
    if (hours.isEmpty) return const SizedBox.shrink();
    final small = TextStyle(
      fontFamily: 'Nunito',
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: palette.inkSoft,
    );
    final columns = Row(
      children: [
        for (final (i, h) in hours.indexed)
          Semantics(
            label: h.precipitation >= rainHour
                ? tr.hourSpokenRain(
                    h.time.hour,
                    spokenDegrees(h.temperature.round()),
                    dec(h.precipitation),
                    rainPercent(h.rainChance),
                    '${windValue(h.wind)} $windUnitSpoken',
                  )
                : tr.hourSpoken(
                    h.time.hour,
                    spokenDegrees(h.temperature.round()),
                    rainPercent(h.rainChance),
                    '${windValue(h.wind)} $windUnitSpoken',
                  ),
            excludeSemantics: true,
            child: SizedBox(
              width: col,
              child: Column(
                children: [
                  SizedBox(
                    height: timeH,
                    child: Text(
                      i == 0 && nowLabel
                          ? tr.now
                          : h.time.hour == 0
                          ? shortWeekday(h.time)
                          : const Clock.hours().format(h.time),
                      style: small.copyWith(
                        color: i == 0 || h.time.hour == 0
                            ? palette.ink
                            : palette.inkSoft,
                        fontWeight: i == 0 || h.time.hour == 0
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: _iconH,
                    child: Center(
                      child: WeatherIcon(
                        i == 0 && nowLabel && widget.nowLook != null
                            ? widget.nowLook!
                            : Look.hour(
                                h,
                                night: widget.sunFor(h.time).isNight(h.time),
                              ),
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(height: _curveH + _barH),
                  SizedBox(
                    height: riskH,
                    // Regnrisken för varje timme, med en droppe som blir
                    // tydligare ju större risken är: från 30 % blått och fetare.
                    // Krymper hellre än flödar över ("100%" i stor text).
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.water_drop_rounded,
                            size: 11,
                            color: palette.rain.withValues(
                              alpha: 0.25 + 0.75 * h.rainChance,
                            ),
                          ),
                          const SizedBox(width: 1),
                          Text(
                            '${rainPercent(h.rainChance)}%',
                            style: h.rainChance >= 0.3
                                ? small.copyWith(
                                    color: palette.rain,
                                    fontWeight: FontWeight.w800,
                                  )
                                : small.copyWith(
                                    color: palette.inkSoft.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: windH,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (h.windFrom != null)
                            Transform.rotate(
                              angle: (h.windFrom! + 180) * pi / 180,
                              child: Icon(
                                Icons.navigation_rounded,
                                size: 12,
                                color: palette.inkSoft,
                              ),
                            ),
                          const SizedBox(width: 2),
                          Text(windValue(h.wind), style: small),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
    Widget painted(double progress) => CustomPaint(
      painter: _CurvePainter(
        hours,
        palette,
        progress,
        col,
        curveTop,
        nowDot: nowLabel,
      ),
      child: columns,
    );
    final strip = SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 8),
      // Eget lager: när remsan sveps flyttas det bara, i stället för att
      // 48 ikoner, kurvan och siffrorna ritas om i varje bild.
      child: RepaintBoundary(
        child: SizedBox(
          width: hours.length * col,
          height: curveTop + _curveH + _barH + riskH + windH,
          child: widget.animate
              ? TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeOutCubic,
                  builder: (_, p, _) => painted(p),
                )
              : painted(1),
        ),
      ),
    );
    return Column(
      children: [
        // Få timmar kvar av dagen börjar till vänster, inte mitt i rutan.
        Align(alignment: Alignment.centerLeft, child: strip),
        const SizedBox(height: 8),
        _ScrollBar(
          controller: _scroll,
          palette: palette,
          visible: 6.5 / hours.length,
        ),
      ],
    );
  }
}

/// En smal list: tummen visar vilken del av timmarna som syns.
class _ScrollBar extends StatelessWidget {
  const _ScrollBar({
    required this.controller,
    required this.palette,
    required this.visible,
  });

  final ScrollController controller;
  final Palette palette;

  /// Andelen av remsan som syns.
  final double visible;

  @override
  Widget build(BuildContext context) {
    if (visible >= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: LayoutBuilder(
        builder: (context, c) => AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final max =
                controller.hasClients &&
                    controller.position.hasContentDimensions
                ? controller.position.maxScrollExtent
                : 0.0;
            final at = max > 0
                ? (controller.offset / max).clamp(0.0, 1.0)
                : 0.0;
            final thumb = c.maxWidth * visible;
            return Container(
              height: 4,
              decoration: BoxDecoration(
                color: palette.inkFaint,
                borderRadius: BorderRadius.circular(2),
              ),
              alignment: Alignment.centerLeft,
              child: Container(
                margin: EdgeInsets.only(left: (c.maxWidth - thumb) * at),
                width: thumb,
                decoration: BoxDecoration(
                  color: palette.inkSoft.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(
    this.hours,
    this.palette,
    this.progress,
    this.col,
    this.curveTop, {
    required this.nowDot,
  });

  final List<Hour> hours;
  final Palette palette;

  /// [curveTop]: kurvans överkant, under tiderna och ikonerna.
  final double progress, col, curveTop;
  final bool nowDot;

  TextPainter _text(String s, double size, FontWeight w, Color c) =>
      TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: size,
            fontWeight: w,
            color: c,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final temps = [for (final h in hours) h.temperature];
    final lo = temps.reduce(min), hi = max(temps.reduce(max), lo + 4);
    double x(int i) => i * col + col / 2;
    // Plats ovanför kurvan för siffrorna.
    double y(double t) =>
        curveTop + 22 + (1 - (t - lo) / (hi - lo)) * (_curveH - 30);
    final points = [
      for (var i = 0; i < hours.length; i++) Offset(x(i), y(temps[i])),
    ];

    // Dygnsskiften: en tunn linje vid midnatt.
    final faint = Paint()
      ..color = palette.inkFaint
      ..strokeWidth = 1;
    for (var i = 1; i < hours.length; i++) {
      if (hours[i].time.hour == 0) {
        canvas.drawLine(
          Offset(i * col, 0),
          Offset(i * col, size.height),
          faint,
        );
      }
    }

    // Mjuk kurva (Catmull-Rom) genom timmarna.
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[max(i - 1, 0)],
          p1 = points[i],
          p2 = points[i + 1],
          p3 = points[min(i + 2, points.length - 1)];
      path.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
        p2.dx,
        p2.dy,
      );
    }
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    final bottom = curveTop + _curveH;
    final fill = Path.from(path)
      ..lineTo(points.last.dx, bottom)
      ..lineTo(points.first.dx, bottom)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.warm.withValues(alpha: 0.32),
            palette.warm.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTRB(0, curveTop, size.width, bottom)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = palette.warm
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final (i, p) in points.indexed) {
      final label = _text(
        '${temps[i].round()}°',
        14,
        FontWeight.w700,
        palette.ink,
      );
      label.paint(
        canvas,
        Offset(p.dx - label.width / 2 + 2, p.dy - label.height - 6),
      );
    }
    canvas.restore();

    // Nu: en prick med ring i himlens ton.
    if (nowDot) {
      canvas.drawCircle(
        points.first,
        6,
        Paint()..color = palette.dark ? const Color(0xFF1B2140) : Colors.white,
      );
    }
    if (nowDot) {
      canvas.drawCircle(points.first, 4, Paint()..color = palette.warm);
    }

    // Regn: höjd = mängd (minst 2 mm i skalan), täthet = risk.
    final most = max(2.0, hours.map((h) => h.precipitation).reduce(max));
    final base = bottom + _barH - 4;
    for (final (i, h) in hours.indexed) {
      if (h.precipitation < rainHour) continue;
      final height = max(4.0, (h.precipitation / most) * (_barH - 18));
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(x(i) - 8, base - height, 16, height),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
        bottomLeft: const Radius.circular(2),
        bottomRight: const Radius.circular(2),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = palette.rain.withValues(alpha: 0.3 + 0.7 * h.rainChance),
      );
      if (h.precipitation >= 0.3) {
        final mm = _text(
          h.precipitation.toStringAsFixed(1).replaceAll('.', ','),
          11,
          FontWeight.w700,
          palette.inkSoft,
        );
        mm.paint(
          canvas,
          Offset(x(i) - mm.width / 2, base - height - mm.height - 1),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.progress != progress ||
      old.hours != hours ||
      old.palette != palette ||
      old.col != col ||
      old.curveTop != curveTop;
}
