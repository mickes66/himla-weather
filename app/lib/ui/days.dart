import 'dart:math';

import 'package:flutter/material.dart';

import '../data/blend.dart';
import '../data/sun.dart';
import 'horizon.dart';
import 'icons.dart';
import 'look.dart';
import '../data/language.dart';

/// Dygn med timmar att fälla ut; längre fram fälls dygnet ut i förmiddag,
/// eftermiddag, kväll och natt.
const hourlyDays = 5;

String _day(DateTime t) => '${shortWeekday(t)} ${shortDate(t)}';

String dayName(DateTime date, DateTime now) {
  final diff = DateTime(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  if (diff == 0) return tr.today;
  if (diff == 1) return tr.tomorrow;
  final s = _day(date);
  return s[0].toUpperCase() + s.substring(1);
}

/// Kommande dagar: ikon, regnrisk, högsta, en värmestapel på gemensam skala
/// (varmt till vänster vid högsta, kallt till höger vid lägsta) och lägsta. Modellernas spridning för dagens högsta syns som en tunn
/// förlängning av stapeln. De första dagarna fälls ut till timmar.
class DaysList extends StatefulWidget {
  const DaysList({
    super.key,
    required this.days,
    required this.palette,
    required this.sunFor,
    required this.now,
    this.animate = true,
    this.initiallyOpen,
  });

  final List<Day> days;
  final Palette palette;
  final SunTimes Function(DateTime) sunFor;
  final DateTime now;
  final bool animate;
  final int? initiallyOpen;

  @override
  State<DaysList> createState() => _DaysListState();
}

class _DaysListState extends State<DaysList> {
  late int? _open = widget.initiallyOpen;

  /// Idag börjar vid timmen som pågår: det som redan varit är inte
  /// intressant (de andra dygnen ligger helt framåt och påverkas inte).
  List<Hour> _fromNow(List<Hour> hours) {
    final n = widget.now;
    final start = DateTime(n.year, n.month, n.day, n.hour);
    final ahead = [
      for (final h in hours)
        if (!h.time.isBefore(start)) h,
    ];
    return ahead.isEmpty ? hours : ahead;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final days = widget.days;
    if (days.isEmpty) return const SizedBox.shrink();
    final lo = days.map((d) => d.low).reduce(min);
    final hi = days.map((d) => max(d.high, d.highHigh)).reduce(max);
    final body = TextStyle(
      fontFamily: 'Nunito',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: p.ink,
    );
    final small = body.copyWith(fontSize: 13, color: p.inkSoft);
    return Column(
      children: [
        for (final (i, d) in days.indexed) ...[
          Semantics(
            label: tr.daySpoken(
              dayName(d.date, widget.now),
              Look.day(d, night: widget.sunFor(d.date).polarNight).text,
              spokenDegrees(d.high.round()),
              spokenDegrees(d.low.round()),
              rainPercent(d.rainChance),
            ),
            button: true,
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => _open = _open == i ? null : i),
              // Raden har fasta kolumner: över 130 % textstorlek delades
              // siffrorna ("1 5°") och nattens lägsta kapades.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      // Krymper hellre än bryter raden: finskans "Huomenna"
                      // (imorgon) är bredare än kolumnen på smala skärmar.
                      SizedBox(
                        width: 88,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            dayName(d.date, widget.now),
                            style: body,
                            maxLines: 1,
                          ),
                        ),
                      ),
                      WeatherIcon(
                        Look.day(d, night: widget.sunFor(d.date).polarNight),
                        size: 44,
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          d.rainChance >= 0.2
                              ? '${rainPercent(d.rainChance)}%'
                              : '',
                          textAlign: TextAlign.center,
                          style: small,
                        ),
                      ),
                      // Dagens högsta först och störst, nattens lägsta efter
                      // stapeln.
                      // Bredare och krymper hellre än bryter: "-11°" fick
                      // gradtecknet på en egen rad i Tromsø (2026-12-12).
                      // De 8 punkterna kommer från dagens namn (som också
                      // krymper), så raden får plats på 360 punkter med
                      // 130 % text.
                      SizedBox(
                        width: 42,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${d.high.round()}°',
                            maxLines: 1,
                            style: body.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: CustomPaint(
                            size: const Size.fromHeight(10),
                            painter: _RangePainter(d, lo, hi, p),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 34,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${d.low.round()}°',
                            maxLines: 1,
                            style: small.copyWith(fontSize: 15),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        // En rad: "5 mm" delades på två i stor text.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            d.precipitation >= rainDay
                                ? '${d.precipitation.round()} mm'
                                : '',
                            maxLines: 1,
                            style: small,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: _open != i
                ? const SizedBox(width: double.infinity)
                : i < hourlyDays
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: HorizonStrip(
                      hours: _fromNow(d.hours),
                      palette: p,
                      sunFor: widget.sunFor,
                      animate: widget.animate,
                      nowLabel: false,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 12),
                    child: _Periods(
                      day: d,
                      nextDay: i + 1 < days.length ? days[i + 1] : null,
                      palette: p,
                      sunFor: widget.sunFor,
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}

/// Ett dygn längre fram i fyra delar: förmiddag, eftermiddag, kväll och
/// natten efter. Ikon, medeltemperatur och största timliga regnrisken.
class _Periods extends StatelessWidget {
  const _Periods({
    required this.day,
    required this.nextDay,
    required this.palette,
    required this.sunFor,
  });

  final Day day;
  final Day? nextDay;
  final Palette palette;
  final SunTimes Function(DateTime) sunFor;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    List<Hour> between(List<Hour> hs, int from, int to) => [
      for (final h in hs)
        if (h.time.hour >= from && h.time.hour < to) h,
    ];
    final parts = [
      (tr.setDailyMorning, between(day.hours, 6, 12), true),
      (tr.setDailyMidday, between(day.hours, 12, 18), true),
      (tr.setDailyEvening, between(day.hours, 18, 24), false),
      (tr.night, between(nextDay?.hours ?? const [], 0, 6), false),
    ].where((part) => part.$2.isNotEmpty);
    final label = TextStyle(
      fontFamily: 'Nunito',
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: p.inkSoft,
    );
    return Row(
      children: [
        for (final (name, hs, daySide) in parts)
          Expanded(
            child: Builder(
              builder: (context) {
                final look = Look.period(
                  hs,
                  night: periodIsNight(
                    [for (final h in hs) h.time],
                    sunFor,
                    daySide: daySide,
                  ),
                );
                final temp =
                    hs.fold(0.0, (a, h) => a + h.temperature) / hs.length;
                final rain = hs.map((h) => h.rainChance).reduce(max);
                return Semantics(
                  label: tr.partSpoken(
                    name,
                    look.text,
                    spokenDegrees(temp.round()),
                    rainPercent(rain),
                  ),
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      // Krymper hellre än bryter ("Förmidda-g" i stor text
                      // på en smal telefon).
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(name, style: label, maxLines: 1),
                        ),
                      ),
                      const SizedBox(height: 2),
                      WeatherIcon(look, size: 40),
                      Text(
                        '${temp.round()}°',
                        style: label.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: p.ink,
                        ),
                      ),
                      Text(
                        rain >= 0.2 ? '${rainPercent(rain)}%' : '',
                        style: label.copyWith(
                          color: rain >= 0.3 ? p.rain : p.inkSoft,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter(this.d, this.lo, this.hi, this.p);

  final Day d;
  final double lo, hi;
  final Palette p;

  @override
  void paint(Canvas canvas, Size size) {
    // På en smal telefon (360 dp) med stor text blir stapeln bara några
    // punkter bred: då ritades den som en prick över nattens lägsta.
    if (size.width < 24) return;
    // Varmt till vänster (vid högsta), kallt till höger (vid lägsta).
    double x(double t) => (hi - t) / max(hi - lo, 1) * size.width;
    final mid = size.height / 2;
    final track = RRect.fromLTRBR(
      0,
      mid - 3,
      size.width,
      mid + 3,
      const Radius.circular(3),
    );
    canvas.drawRRect(track, Paint()..color = p.inkFaint);
    // Modellernas spridning för högsta: en tunn, blek förlängning.
    final spread = Rect.fromLTRB(
      x(d.highHigh),
      mid - 1.5,
      max(x(d.highLow), x(d.highHigh) + 2),
      mid + 1.5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(spread, const Radius.circular(2)),
      Paint()..color = temperatureColor(d.high).withValues(alpha: 0.45),
    );
    final bar = Rect.fromLTRB(
      x(d.high),
      mid - 4,
      max(x(d.low), x(d.high) + 8),
      mid + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, const Radius.circular(4)),
      Paint()
        ..shader = LinearGradient(
          colors: [temperatureColor(d.high), temperatureColor(d.low)],
        ).createShader(bar),
    );
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.d != d || old.lo != lo || old.hi != hi || old.p != p;
}
