import 'dart:math';

import 'place_time.dart';

/// Solens upp- och nedgång för ett datum och en plats, med NOAA:s
/// förenklade algoritm (någon minut fel, räcker för väder). Tiderna är
/// platsens (place_time.dart). null = solen går inte upp (polarnatt) eller ner (midnattssol).
class SunTimes {
  const SunTimes(this.rise, this.set, {this.polarNight = false});

  final DateTime? rise, set;
  final bool polarNight;

  /// Är det mörkt vid [t]? (Mellan nedgång och uppgång.)
  bool isNight(DateTime t) {
    if (polarNight) return true;
    if (rise == null || set == null) return false; // midnattssol
    return t.isBefore(rise!) || !t.isBefore(set!);
  }

  Duration? get daylight =>
      rise != null && set != null ? set!.difference(rise!) : null;
}

/// Ska en del av dygnet ritas som natt? Förmiddag och eftermiddag
/// ([daySide]) är dag om solen är uppe någon av timmarna, så en klar
/// vintereftermiddag får sol fast mittimmen (15) redan är mörk. Kväll och
/// natt följer mittimmen: en kväll är dag bara om solen är uppe till nio.
bool periodIsNight(
  List<DateTime> hours,
  SunTimes Function(DateTime) sunFor, {
  required bool daySide,
}) {
  if (daySide) return hours.every((t) => sunFor(t).isNight(t));
  final mid = hours[hours.length ~/ 2];
  return sunFor(mid).isNight(mid);
}

double _rad(double d) => d * pi / 180;
double _deg(double r) => r * 180 / pi;
double _wrap(double x, double m) => ((x % m) + m) % m;

SunTimes sunTimes(DateTime date, double lat, double lon) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final n = day.difference(DateTime.utc(date.year, 1, 1)).inDays + 1;
  final lngHour = lon / 15;

  /// Tidpunkten i UTC-timmar, eller ±inf när solen inte passerar horisonten.
  double event(bool rising) {
    final t = n + ((rising ? 6 : 18) - lngHour) / 24;
    final m = 0.9856 * t - 3.289;
    final l = _wrap(
      m + 1.916 * sin(_rad(m)) + 0.020 * sin(_rad(2 * m)) + 282.634,
      360,
    );
    var ra = _wrap(_deg(atan(0.91764 * tan(_rad(l)))), 360);
    ra += (l / 90).floor() * 90 - (ra / 90).floor() * 90;
    ra /= 15;
    final sinDec = 0.39782 * sin(_rad(l));
    final cosDec = cos(asin(sinDec));
    final cosH =
        (cos(_rad(90.833)) - sinDec * sin(_rad(lat))) /
        (cosDec * cos(_rad(lat)));
    if (cosH > 1) return double.infinity; // går aldrig upp
    if (cosH < -1) return double.negativeInfinity; // går aldrig ner
    final h = (rising ? 360 - _deg(acos(cosH)) : _deg(acos(cosH))) / 15;
    final localT = h + ra - 0.06571 * t - 6.622;
    return _wrap(localT - lngHour, 24);
  }

  final rise = event(true), set = event(false);
  // Uppgången och nedgången räknas med solens läge kl. 6 och 18, så dagen
  // då polarnatten eller midnattssolen börjar kan den ena finnas och den
  // andra inte (Kiruna i december kraschade, 2026-12-09). Solen tittar då
  // upp några minuter eller inte alls: räkna dagen som den som börjar.
  if (rise == double.infinity || set == double.infinity) {
    return const SunTimes(null, null, polarNight: true);
  }
  if (rise.isInfinite || set.isInfinite) return const SunTimes(null, null);
  DateTime at(double ut) =>
      PlaceTime.of(day.add(Duration(seconds: (ut * 3600).round())));
  var r = at(rise), s = at(set);
  // UTC-timmen kan hamna på fel dygn för svensk tid: håll dem på datumet.
  if (s.isBefore(r)) s = s.add(const Duration(days: 1));
  return SunTimes(r, s);
}
