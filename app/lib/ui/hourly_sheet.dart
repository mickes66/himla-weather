import 'dart:math';

import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/blend.dart';
import 'days.dart';
import '../data/pollen.dart';
import 'details.dart' show PollenBlock, uvLevel, uvValue;
import 'icons.dart';
import 'look.dart';
import '../data/language.dart';
import 'insets.dart';

Clock get _hour => const Clock.hours();

/// Rutorna som visar timmarna framåt när man trycker på dem.
enum Hourly { wind, rain, humidity, feelsLike, uv }

/// Gör rutan [child] tryckbar: ett blad med [hours] timme för timme.
class HourlyTap extends StatelessWidget {
  const HourlyTap(
    this.kind,
    this.hours,
    this.palette, {
    super.key,
    required this.child,
    this.uv = const {},
  });

  final Hourly kind;
  final List<Hour> hours;
  final Palette palette;
  final Widget child;

  /// UV-index per timme (för [Hourly.uv]), som i [Pollen.uv].
  final Map<DateTime, double> uv;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    hint: tr.hourlyHint,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: hours.isEmpty
          ? null
          : () => showHourly(context, kind, hours, palette, uv: uv),
      child: child,
    ),
  );
}

void showHourly(
  BuildContext context,
  Hourly kind,
  List<Hour> hours,
  Palette p, {
  Map<DateTime, double> uv = const {},
}) {
  double? uvOf(Hour h) =>
      uv[DateTime(h.time.year, h.time.month, h.time.day, h.time.hour)];
  final sheet = p.dark ? const Color(0xFF1F2850) : const Color(0xFFF7FAFD);
  TextStyle style(double size, FontWeight weight, {bool soft = false}) =>
      TextStyle(
        fontFamily: 'Nunito',
        fontSize: size,
        fontWeight: weight,
        color: soft ? p.inkSoft : p.ink,
      );
  final (glyph, title) = switch (kind) {
    Hourly.wind => (Glyph.wind, tr.detWind),
    Hourly.rain => (Glyph.umbrella, tr.detPrecipitation),
    Hourly.humidity => (Glyph.drop, tr.detHumidity),
    Hourly.feelsLike => (Glyph.feelsLike, tr.detFeelsLike),
    Hourly.uv => (Glyph.uv, tr.uvIndex),
  };
  final rows = switch (kind) {
    Hourly.humidity => [
      for (final h in hours)
        if (h.humidity != null) h,
    ],
    // Bara timmarna med sol.
    Hourly.uv => [
      for (final h in hours)
        if ((uvOf(h) ?? 0) > 0) h,
    ],
    _ => hours,
  };
  // Gemensam skala för staplarna, så att timmarna går att jämföra.
  final scale = switch (kind) {
    Hourly.wind => max(rows.map((h) => h.gusts).fold(0.0, max), 8.0),
    // Regnet: stapeln är regnrisken (andel modeller), mängden står i text.
    Hourly.rain => 1.0,
    Hourly.humidity => 100.0,
    Hourly.feelsLike => 0.0,
    // Minst UV 6, så att en vinterdag syns som den låga dag den är.
    Hourly.uv => max(rows.map((h) => uvOf(h)!).fold(0.0, max), 6.0),
  };
  // Känns som: gemensamt spann för termometern och det kännbara.
  final temps = [
    for (final h in rows) ...[
      h.temperature,
      feelsLike(h.temperature, h.wind, h.humidity),
    ],
  ];
  final span = _span(temps);
  final now = rows.isEmpty ? DateTime.now() : rows.first.time;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: sheet,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(24, 0, 24, bottomRoom(context)),
        children: [
          Row(
            children: [
              GlyphIcon(glyph),
              const SizedBox(width: 10),
              Text(title, style: style(22, FontWeight.w800)),
              // Siffrorna i raderna står utan enhet: den står här.
              if (kind == Hourly.wind) ...[
                const SizedBox(width: 8),
                Text(
                  windUnitLabel,
                  style: style(16, FontWeight.w700, soft: true),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            rows.isEmpty
                ? tr.hourlyPullToRefresh
                : kind == Hourly.rain
                ? tr.hourlyRainAbout
                : kind == Hourly.feelsLike
                ? _feelsSummary(rows)
                : kind == Hourly.uv
                ? tr.hourlyUvAbout
                : tr.hourlyAbout,
            style: style(14, FontWeight.w600, soft: true),
          ),
          if (kind == Hourly.feelsLike && rows.isNotEmpty) ...[
            const SizedBox(height: 10),
            _FeelsLegend(p, sheet, style(13, FontWeight.w600, soft: true)),
          ],
          const SizedBox(height: 8),
          for (final (i, h) in rows.indexed) ...[
            // Rubrik när dygnet byts (och "Idag" överst).
            if (i == 0 || h.time.day != rows[i - 1].time.day)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(
                  dayName(h.time, now),
                  style: style(15, FontWeight.w800),
                ),
              ),
            SizedBox(
              height: 36,
              child: Row(
                children: [
                  // "15" eller "12 PM": bredare med 12 h, och krymper
                  // hellre än bryter raden (stor text).
                  SizedBox(
                    width: Language.use24 ? 36 : 62,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        identical(h, hours.first)
                            ? tr.now
                            : _hour.format(h.time),
                        maxLines: 1,
                        style: style(
                          15,
                          FontWeight.w700,
                          soft: !identical(h, hours.first),
                        ),
                      ),
                    ),
                  ),
                  ..._row(
                    kind,
                    h,
                    scale,
                    span,
                    // Plats för "-12° (-8°)" i telefonens textstorlek, så
                    // att alla spår blir lika långa.
                    MediaQuery.textScalerOf(context).scale(74),
                    uvOf(h),
                    p,
                    sheet,
                    style,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Timmens rad efter tiden: en stapel (eller pil) och värdena.
List<Widget> _row(
  Hourly kind,
  Hour h,
  double scale,
  (double, double) span,
  double numbers,
  double? uv,
  Palette p,
  Color sheet,
  TextStyle Function(double, FontWeight, {bool soft}) style,
) {
  final value = style(15, FontWeight.w800);
  final soft = style(13, FontWeight.w600, soft: true);
  // Kolumnerna växer med telefonens textstorlek ([numbers] är 74 gånger
  // den), så att spåren blir lika långa och siffrorna står i linje.
  final grow = numbers / 74;
  // Krymper hellre än klipps (byar över 100 km/h).
  Widget right(String text, TextStyle s, double width) => SizedBox(
    width: width * grow,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(text, maxLines: 1, style: s),
    ),
  );
  // Text med ord först ("byar 10"): vänsterjusterad, så att ordet står
  // still när siffran får två siffror.
  Widget left(String text, TextStyle s, double width) => SizedBox(
    width: width * grow,
    child: Padding(
      padding: const EdgeInsets.only(left: 10),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(text, maxLines: 1, style: s),
      ),
    ),
  );
  switch (kind) {
    case Hourly.wind:
      return [
        SizedBox(
          width: 22,
          child: h.windFrom == null
              ? null
              : Transform.rotate(
                  angle: (h.windFrom! + 180) * pi / 180,
                  child: Icon(
                    Icons.navigation_rounded,
                    size: 16,
                    color: p.inkSoft,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _Bar(h.wind / scale, p, _windColor(p), reach: h.gusts / scale),
        ),
        right(windValue(h.wind), value, 36),
        left(tr.hourlyGusts(windValue(h.gusts)), soft, 70),
      ];
    case Hourly.rain:
      final mm = h.precipitation;
      return [
        Expanded(child: _Bar(h.rainChance / scale, p, p.rain)),
        right(mm >= 0.1 ? '${dec(mm)} mm' : '–', value, 64),
        right('${rainPercent(h.rainChance)}%', soft, 48),
      ];
    case Hourly.humidity:
      final dew = h.dewPoint;
      return [
        Expanded(child: _Bar(h.humidity! / scale, p, _humidColor(p))),
        right('${h.humidity!.round()} %', value, 56),
        right(dew == null ? '' : tr.hourlyDewPoint(dew.round()), soft, 52),
      ];
    case Hourly.uv:
      final (word, color) = uvLevel(uv!);
      return [
        Expanded(child: _Bar(uv / scale, p, color)),
        right(uvValue(uv), value, 40),
        right(word, soft, numbers),
      ];
    case Hourly.feelsLike:
      final temp = h.temperature.round();
      final feels = feelsLike(h.temperature, h.wind, h.humidity).round();
      return [
        // Termometern (ring) och hur det känns (prick) på samma skala,
        // sedan siffrorna: "6° (8°)", som vinden "3 (5) m/s".
        Expanded(
          child: CustomPaint(
            size: const Size.fromHeight(36),
            painter: _FeelsPainter(
              temp.toDouble(),
              feels.toDouble(),
              span,
              p,
              sheet,
            ),
          ),
        ),
        // Två kolumner, så att de feta siffrorna står i linje även när
        // termometerns värde är "(10°)" på en rad och "(9°)" på nästa.
        SizedBox(
          width: numbers * 0.45,
          child: Text(
            '$feels°',
            textAlign: TextAlign.right,
            maxLines: 1,
            softWrap: false,
            style: value.copyWith(color: _feelsInk(feels, p)),
          ),
        ),
        SizedBox(
          width: numbers * 0.55,
          child: Text(' ($temp°)', maxLines: 1, softWrap: false, style: soft),
        ),
      ];
  }
}

/// "Blåsten gör att det känns 2–3° kallare än termometern visar." och vad
/// siffrorna är.
String _feelsSummary(List<Hour> rows) {
  final diffs = [
    for (final h in rows)
      feelsLike(h.temperature, h.wind, h.humidity).round() -
          h.temperature.round(),
  ];
  String span(Iterable<int> d) {
    final lo = d.reduce(min), hi = d.reduce(max);
    return lo == hi ? '$lo°' : '$lo–$hi°';
  }

  final colder = diffs.where((d) => d < 0).map((d) => -d);
  final warmer = diffs.where((d) => d > 0);
  final parts = [
    if (colder.isNotEmpty) tr.hourlyFeelsColder(span(colder)),
    if (warmer.isNotEmpty) tr.hourlyFeelsWarmer(span(warmer)),
    if (colder.isEmpty && warmer.isEmpty) tr.hourlyFeelsSame,
  ];
  return parts.join(' ');
}

/// Spannet för Känns som-raderna: lägsta och högsta, minst 8° brett så
/// att små skillnader inte ser dramatiska ut.
(double, double) _span(List<double> temps) {
  if (temps.isEmpty) return (0, 10);
  var lo = temps.reduce(min).floorToDouble() - 1;
  var hi = temps.reduce(max).ceilToDouble() + 1;
  if (hi - lo < 8) {
    final mid = (lo + hi) / 2;
    lo = mid - 4;
    hi = mid + 4;
  }
  return (lo, hi);
}

/// Temperaturfärgen, mörkare på det ljusa bladet så att gult och ljusgrönt
/// syns som text.
Color _feelsInk(int c, Palette p) {
  final color = temperatureColor(c.toDouble());
  return p.dark ? color : Color.lerp(color, const Color(0xFF1B2A4A), 0.35)!;
}

/// En rad i Känns som: ett spår, en ring där termometern står och en
/// färgad prick där det känns, med en bro mellan dem. Ett streck vid 0°.
class _FeelsPainter extends CustomPainter {
  _FeelsPainter(this.temp, this.feels, this.span, this.p, this.sheet);

  final double temp, feels;
  final (double, double) span;
  final Palette p;
  final Color sheet;

  @override
  void paint(Canvas canvas, Size size) {
    final (lo, hi) = span;
    const r = 7.0;
    final y = size.height / 2;
    double x(double c) => r + (size.width - 2 * r) * ((c - lo) / (hi - lo));
    final track = RRect.fromLTRBR(
      0,
      y - 5,
      size.width,
      y + 5,
      const Radius.circular(5),
    );
    canvas.drawRRect(track, Paint()..color = p.inkFaint);
    if (lo < 0 && hi > 0) {
      canvas.drawLine(
        Offset(x(0), y - 9),
        Offset(x(0), y + 9),
        Paint()
          ..color = p.inkSoft.withValues(alpha: 0.5)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }
    final tx = x(temp), fx = x(feels);
    final warm = temperatureColor(feels);
    if (tx != fx) {
      final bridge = Rect.fromLTRB(min(tx, fx), y - 5, max(tx, fx), y + 5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bridge, const Radius.circular(5)),
        Paint()
          ..shader = LinearGradient(
            colors: [
              temperatureColor(temp).withValues(alpha: 0.25),
              warm.withValues(alpha: 0.7),
            ],
            begin: tx < fx ? Alignment.centerLeft : Alignment.centerRight,
            end: tx < fx ? Alignment.centerRight : Alignment.centerLeft,
          ).createShader(bridge),
      );
      // Termometern: en ring.
      canvas.drawCircle(Offset(tx, y), r - 1.5, Paint()..color = sheet);
      canvas.drawCircle(
        Offset(tx, y),
        r - 1.5,
        Paint()
          ..color = p.inkSoft
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    // Hur det känns: en fylld prick med en tunn kant mot bladet.
    canvas.drawCircle(Offset(fx, y), r + 1, Paint()..color = sheet);
    canvas.drawCircle(Offset(fx, y), r, Paint()..color = warm);
    canvas.drawCircle(
      Offset(fx, y),
      r,
      Paint()
        ..color = p.ink.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_FeelsPainter old) =>
      old.temp != temp ||
      old.feels != feels ||
      old.span != span ||
      old.p != p ||
      old.sheet != sheet;
}

/// Förklaringen under sammanfattningen: prick = känns som, ring =
/// termometern.
class _FeelsLegend extends StatelessWidget {
  const _FeelsLegend(this.p, this.sheet, this.style);

  final Palette p;
  final Color sheet;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    Widget item(bool dot, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 16,
          child: CustomPaint(painter: _Mark(dot, p, sheet)),
        ),
        const SizedBox(width: 6),
        Text(text, style: style),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        item(true, tr.hourlyLegendFeels),
        item(false, tr.hourlyLegendThermometer),
      ],
    );
  }
}

/// Pricken eller ringen i förklaringen, ritade som i raderna.
class _Mark extends CustomPainter {
  _Mark(this.dot, this.p, this.sheet);

  final bool dot;
  final Palette p;
  final Color sheet;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    if (dot) {
      canvas.drawCircle(c, 7, Paint()..color = temperatureColor(9));
      canvas.drawCircle(
        c,
        7,
        Paint()
          ..color = p.ink.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    } else {
      canvas.drawCircle(c, 5.5, Paint()..color = sheet);
      canvas.drawCircle(
        c,
        5.5,
        Paint()
          ..color = p.inkSoft
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_Mark old) =>
      old.dot != dot || old.p != p || old.sheet != sheet;
}

Color _windColor(Palette p) =>
    p.dark ? const Color(0xFF8FD8D2) : const Color(0xFF2A9D8F);

Color _humidColor(Palette p) =>
    p.dark ? const Color(0xFF9FD9F5) : const Color(0xFF3A9BC9);

/// En liggande stapel, 0…1 av bredden, med en blekare förlängning till
/// [reach] (byarna).
/// Gör pollenrutan [child] tryckbar: ett blad med pollen per dygn.
class PollenTap extends StatelessWidget {
  const PollenTap(
    this.pollen,
    this.now,
    this.palette, {
    super.key,
    required this.child,
  });

  /// null: kunde inte hämtas (då går rutan inte att trycka på).
  final Pollen? pollen;
  final DateTime now;
  final Palette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: pollen != null,
    hint: pollen == null ? null : tr.pollenHint,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: pollen == null
          ? null
          : () => showPollen(context, pollen!, now, palette),
      child: child,
    ),
  );
}

/// Dygn i pollenbladet: idag och två framåt (CAMS räknar fyra, men ju
/// längre fram desto osäkrare).
const pollenDays = 3;

/// Pollen per dygn: varje sort med nivå som färg, stapel (fyra steg) och
/// ord, i samma blad som timmarna i de andra rutorna.
void showPollen(BuildContext context, Pollen pollen, DateTime now, Palette p) {
  final sheet = p.dark ? const Color(0xFF1F2850) : const Color(0xFFF7FAFD);
  TextStyle style(double size, FontWeight weight, {bool soft = false}) =>
      TextStyle(
        fontFamily: 'Nunito',
        fontSize: size,
        fontWeight: weight,
        color: soft ? p.inkSoft : p.ink,
      );
  final days = [
    for (var i = 0; i < pollenDays; i++)
      DateTime(now.year, now.month, now.day + i),
  ];
  Map<String, PollenLevel> levels(DateTime day) => {
    for (final type in pollenTypes.keys)
      if (pollen.on(day)[type] case final grains?
          when pollenLevel(type, grains) != PollenLevel.none)
        type: pollenLevel(type, grains),
  };
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: sheet,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(24, 0, 24, bottomRoom(context)),
        children: [
          Row(
            children: [
              const GlyphIcon(Glyph.pollen),
              const SizedBox(width: 10),
              Text(tr.pollen, style: style(22, FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 4),
          Text(tr.pollenAbout, style: style(14, FontWeight.w600, soft: true)),
          const SizedBox(height: 8),
          for (final day in days) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Text(dayName(day, now), style: style(15, FontWeight.w800)),
            ),
            if (levels(day).isEmpty)
              SizedBox(
                height: 36,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tr.pollenNone,
                    style: style(15, FontWeight.w700, soft: true),
                  ),
                ),
              )
            else
              for (final MapEntry(key: type, value: level) in levels(
                day,
              ).entries)
                SizedBox(
                  height: 36,
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: PollenBlock.words[level]!.$2,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 64,
                        child: Text(
                          pollenTypes[type]!,
                          style: style(15, FontWeight.w700),
                        ),
                      ),
                      Expanded(
                        child: _Bar(
                          level.index / PollenLevel.veryHigh.index,
                          p,
                          PollenBlock.words[level]!.$2,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // "Mycket höga halter" i telefonens textstorlek.
                      SizedBox(
                        width: MediaQuery.textScalerOf(context).scale(124),
                        child: Text(
                          PollenBlock.words[level]!.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style(13, FontWeight.w600, soft: true),
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ],
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar(this.share, this.p, this.color, {this.reach});

  final double share;
  final double? reach;
  final Palette p;
  final Color color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      double width(double s) => box.maxWidth * s.clamp(0.0, 1.0);
      final radius = BorderRadius.circular(5);
      return SizedBox(
        height: 10,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: p.inkFaint,
                  borderRadius: radius,
                ),
              ),
            ),
            if (reach != null)
              Container(
                width: width(reach!),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.35),
                  borderRadius: radius,
                ),
              ),
            if (share > 0)
              Container(
                width: max(width(share), 6),
                decoration: BoxDecoration(color: color, borderRadius: radius),
              ),
          ],
        ),
      );
    },
  );
}
