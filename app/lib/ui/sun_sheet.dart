import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/language.dart';
import '../data/moon.dart';
import '../data/sun.dart';
import '../data/sun_calendar.dart';
import 'details.dart' show MoonPainter;
import 'icons.dart';
import 'look.dart';
import 'insets.dart';

/// Gör sol- och månrutan [child] tryckbar: kalendern med soluppgång och
/// solnedgång dag för dag.
class SunCalendarTap extends StatelessWidget {
  const SunCalendarTap(
    this.now,
    this.palette, {
    super.key,
    required this.lat,
    required this.lon,
    required this.child,
  });

  final DateTime now;
  final Palette palette;
  final double lat, lon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    hint: tr.sunCalHint,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showSunCalendar(context, now, palette, lat: lat, lon: lon),
      child: child,
    ),
  );
}

/// Bladet: en rad per dag med uppgång, ett band över dygnet där solen är
/// uppe, nedgång, dagens längd och hur mycket den ändrats sedan dagen
/// innan; månens faser och solstånden under sin dag. Öppnas på idag, med
/// två dagar före ovanför; förra månaden finns uppåt.
void showSunCalendar(
  BuildContext context,
  DateTime now,
  Palette p, {
  required double lat,
  required double lon,
}) {
  final rows = sunCalendar(now, lat, lon);
  final today = DateTime(now.year, now.month, now.day);
  final sheet = p.dark ? const Color(0xFF1F2850) : const Color(0xFFF7FAFD);
  TextStyle style(double size, FontWeight weight, {bool soft = false}) =>
      TextStyle(
        fontFamily: 'Nunito',
        fontSize: size,
        fontWeight: weight,
        color: soft ? p.inkSoft : p.ink,
      );
  // Bara första gången bladet byggs: annars hoppar listan tillbaka när
  // bladet dras eller telefonen vrids.
  var placed = false;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: sheet,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      final scale = MediaQuery.textScalerOf(context);
      // Höjderna följer telefonens textstorlek, och raderna är exakt så
      // höga, så att idag går att räkna fram utan att bygga hela listan.
      final dayHeight = max(
        48.0,
        (scale.scale(15) + scale.scale(13)) * 1.4 + 8,
      );
      final markHeight = max(26.0, scale.scale(13) * 1.4 + 8);
      final monthHeight = scale.scale(17) * 1.4 + 26;
      double height(CalRow r) => switch (r) {
        CalMonth() => monthHeight,
        CalDay(:final moons, :final sunEvent) =>
          dayHeight + (moons.length + (sunEvent == null ? 0 : 1)) * markHeight,
      };
      final todayAt = rows.indexWhere((r) => r is CalDay && r.date == today);
      var offset = 0.0;
      for (var i = 0; i < todayAt - 2; i++) {
        offset += height(rows[i]);
      }
      // Kolumnerna växer med textstorleken, som i timbladen.
      final grow = scale.scale(74) / 74;
      final times = (Language.use24 ? 44.0 : 70.0) * grow;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        maxChildSize: 0.92,
        builder: (context, scroll) {
          if (!placed) {
            placed = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (scroll.hasClients) {
                scroll.jumpTo(min(offset, scroll.position.maxScrollExtent));
              }
            });
          }
          // Dubbeltryck var som helst i bladet: tillbaka till idag (förslag
          // från användaren, det är lätt att tappa bort sig när man rullat).
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onDoubleTap: () {
              if (!scroll.hasClients) return;
              HapticFeedback.selectionClick();
              scroll.animateTo(
                min(offset, scroll.position.maxScrollExtent),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const GlyphIcon(Glyph.sunrise),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              tr.detSunMoon,
                              style: style(22, FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tr.sunCalAbout,
                        style: style(14, FontWeight.w600, soft: true),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scroll,
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      bottomRoom(context),
                    ),
                    itemCount: rows.length,
                    itemBuilder: (context, i) => SizedBox(
                      height: height(rows[i]),
                      child: switch (rows[i]) {
                        CalMonth(:final first) => _MonthTitle(
                          first,
                          style(17, FontWeight.w800),
                        ),
                        final CalDay day => _DayRow(
                          day,
                          p,
                          today: day.date == today,
                          dayHeight: dayHeight,
                          markHeight: markHeight,
                          times: times,
                          grow: grow,
                          style: style,
                        ),
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _MonthTitle extends StatelessWidget {
  const _MonthTitle(this.first, this.style);

  final DateTime first;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final name = DateFormat('LLLL y', Language.current).format(first);
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Text(
          name[0].toUpperCase() + name.substring(1),
          maxLines: 1,
          style: style,
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow(
    this.day,
    this.p, {
    required this.today,
    required this.dayHeight,
    required this.markHeight,
    required this.times,
    required this.grow,
    required this.style,
  });

  final CalDay day;
  final Palette p;
  final bool today;
  final double dayHeight, markHeight, times, grow;
  final TextStyle Function(double, FontWeight, {bool soft}) style;

  static Clock get _clock => const Clock();

  /// "+2", "−3" eller "±0" minuter.
  static String _change(int seconds) {
    final m = (seconds / 60).round();
    return m > 0
        ? '+$m'
        : m < 0
        ? '−${-m}'
        : '±0';
  }

  @override
  Widget build(BuildContext context) {
    final sun = day.sun;
    final light = sun.daylight;
    final value = style(15, FontWeight.w800);
    final soft = style(13, FontWeight.w700, soft: true);
    Widget fit(String text, TextStyle s, Alignment a) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: a,
      child: Text(text, maxLines: 1, style: s),
    );
    final row = Container(
      height: dayHeight,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: today
          ? BoxDecoration(
              color: p.warm.withValues(alpha: p.dark ? 0.16 : 0.2),
              borderRadius: BorderRadius.circular(14),
            )
          : null,
      child: Row(
        children: [
          SizedBox(
            width: 40 * grow,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                fit(
                  shortWeekday(day.date),
                  style(12, FontWeight.w700, soft: true),
                  Alignment.centerLeft,
                ),
                fit(
                  '${day.date.day}',
                  style(16, FontWeight.w800),
                  Alignment.centerLeft,
                ),
              ],
            ),
          ),
          // Uppgången, bandet och nedgången; under bandet dagens längd och
          // ändringen, så att höger sida inte blir trång (Pixel med större
          // text, 2026-12-09).
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Bandet behåller minst 40 dp: tiderna krymper hellre
                // (12-timmarsklocka och dubbel text på en smal telefon).
                LayoutBuilder(
                  builder: (context, box) {
                    final t = min(times, max(0.0, (box.maxWidth - 60) / 2));
                    return Row(
                      children: [
                        SizedBox(
                          width: t,
                          child: fit(
                            sun.rise == null ? '–' : _clock.format(sun.rise!),
                            value,
                            Alignment.centerRight,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: CustomPaint(
                              size: const Size.fromHeight(10),
                              painter: _DayBand(day.date, sun, p, today: today),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: t,
                          child: fit(
                            sun.set == null ? '–' : _clock.format(sun.set!),
                            value,
                            Alignment.centerLeft,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                fit(
                  [
                    light == null
                        ? (sun.polarNight
                              ? tr.detPolarNight
                              : tr.detMidnightSun)
                        : light.inHours == 0
                        ? tr.sunCalMinutes(light.inMinutes)
                        : tr.sunCalLength(light.inHours, light.inMinutes % 60),
                    if (day.change != null)
                      tr.sunCalChange(_change(day.change!)),
                  ].join(' · '),
                  soft,
                  Alignment.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    Widget mark(Widget icon, String text) => SizedBox(
      height: markHeight,
      child: Row(
        children: [
          SizedBox(width: 8 + 40 * grow),
          SizedBox.square(dimension: 16, child: icon),
          const SizedBox(width: 8),
          // Krymper hellre än kapas (stor text på en smal telefon).
          Expanded(child: fit(text, soft, Alignment.centerLeft)),
        ],
      ),
    );
    return Column(
      children: [
        row,
        for (final m in day.moons)
          mark(
            CustomPaint(painter: MoonPainter(m.index / 8)),
            tr.sunCalEvent(moonPhaseName(m.index / 8), _clock.format(m.at)),
          ),
        if (day.sunEvent case (:final kind, :final at)?)
          mark(
            Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: p.warm,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            tr.sunCalEvent(switch (kind) {
              SunEvent.springEquinox => tr.sunCalSpringEquinox,
              SunEvent.summerSolstice => tr.sunCalSummerSolstice,
              SunEvent.autumnEquinox => tr.sunCalAutumnEquinox,
              SunEvent.winterSolstice => tr.sunCalWinterSolstice,
            }, _clock.format(at)),
          ),
      ],
    );
  }
}

/// Dygnet som ett spår från midnatt till midnatt, med biten där solen är
/// uppe i solens färg: på vintern en kort bit i mitten, på sommaren nästan
/// hela spåret. Polarnatt: tomt spår; midnattssol: fullt.
class _DayBand extends CustomPainter {
  _DayBand(this.date, this.sun, this.p, {required this.today});

  final DateTime date;
  final SunTimes sun;
  final Palette p;
  final bool today;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final track = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, radius),
      Paint()..color = p.inkFaint,
    );
    if (sun.polarNight) return;
    double at(DateTime? t, double otherwise) => t == null
        ? otherwise
        : (t.difference(date).inMinutes / 1440).clamp(0.0, 1.0);
    final from = at(sun.rise, 0), to = at(sun.set, 1);
    if (to <= from) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          size.width * from,
          0,
          max(size.width * to, size.width * from + size.height),
          size.height,
        ),
        radius,
      ),
      Paint()..color = today ? p.warm : p.warm.withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(_DayBand old) =>
      old.date != date || old.p != p || old.today != today;
}
