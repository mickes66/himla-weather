/// Högtider och dagar som är trevliga att nämna, bara på själva dagen, för
/// Sverige, Norge, Danmark och Finland. Allt räknas fram (påsken med den
/// gregorianska påskregeln), inget hämtas. Vilka länder som gäller väljs i
/// Inställningar (landet där man är och de ikryssade, AppSettings); texten
/// säger landet när dagen inte hör till landet där man är ("Mors dag i
/// Norge"). Datumen kontrollerade 2026-11-15 (TODO.md, Högtider).
library;

import 'country.dart';
import 'language.dart';
import 'place_time.dart';

/// Vilken bild som hör till dagen (ritas i lib/ui/day_icons.dart).
enum DayIcon {
  tomte,
  fireworks,
  heart,
  egg,
  bonfire,
  flagSe,
  flagNo,
  flagDk,
  flagFi,
  maypole,
  candle,
  advent,
  semla,
  bun,
  waffle,
  flower,
  tie,
  balloon,
  tart,
  duck,
  clock,
  sun,
  meteor,
  solarEclipse,
  lunarEclipse,
  snowflake,
  frost,
  warm,
  cold,
}

/// Påskdagen ett visst år (anonym gregoriansk algoritm, Meeus).
DateTime easterSunday(int year) {
  final a = year % 19, b = year ~/ 100, c = year % 100;
  final d = b ~/ 4, e = b % 4, f = (b + 8) ~/ 25, g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4, k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final day = (h + l - 7 * m + 114) % 31 + 1;
  return DateTime(year, month, day);
}

/// [d] plus [n] kalenderdagar. Inte Duration: över bytet till sommartid
/// blir ett "dygn" 23 timmar och datumet hamnar en dag fel.
DateTime _plus(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Första dagen i [from]…[from]+6 som är veckodagen [weekday].
DateTime _weekdayFrom(DateTime from, int weekday) =>
    _plus(from, (weekday - from.weekday + 7) % 7);

/// Första advent: söndagen 27 november–3 december.
DateTime firstAdvent(int year) =>
    _weekdayFrom(DateTime(year, 11, 27), DateTime.sunday);

/// Den [n]:e söndagen i en månad.
DateTime _nthSunday(int year, int month, int n) =>
    _plus(_weekdayFrom(DateTime(year, month, 1), DateTime.sunday), 7 * (n - 1));

/// Sista söndagen i en månad.
DateTime _lastSunday(int year, int month) {
  final last = DateTime(year, month + 1, 0);
  return _plus(last, -(last.weekday % 7));
}

/// En dag i kalendern: länderna, datumen ett visst år, bilden och texten.
class _Day {
  const _Day(
    this.countries,
    this.icon,
    this.dates,
    this.text, {
    this.iconFor = const {},
    this.theme = false,
    this.general = const {},
  });

  final Set<Country> countries;
  final DayIcon icon;

  /// En annan bild i ett land (juhannus i Finland: brasan, inte stången).
  final Map<Country, DayIcon> iconFor;

  final List<DateTime> Function(int year) dates;

  /// Texten för datum nummer [i] i [dates] (advent: vilken söndag);
  /// [here] är 'yes' när dagen hör till landet där man är, annars 'no'
  /// (texten säger då landet).
  final String Function(int i, String here) text;

  /// Temadag (alla hjärtans dag, våffeldagen …), med en egen ruta.
  final bool theme;

  /// Kalendrarna utanför de fyra länderna där dagen också finns.
  final Set<GeneralCalendar> general;
}

const _christian = {GeneralCalendar.western, GeneralCalendar.orthodox};

const _all = {...Country.values};

/// Alla dagar, viktigast först (nu-rutan visar de två första i dagens extra).
final _days = <_Day>[
  // Hela Norden, och jul och nyår i stora delar av världen.
  _Day(
    _all,
    DayIcon.tomte,
    (y) => [DateTime(y, 12, 24)],
    (_, _) => tr.calChristmasEve,
    general: _christian,
  ),
  _Day(
    _all,
    DayIcon.tomte,
    (y) => [DateTime(y, 12, 25)],
    (_, _) => tr.calChristmasDay,
    general: _christian,
  ),
  _Day(
    _all,
    DayIcon.fireworks,
    (y) => [DateTime(y, 12, 31)],
    (_, _) => tr.calNewYearsEve,
    general: {...GeneralCalendar.values},
  ),
  _Day(
    _all,
    DayIcon.fireworks,
    (y) => [DateTime(y, 1, 1)],
    (_, _) => tr.calNewYear,
    general: {...GeneralCalendar.values},
  ),
  // Nationaldagarna.
  _Day(
    {Country.se},
    DayIcon.flagSe,
    (y) => [DateTime(y, 6, 6)],
    (_, h) => tr.calNationalDaySe(h),
  ),
  _Day(
    {Country.no},
    DayIcon.flagNo,
    (y) => [DateTime(y, 5, 17)],
    (_, h) => tr.calNationalDayNo(h),
  ),
  // Grundlovsdag, också fars dag i Danmark.
  _Day(
    {Country.dk},
    DayIcon.flagDk,
    (y) => [DateTime(y, 6, 5)],
    (_, h) => tr.calNationalDayDk(h),
  ),
  _Day(
    {Country.fi},
    DayIcon.flagFi,
    (y) => [DateTime(y, 12, 6)],
    (_, h) => tr.calIndependenceDayFi(h),
  ),
  _Day(
    _all,
    DayIcon.candle,
    (y) => [DateTime(y, 12, 13)],
    (_, _) => tr.calLucia,
  ),
  _Day(
    _all,
    DayIcon.advent,
    (y) => [for (var i = 0; i < 4; i++) _plus(firstAdvent(y), 7 * i)],
    (i, _) => tr.calAdvent('${i + 1}'),
  ),
  _Day(
    _all,
    DayIcon.egg,
    (y) {
      final easter = easterSunday(y);
      return [_plus(easter, -1), easter];
    },
    (_, _) => tr.calEaster,
    general: {GeneralCalendar.western},
  ),
  // Påsken i Grekland, Rumänien, Bulgarien, Ukraina …
  _Day(
    const {},
    DayIcon.egg,
    (y) {
      final easter = orthodoxEaster(y);
      return [_plus(easter, -1), easter];
    },
    (_, _) => tr.calEaster,
    general: {GeneralCalendar.orthodox},
  ),
  // Fettisdagen (laskiaistiistai) och fastlagssöndagen (fastelavn).
  _Day(
    {Country.se, Country.fi},
    DayIcon.semla,
    (y) => [_plus(easterSunday(y), -47)],
    (_, h) => tr.calShroveTuesday(h),
  ),
  _Day(
    {Country.no, Country.dk},
    DayIcon.semla,
    (y) => [_plus(easterSunday(y), -49)],
    (_, h) => tr.calFastelavn(h),
  ),
  // Midsommarafton (juhannusaatto): fredagen 19–25 juni; sankthans 23 juni.
  _Day(
    {Country.se, Country.fi},
    DayIcon.maypole,
    (y) => [_weekdayFrom(DateTime(y, 6, 19), DateTime.friday)],
    (_, h) => tr.calMidsummer(h),
    iconFor: {Country.fi: DayIcon.bonfire},
  ),
  _Day(
    {Country.no, Country.dk},
    DayIcon.bonfire,
    (y) => [DateTime(y, 6, 23)],
    (_, h) => tr.calStHans(h),
  ),
  _Day(
    {Country.se},
    DayIcon.bonfire,
    (y) => [DateTime(y, 4, 30)],
    (_, h) => tr.calWalpurgis(h),
  ),
  _Day(
    {Country.fi},
    DayIcon.balloon,
    (y) => [DateTime(y, 4, 30)],
    (_, h) => tr.calVappuEve(h),
  ),
  _Day(
    {Country.fi},
    DayIcon.balloon,
    (y) => [DateTime(y, 5, 1)],
    (_, h) => tr.calVappu(h),
  ),
  _Day(
    {Country.fi},
    DayIcon.tart,
    (y) => [DateTime(y, 2, 5)],
    (_, h) => tr.calRuneberg(h),
  ),
  _Day(
    {Country.dk},
    DayIcon.duck,
    (y) => [DateTime(y, 11, 10)],
    (_, h) => tr.calMortensaften(h),
  ),
  // Mors dag: Sverige sista söndagen i maj, Norge andra i februari,
  // Danmark och Finland andra i maj.
  _Day(
    {Country.se},
    DayIcon.flower,
    (y) => [_lastSunday(y, 5)],
    (_, h) => tr.calMothersDaySe(h),
  ),
  _Day(
    {Country.no},
    DayIcon.flower,
    (y) => [_nthSunday(y, 2, 2)],
    (_, h) => tr.calMothersDayNo(h),
  ),
  _Day(
    {Country.dk, Country.fi},
    DayIcon.flower,
    (y) => [_nthSunday(y, 5, 2)],
    (_, h) => tr.calMothersDayDkFi(h),
  ),
  // Fars dag: andra söndagen i november (Danmark: grundlovsdag ovan).
  _Day(
    {Country.se, Country.no, Country.fi},
    DayIcon.tie,
    (y) => [_nthSunday(y, 11, 2)],
    (_, h) => tr.calFathersDay(h),
  ),
  // Alla helgons dag: lördagen 31 oktober–6 november; i Norge och Danmark
  // första söndagen i november.
  _Day(
    {Country.se, Country.fi},
    DayIcon.candle,
    (y) => [_weekdayFrom(DateTime(y, 10, 31), DateTime.saturday)],
    (_, h) => tr.calAllSaints(h),
  ),
  _Day(
    {Country.no, Country.dk},
    DayIcon.candle,
    (y) => [_nthSunday(y, 11, 1)],
    (_, h) => tr.calAllSaintsNoDk(h),
  ),
  // Temadagar.
  _Day(
    _all,
    DayIcon.heart,
    (y) => [DateTime(y, 2, 14)],
    (_, _) => tr.calValentine,
    theme: true,
    general: _christian,
  ),
  _Day(
    {Country.se, Country.no},
    DayIcon.waffle,
    (y) => [DateTime(y, 3, 25)],
    (_, h) => tr.calWaffle(h),
    theme: true,
  ),
  _Day(
    {Country.se, Country.fi},
    DayIcon.bun,
    (y) => [DateTime(y, 10, 4)],
    (_, h) => tr.calCinnamonBun(h),
    theme: true,
  ),
];

/// Ställs klockan om inatt där platsen ligger? 1 (sommartid), −1 (vintertid)
/// eller 0. Med platsens tidszon (PlaceTime) var som helst i världen: dygnet
/// från kl. 12 idag till kl. 12 imorgon är en timme kortare eller längre.
/// Utan zon (gammal cache, testerna) EU:s regel: natten mot sista söndagen
/// i mars och oktober.
int clockChangeTonight(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  if (PlaceTime.zoneName == null) {
    if (today == _plus(_lastSunday(now.year, 3), -1)) return 1;
    if (today == _plus(_lastSunday(now.year, 10), -1)) return -1;
    return 0;
  }
  final noon = PlaceTime.instant(DateTime(now.year, now.month, now.day, 12));
  final next = PlaceTime.instant(
    DateTime(now.year, now.month, now.day + 1, 12),
  );
  final minutes = next.difference(noon).inMinutes - 24 * 60;
  return minutes < 0
      ? 1
      : minutes > 0
      ? -1
      : 0;
}

/// Ortodoxa påskdagen (den julianska påskregeln, Meeus), som gregorianskt
/// datum: 13 dagar senare 1900–2099.
DateTime orthodoxEaster(int year) {
  final a = year % 4, b = year % 7, c = year % 19;
  final d = (19 * c + 15) % 30;
  final e = (2 * a + 4 * b - d + 34) % 7;
  final month = (d + e + 114) ~/ 31;
  final day = (d + e + 114) % 31 + 1;
  return _plus(DateTime(year, month, day), 13);
}

/// Dagens högtider och temadagar i [countries] (landet där man är och de
/// ikryssade), viktigast först; tom en vanlig dag. [home] är landet där man
/// är: dess dagar får texten utan land och dess bild. [general]: landet där
/// man är är inget av de fyra (jul, påsk och nyår, se GeneralCalendar).
/// [themes]: även temadagarna. Sist sommar- eller vintertid, var man än är.
List<(DayIcon, String)> calendarDays(
  DateTime now,
  Set<Country> countries, {
  Country? home,
  GeneralCalendar? general,
  bool themes = true,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final out = <(DayIcon, String)>[];
  for (final day in _days) {
    if (day.theme && !themes) continue;
    final shown = day.countries.intersection(countries);
    final elsewhere = general != null && day.general.contains(general);
    if (shown.isEmpty && !elsewhere) continue;
    final dates = day.dates(now.year);
    final i = dates.indexOf(today);
    if (i < 0) continue;
    // Dagarna utanför Norden har samma text överallt.
    final here = elsewhere || (home != null && day.countries.contains(home));
    final country = home != null && day.countries.contains(home)
        ? home
        : Country.values.where(shown.contains).firstOrNull;
    out.add((
      day.iconFor[country] ?? day.icon,
      day.text(i, here ? 'yes' : 'no'),
    ));
  }
  switch (clockChangeTonight(now)) {
    case 1:
      out.add((DayIcon.clock, tr.calSummerTime));
    case -1:
      out.add((DayIcon.clock, tr.calWinterTime));
  }
  return out;
}
