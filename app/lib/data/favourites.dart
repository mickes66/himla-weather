import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'blend.dart';
import 'language.dart';

/// Favoritväder: vädren man kan välja med ett hjärta (Inställningar →
/// Favoritväder). När det verkligen blir sådant väder får sammanfattningen
/// ibland en egen rad i stället för dagens tips. Bara glada rader, och valen
/// lämnar aldrig telefonen.
enum Favourite { sun, warmth, cold, snow, rain, wind, thunder }

/// Bilderna till raderna och till listan i Inställningar (lib/art).
enum FavouriteIcon {
  coolSun,
  iceCream,
  flake,
  snowman,
  winterSun,
  windWalker,
  flyingBeanie,
  sleepingCat,
  boots,
  bolts,
  teaCup,
  happySun,
  beamingSun,
  swim,
  beanie,
  mittens,
  coldWalk,
  happyHeart,
  happyDrop,
  kite,
  window,
  happyThunder,
  catWindow,
  umbrella,
  wind,
  warmth,
  cold,
}

/// Vad en rad handlar om, det ovanligaste först: stämmer flera samma dag
/// vinner den översta. Paren (sol och kyla, sol och värme) har egna rader
/// för den som valt båda.
enum FavouriteKind {
  thunder({Favourite.thunder}),
  wind({Favourite.wind}),
  snow({Favourite.snow}),
  sunCold({Favourite.sun, Favourite.cold}),
  cold({Favourite.cold}),
  sunWarmth({Favourite.sun, Favourite.warmth}),
  warmth({Favourite.warmth}),
  rain({Favourite.rain}),
  sun({Favourite.sun});

  const FavouriteKind(this.needs);

  /// Favoriterna som måste vara valda.
  final Set<Favourite> needs;
}

/// En rad, med en liten bild efter sista ordet.
class FavouriteLine {
  const FavouriteLine(this.id, this.text, this.icon, [this.short]);

  /// Radens nummer bland vädrets rader, fast mellan versionerna.
  final int id;
  final String text;
  final FavouriteIcon icon;

  /// Formen när första meningen redan sagt när vädret kommer.
  final String? short;
}

/// Raderna som passar för ett väder just nu.
typedef FavouriteMatch = ({FavouriteKind kind, List<FavouriteLine> lines});

/// Vädren som stämmer vid [now] (platsens tid) och raderna som passar,
/// det ovanligaste först. Gränserna är satta så att raden bara kommer när
/// det verkligen är sådant väder. [hours] är hela dagens timmar, även de
/// som varit; [high] dagens högsta som startsidan visar den.
List<FavouriteMatch> favouriteMatches(
  List<Hour> hours,
  DateTime now, {
  required bool Function(DateTime) isNight,
  double? high,
}) {
  // På natten väntar raden till morgonen.
  if (now.hour < 5) return const [];
  final thisHour = DateTime(now.year, now.month, now.day, now.hour);
  final day = DateTime(now.year, now.month, now.day);
  DateTime at(int hour) => DateTime(day.year, day.month, day.day, hour);
  List<Hour> span(int from, int to) => [
    for (final h in hours)
      if (!h.time.isBefore(at(from)) && h.time.isBefore(at(to))) h,
  ];
  List<Hour> left(List<Hour> hs) => [
    for (final h in hs)
      if (!h.time.isBefore(thisHour)) h,
  ];
  double sum(List<Hour> hs) => hs.fold(0.0, (a, h) => a + h.precipitation);
  bool wet(Hour h) => h.precipitation >= rainHour && h.rainChance >= likelyRain;

  final matches = <FavouriteMatch>[];
  void add(FavouriteKind kind, List<FavouriteLine> lines) {
    if (lines.isNotEmpty) matches.add((kind: kind, lines: lines));
  }

  final awake = span(7, 20);
  if (awake.isEmpty) return const [];
  final top = high ?? awake.map((h) => h.temperature).reduce(max);

  // Åska: minst hälften av modellerna, från nu till midnatt.
  final thunder = left(span(6, 24)).where((h) => h.thunderShare >= 0.5);
  if (thunder.isNotEmpty) {
    final byDay = thunder.any((h) => h.time.hour < 18);
    final byEvening = thunder.any((h) => h.time.hour >= 18);
    final wait = thunder.first.time.difference(thisHour).inHours;
    add(FavouriteKind.thunder, [
      FavouriteLine(
        1,
        tr.favThunder1(byDay ? 'today' : 'evening'),
        FavouriteIcon.bolts,
      ),
      if (byEvening && !byDay)
        FavouriteLine(2, tr.favThunder2, FavouriteIcon.window),
      if (wait >= 1 && wait <= 6)
        FavouriteLine(3, tr.favThunder3, FavouriteIcon.happyThunder),
      if (byDay) FavouriteLine(4, tr.favThunder4, FavouriteIcon.catWindow),
    ]);
  }

  // Blåst: byar på minst 20 m/s.
  final windy = left(span(6, 24)).where((h) => h.gusts >= 19.5);
  if (windy.isNotEmpty) {
    final byDay = windy.any((h) => h.time.hour < 18);
    final wait = windy.first.time.difference(thisHour).inHours;
    add(FavouriteKind.wind, [
      if (byDay) FavouriteLine(1, tr.favWind1, FavouriteIcon.windWalker),
      if (wait >= 1 && wait <= 3)
        FavouriteLine(2, tr.favWind2, FavouriteIcon.kite),
      if (byDay) FavouriteLine(3, tr.favWind3, FavouriteIcon.flyingBeanie),
      if (byDay) FavouriteLine(4, tr.favWind4, FavouriteIcon.sleepingCat),
    ]);
  }

  // Snöfall: minst tre timmar och ett par centimeter, nästan alla modeller
  // överens och klara minusgrader hela tiden.
  bool sureSnow(Hour h) =>
      h.precipitation >= rainHour &&
      h.rainChance >= 0.5 &&
      h.snowShare >= 0.7 &&
      h.temperature < -1.5;
  bool plenty(List<Hour> hs) => hs.length >= 3 && sum(hs) >= 3;
  final snowDay = span(6, 20).where(sureSnow).toList();
  final snowNight = span(18, 30).where(sureSnow).toList();
  if (plenty(snowDay) && left(snowDay).length >= 2) {
    add(FavouriteKind.snow, [
      FavouriteLine(1, tr.favSnow1, FavouriteIcon.flake),
      if (left(snowDay).length >= 3)
        FavouriteLine(3, tr.favSnow3, FavouriteIcon.mittens),
    ]);
  } else if (plenty(left(snowNight)) &&
      // Snön ska ligga kvar på morgonen.
      left(span(18, 33)).every((h) => h.temperature <= 0)) {
    final evening = left(snowNight).any((h) => h.time.isBefore(at(24)));
    final night = snowNight.any((h) => !h.time.isBefore(at(24)));
    add(FavouriteKind.snow, [
      FavouriteLine(
        2,
        tr.favSnow2(
          evening && night
              ? 'both'
              : evening
              ? 'evening'
              : 'night',
        ),
        FavouriteIcon.snowman,
        tr.favSnow2('said'),
      ),
    ]);
  }

  // Sol: alla hela timmar mellan soluppgången och solnedgången, oavsett hur
  // kort eller kall dagen är.
  final daylight = [
    for (final h in span(0, 24))
      if (!isNight(h.time) && !isNight(h.time.add(const Duration(minutes: 59))))
        h,
  ];
  final sunny =
      daylight.length >= 3 &&
      left(daylight).length >= 2 &&
      daylight.every(
        (h) => h.cloud < 40 && h.precipitation < rainHour && h.fogShare < 0.5,
      ) &&
      mean(daylight.map((h) => h.cloud)) < 25;

  // Kyla: minst 10 minus någon gång under resten av dagen.
  final coldest = left(awake).isEmpty
      ? 0.0
      : left(awake).map((h) => h.temperature).reduce(min);
  final minus = (-coldest).round();
  if (coldest <= -9.5) {
    if (sunny) {
      add(FavouriteKind.sunCold, [
        FavouriteLine(1, tr.favSunCold1, FavouriteIcon.winterSun),
        FavouriteLine(2, tr.favSunCold2, FavouriteIcon.happyHeart),
        FavouriteLine(3, tr.favSunCold3(minus), FavouriteIcon.mittens),
      ]);
    }
    add(FavouriteKind.cold, [
      FavouriteLine(1, tr.favCold1, FavouriteIcon.flake),
      FavouriteLine(2, tr.favCold2(minus), FavouriteIcon.coldWalk),
      FavouriteLine(3, tr.favCold3, FavouriteIcon.beanie),
      FavouriteLine(4, tr.favCold4, FavouriteIcon.teaCup),
    ]);
  }

  // Värme: 25 till 29 grader, före kvällen. Från 30 har appen ett råd om
  // värmen, som inte ska bytas mot en mysig rad.
  if (top >= 24.5 && top < 29.5 && now.hour < 17) {
    if (sunny) {
      add(FavouriteKind.sunWarmth, [
        FavouriteLine(1, tr.favSunWarmth1, FavouriteIcon.coolSun),
        FavouriteLine(2, tr.favSunWarmth2, FavouriteIcon.iceCream),
        FavouriteLine(
          3,
          tr.favSunWarmth3(top.round()),
          FavouriteIcon.happyHeart,
        ),
      ]);
    }
    add(FavouriteKind.warmth, [
      FavouriteLine(1, tr.favWarmth1(top.round()), FavouriteIcon.happySun),
      FavouriteLine(2, tr.favWarmth2, FavouriteIcon.iceCream),
      FavouriteLine(3, tr.favWarmth3, FavouriteIcon.swim),
    ]);
  }

  // Regn: minst 10 mm under dagen, i flera timmar.
  final rain = span(7, 21).where((h) => wet(h) && h.snowShare < 0.3).toList();
  if (rain.length >= 4 &&
      sum(rain) >= 10 &&
      left(rain).length >= 2 &&
      now.hour < 19) {
    final allDay = rain.length >= 10;
    add(FavouriteKind.rain, [
      if (allDay) FavouriteLine(1, tr.favRain1, FavouriteIcon.umbrella),
      FavouriteLine(2, tr.favRain2, FavouriteIcon.happyDrop),
      if (allDay) FavouriteLine(3, tr.favRain3, FavouriteIcon.teaCup),
      if (now.hour < 17) FavouriteLine(4, tr.favRain4, FavouriteIcon.boots),
    ]);
  }

  // Bara sol: upp till 24 grader, varmare dagar hör till värmen.
  if (sunny && top < 24.5) {
    final long = daylight.length >= 10;
    add(FavouriteKind.sun, [
      if (top >= 19.5 && now.hour < 17)
        FavouriteLine(1, tr.favSun1, FavouriteIcon.coolSun),
      if (long) FavouriteLine(2, tr.favSun2, FavouriteIcon.beamingSun),
      FavouriteLine(3, tr.favSun3, FavouriteIcon.happySun),
      if (!long) FavouriteLine(4, tr.favSun4, FavouriteIcon.beamingSun),
    ]);
  }
  return matches;
}

/// Exempel på rader för [f], utan något väder: sidan Favoritväder visar den
/// första, utvecklarbygget kan bläddra bland alla.
List<FavouriteLine> favouriteExamples(Favourite f) => switch (f) {
  Favourite.sun => [
    FavouriteLine(1, tr.favSun1, FavouriteIcon.coolSun),
    FavouriteLine(2, tr.favSun2, FavouriteIcon.beamingSun),
    FavouriteLine(3, tr.favSun3, FavouriteIcon.happySun),
    FavouriteLine(4, tr.favSun4, FavouriteIcon.beamingSun),
  ],
  Favourite.warmth => [
    FavouriteLine(2, tr.favWarmth2, FavouriteIcon.iceCream),
    FavouriteLine(1, tr.favWarmth1(27), FavouriteIcon.happySun),
    FavouriteLine(3, tr.favWarmth3, FavouriteIcon.swim),
  ],
  Favourite.cold => [
    FavouriteLine(1, tr.favCold1, FavouriteIcon.flake),
    FavouriteLine(2, tr.favCold2(11), FavouriteIcon.coldWalk),
    FavouriteLine(3, tr.favCold3, FavouriteIcon.beanie),
    FavouriteLine(4, tr.favCold4, FavouriteIcon.teaCup),
  ],
  Favourite.snow => [
    FavouriteLine(1, tr.favSnow1, FavouriteIcon.flake),
    FavouriteLine(2, tr.favSnow2('both'), FavouriteIcon.snowman),
    FavouriteLine(3, tr.favSnow3, FavouriteIcon.mittens),
  ],
  Favourite.rain => [
    FavouriteLine(4, tr.favRain4, FavouriteIcon.boots),
    FavouriteLine(1, tr.favRain1, FavouriteIcon.umbrella),
    FavouriteLine(2, tr.favRain2, FavouriteIcon.happyDrop),
    FavouriteLine(3, tr.favRain3, FavouriteIcon.teaCup),
  ],
  Favourite.wind => [
    FavouriteLine(4, tr.favWind4, FavouriteIcon.sleepingCat),
    FavouriteLine(1, tr.favWind1, FavouriteIcon.windWalker),
    FavouriteLine(2, tr.favWind2, FavouriteIcon.kite),
    FavouriteLine(3, tr.favWind3, FavouriteIcon.flyingBeanie),
  ],
  Favourite.thunder => [
    FavouriteLine(1, tr.favThunder1('evening'), FavouriteIcon.bolts),
    FavouriteLine(2, tr.favThunder2, FavouriteIcon.window),
    FavouriteLine(3, tr.favThunder3, FavouriteIcon.happyThunder),
    FavouriteLine(4, tr.favThunder4, FavouriteIcon.catWindow),
  ],
};

/// Parens rader, för den som valt båda.
List<FavouriteLine> favouritePairExamples(Set<Favourite> chosen) => [
  if (chosen.containsAll(FavouriteKind.sunCold.needs)) ...[
    FavouriteLine(1, tr.favSunCold1, FavouriteIcon.winterSun),
    FavouriteLine(2, tr.favSunCold2, FavouriteIcon.happyHeart),
    FavouriteLine(3, tr.favSunCold3(12), FavouriteIcon.mittens),
  ],
  if (chosen.containsAll(FavouriteKind.sunWarmth.needs)) ...[
    FavouriteLine(1, tr.favSunWarmth1, FavouriteIcon.coolSun),
    FavouriteLine(2, tr.favSunWarmth2, FavouriteIcon.iceCream),
    FavouriteLine(3, tr.favSunWarmth3(27), FavouriteIcon.happyHeart),
  ],
];

/// Ett väder i minnet: senaste dagen det var här, senaste dagen det fick
/// en rad och hur många rader det fått sedan det kom tillbaka.
typedef _Memory = ({DateTime seen, DateTime? shown, int count});

/// Minns favoritvädren, så att raderna känns som något: alltid en rad första
/// gången på länge ([_longAgo] dagar utan vädret), sedan allt glesare ju
/// oftare vädret kommer (användarens önskan 2026-12-17). Högst en rad om
/// dagen, och raderna kommer i tur och ordning. Sparas bara i telefonen.
class FavouriteLog {
  static var _weather = <Favourite, _Memory>{};

  /// Senast visade rad per sort.
  static var _line = <FavouriteKind, int>{};

  /// Dagens rad: dagen och sorten.
  static (DateTime, FavouriteKind)? _today;
  static const _key = 'favorit.minne';
  static const _longAgo = 14;

  /// Dagarna till nästa rad efter [count] rader i samma period. Åskan är
  /// ovanlig och får komma oftare.
  static int _pause(Favourite f, int count) =>
      f == Favourite.thunder ? (count <= 1 ? 1 : 3) : (count <= 1 ? 7 : 14);

  static Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final favourites = Favourite.values.asNameMap();
      final kinds = FavouriteKind.values.asNameMap();
      _weather = {
        for (final MapEntry(:key, :value)
            in (json['weather'] as Map<String, dynamic>).entries)
          ?favourites[key]: (
            seen: DateTime.parse((value as List)[0] as String),
            shown: DateTime.tryParse('${value[1]}'),
            count: value[2] as int,
          ),
      };
      _line = {
        for (final MapEntry(:key, :value)
            in (json['line'] as Map<String, dynamic>).entries)
          ?kinds[key]: value as int,
      };
      _today = switch (json['today']) {
        [final String day, final String kind] when kinds[kind] != null => (
          DateTime.parse(day),
          kinds[kind]!,
        ),
        _ => null,
      };
    } catch (_) {}
  }

  /// Glömmer allt (för testerna).
  static void reset() {
    _weather = {};
    _line = {};
    _today = null;
  }

  /// Dagens rad bland [matches] för den som valt [chosen], eller null.
  /// Samma rad hela dagen så länge vädret stämmer.
  static FavouriteLine? pick(
    List<FavouriteMatch> matches,
    Set<Favourite> chosen,
    DateTime now,
  ) {
    final day = DateTime.utc(now.year, now.month, now.day);
    final wanted = [
      for (final m in matches)
        if (chosen.containsAll(m.kind.needs)) m,
    ];
    if (wanted.isEmpty) return null;
    _see({for (final m in wanted) ...m.kind.needs}, day);

    final today = _today;
    if (today != null &&
        today.$1 == day &&
        chosen.containsAll(today.$2.needs)) {
      final m = wanted.where((m) => m.kind == today.$2).firstOrNull;
      if (m == null) return null;
      final same = m.lines.where((l) => l.id == _line[m.kind]).firstOrNull;
      return same ?? _show(m, day);
    }
    final m = wanted
        .where((m) => m.kind.needs.every((f) => _rested(f, day)))
        .firstOrNull;
    return m == null ? null : _show(m, day);
  }

  /// Noterar att vädren är här idag. Efter ett långt uppehåll börjar
  /// räkningen om, så att raden kommer direkt.
  static void _see(Set<Favourite> here, DateTime day) {
    var changed = false;
    for (final f in here) {
      final m = _weather[f];
      if (m?.seen == day) continue;
      final back = m == null || day.difference(m.seen).inDays.abs() >= _longAgo;
      _weather[f] = (
        seen: day,
        shown: back ? null : m.shown,
        count: back ? 0 : m.count,
      );
      changed = true;
    }
    if (changed) _save();
  }

  static bool _rested(Favourite f, DateTime day) {
    final m = _weather[f];
    final shown = m?.shown;
    if (m == null || shown == null) return true;
    // En klocka som ställts tillbaka ska inte tysta raden.
    return day.difference(shown).inDays.abs() >= _pause(f, m.count);
  }

  static FavouriteLine _show(FavouriteMatch m, DateTime day) {
    // Nästa efter den förra, annars börja om.
    final line =
        m.lines.where((l) => l.id > (_line[m.kind] ?? 0)).firstOrNull ??
        m.lines.first;
    _line[m.kind] = line.id;
    _today = (day, m.kind);
    for (final f in m.kind.needs) {
      final w = _weather[f]!;
      if (w.shown == day) continue;
      _weather[f] = (seen: w.seen, shown: day, count: w.count + 1);
    }
    _save();
    return line;
  }

  static Future<void> _save() async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key,
        jsonEncode({
          'weather': {
            for (final MapEntry(:key, :value) in _weather.entries)
              key.name: [
                value.seen.toIso8601String(),
                value.shown?.toIso8601String(),
                value.count,
              ],
          },
          'line': {
            for (final MapEntry(:key, :value) in _line.entries) key.name: value,
          },
          if (_today case (final day, final kind))
            'today': [day.toIso8601String(), kind.name],
        }),
      );
    } catch (_) {}
  }
}
