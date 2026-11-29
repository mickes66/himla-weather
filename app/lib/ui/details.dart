import 'dart:math';

import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/blend.dart';
import '../data/moon.dart';
import '../data/pollen.dart';
import '../data/sun.dart';
import 'hourly_sheet.dart';
import 'icons.dart';
import 'look.dart';
import '../data/language.dart';

Clock get _clock => const Clock();

TextStyle _style(Palette p, double size, FontWeight w, {bool soft = false}) =>
    TextStyle(
      fontFamily: 'Nunito',
      fontSize: size,
      fontWeight: w,
      color: soft ? p.inkSoft : p.ink,
    );

/// Rutans rubrik med ikonen. Rubriken krymper hellre än kapas
/// ("Luftfugtighed", "Precipitation", större text i telefonen).
Widget _header(Glyph glyph, String title, Palette p) => Row(
  children: [
    GlyphIcon(glyph),
    const SizedBox(width: 8),
    Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(title, style: _style(p, 16, FontWeight.w700)),
      ),
    ),
  ],
);

/// Just nu: vinden som kompass, solen som båge, nederbörden och hur överens
/// modellerna är. Olika former för olika saker, inga likadana kort.
class Details extends StatelessWidget {
  const Details({
    super.key,
    required this.clock,
    required this.now,
    required this.today,
    required this.next24,
    required this.sun,
    required this.palette,
    required this.lat,
    required this.lon,
  });

  final DateTime clock;
  final Hour now;
  final Day? today;
  final List<Hour> next24;
  final SunTimes sun;
  final Palette palette;
  final double lat, lon;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: HourlyTap(Hourly.wind, next24, p, child: WindDial(now, p)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SunArc(sun, clock, p, lat: lat, lon: lon),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: HourlyTap(
                Hourly.rain,
                next24,
                p,
                child: InfoBlock.rain(next24, p),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: InfoBlock.models(now, p)),
          ],
        ),
      ],
    );
  }
}

class InfoBlock extends StatelessWidget {
  /// Nederbörden närmaste dygnet.
  factory InfoBlock.rain(List<Hour> next24, Palette p) {
    final rain = next24.fold(0.0, (a, h) => a + h.precipitation);
    final chance = next24.isEmpty
        ? 0.0
        : next24.map((h) => h.rainChance).reduce(max);
    return InfoBlock(
      p,
      glyph: Glyph.umbrella,
      title: tr.detPrecipitation,
      value: rain >= 0.1 ? '${dec(rain)} mm' : tr.detDry,
      text: rain >= 0.1
          ? tr.detPrecipitationChance(rainPercent(chance))
          : tr.detNoRain,
    );
  }

  /// Hur överens modellerna är om temperaturen just nu.
  factory InfoBlock.models(Hour now, Palette p) {
    final spread = now.tempHigh - now.tempLow;
    return InfoBlock(
      p,
      glyph: Glyph.thermometer,
      title: tr.detModels,
      value: spread < 2
          ? tr.detModelsAgree
          : spread < 4
          ? tr.detModelsMostlyAgree
          : tr.detModelsDisagree,
      text: now.tempLow.round() == now.tempHigh.round()
          ? tr.detModelsSay(now.models, '${now.tempLow.round()}°')
          : tr.detModelsSay(
              now.models,
              '${now.tempLow.round()}–${now.tempHigh.round()}°',
            ),
    );
  }

  /// Luftfuktigheten nu, med daggpunkten och ett ord om hur luften känns.
  factory InfoBlock.humidity(Hour now, Palette p) {
    final rh = now.humidity, dew = now.dewPoint;
    if (rh == null) {
      return InfoBlock(
        p,
        glyph: Glyph.drop,
        title: tr.detHumidity,
        value: '–',
        text: tr.detPullToRefresh,
      );
    }
    final feel = dew != null && dew >= 18
        ? tr.detMuggy
        : dew != null && dew >= 16
        ? tr.detSlightlyMuggy
        : rh >= 90
        ? tr.detVeryHumid
        : rh >= 70
        ? tr.detHumid
        : rh >= 40
        ? tr.detPleasant
        : tr.detDryAir;
    return InfoBlock(
      p,
      glyph: Glyph.drop,
      title: tr.detHumidity,
      value: '${rh.round()} %',
      text: dew == null ? feel : tr.detDewPoint(feel, dew.round()),
    );
  }

  /// Hur varmt det känns i blåsten (eller i fukten när det är varmt).
  factory InfoBlock.feelsLike(Hour now, Palette p) {
    final temp = now.temperature.round();
    final feels = feelsLike(now.temperature, now.wind, now.humidity).round();
    return InfoBlock(
      p,
      glyph: Glyph.feelsLike,
      title: tr.detFeelsLike,
      value: '$feels°',
      text: feels < temp
          ? tr.detFeelsColder(temp - feels)
          : feels > temp
          ? tr.detFeelsWarmer(feels - temp)
          : tr.detFeelsSame,
    );
  }

  const InfoBlock(
    this.p, {
    super.key,
    required this.glyph,
    required this.title,
    required this.value,
    required this.text,
  });

  final Palette p;
  final Glyph glyph;
  final String title, value, text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _header(glyph, title, p),
      const SizedBox(height: 8),
      Text(value, style: _style(p, 22, FontWeight.w700)),
      const SizedBox(height: 4),
      Text(text, style: _style(p, 13, FontWeight.w600, soft: true)),
    ],
  );
}

/// UV-index efter WHO:s skala: ord och färg.
(String, Color) uvLevel(double uv) => switch (uv.round()) {
  <= 2 => (tr.uvLow, const Color(0xFF8BCF7A)),
  <= 5 => (tr.uvModerate, const Color(0xFFF2C94C)),
  <= 7 => (tr.uvHigh, const Color(0xFFF2994A)),
  <= 10 => (tr.uvVeryHigh, const Color(0xFFEB5757)),
  _ => (tr.uvExtreme, const Color(0xFFA77BDB)),
};

/// "0,7" under 3 (så att vintern inte bara blir nollor), annars heltal.
String uvValue(double uv) => uv < 2.5 ? dec(uv) : '${uv.round()}';

/// Dagens högsta UV-index: värdet och ordet, en färgad skala (WHO:s fem
/// nivåer) med en markering, och när solskydd behövs. Efter att solen gått
/// ner för dagen: morgondagen.
class UvBlock extends StatelessWidget {
  const UvBlock(this.pollen, this.now, this.p, {super.key});

  /// null: kunde inte hämtas (UV-index kommer i samma anrop som pollen).
  final Pollen? pollen;
  final DateTime now;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    final header = _header(Glyph.uv, tr.uvIndex, p);
    final uv = pollen?.uv ?? const <DateTime, double>{};
    List<MapEntry<DateTime, double>> dayOf(DateTime d) => [
      for (final e in uv.entries)
        if (e.key.year == d.year &&
            e.key.month == d.month &&
            e.key.day == d.day &&
            e.value > 0)
          e,
    ]..sort((a, b) => a.key.compareTo(b.key));
    var hours = dayOf(now);
    var day = 'today';
    final hour = DateTime(now.year, now.month, now.day, now.hour);
    if (hours.isEmpty || hours.last.key.isBefore(hour)) {
      hours = dayOf(now.add(const Duration(days: 1)));
      day = 'tomorrow';
    }
    if (hours.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 8),
          Text('–', style: _style(p, 22, FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            pollen == null ? tr.detCouldNotFetch : tr.uvNoSun,
            style: _style(p, 13, FontWeight.w600, soft: true),
          ),
        ],
      );
    }
    final peak = hours.map((e) => e.value).reduce(max);
    final (word, color) = uvLevel(peak);
    final strong = [
      for (final e in hours)
        if (e.value >= 2.5) e.key,
    ];
    final String text;
    if (peak < 0.5) {
      // Polarnatten: en tiondel diffust ljus mitt på dagen, ingen sol. Förut
      // "högst runt kl. 9 imorgon" i Tromsø (AI-testrundan 2026-11-29).
      text = tr.uvNoSun;
    } else if (strong.isEmpty) {
      final top = hours.firstWhere((e) => e.value == peak).key;
      text = tr.uvPeakNoProtection(clockHour(top.hour), day);
    } else {
      final from = strong.first.hour, to = strong.last.hour + 1;
      text = tr.uvProtection(clockHour(from), clockHour(to % 24), day);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: uvValue(peak),
                style: _style(p, 22, FontWeight.w700),
              ),
              TextSpan(text: '  $word', style: _style(p, 16, FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 14,
          width: double.infinity,
          child: CustomPaint(painter: _UvScalePainter(peak, color, p)),
        ),
        const SizedBox(height: 8),
        Text(text, style: _style(p, 13, FontWeight.w600, soft: true)),
      ],
    );
  }
}

/// WHO:s fem nivåer som en delad stapel (0–2, 3–5, 6–7, 8–10, 11+), där
/// dagens nivå lyser och de andra är bleka, och en prick vid värdet.
class _UvScalePainter extends CustomPainter {
  _UvScalePainter(this.uv, this.color, this.p);

  final double uv;
  final Color color;
  final Palette p;

  // Nivåernas gränser på en skala 0–12 och färger.
  static const _bands = [
    (0.0, 2.5, Color(0xFF8BCF7A)),
    (2.5, 5.5, Color(0xFFF2C94C)),
    (5.5, 7.5, Color(0xFFF2994A)),
    (7.5, 10.5, Color(0xFFEB5757)),
    (10.5, 12.0, Color(0xFFA77BDB)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 3.0, r = 6.0;
    final y = size.height / 2;
    final w = size.width - 2 * r;
    double x(double v) => r + w * (v.clamp(0, 12) / 12);
    for (final (lo, hi, c) in _bands) {
      final on = uv >= lo && (uv < hi || hi == 12);
      canvas.drawRRect(
        RRect.fromLTRBR(
          x(lo) + (lo == 0 ? -r : gap / 2),
          y - 4,
          x(hi) - (hi == 12 ? -r : gap / 2),
          y + 4,
          const Radius.circular(4),
        ),
        Paint()..color = on ? c : c.withValues(alpha: 0.3),
      );
    }
    final c = Offset(x(uv), y);
    canvas.drawCircle(
      c,
      r + 1.5,
      Paint()..color = p.dark ? p.ink : Colors.white,
    );
    canvas.drawCircle(c, r, Paint()..color = color);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = p.ink.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_UvScalePainter old) =>
      old.uv != uv || old.color != color || old.p != p;
}

class WindDial extends StatelessWidget {
  const WindDial(this.h, this.p, {super.key, this.compact = false});

  final Hour h;
  final Palette p;

  /// Mindre ratt, när rutan delar plats med UV-index bredvid Sol och måne.
  final bool compact;

  TextStyle get _dialValue =>
      _style(p, compact ? 24 : 30, FontWeight.w800).copyWith(height: 1.05);
  TextStyle get _dialUnit =>
      _style(p, 13, FontWeight.w600, soft: true).copyWith(height: 1.1);

  @override
  // Rubrik överst, ratten i mitten och texten längst ner när rutan är högre
  // än innehållet (bredvid Sol och måne).
  Widget build(BuildContext context) {
    // Ratten växer med texten (högst 160 %), annars krockade siffran i
    // mitten med väderstrecken.
    final k = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _header(Glyph.wind, tr.detWind, p),
        Padding(
          padding: EdgeInsets.symmetric(vertical: compact ? 4 : 8),
          child: Center(
            child: SizedBox.square(
              dimension: k.scale(compact ? 100 : 128),
              child: CustomPaint(
                // Skaftet mäter siffran i samma storlek som den visas.
                painter: _DialPainter(
                  h.windFrom,
                  p,
                  _dialValue.copyWith(fontSize: k.scale(_dialValue.fontSize!)),
                  _dialUnit.copyWith(fontSize: k.scale(_dialUnit.fontSize!)),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(windValue(h.wind), style: _dialValue, textScaler: k),
                      Text(windUnitLabel, style: _dialUnit, textScaler: k),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(windWord(h.wind), style: _style(p, 16, FontWeight.w700)),
            Text(
              tr.detGusts('${windValue(h.gusts)} $windUnitLabel'),
              style: _style(p, 13, FontWeight.w600, soft: true),
            ),
          ],
        ),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.from, this.p, this.valueStyle, this.unitStyle);

  final double? from;
  final Palette p;
  // Siffrans och enhetens stil, så att skaftet kan hålla sig utanför dem.
  final TextStyle valueStyle, unitStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 10;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = p.inkFaint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );
    for (final (label, deg) in [
      (tr.compassNorth, 0.0),
      (tr.compassEast, 90.0),
      (tr.compassSouth, 180.0),
      (tr.compassWest, 270.0),
    ]) {
      final t = TextPainter(
        text: TextSpan(
          text: label,
          style: _style(p, 11, FontWeight.w800, soft: true),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final a = (deg - 90) * pi / 180;
      t.paint(
        canvas,
        c +
            Offset(cos(a), sin(a)) * (r + 0) -
            Offset(t.width / 2, t.height / 2),
      );
    }
    if (from == null) return;
    // Pilen på ringen pekar dit vinden blåser. Samma form som vindpilen i
    // timraden (Icons.navigation_rounded: bred bas med ett hack bakåt), med
    // ett kort skaft så att den inte läses som en kompassnål (testare
    // 2026-11-08).
    final to = (from! + 180 - 90) * pi / 180;
    final dir = Offset(cos(to), sin(to));
    final side = Offset(-dir.dy, dir.dx);
    const len = 14.0, half = 6.0, notch = 2.5;
    final tip = c + dir * (r - 2);
    final base = tip - dir * len;
    final nock = base + dir * notch;
    // Skaftet går inåt men stannar en bit från texten i mitten (siffran och
    // enheten som en ruta), så det blir kortare uppåt och neråt.
    Size measure(String text, TextStyle style) => (TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout()).size;
    final value = measure('88', valueStyle);
    final unit = measure(windUnitLabel, unitStyle);
    final hw = max(value.width, unit.width) / 2;
    final hh = (value.height + unit.height) / 2;
    final edge = min(
      dir.dx.abs() < 1e-6 ? double.infinity : hw / dir.dx.abs(),
      dir.dy.abs() < 1e-6 ? double.infinity : hh / dir.dy.abs(),
    );
    final shaft = min(9.0, (r - 2 - len + notch) - (edge + 3));
    if (shaft > 1) {
      canvas.drawLine(
        nock,
        nock - dir * shaft,
        Paint()
          ..color = p.warm
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    final arrow = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + side.dx * half, base.dy + side.dy * half)
      ..lineTo(nock.dx, nock.dy)
      ..lineTo(base.dx - side.dx * half, base.dy - side.dy * half)
      ..close();
    canvas.drawPath(
      arrow,
      Paint()
        ..color = p.warm
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(arrow, Paint()..color = p.warm);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.from != from || old.p != p || old.valueStyle != valueStyle;
}

class SunArc extends StatelessWidget {
  const SunArc(
    this.sun,
    this.now,
    this.p, {
    super.key,
    required this.lat,
    required this.lon,
  });

  final SunTimes sun;
  final DateTime now;
  final Palette p;
  final double lat, lon;

  @override
  Widget build(BuildContext context) {
    final light = sun.daylight;
    final moon = moonPass(now, lat, lon);
    final phase = moonPhase(now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const GlyphIcon(Glyph.sunrise),
            const SizedBox(width: 8),
            Flexible(
              child: Text(tr.detSunMoon, style: _style(p, 16, FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 128,
          width: double.infinity,
          child: CustomPaint(painter: _ArcPainter(sun, moon, phase, now, p)),
        ),
        const SizedBox(height: 8),
        _TimesRow(
          p,
          icon: _SunDot(p),
          times: sun.rise != null && sun.set != null
              ? '${_clock.format(sun.rise!)} – ${_clock.format(sun.set!)}'
              : sun.polarNight
              ? tr.detPolarNight
              : tr.detMidnightSun,
          text: light == null
              ? null
              : tr.detDayLength(light.inHours, light.inMinutes % 60),
        ),
        const SizedBox(height: 8),
        _MoonLine(p, moon, phase),
      ],
    );
  }
}

/// En rad i sol- och månrutan: ikon, tider i fetstil, en rad under.
class _TimesRow extends StatelessWidget {
  const _TimesRow(this.p, {required this.icon, required this.times, this.text});

  final Palette p;
  final Widget icon;
  final String times;
  final String? text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 1),
        child: SizedBox.square(dimension: 20, child: icon),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // "7:12 AM – 4:01 PM" krymper hellre än bryter raden.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                times,
                maxLines: 1,
                style: _style(p, 16, FontWeight.w700),
              ),
            ),
            if (text != null)
              Text(text!, style: _style(p, 13, FontWeight.w600, soft: true)),
          ],
        ),
      ),
    ],
  );
}

class _SunDot extends StatelessWidget {
  const _SunDot(this.p);

  final Palette p;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: p.warm,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: p.warm.withValues(alpha: 0.35), spreadRadius: 3),
        ],
      ),
    ),
  );
}

/// Månens tider som solens ("15:42 – 11:18", nedgången ofta nästa dag),
/// fasen och när nästa fullmåne eller nymåne kommer.
class _MoonLine extends StatelessWidget {
  const _MoonLine(this.p, this.moon, this.f);

  final Palette p;
  final ({bool up, DateTime? rise, DateTime? set}) moon;
  final double f;

  static const _month = 29.530588853;

  String _times() {
    final (:up, :rise, :set) = moon;
    if (rise != null && set != null) {
      return '${_clock.format(rise)} – ${_clock.format(set)}';
    }
    if (up) {
      return set == null ? tr.moonUpAllDay : tr.moonSets(_clock.format(set));
    }
    return rise == null ? tr.moonNotToday : tr.moonRises(_clock.format(rise));
  }

  String _next() {
    final toFull = ((0.5 - f) % 1) * _month;
    final toNew = ((1 - f) % 1) * _month;
    final full = toFull <= toNew;
    final d = (full ? toFull : toNew).round();
    // Kvällarna nära fullmåne eller nymåne heter fasen redan så.
    final already = moonPhaseIndex(f) == (full ? 4 : 0);
    return full
        ? (already ? tr.moonFullest(d) : tr.moonNextFull(d))
        : (already ? tr.moonDarkest(d) : tr.moonNextNew(d));
  }

  @override
  Widget build(BuildContext context) => _TimesRow(
    p,
    icon: CustomPaint(painter: MoonPainter(f)),
    times: _times(),
    text: '${moonPhaseName(f)}, ${_next()}',
  );
}

/// Månen med rätt fas i en cirkel med mittpunkt [c] och radie [r].
void _drawMoon(Canvas canvas, Offset c, double r, double f) {
  canvas.drawCircle(
    c,
    r,
    Paint()..color = const Color(0xFFB9C6E8).withValues(alpha: 0.35),
  );
  paintMoonSurface(canvas, litMoon(c, r, f), c, r);
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF3D6A96),
  );
}

/// Månen med rätt fas (fas 0–1, som moonPhase).
class MoonPainter extends CustomPainter {
  MoonPainter(this.f);

  final double f;

  @override
  void paint(Canvas canvas, Size size) =>
      _drawMoon(canvas, size.center(Offset.zero), size.width / 2 - 1.5, f);

  @override
  bool shouldRepaint(MoonPainter old) => old.f != f;
}

/// Solen och månen på samma båge (som i Breezy): var och en så långt som
/// den hunnit mellan sin uppgång och nedgång. Den som är nere syns inte.
class _ArcPainter extends CustomPainter {
  _ArcPainter(this.sun, this.moon, this.phase, this.now, this.p);

  final SunTimes sun;
  final ({bool up, DateTime? rise, DateTime? set}) moon;
  final double phase;
  final DateTime now;
  final Palette p;

  static const _lilac = Color(0xFFB9A6F0);

  /// Hur långt mellan [rise] och [set] vi är (0…1), null när den är nere.
  double? _progress(DateTime? rise, DateTime? set) {
    if (rise == null || set == null) return null;
    final f = now.difference(rise).inSeconds / set.difference(rise).inSeconds;
    return f > 0 && f < 1 ? f : null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height - 16;
    final rect = Rect.fromLTRB(14, 16, size.width - 14, base * 2 - 16);
    canvas.drawLine(
      Offset(0, base),
      Offset(size.width, base),
      Paint()
        ..color = p.inkFaint
        ..strokeWidth = 2,
    );
    Paint stroke(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, pi, pi, false, stroke(p.inkFaint));
    Offset at(double f) {
      final a = pi + pi * f;
      return rect.center +
          Offset(cos(a) * rect.width / 2, sin(a) * rect.height / 2);
    }

    final sunF = _progress(sun.rise, sun.set);
    final moonF = moon.up ? _progress(moon.rise, moon.set) : null;
    // Bågarna först, kropparna ovanpå; solen sist så att den ligger överst.
    if (moonF != null) {
      canvas.drawArc(rect, pi, pi * moonF, false, stroke(_lilac));
    }
    if (sunF != null) {
      canvas.drawArc(rect, pi, pi * sunF, false, stroke(p.warm));
    }
    if (moonF != null) {
      final c = at(moonF);
      canvas.drawCircle(c, 15, Paint()..color = _lilac.withValues(alpha: 0.3));
      _drawMoon(canvas, c, 10, phase);
    }
    if (sunF != null) {
      final c = at(sunF);
      canvas.drawCircle(c, 16, Paint()..color = p.warm.withValues(alpha: 0.25));
      canvas.drawCircle(c, 9, Paint()..color = p.warm);
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.now != now || old.p != p || old.moon != moon;
}

/// Pollen i dag: varje sort med halt, som ord och en färgad prick.
class PollenBlock extends StatelessWidget {
  const PollenBlock(this.pollen, this.today, this.p, {super.key});

  /// null: kunde inte hämtas.
  final Pollen? pollen;
  final DateTime today;
  final Palette p;

  /// Nivån som ord och färg (rutan och pollenbladet).
  static Map<PollenLevel, (String, Color)> get words => {
    PollenLevel.low: (tr.pollenLow, const Color(0xFF8BCF7A)),
    PollenLevel.moderate: (tr.pollenModerate, const Color(0xFFF2C94C)),
    PollenLevel.high: (tr.pollenHigh, const Color(0xFFF2994A)),
    PollenLevel.veryHigh: (tr.pollenVeryHigh, const Color(0xFFEB5757)),
  };

  @override
  Widget build(BuildContext context) {
    final levels = {
      for (final MapEntry(key: type, value: grains)
          in (pollen?.on(today) ?? const <String, double>{}).entries)
        if (pollenLevel(type, grains) != PollenLevel.none)
          type: pollenLevel(type, grains),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(Glyph.pollen, tr.pollen, p),
        const SizedBox(height: 8),
        if (pollen == null) ...[
          Text(tr.pollenMissing, style: _style(p, 22, FontWeight.w700)),
          Text(
            tr.pollenCouldNotFetch,
            style: _style(p, 13, FontWeight.w600, soft: true),
          ),
        ] else if (levels.isEmpty) ...[
          Text(tr.pollenNone, style: _style(p, 22, FontWeight.w700)),
          Text(
            tr.pollenNoneHint,
            style: _style(p, 13, FontWeight.w600, soft: true),
          ),
        ] else
          for (final MapEntry(key: type, value: level) in levels.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: words[level]!.$2,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 64,
                    child: Text(
                      pollenTypes[type]!,
                      style: _style(p, 16, FontWeight.w700),
                    ),
                  ),
                  Text(
                    words[level]!.$1,
                    style: _style(p, 13, FontWeight.w600, soft: true),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
