import 'blend.dart';
import 'calendar.dart';
import 'country.dart';
import 'history.dart';
import 'moon.dart';
import 'sky_events.dart';
import 'sun.dart';
import 'language.dart';

/// En rad med dagens extra i nu-rutan: en bild (eller månen i rätt fas)
/// och en kort text.
class Highlight {
  const Highlight(this.text, {this.icon, this.moonPhase});

  final String text;
  final DayIcon? icon;

  /// Rita månen i den här fasen i stället för en bild.
  final double? moonPhase;
}

/// Dagens extra, viktigast först (nu-rutan visar de två första): förmörkelser,
/// högtider, väderhändelser, solstånd, meteorregn och månen. Bara sådant
/// som händer idag eller inatt. Högtiderna i [countries] (landet där man är,
/// [home], och de ikryssade), temadagarna bara med [themes].
List<Highlight> highlights({
  required DateTime now,
  required double lat,
  required double lon,
  required List<Hour> hours,
  required SunTimes Function(DateTime) sunFor,
  History? history,
  String? solarEclipse,
  Set<Country> countries = const {},
  Country? home,
  GeneralCalendar? general,
  bool themes = true,
  Map<String, DateTime> shownFirsts = const {},
  void Function(String id, DateTime today)? announceFirst,
}) {
  final out = <Highlight>[];
  if (solarEclipse != null) {
    out.add(Highlight(solarEclipse, icon: DayIcon.solarEclipse));
  }
  if (lunarEclipseText(now, lat, lon, sunFor) case final t?) {
    out.add(Highlight(t, icon: DayIcon.lunarEclipse));
  }
  for (final (icon, text) in calendarDays(
    now,
    countries,
    home: home,
    general: general,
    themes: themes,
  )) {
    out.add(Highlight(text, icon: icon));
  }
  if (history != null) {
    for (final (kind, text) in weatherRecords(
      history,
      hours,
      now,
      shown: shownFirsts,
      announce: announceFirst,
    )) {
      out.add(
        Highlight(
          text,
          icon: switch (kind) {
            RecordKind.warm => DayIcon.warm,
            RecordKind.cold => DayIcon.cold,
            RecordKind.frost => DayIcon.frost,
            RecordKind.snow => DayIcon.snowflake,
          },
        ),
      );
    }
  }
  if (sunEventText(now, lat) case final t?) {
    out.add(Highlight(t, icon: DayIcon.sun));
  }
  // Molnen inatt (22–04) för meteorregnen.
  final today = DateTime(now.year, now.month, now.day);
  final night = hours.where(
    (h) =>
        !h.time.isBefore(today.add(const Duration(hours: 22))) &&
        h.time.isBefore(today.add(const Duration(hours: 28))),
  );
  final cloud = night.isEmpty
      ? null
      : night.map((h) => h.cloud).reduce((a, b) => a + b) / night.length;
  if (meteorText(now, cloud) case final t?) {
    out.add(Highlight(t, icon: DayIcon.meteor));
  }
  if (moonToday(now) case final moon?) {
    final full = nextMoonEvent(today).at;
    out.add(
      Highlight(
        moon.full && isSuperMoon(full) ? tr.moonSuperToday : moon.text,
        moonPhase: moon.full ? 0.5 : 0.0,
      ),
    );
  }
  return out;
}
