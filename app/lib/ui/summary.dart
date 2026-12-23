import 'dart:math';

import '../data/app_settings.dart';
import '../data/blend.dart';
import '../data/calendar.dart' show firstAdvent;
import '../data/cozy_streaks.dart';
import '../data/language.dart';
import '../data/nowcast.dart';
import 'look.dart';

/// En eller två meningar på vardagligt språk om de närmaste timmarna:
/// först vad som händer, sedan ett tips när det finns något att säga.
///
/// Med [radar] bestämmer regnradarn så långt den ser (ungefär två timmar,
/// den är säkrare än modellerna så nära), modellerna därefter; så motsäger
/// meningen aldrig regnradarns ruta.
///
/// [personal]: favoritvädrets rad (favourites.dart), som går före tipset.
/// Den får första meningen och svarar med raden, eller null.
String summary(
  List<Hour> hours,
  DateTime now, {
  Nowcast? radar,
  bool Function(DateTime)? isNight,
  String? Function(String first)? personal,
}) {
  final night = isNight ?? (t) => t.hour >= 18 || t.hour < 5;
  final start = DateTime(now.year, now.month, now.day, now.hour);
  final next = hours.where((h) => !h.time.isBefore(start)).take(24).toList();
  if (next.isEmpty) return '';
  bool wet(Hour h) => h.precipitation >= rainHour && h.rainChance >= likelyRain;
  final snowy = next.where(wet).any((h) => h.snowShare >= 0.7);
  final kind = snowy ? 'snow' : 'rain';

  // På dagen (före 15) när regnet inte kommer förrän på kvällen eller
  // natten: hela dagen är torr, inte bara "de närmaste timmarna" (kl. 8
  // med regn kl. 5 nästa morgon, 2026-11-10).
  bool dryDay(DateTime firstWet) =>
      now.hour < 15 &&
      !night(now) &&
      (firstWet.day != now.day || firstWet.hour >= 18);

  final steps = radar == null || !radar.coverage
      ? const <(DateTime, double)>[]
      : radar.from(now);
  final String first;
  if (steps.length >= 6) {
    first = _withRadar(radar!, steps, next, now, wet, night, dryDay);
  } else if (wet(next.first)) {
    final dry = next.indexWhere((h) => !wet(h));
    first = dry < 0
        ? tr.sumRestOfDay(kind)
        : tr.sumNowUntil(kind, _when(next[dry].time, now));
  } else {
    final i = next.indexWhere(wet);
    if (i >= 0) {
      final (total, unsure) = _spell(next, i, wet);
      final when = _when(next[i].time, now);
      first = dryDay(next[i].time)
          ? (unsure ? tr.sumDryDayMaybe : tr.sumDryDayThen)(kind, when)
          : unsure
          ? tr.sumMaybe(kind, when)
          : total >= 1
          ? tr.sumComesAmount(kind, when, total.round())
          : tr.sumComes(kind, when);
    } else {
      first = _dry(next, now, night);
    }
  }

  final own = personal?.call(first);
  if (own != null) return '$first $own';

  // Tipset räknar med samma timmar som timraden: radarns (utanför Norden
  // kvartsprognosens) regn där den når, modellernas efter. Annars kunde det
  // stå "Grått men torrt. Paraplyet är en bra följeslagare idag." när bara
  // modellerna hade duggregn de närmaste timmarna (München 2026-11-30).
  final tip = _tip(radar == null ? next : radar.over(next, now), now, wet);
  // Säger tipset bara samma sak igen (regnet ikväll, när första meningen
  // redan sagt det) hoppar vi över det.
  return tip == null || saysAgain(first, tip) ? first : '$first $tip';
}

/// Sant om [later] nämner samma väder (regn, snö) vid samma tid (ikväll,
/// inatt …) som [earlier], alltså bara upprepar den. "Resten av dygnet"
/// räknas som alla tider. Orden kommer från språket (repeatWeather,
/// repeatTimes, repeatAllDay, repeatPause i lib/l10n): grupper skilda med
/// ";", alternativ i samma grupp med "|" (engelskans "evening|tonight").
bool saysAgain(String earlier, String later) {
  List<List<String>> groups(String spec) => [
    for (final g in spec.split(';')) g.split('|'),
  ];
  final weatherWords = groups(tr.repeatWeather);
  final timeWords = groups(tr.repeatTimes);
  // "… uppehåll ikväll runt kl. 20" säger när det slutar, inte att det
  // regnar ikväll: den delen räknas inte.
  final pause = RegExp('(${tr.repeatPause})[^,.]*');
  String said(String s) => s.toLowerCase().replaceAll(pause, '');
  Set<int> found(String s, List<List<String>> groups) => {
    for (final (i, g) in groups.indexed)
      if (g.any(s.contains)) i,
  };
  Set<int> when(String s) => s.contains(tr.repeatAllDay)
      ? {for (var i = 0; i < timeWords.length; i++) i}
      : found(s, timeWords);

  final (a, b) = (said(earlier), said(later));
  return found(
        a,
        weatherWords,
      ).intersection(found(b, weatherWords)).isNotEmpty &&
      when(a).intersection(when(b)).isNotEmpty;
}

/// Uppehåll: hur himlen ser ut de närmaste sex timmarna. På dagen bara
/// timmarna före mörkret (minst tre), så att en klar kväll inte gör en
/// mulen eftermiddag solig.
String _dry(List<Hour> next, DateTime now, bool Function(DateTime) night) {
  final dark = night(now);
  var hs = next.take(6).toList();
  if (!dark) {
    final light = hs.takeWhile((h) => !night(h.time)).toList();
    hs = light.length >= 3 ? light : hs.take(3).toList();
  }
  double mean(Iterable<Hour> xs) =>
      xs.map((h) => h.cloud).reduce((a, b) => a + b) / xs.length;

  // Himlen slår om: säg båda, annars stod det "Torrt och stjärnklart."
  // under "Mulet" när det klarnade först om två timmar (2026-11-26 20:50).
  // Omslaget ska hålla i sig (minst två timmar kvar i fönstret).
  final nowCover = Look.coverFor(hs.first.cloud);
  final grey = nowCover == Cover.mostly || nowCover == Cover.overcast;
  if (grey || nowCover == Cover.clear) {
    for (var i = 1; i <= hs.length - 2; i++) {
      final tail = mean(hs.skip(i));
      final turned = grey
          ? hs[i].cloud < 25 && tail < 25
          : hs[i].cloud >= 65 && tail >= 65;
      if (!turned) continue;
      final when = _when(hs[i].time, now);
      return grey
          ? tr.sumDryClearing(night(hs[i].time) ? 'night' : 'day', when)
          : tr.sumDryClouding(dark ? 'night' : 'day', when);
    }
  }

  final cloud = mean(hs);
  return switch (Look.coverFor(cloud)) {
    Cover.clear => dark ? tr.sumDryStarry : tr.sumDrySunny,
    Cover.partly => tr.sumDryPartly,
    _ => tr.sumDryGrey,
  };
}

/// Regnet som börjar timmen [i] (högst en torr timme emellan): hur mycket,
/// och om det är osäkert, alltså under 1 mm och ingen timme med minst 40 %
/// risk. Då "lite regn kan komma", inte "regnet kommer" (20 % risk för
/// 0,1 mm, Eskilstuna 2026-12-23).
(double, bool) _spell(List<Hour> hs, int i, bool Function(Hour) wet) {
  var total = 0.0, chance = 0.0;
  for (var j = i, gap = 0; j < hs.length && gap <= 1; j++) {
    if (wet(hs[j])) {
      total += hs[j].precipitation;
      chance = max(chance, hs[j].rainChance);
      gap = 0;
    } else {
      gap++;
    }
  }
  return (total, total < 1 && chance < 0.4);
}

/// Första meningen när regnradarn täcker platsen: radarn för de närmaste
/// [steps] (5-min steg), modellernas timmar efter dem.
String _withRadar(
  Nowcast radar,
  List<(DateTime, double)> steps,
  List<Hour> next,
  DateTime now,
  bool Function(Hour) wet,
  bool Function(DateTime) night,
  bool Function(DateTime) dryDay,
) {
  final kind = radar.kind == Precip.snow ? 'snow' : 'rain';
  final radarEnd = steps.last.$1.add(const Duration(minutes: 5));
  final later = next.where((h) => !h.time.isBefore(radarEnd)).toList();
  final laterWet = later.indexWhere(wet);
  final unsure = laterWet >= 0 && _spell(later, laterWet, wet).$2;
  final more = laterWet < 0
      ? ''
      : ' ${(unsure ? tr.sumMoreMaybe : tr.sumMore)(kind, _when(later[laterWet].time, now))}';
  final event = rainEvent(steps);

  if (event == null) {
    // Stationen mätte nederbörd senaste timmen fast radarn är torr (lätt
    // snö syns dåligt): inte "torrt" (2026-11-18).
    // Stationens väderkod säger att det faller något nu (2026-11-25).
    if (laterWet < 0) {
      if (radar.fallingNear) return tr.sumFallingNear(radar.kind.name);
      return radar.wetBefore ? tr.sumJustWet(kind) : _dry(next, now, night);
    }
    final at = later[laterWet].time;
    return (dryDay(at)
        ? (unsure ? tr.sumDryDayMaybe : tr.sumDryDayThen)
        : (unsure ? tr.sumDryMaybe : tr.sumDryThen))(kind, _when(at, now));
  }
  final (start, end) = event;
  // Kommer det mer på radarn efter uppehållet säger den när, inte
  // modellerna: "… uppehåll strax." fast snön kom tillbaka efter en
  // halvtimme (Eskilstuna 2026-12-12).
  String after(int end) {
    final again = steps.indexed
        .skip(end)
        .where((s) => s.$2.$2 >= nowcastRain)
        .firstOrNull;
    return again == null
        ? more
        : ' ${tr.sumMore(kind, _radarWhen(again.$2.$1, now))}';
  }

  if (start > 0) {
    final at = _radarWhen(steps[start].$1, now);
    return '${tr.sumComes(kind, at)}${end == null ? '' : after(end)}';
  }
  if (end != null) {
    return '${tr.sumNowUntil(kind, _radarWhen(steps[end].$1, now))}'
        '${after(end)}';
  }
  // Regnar hela radarns fönster: modellerna säger när det slutar.
  final dry = later.indexWhere((h) => !wet(h));
  if (later.isEmpty || dry == 0) return tr.sumNowHours(kind);
  return dry < 0
      ? tr.sumRestOfDay(kind)
      : tr.sumNowUntil(kind, _when(later[dry].time, now));
}

/// Radarns tider: "strax", "om ca 25 min", "runt kl. 15:20".
String _radarWhen(DateTime t, DateTime now) {
  final m = t.difference(now).inMinutes;
  if (m <= 5) return tr.radarSoon;
  if (m < 60) return tr.radarInMinutes((m / 5).round() * 5);
  return tr.radarAt(hhmm(t));
}

/// Regnkvällens tips, ett per dag (samma hela dagen, nästa dag ett annat).
/// Första meningen har redan sagt att det regnar ikväll, så tipsen handlar
/// om kvällen, inte om regnet (se [saysAgain]).
List<String> get cozyEvenings => [
  tr.tipCozy1,
  tr.tipCozy2,
  tr.tipCozy3,
  tr.tipCozy4,
  tr.tipCozy5,
];

/// Bara april–september, när trädgården växer.
String get gardenEvening => tr.tipGardenEvening;

/// Kallt (minst 5 minus på dagen), ett per dag; [tomorrow]: morgondagen.
List<String> coldDays(bool tomorrow) => [
  tr.tipCold1(_day(tomorrow)),
  tr.tipCold2(_day(tomorrow)),
];

/// Snö på dagen (minst 1° kallt), ett per dag. Halsduken bara när snön
/// är säker i flera timmar ([sure]); utan "på gång" när det redan snöar
/// ([now]).
List<String> snowDays({required bool sure, bool now = false}) => now
    ? [
        tr.tipMittensNow1,
        tr.tipMittensNow2,
        if (sure) tr.tipMittensNow3,
        tr.tipMittensNow4,
      ]
    : [tr.tipMittens, tr.tipMittens2, if (sure) tr.tipMittens3, tr.tipMittens4];

/// Snökvällens tips, ett per dag som regnkvällens (inte om snön själv).
List<String> get snowEvenings => [
  tr.tipSnowEvening1,
  tr.tipSnowEvening2,
  tr.tipSnowEvening3,
  tr.tipSnowEvening4,
  tr.tipSnowEvening5,
];

/// Riktigt varmt (minst 25° på dagen), ett per dag.
List<String> hotDays(bool tomorrow) => [
  tr.tipHot1(_day(tomorrow)),
  tr.tipHot2(_day(tomorrow)),
];

/// De korta formerna, dagarna efter den första i följd. Visas bara när
/// första meningen inte redan sagt det ([saysAgain]).
List<String> get rainAgain => [tr.tipRainAgain1, tr.tipRainAgain2];
List<String> get snowAgain => [tr.tipSnowAgain1, tr.tipSnowAgain2];
List<String> coldAgain(bool tomorrow) => [
  tr.tipColdAgain1(_day(tomorrow)),
  tr.tipColdAgain2(_day(tomorrow)),
];
List<String> hotAgain(bool tomorrow) => [
  tr.tipHotAgain1(_day(tomorrow)),
  tr.tipHotAgain2(_day(tomorrow)),
];
List<String> sunnyAgain(bool tomorrow) => [
  tr.tipSunnyAgain1(_day(tomorrow)),
  tr.tipSunnyAgain2(_day(tomorrow)),
];

/// Bara från första advent till nyår.
String get adventEvening => tr.tipAdventEvening;

/// Värdet för texternas "day"-val: idag eller imorgon.
String _day(bool tomorrow) => tomorrow ? 'tomorrow' : 'today';

String _cozyEvening(DateTime now) => _ofTheDay(now, [
  ...cozyEvenings,
  if (now.month >= 4 && now.month <= 9) gardenEvening,
]);

String _snowEvening(DateTime now) => _ofTheDay(now, [
  ...snowEvenings,
  if (!DateTime(now.year, now.month, now.day).isBefore(firstAdvent(now.year)))
    adventEvening,
]);

/// En av [texts] per dag: samma hela dagen, nästa dag nästa.
String _ofTheDay(DateTime now, List<String> texts) {
  final day = DateTime.utc(now.year, now.month, now.day);
  final n = day.difference(DateTime.utc(2026)).inDays;
  return texts[n % texts.length];
}

String? _tip(List<Hour> next, DateTime now, bool Function(Hour) wet) {
  final rainy = next.where(wet).toList();
  // Kvällen (från 19) de närmaste tolv timmarna, inte imorgon kväll.
  bool tonight(Hour h) =>
      h.time.hour >= 19 && h.time.difference(now).inHours < 12;
  // Snö som ikonerna räknar den (minst 70 % snö), oavsett temperatur: då
  // passar inte paraplyet, inte heller blötsnö kring noll (2026-11-20).
  // Snöblandat faller vidare till regnets tips.
  final snowy = rainy.where((h) => h.snowShare >= 0.7).toList();
  final rain = rainy.where((h) => h.snowShare < 0.7).toList();
  // Riktig snö till snökvällen, inte slask: minst 1° kallt, två timmar.
  final snow = snowy.where((h) => h.temperature <= -1);
  // Mycket snö, runt en decimeter eller mer, och kallt nog att inte bli
  // slask: kängorna, före allt annat om snön (användarens önskan
  // 2026-12-12). 8 mm smält vatten blir ungefär 8–12 cm i -2 till -5.
  final snowWater = snowy.fold(0.0, (sum, h) => sum + h.precipitation);
  if (snowWater >= 8 && snowy.every((h) => h.temperature <= -2)) {
    return tr.tipBoots;
  }
  // Långa tipset första dagen, sedan oftast ett kort (CozyStreaks).
  if (snow.where(tonight).length >= 2) {
    return CozyStreaks.fresh(Cozy.snowEvening, now)
        ? _snowEvening(now)
        : _ofTheDay(now, snowAgain);
  }
  // Vantar när det snöar minst två timmar, eller när snön är det enda som
  // faller (även en enda timme: paraplyet passar inte då). Mössan i
  // stället när snön är mild (över -1°). Snö blandat med regn faller
  // vidare till paraplyet.
  if (snowy.length >= 2 || (rainy.isNotEmpty && rain.isEmpty)) {
    // Snöar det redan (timmen som pågår) är snön inte "på gång"
    // (Eskilstuna 2026-12-12: "Det snöar nu … Snö på gång, plocka fram
    // vantarna.").
    final snowingNow = snowy.isNotEmpty && snowy.first.time == next.first.time;
    if (snow.isEmpty) return snowingNow ? tr.tipBeanieNow : tr.tipBeanie;
    // Halsduk och vantar bara när snön är säker och håller på i flera
    // timmar (användarens önskan 2026-12-12).
    final sure = snow.where((h) => h.rainChance >= 0.7).length >= 3;
    return _ofTheDay(now, snowDays(sure: sure, now: snowingNow));
  }
  // Kallt, minst 5 minus, under dagens ljusa timmar (från 17 morgondagens).
  final tomorrowDay = now.hour >= 17;
  final day = DateTime(now.year, now.month, now.day + (tomorrowDay ? 1 : 0));
  final daytime = next.where(
    (h) =>
        h.time.year == day.year &&
        h.time.month == day.month &&
        h.time.day == day.day &&
        h.time.hour >= 7 &&
        h.time.hour < 20,
  );
  if (daytime.any((h) => h.temperature <= -5)) {
    return _ofTheDay(
      now,
      CozyStreaks.fresh(Cozy.cold, now)
          ? coldDays(tomorrowDay)
          : coldAgain(tomorrowDay),
    );
  }
  // Värmen under samma ljusa timmar: från 30° en varning (varje dag, kort
  // dagarna efter), från 25° ett sommartips längre ner.
  final hottest = daytime.isEmpty
      ? null
      : daytime.map((h) => h.temperature).reduce(max);
  if (hottest != null && hottest >= 29.5) {
    return CozyStreaks.fresh(Cozy.heat, now)
        ? tr.tipHeat(_day(tomorrowDay), hottest.round())
        : tr.tipHeatAgain(_day(tomorrowDay), hottest.round());
  }
  final coldest = next
      .take(18)
      .map((h) => h.temperature)
      .reduce((a, b) => a < b ? a : b);
  if (coldest <= 0 && next.first.temperature > 0) {
    // Efter midnatt är "imorgon bitti" redan idag.
    return now.hour < 6 ? tr.tipFrostMorning : tr.tipFrostTonight;
  }
  final gusts = next.map((h) => h.gusts).reduce((a, b) => a > b ? a : b);
  if (gusts >= 14) {
    // Natten (00–05, "inatt" i _when): de flesta sover. Blåser det också
    // när folk är vakna gäller tipset de timmarna (och deras byar), annars
    // "om du är ute då" (en blåsig natt kl. 3, 2026-11-22).
    bool asleep(Hour h) => h.time.hour < 6;
    final awake = next.indexWhere((h) => h.gusts >= 14 && !asleep(h));
    final first = next.indexWhere((h) => h.gusts >= 14);
    // När: byarna räknas för hela dygnet, så "nu" bara om det blåser nu.
    final windy = first <= 1 || awake < 0 ? first : awake;
    final night = windy > 1 && asleep(next[windy]);
    final top = windy == awake
        ? next
              .where((h) => !asleep(h))
              .map((h) => h.gusts)
              .reduce((a, b) => a > b ? a : b)
        : gusts;
    final when = windy <= 1 ? tr.whenNow : _when(next[windy].time, now);
    final up = '${windValue(top)} $windUnitLabel';
    if (!CozyStreaks.fresh(Cozy.wind, now)) return tr.tipWindyAgain(up);
    return night ? tr.tipWindyNight(when, up) : tr.tipWindy(when, up);
  }
  // Paraplyet och regnkvällen bara för regn, inte för enstaka snötimmar.
  // Paraplyet när regnet är troligt och märks, samma gräns som notisen
  // Dagens väder (DailyNotice.kt wet): 0,1 mm med 20–30 % risk kl. 14–16
  // räckte förut till "Lägg fram paraplyet" (Eskilstuna 2026-12-23).
  final umbrella = rain
      .where(
        (h) =>
            h.precipitation >= 0.2 && h.rainChance >= 0.4 ||
            h.precipitation >= 0.5,
      )
      .toList();
  final daytimeRain = umbrella
      .where((h) => h.time.hour >= 8 && h.time.hour < 19)
      .toList();
  // Paraplyet till imorgon först från kl. 17, som en påminnelse innan man
  // lägger sig: på morgonen var det för tidigt (2026-11-10).
  final evening = now.hour >= 17;
  if (daytimeRain.isNotEmpty) {
    if (daytimeRain.first.time.day == now.day) return tr.tipUmbrellaToday;
    if (evening) return tr.tipUmbrellaTomorrow;
  }
  // Regn bara på kvällen, natten eller tidigt: tipset efter när det faller.
  // Kvällen (från 19) räknas bara de närmaste tolv timmarna (inte imorgon
  // kväll), och bara när det regnar minst två timmar: en skur räcker inte.
  if (rain.where(tonight).length >= 2) {
    return CozyStreaks.fresh(Cozy.rainEvening, now)
        ? _cozyEvening(now)
        : _ofTheDay(now, rainAgain);
  }
  final morning = umbrella.where((h) => h.time.hour >= 6 && h.time.hour < 8);
  if (morning.isNotEmpty) {
    if (morning.first.time.day == now.day) return tr.tipUmbrellaMorning;
    if (evening) return tr.tipUmbrellaTomorrowMorning;
  }
  // "Det mesta" bara när det stämmer: inte när lika mycket faller på dagen
  // (eller ikväll). Till kl. 8, som paraplyets morgon.
  double water(Iterable<Hour> hs) =>
      hs.fold(0.0, (sum, h) => sum + h.precipitation);
  if (rainy.any((h) => h.time.hour < 6) &&
      water(rainy.where((h) => h.time.hour < 8)) > 0.6 * water(rainy)) {
    return tr.tipWhileYouSleep;
  }
  if (hottest != null && hottest >= 24.5) {
    return _ofTheDay(
      now,
      CozyStreaks.fresh(Cozy.hot, now)
          ? hotDays(tomorrowDay)
          : hotAgain(tomorrowDay),
    );
  }
  final daylight = next
      .where((h) => h.time.hour >= 9 && h.time.hour < 18)
      .toList();
  final sunny = daylight.isNotEmpty && daylight.every((h) => h.cloud < 40);
  final warmest = next
      .map((h) => h.temperature)
      .reduce((a, b) => a > b ? a : b);
  // Från 17 är det mest morgondagens ljusa timmar som räknas.
  final tomorrow = now.hour >= 17;
  if (sunny && warmest >= 18) {
    if (!CozyStreaks.fresh(Cozy.sunny, now)) {
      return _ofTheDay(now, sunnyAgain(tomorrow));
    }
    return tr.tipLovely(_day(tomorrow));
  }
  if (sunny) return tr.tipFreshAir(_day(tomorrow));
  return null;
}

/// "i eftermiddag runt kl. 14", "runt midnatt", "inatt runt kl. 3",
/// "imorgon förmiddag …".
String _when(DateTime t, DateTime now) {
  if (t.difference(now).inMinutes < 75) return tr.whenSoon;
  final days = DateTime(
    t.year,
    t.month,
    t.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  final h = t.hour;
  // "kl. 0" ser konstigt ut.
  if (h == 0 && days <= 1) return tr.whenMidnight;
  if (h < 6 && days <= 1) return tr.whenNight(clockHour(h));
  // Kl. 6–8 "imorgon bitti": "imorgon förmiddag runt kl. 6" lät konstigt.
  final part = h < 9
      ? 'early'
      : h < 12
      ? 'morning'
      : h < 18
      ? 'afternoon'
      : 'evening';
  if (days == 0) return tr.whenToday(part, clockHour(h));
  if (days == 1) return tr.whenTomorrow(part, clockHour(h));
  return tr.whenInDays(days);
}
