import 'dart:math';

import 'place_time.dart';
import 'language.dart';

/// Månens fas för ett datum: 0 = nymåne, 0,25 = första kvarteret, 0,5 =
/// fullmåne, 0,75 = sista kvarteret. Räknat från en känd nymåne
/// (2000-01-06 18:14 UTC) med den synodiska månaden; felet är några
/// timmar, vilket räcker för att rita månen.
double moonPhase(DateTime when) {
  const synodic = 29.530588853;
  final known = DateTime.utc(2000, 1, 6, 18, 14);
  final days = PlaceTime.instant(when).difference(known).inSeconds / 86400;
  final f = (days / synodic) % 1;
  return f < 0 ? f + 1 : f;
}

/// Fasen i ord (åtta lägen).
String moonPhaseName(double f) => [
  tr.moonNew,
  tr.moonWaxingCrescent,
  tr.moonFirstQuarter,
  tr.moonWaxingGibbous,
  tr.moonFull,
  tr.moonWaningGibbous,
  tr.moonLastQuarter,
  tr.moonWaningCrescent,
][moonPhaseIndex(f)];

/// Fasen i åttondelar: 0 nymåne, 2 första kvarteret, 4 fullmåne …
int moonPhaseIndex(double f) => ((f * 8) + 0.5).floor() % 8;

enum Season { spring, summer, autumn, winter }

/// Årstiden efter månad (meteorologiskt: mars–maj vår osv.), omvänd på
/// södra halvklotet.
Season seasonOf(DateTime when, {double lat = 60}) {
  var m = when.month;
  if (lat < 0) m = (m + 5) % 12 + 1;
  return switch (m) {
    3 || 4 || 5 => Season.spring,
    6 || 7 || 8 => Season.summer,
    9 || 10 || 11 => Season.autumn,
    _ => Season.winter,
  };
}

double _rad(double d) => d * pi / 180;
double _deg(double r) => r * 180 / pi;

/// Juliansk dag och århundraden sedan J2000.
double _jd(DateTime when) =>
    PlaceTime.instant(when).millisecondsSinceEpoch / 86400000 + 2440587.5;

/// Månens ekliptiska longitud i grader, [t] i julianska århundraden sedan
/// J2000 (Astronomical Almanacs korta serie).
double _moonLongitude(double t) {
  double s(double a, double b) => sin(_rad(a + b * t));
  return 218.32 +
      481267.881 * t +
      6.29 * s(135.0, 477198.87) -
      1.27 * s(259.3, -413335.36) +
      0.66 * s(235.7, 890534.22) +
      0.21 * s(269.9, 954397.74) -
      0.19 * s(357.5, 35999.05) -
      0.11 * s(186.5, 966404.03);
}

/// Solens ekliptiska longitud i grader (Almanackans korta formel, ~0,01°).
double _sunLongitude(double jd) {
  final d = jd - 2451545;
  final g = _rad(357.528 + 0.9856003 * d);
  return 280.460 + 0.9856474 * d + 1.915 * sin(g) + 0.020 * sin(2 * g);
}

/// Hur långt månen ligger före solen, 0–360° (0 nymåne, 180 fullmåne).
double _elongation(DateTime when) {
  final jd = _jd(when);
  final e = _moonLongitude((jd - 2451545) / 36525) - _sunLongitude(jd);
  return ((e % 360) + 360) % 360;
}

/// Nästa nymåne eller fullmåne efter [from] (lokal tid), på ungefär en
/// halvtimme när: medelmånaden ger en gissning som kan slå ett halvt dygn
/// fel, sedan söks ögonblicket då månen står 0° eller 180° från solen.
({bool full, DateTime at}) nextMoonEvent(DateTime from) {
  const synodic = 29.530588853;
  final f = moonPhase(from);
  final toFull = ((0.5 - f) % 1) * synodic, toNew = ((1 - f) % 1) * synodic;
  final full = toFull < toNew;
  final target = full ? 180.0 : 0.0;
  final guess = from.add(
    Duration(minutes: ((full ? toFull : toNew) * 1440).round()),
  );
  // Avvikelsen från målet i −180…180°, växer med tiden (~12° per dygn).
  double off(DateTime t) => ((_elongation(t) - target + 540) % 360) - 180;
  var lo = guess.subtract(const Duration(days: 2));
  var hi = guess.add(const Duration(days: 2));
  while (hi.difference(lo).inMinutes > 1) {
    final mid = lo.add(hi.difference(lo) ~/ 2);
    if (off(mid) < 0) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  final at = PlaceTime.of(lo.add(hi.difference(lo) ~/ 2));
  // Gissningen kan ligga strax efter ett ögonblick som redan varit: ta
  // då nästa.
  if (at.isBefore(from)) {
    return nextMoonEvent(from.add(const Duration(days: 3)));
  }
  return (full: full, at: at);
}

/// Månens höjd över horisonten i grader (geocentrisk) och dess parallax,
/// med Astronomical Almanacs korta serie (felet runt 0,3°, ett par minuter
/// i upp- och nedgång).
(double, double) _moonAltitude(DateTime when, double lat, double lon) {
  final jd = _jd(when);
  final t = (jd - 2451545) / 36525;
  double s(double a, double b) => sin(_rad(a + b * t));
  double c(double a, double b) => cos(_rad(a + b * t));
  final lambda = _moonLongitude(t);
  final beta =
      5.13 * s(93.3, 483202.02) +
      0.28 * s(228.2, 960400.89) -
      0.28 * s(318.3, 6003.15) -
      0.17 * s(217.6, -407332.21);
  final parallax =
      0.9508 +
      0.0518 * c(135.0, 477198.87) +
      0.0095 * c(259.3, -413335.36) +
      0.0078 * c(235.7, 890534.22) +
      0.0028 * c(269.9, 954397.74);
  final eps = _rad(23.4393 - 0.013 * t);
  final l = _rad(lambda), b = _rad(beta);
  final x = cos(b) * cos(l);
  final y = cos(eps) * cos(b) * sin(l) - sin(eps) * sin(b);
  final z = sin(eps) * cos(b) * sin(l) + cos(eps) * sin(b);
  final ra = atan2(y, x);
  final dec = asin(z);
  final lst = _rad(280.46061837 + 360.98564736629 * (jd - 2451545) + lon);
  final h = lst - ra;
  final alt = asin(
    sin(_rad(lat)) * sin(dec) + cos(_rad(lat)) * cos(dec) * cos(h),
  );
  return (_deg(alt), parallax);
}

/// Grader över den höjd där övre kanten nuddar horisonten: halva skivan och
/// ljusbrytningen lyfter, parallaxen sänker (Meeus h0 = 0,7275π − 0,5667°).
double _aboveHorizon(DateTime t, double lat, double lon) {
  final (alt, parallax) = _moonAltitude(t, lat, lon);
  return alt - (0.7275 * parallax - 0.5667);
}

/// Syns månen över horisonten vid [t]?
bool moonIsUp(DateTime t, double lat, double lon) =>
    _aboveHorizon(t, lat, lon) >= 0;

/// Första gången efter (eller före, [backward]) [from] inom [hours] timmar
/// som månen går upp ([rising]) eller ner; null om det inte sker.
DateTime? _crossing(
  DateTime from,
  double lat,
  double lon, {
  required bool rising,
  required int hours,
  bool backward = false,
}) {
  double above(DateTime t) => _aboveHorizon(t, lat, lon);
  final step = Duration(minutes: backward ? -10 : 10);
  var t0 = from;
  var a0 = above(t0);
  for (var i = 0; i < hours * 6; i++) {
    final t1 = t0.add(step);
    final a1 = above(t1);
    // I tidsordning: före och efter passagen.
    final (early, late, aEarly, aLate) = backward
        ? (t1, t0, a1, a0)
        : (t0, t1, a0, a1);
    if ((aEarly < 0) != (aLate < 0) && (aEarly < 0) == rising) {
      // Halvera intervallet ner till en halv minut.
      var lo = early, hi = late;
      while (hi.difference(lo).inSeconds > 30) {
        final mid = lo.add(hi.difference(lo) ~/ 2);
        if ((above(mid) < 0) == (aEarly < 0)) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      return lo.add(hi.difference(lo) ~/ 2);
    }
    t0 = t1;
    a0 = a1;
  }
  return null;
}

/// Månens nästa uppgång och nedgång inom [hours] timmar från [from]; null
/// för den som inte sker (i fjällen kan månen vara uppe eller nere ett helt
/// dygn). Räknat för övre kanten med ljusbrytning, som almanackan.
({DateTime? rise, DateTime? set}) moonRiseSet(
  DateTime from,
  double lat,
  double lon, {
  int hours = 24,
}) => (
  rise: _crossing(from, lat, lon, rising: true, hours: hours),
  set: _crossing(from, lat, lon, rising: false, hours: hours),
);

/// Månens varv över himlen kring [now]: när den är uppe senaste uppgången
/// och nästa nedgång, annars nästa uppgång och nedgången efter den. rise
/// eller set är null när de ligger mer än två dygn bort (i fjällen).
({bool up, DateTime? rise, DateTime? set}) moonPass(
  DateTime now,
  double lat,
  double lon,
) {
  if (moonIsUp(now, lat, lon)) {
    return (
      up: true,
      rise: _crossing(now, lat, lon, rising: true, hours: 48, backward: true),
      set: _crossing(now, lat, lon, rising: false, hours: 48),
    );
  }
  final rise = _crossing(now, lat, lon, rising: true, hours: 48);
  return (
    up: false,
    rise: rise,
    set: rise == null
        ? null
        : _crossing(rise, lat, lon, rising: false, hours: 48),
  );
}

/// "Fullmåne idag" eller "Nymåne idag" när ögonblicket infaller i dag
/// (lokal tid), annars null: bara på själva dagen, inte i förväg.
({bool full, String text})? moonToday(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final e = nextMoonEvent(today);
  final at = e.at;
  if (at.year != now.year || at.month != now.month || at.day != now.day) {
    return null;
  }
  return (full: e.full, text: e.full ? tr.moonFullToday : tr.moonNewToday);
}

/// Avståndet jorden–månen i km (ur parallaxen i samma korta serie).
double moonDistanceKm(DateTime when) {
  final t = (_jd(when) - 2451545) / 36525;
  double c(double a, double b) => cos(_rad(a + b * t));
  final parallax =
      0.9508 +
      0.0518 * c(135.0, 477198.87) +
      0.0095 * c(259.3, -413335.36) +
      0.0078 * c(235.7, 890534.22) +
      0.0028 * c(269.9, 954397.74);
  return 6378.14 / sin(_rad(parallax));
}

/// Supermåne: fullmånen närmare än 362 000 km, ungefär Nolles gräns (inom
/// 90 % av vägen mot närmaste läget) som de flesta almanackor följer.
bool isSuperMoon(DateTime fullMoon) => moonDistanceKm(fullMoon) < 362000;

enum SunEvent { springEquinox, summerSolstice, autumnEquinox, winterSolstice }

/// Ögonblicket för solståndet eller dagjämningen ett visst år (lokal tid):
/// när solens longitud passerar 0°, 90°, 180° eller 270°.
DateTime sunEventTime(int year, SunEvent e) {
  final (month, day, target) = switch (e) {
    SunEvent.springEquinox => (3, 20, 0.0),
    SunEvent.summerSolstice => (6, 21, 90.0),
    SunEvent.autumnEquinox => (9, 22, 180.0),
    SunEvent.winterSolstice => (12, 21, 270.0),
  };
  double off(DateTime t) =>
      ((_sunLongitude(_jd(t)) - target + 540) % 360) - 180;
  var lo = DateTime.utc(year, month, day).subtract(const Duration(days: 4));
  var hi = lo.add(const Duration(days: 8));
  while (hi.difference(lo).inMinutes > 1) {
    final mid = lo.add(hi.difference(lo) ~/ 2);
    if (off(mid) < 0) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return PlaceTime.of(lo);
}

/// Månens fyra huvudfaser mellan [from] och [to] (platsens tid): nymåne,
/// första kvarteret, fullmåne och sista kvarteret som åttondelar (0, 2, 4,
/// 6 som moonPhaseIndex) med ögonblicket, på någon minut när. Månen står då
/// 0°, 90°, 180° eller 270° från solen; var sjätte timme räcker för att se
/// vilken fjärdedel den är i (den går ~3° på sex timmar).
List<({int index, DateTime at})> moonQuarters(DateTime from, DateTime to) {
  final out = <({int index, DateTime at})>[];
  // Riktiga ögonblick (UTC) inuti; platsens klocka bara i svaret.
  final start = PlaceTime.instant(from).toUtc();
  final end = PlaceTime.instant(to).toUtc();
  int quarter(DateTime t) => (_elongation(t) / 90).floor() % 4;
  var t0 = start;
  var q0 = quarter(t0);
  while (t0.isBefore(end)) {
    final t1 = t0.add(const Duration(hours: 6));
    final q1 = quarter(t1);
    if (q1 != q0) {
      final target = q1 * 90.0;
      double off(DateTime t) => ((_elongation(t) - target + 540) % 360) - 180;
      var lo = t0, hi = t1;
      while (hi.difference(lo).inMinutes > 1) {
        final mid = lo.add(hi.difference(lo) ~/ 2);
        if (off(mid) < 0) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      final at = lo.add(hi.difference(lo) ~/ 2);
      if (!at.isBefore(start) && at.isBefore(end)) {
        out.add((index: q1 * 2, at: PlaceTime.of(at)));
      }
    }
    t0 = t1;
    q0 = q1;
  }
  return out;
}
