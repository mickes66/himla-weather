import 'moon.dart';
import 'sun.dart';

/// Kalendern bakom Sol och måne: soluppgång och solnedgång dag för dag
/// (önskemål från en testare på Sweclockers 2026-12-08). En månad bakåt,
/// så att man ser åt vilket håll det går, och ett år framåt, så att
/// midsommar och nästa vinter finns med.
const sunCalMonthsBack = 1, sunCalMonthsAhead = 12;

/// En rad i kalendern: en månads rubrik eller en dag.
sealed class CalRow {}

class CalMonth extends CalRow {
  CalMonth(this.first);

  /// Månadens första dag.
  final DateTime first;
}

class CalDay extends CalRow {
  CalDay(this.date, this.sun, this.change, this.moons, this.sunEvent);

  final DateTime date;
  final SunTimes sun;

  /// Dagens längd mot dagen innan i sekunder; null när någon av dem är
  /// polarnatt eller midnattssol.
  final int? change;

  /// Månens huvudfaser den här dagen (index 0, 2, 4, 6 som moonPhaseIndex).
  final List<({int index, DateTime at})> moons;

  /// Solstånd eller dagjämning den här dagen, med ögonblicket. Namnet är
  /// platsens: på södra halvklotet är decembers solstånd sommarsolståndet.
  final ({SunEvent kind, DateTime at})? sunEvent;
}

/// Raderna från första dagen förra månaden till sista dagen om ett år,
/// med en rubrik före varje månad. [now] är platsens tid.
List<CalRow> sunCalendar(DateTime now, double lat, double lon) {
  final first = DateTime(now.year, now.month - sunCalMonthsBack, 1);
  final end = DateTime(now.year, now.month + sunCalMonthsAhead + 1, 1);
  final moons = <DateTime, List<({int index, DateTime at})>>{};
  for (final m in moonQuarters(first, end)) {
    moons
        .putIfAbsent(DateTime(m.at.year, m.at.month, m.at.day), () => [])
        .add(m);
  }
  final south = lat < 0;
  final sunEvents = <DateTime, ({SunEvent kind, DateTime at})>{};
  for (var y = first.year; y <= end.year; y++) {
    for (final e in SunEvent.values) {
      final at = sunEventTime(y, e);
      final kind = !south
          ? e
          : switch (e) {
              SunEvent.springEquinox => SunEvent.autumnEquinox,
              SunEvent.autumnEquinox => SunEvent.springEquinox,
              SunEvent.summerSolstice => SunEvent.winterSolstice,
              SunEvent.winterSolstice => SunEvent.summerSolstice,
            };
      sunEvents[DateTime(at.year, at.month, at.day)] = (kind: kind, at: at);
    }
  }
  final rows = <CalRow>[];
  var before = sunTimes(
    DateTime(first.year, first.month, first.day - 1),
    lat,
    lon,
  ).daylight;
  for (
    var d = first;
    d.isBefore(end);
    d = DateTime(d.year, d.month, d.day + 1)
  ) {
    if (d.day == 1) rows.add(CalMonth(d));
    final sun = sunTimes(d, lat, lon);
    final light = sun.daylight;
    rows.add(
      CalDay(
        d,
        sun,
        light != null && before != null ? (light - before).inSeconds : null,
        moons[d] ?? const [],
        sunEvents[d],
      ),
    );
    before = light;
  }
  return rows;
}
