import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Klockan där platsen ligger, med platsens sommar- och vintertid.
///
/// Appen visar en plats i taget, och alla vanliga (icke-UTC) DateTime i
/// appen är platsens väggklocka: timme och datum som i London när London
/// visas, fast telefonen går på svensk tid. UTC-tider från källorna görs om
/// med [of], och den som behöver ett riktigt ögonblick (månen, solen,
/// widgetarna) går tillbaka med [instant]. Utan zon (gammal cache, tester)
/// är det telefonens egen tid, precis som förut.
///
/// Tidsstämplar för cachens ålder jämförs bara med DateTime.now() och är
/// telefonens tid; de får inte blandas med platsens.
class PlaceTime {
  static tz.Location? _zone;
  static bool _loaded = false;

  /// Zonens namn (t.ex. Europe/London), eller null för telefonens tid.
  static String? get zoneName => _zone?.name;

  /// Byter plats: [name] är IANA-zonen från Open-Meteo. GMT/UTC (det appen
  /// bad om förut) och okända namn ger telefonens tid.
  static void use(String? name) {
    if (name == null || name == 'GMT' || name == 'UTC') {
      _zone = null;
      return;
    }
    if (!_loaded) {
      tzdata.initializeTimeZones();
      _loaded = true;
    }
    try {
      _zone = tz.getLocation(name);
    } on tz.LocationNotFoundException {
      _zone = null;
    }
  }

  /// Platsens väggklocka vid ögonblicket [t].
  static DateTime of(DateTime t) {
    final zone = _zone;
    final local = t.toLocal();
    if (zone == null) return local;
    final p = tz.TZDateTime.from(t, zone);
    // Samma tid som telefonen (svensk plats i Sverige): telefonens egen, så
    // att timmen som finns två gånger när vintertiden börjar blir rätt.
    if (p.timeZoneOffset == local.timeZoneOffset) return local;
    return DateTime(
      p.year,
      p.month,
      p.day,
      p.hour,
      p.minute,
      p.second,
      p.millisecond,
    );
  }

  /// Nu, på platsens väggklocka.
  static DateTime now() => of(DateTime.now());

  /// Går platsens klocka annorlunda än telefonens just nu?
  static bool get differsFromPhone {
    final t = DateTime.now();
    return of(t) != t;
  }

  /// Det riktiga ögonblicket för väggklockan [t] (UTC-tider är redan det).
  static DateTime instant(DateTime t) {
    final zone = _zone;
    if (t.isUtc || zone == null) return t;
    final p = tz.TZDateTime(
      zone,
      t.year,
      t.month,
      t.day,
      t.hour,
      t.minute,
      t.second,
      t.millisecond,
    );
    // Samma tid som telefonen: [t] är redan rätt ögonblick.
    return p.timeZoneOffset == t.timeZoneOffset ? t : p.toUtc();
  }
}
