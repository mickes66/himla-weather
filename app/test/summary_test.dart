import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/app_settings.dart';
import 'package:vader/data/blend.dart';
import 'package:vader/data/cozy_streaks.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/nowcast.dart';
import 'package:vader/ui/summary.dart';

final now = DateTime(2026, 10, 25, 16, 3);

/// Timmar från 16 med regn (mm) per timme; resten torrt och mulet, milt.
List<Hour> hours(
  List<double> rain, {
  List<double> gusts = const [],
  double snow = 0,
  double temperature = 9,
  DateTime? from,
}) => [
  for (var i = 0; i < 24; i++)
    Hour(
      time: (from ?? DateTime(2026, 10, 25, 16)).add(Duration(hours: i)),
      models: 13,
      temperature: temperature,
      tempLow: temperature - 1,
      tempHigh: temperature + 1,
      precipitation: i < rain.length ? rain[i] : 0,
      rainChance: i < rain.length && rain[i] > 0 ? 0.9 : 0,
      wind: 4,
      gusts: i < gusts.length ? gusts[i] : 8,
      windFrom: 200,
      cloud: 95,
      snowShare: snow,
    ),
];

/// Radarn från 16:05, 24 steg à 5 min, med takterna [rates] (mm/h).
Nowcast radar(List<double> rates) => Nowcast(now, [
  for (var i = 0; i < 24; i++)
    (
      DateTime(2026, 10, 25, 16, 5).add(Duration(minutes: 5 * i)),
      i < rates.length ? rates[i] : 0.0,
    ),
], temperature: 9);

void main() {
  // Varje test börjar som om vädret just slagit om (första dagen).
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CozyStreaks.reset();
  });

  test('mysiga tips: alltid första dagen, sedan ibland', () {
    final start = DateTime(2026, 11, 2, 12);
    final shown = [
      for (var d = 0; d < 30; d++)
        CozyStreaks.fresh(Cozy.rainEvening, start.add(Duration(days: d))),
    ];
    expect(shown.first, isTrue);
    // Ungefär var tredje dag efter den första, inte alla och inte ingen.
    final later = shown.skip(1).where((s) => s).length;
    expect(later, inInclusiveRange(4, 16));
    // Samma svar flera gånger samma dag.
    final day = start.add(const Duration(days: 5));
    expect(
      CozyStreaks.fresh(Cozy.rainEvening, day.add(const Duration(hours: 3))),
      shown[5],
    );
    // Ett uppehåll på en dag: nästa gång är första dagen igen.
    expect(
      CozyStreaks.fresh(Cozy.rainEvening, start.add(const Duration(days: 31))),
      isTrue,
    );
  });

  test('utan radar: modellerna som förut', () {
    expect(
      summary(hours([1, 1, 1, 1]), now),
      startsWith('Det regnar nu, men det blir uppehåll ikväll runt kl. 20.'),
    );
  });

  test('radarn ser uppehåll om en halvtimme, modellerna regn till 20', () {
    final s = summary(
      hours([1, 1, 1, 1]),
      now,
      radar: radar([2, 2, 2, 2, 2, 2]),
    );
    expect(s, startsWith('Det regnar nu, men det blir uppehåll om ca 30 min.'));
    // Radarn ser till 18:05; modellernas första timme efter det är 19.
    expect(s, contains('Mer regn ikväll runt kl. 19.'));
  });

  test('radarn: regnet kommer, modellerna torra', () {
    expect(
      summary(hours([]), now, radar: radar([0, 0, 0, 0, 1, 1, 1])),
      startsWith('Regnet kommer om ca 20 min.'),
    );
  });

  test('radarn torr fast modellerna säger regn nu', () {
    expect(
      summary(hours([1, 1, 0, 0, 0, 1]), now, radar: radar([])),
      startsWith(
        'Uppehåll de närmaste timmarna, men regnet kommer ikväll runt kl. 21.',
      ),
    );
    expect(
      summary(hours([1]), now, radar: radar([])),
      startsWith('Grått men torrt.'),
    );
  });

  test('radarn torr men stationen mätte nederbörd nyss: inte "torrt"', () {
    expect(
      summary(hours([1]), now, radar: radar([]).withWetBefore(true)),
      startsWith('Uppehåll efter regnet, några droppar kan komma.'),
    );
    final snow = Nowcast(
      now,
      radar([]).steps,
      temperature: -1.4,
      wetBefore: true,
    );
    expect(
      summary(hours([0.3], snow: 1, temperature: -1), now, radar: snow),
      startsWith('Uppehåll efter snön, några flingor kan dröja sig kvar.'),
    );
    // Kommer det mer senare säger meningen det, som förut.
    expect(
      summary(
        hours([1, 1, 0, 0, 0, 1]),
        now,
        radar: radar([]).withWetBefore(true),
      ),
      startsWith('Uppehåll de närmaste timmarna, men regnet kommer'),
    );
  });

  test('radarn torr men stationens väderkod säger nederbörd nu', () {
    expect(
      summary(hours([0]), now, radar: radar([]).withFallingNear(true)),
      startsWith('Lätt regn i närheten, några droppar kan komma hit också.'),
    );
    final snow = Nowcast(
      now,
      radar([]).steps,
      temperature: 0.4,
      fallingNear: true,
      wetBefore: true,
    );
    expect(
      summary(hours([0], snow: 1, temperature: 0), now, radar: snow),
      startsWith('Lätt snöfall i närheten, några flingor kan komma hit också.'),
    );
    // +0,6° (2026-11-25): snöblandat, inte "regn".
    final sleet = Nowcast(
      now,
      radar([]).steps,
      temperature: 0.6,
      fallingNear: true,
    );
    expect(
      summary(hours([0], temperature: 0.6), now, radar: sleet),
      startsWith('Lätt snöblandat regn i närheten, lite kan komma hit också.'),
    );
    // Kommer det mer senare säger meningen det, som förut.
    expect(
      summary(
        hours([1, 1, 0, 0, 0, 1]),
        now,
        radar: radar([]).withFallingNear(true),
      ),
      startsWith('Uppehåll de närmaste timmarna, men regnet kommer'),
    );
  });

  test('regnar hela radarns fönster: modellerna säger när det slutar', () {
    expect(
      summary(hours([1, 1, 1, 1, 1]), now, radar: radar(List.filled(24, 2.0))),
      startsWith('Det regnar nu, men det blir uppehåll ikväll runt kl. 21.'),
    );
  });

  test('blåsten: nu eller när', () {
    expect(
      summary(hours([], gusts: [16, 15]), now),
      endsWith('Blåsigt nu med byar upp till 16 m/s, håll i mössan.'),
    );
    expect(
      summary(hours([], gusts: [8, 8, 8, 8, 8, 15]), now),
      endsWith(
        'Blåsigt ikväll runt kl. 21 med byar upp till 15 m/s, håll i mössan.',
      ),
    );
  });

  test('blåsten bara på natten: om du är ute då', () {
    // 16:00 + 11 h = kl. 3.
    final night = [for (var i = 0; i < 11; i++) 8.0, 15.0];
    expect(
      summary(hours([], gusts: night), now),
      endsWith(
        'Blåsigt inatt runt kl. 3 med byar upp till 15 m/s, '
        'håll i mössan om du är ute då.',
      ),
    );
    // Blåser det också på dagen gäller tipset dagen, med dagens byar.
    final both = [...night, 8.0, 8.0, 8.0, 8.0, 14.0];
    final text = summary(hours([], gusts: both), now);
    expect(
      text,
      contains(
        'imorgon bitti runt kl. 8 med byar upp till 14 m/s, håll i mössan.',
      ),
    );
    expect(text, isNot(contains('om du är ute då')));
  });

  test('snö: kvällen eller vantarna', () {
    bool evening(String s) => [...snowEvenings, adventEvening].any(s.endsWith);
    // Kl. 19 och 20: två timmar snö på kvällen.
    expect(
      evening(summary(hours([0, 0, 0, 1, 1], snow: 1, temperature: -3), now)),
      isTrue,
    );
    // Snöblandat runt noll är slask: ingen snökväll.
    expect(
      evening(summary(hours([0, 0, 0, 1, 1], snow: 1, temperature: 1), now)),
      isFalse,
    );
    // Snö på dagen imorgon: vantarna.
    expect(
      summary(
        hours(
          [for (var i = 0; i < 19; i++) i >= 17 ? 1 : 0],
          snow: 1,
          temperature: -3,
        ),
        now,
      ),
      endsWith('Vantväder på gång.'),
    );
    // En enda timme snö på dagen, inget annat: vantarna, inte paraplyet.
    List<Hour> mixed(List<double> snowy) => [
      for (final (i, h) in hours([
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        1,
        1,
      ]).indexed)
        Hour(
          time: h.time,
          models: 13,
          temperature: -3,
          tempLow: -4,
          tempHigh: -2,
          precipitation: h.precipitation,
          rainChance: h.rainChance,
          wind: 4,
          gusts: 8,
          windFrom: 200,
          cloud: 95,
          snowShare: i < snowy.length ? snowy[i] : 0,
        ),
    ];
    CozyStreaks.reset();
    // Kl. 10 imorgon (i = 18): en timme snö, enda nederbörden.
    expect(
      summary(
        hours(
          [for (var i = 0; i < 19; i++) i == 18 ? 1 : 0],
          snow: 1,
          temperature: -3,
        ),
        now,
      ),
      endsWith('Vantväder på gång.'),
    );
    // En timme snö och en timme regn (kallt men inte snö): paraplyet.
    CozyStreaks.reset();
    expect(
      // Kl. 17: paraplyet till imorgon visas först på kvällen.
      summary(
        mixed([for (var i = 0; i < 20; i++) i == 18 ? 1.0 : 0.0]),
        DateTime(2026, 10, 25, 17, 3),
      ),
      endsWith('Lägg fram paraplyet till imorgon.'),
    );
    // Blötsnö kring noll (ikonerna visar snö): mössan, inte paraplyet.
    CozyStreaks.reset();
    expect(
      summary(
        hours(
          [for (var i = 0; i < 22; i++) i >= 18 ? 1 : 0],
          snow: 1,
          temperature: 0.5,
        ),
        DateTime(2026, 10, 25, 17, 3),
      ),
      allOf(
        endsWith('Snö på gång, mössan är bra att ha.'),
        isNot(contains('paraply')),
      ),
    );
    // Glöggen bara från första advent (2026: 29 november). Varje dag som
    // en första snökväll.
    String snowAt(DateTime day) {
      CozyStreaks.reset();
      return summary(
        hours(
          [0, 0, 0, 1, 1],
          snow: 1,
          temperature: -3,
          from: DateTime(day.year, day.month, day.day, 16),
        ),
        DateTime(day.year, day.month, day.day, 16, 3),
      );
    }

    final texts = {
      for (var d = 0; d < 12; d++) snowAt(DateTime(2026, 12, 1 + d)),
    };
    expect(texts.any((s) => s.endsWith(adventEvening)), isTrue);
    final november = {
      for (var d = 0; d < 12; d++) snowAt(DateTime(2026, 11, 10 + d)),
    };
    expect(november.any((s) => s.endsWith(adventEvening)), isFalse);
  });

  test('dagarna efter: oftast den korta formen', () {
    final texts = [
      for (var d = 0; d < 10; d++)
        summary(
          hours([0, 0, 0, 1, 1], from: DateTime(2026, 10, 25 + d, 16)),
          DateTime(2026, 10, 25 + d, 16, 3),
        ),
    ];
    bool cozy(String s) => [...cozyEvenings, gardenEvening].any(s.endsWith);
    expect(cozy(texts.first), isTrue);
    // Första meningen säger redan "Regnet kommer ikväll": den korta formen
    // ("Regn ikväll igen.") vore bara en upprepning, så då inget tips alls.
    expect(texts.where((s) => rainAgain.any(s.endsWith)), isEmpty);
    expect(texts.skip(1).where((s) => s.endsWith('runt 2 mm.')), isNotEmpty);
    // Blåsten: lång första dagen, sedan "Blåsigt igen" ibland.
    CozyStreaks.reset();
    final windy = [
      for (var d = 0; d < 10; d++)
        summary(
          hours([], gusts: [16], from: DateTime(2026, 10, 25 + d, 16)),
          DateTime(2026, 10, 25 + d, 16, 3),
        ),
    ];
    expect(windy.first, endsWith('håll i mössan.'));
    expect(
      windy
          .skip(1)
          .where((s) => s.endsWith('Blåsigt igen, byar upp till 16 m/s.')),
      isNotEmpty,
    );
  });

  test('värmen: sommartips från 25°, varning från 30°', () {
    final morning = DateTime(2026, 7, 10, 10, 3);
    List<Hour> warm(double t) =>
        hours([], temperature: t, from: DateTime(2026, 7, 10, 10));
    expect(hotDays(false).any(summary(warm(26), morning).endsWith), isTrue);
    CozyStreaks.reset();
    expect(
      summary(warm(31), morning),
      endsWith(
        'Mycket varmt idag, upp till 31°. Drick ordentligt och sök skugga '
        'när solen är som starkast.',
      ),
    );
    // 22° är bara vanligt fint.
    CozyStreaks.reset();
    expect(hotDays(false).any(summary(warm(22), morning).endsWith), isFalse);
  });

  test('kallt: mössan eller halsduken', () {
    bool cold(String s, String when) =>
        coldDays(when == 'imorgon').any(s.endsWith);
    // Kl. 10: -6 på förmiddagen, idag.
    final morning = DateTime(2026, 1, 15, 10, 3);
    expect(
      cold(
        summary(
          hours([], temperature: -6, from: DateTime(2026, 1, 15, 10)),
          morning,
        ),
        'idag',
      ),
      isTrue,
    );
    // Kl. 18: morgondagen.
    final evening = DateTime(2026, 1, 15, 18, 3);
    expect(
      cold(
        summary(
          hours([], temperature: -6, from: DateTime(2026, 1, 15, 18)),
          evening,
        ),
        'imorgon',
      ),
      isTrue,
    );
    // -3 räcker inte.
    expect(
      cold(
        summary(
          hours([], temperature: -3, from: DateTime(2026, 1, 15, 10)),
          morning,
        ),
        'idag',
      ),
      isFalse,
    );
  });

  test('paraplyet bara när timraden också har regn (München 2026-11-30)', () {
    final at = DateTime(2026, 11, 30, 14, 33);
    // Modellerna: duggregn 14–16, sedan torrt.
    final drizzle = hours([0.3, 0.3, 0.3], from: DateTime(2026, 11, 30, 14));
    Nowcast ahead(double rate) => Nowcast(
      at,
      [
        for (var i = 0; i < 30; i++)
          (DateTime(2026, 11, 30, 14, 30).add(Duration(minutes: 5 * i)), rate),
      ],
      radar: false,
      temperature: 2,
    );
    // Kvartsprognosen (eller radarn) torr hela fönstret: inget paraply.
    expect(summary(drizzle, at, radar: ahead(0)), 'Grått men torrt.');
    // Regnar det där: paraplyet som förut.
    expect(summary(drizzle, at, radar: ahead(0.5)), contains('Paraplyet'));
    // Utan radar: modellerna, som förut.
    expect(summary(drizzle, at), contains('Paraplyet'));
  });

  test('paraplyet bara när regnet är troligt (Eskilstuna 2026-12-23)', () {
    final at = DateTime(2026, 12, 23, 17, 36);
    // Timmarna från 17: regn kl. 1–3 inatt och kl. 14–16 imorgon.
    String text(
      double mm,
      double chance, {
      bool night = true,
      Nowcast? radar,
    }) => summary(
      [
        for (final h in hours(
          [
            for (var i = 0; i < 24; i++)
              (night && i >= 8 && i <= 10) || (i >= 21 && i <= 23) ? mm : 0,
          ],
          temperature: 2,
          from: DateTime(2026, 12, 23, 17),
        ))
          h.precipitation > 0 ? h.withRain(mm, chance) : h,
      ],
      at,
      radar: radar,
    );
    const umbrella = 'Lägg fram paraplyet till imorgon.';
    // Knappt duggregn med 20 % risk: varken paraplyet eller "det mesta
    // faller medan du sover" (lika mycket på dagen).
    expect(text(0.1, 0.23), 'Lite regn kan komma inatt runt kl. 1.');
    // Som på skärmbilden, med torr radar.
    final dry = Nowcast(at, [
      for (var i = 0; i < 24; i++)
        (DateTime(2026, 12, 23, 17, 40).add(Duration(minutes: 5 * i)), 0.0),
    ], temperature: 2);
    expect(
      text(0.1, 0.23, radar: dry),
      'Uppehåll de närmaste timmarna, men lite regn kan komma inatt runt kl. 1.',
    );
    // Troligt, eller minst 1 mm: regnet kommer.
    expect(text(0.1, 0.4), startsWith('Regnet kommer inatt runt kl. 1.'));
    expect(text(0.4, 0.23), startsWith('Regnet kommer inatt runt kl. 1, runt'));
    expect(text(0.1, 0.23, night: false), isNot(contains('paraplyet')));
    // Mycket osäkert men mer, eller svagt men troligt: paraplyet.
    expect(text(0.2, 0.4), endsWith(umbrella));
    expect(text(0.5, 0.25), endsWith(umbrella));
    expect(text(0.2, 0.3), isNot(contains('paraplyet')));
  });

  test('snö på radarn när modellerna var torra (Eskilstuna 2026-12-12)', () {
    final at = DateTime(2026, 12, 12, 12, 51);
    // Modellerna: torrt och -3 hela dagen, så ingen snöandel alls.
    final dry = hours([], temperature: -3, from: DateTime(2026, 12, 12, 12));
    // Radarn: snö nu, uppehåll en halvtimme, sedan snö resten av fönstret.
    final radar = Nowcast(at, [
      for (var i = 0; i < 24; i++)
        (
          DateTime(2026, 12, 12, 12, 50).add(Duration(minutes: 5 * i)),
          i == 0 || i >= 7 ? 0.3 : 0.0,
        ),
    ], temperature: -3);
    final text = summary(dry, at, radar: radar);
    // Snö, inte regn: vantarna, inte paraplyet.
    expect(text, isNot(contains('Paraplyet')));
    // Det snöar redan: inte "på gång" (2026-12-12 13:56).
    expect(snowDays(sure: false, now: true).any(text.endsWith), isTrue);
    expect(text, isNot(contains('på gång')));
    // Uppehållet är kort: radarn säger när snön kommer tillbaka.
    expect(
      text,
      startsWith(
        '${tr.sumNowUntil('snow', tr.radarSoon)} '
        '${tr.sumMore('snow', tr.radarInMinutes(35))}',
      ),
    );
    // Radarns timmar får snön, också i timraden.
    expect(radar.over(dry, at).first.snowShare, 1);
    // Varmt: fortfarande regn.
    final mild = hours([], temperature: 6, from: DateTime(2026, 12, 12, 12));
    expect(radar.over(mild, at).first.snowShare, 0);
  });

  test(
    'snötipsen: vantar, halsduk bara vid säker snö, kängor vid mycket snö',
    () {
      final at = DateTime(2026, 12, 12, 9);
      final from = DateTime(2026, 12, 12, 9);
      String tip(List<double> mm, {double temperature = -3, double? chance}) {
        final h = hours(mm, temperature: temperature, snow: 1, from: from);
        final hs = [
          for (final x in h)
            chance == null || x.precipitation == 0
                ? x
                : x.withRain(x.precipitation, chance),
        ];
        return summary(hs, at);
      }

      // Ett par timmar lätt snö, osäker: vantarna, inte halsduken.
      final light = tip([0, 0, 0.3, 0.3], chance: 0.5);
      expect(snowDays(sure: false).any(light.endsWith), isTrue);
      // Halsduken finns bara i listan när snön är säker i flera timmar.
      expect(snowDays(sure: false), isNot(contains(tr.tipMittens3)));
      expect(snowDays(sure: true), contains(tr.tipMittens3));
      // Säker snö fyra timmar: någon av de fyra.
      final sure = tip([0, 0, 0.5, 0.5, 0.5, 0.5], chance: 0.9);
      expect(snowDays(sure: true).any(sure.endsWith), isTrue);
      // En decimeter (12 mm smält) i -4: kängorna.
      expect(
        tip([0, 2, 2, 2, 2, 2, 2], temperature: -4),
        endsWith(tr.tipBoots),
      );
      // Lika mycket men runt noll (slask): inte kängorna.
      expect(
        tip([0, 2, 2, 2, 2, 2, 2], temperature: -1),
        isNot(endsWith(tr.tipBoots)),
      );
      // Lite snö i -4: inte kängorna.
      expect(tip([0, 1, 1], temperature: -4), isNot(endsWith(tr.tipBoots)));
      // Snöar det redan blir det utan "på gång", också för mössan.
      final falling = tip([0.4, 0.4, 0.4], chance: 0.9);
      expect(snowDays(sure: true, now: true).any(falling.endsWith), isTrue);
      expect(falling, isNot(contains('på gång')));
      expect(tip([0.4, 0.4], temperature: 0), endsWith(tr.tipBeanieNow));
      // Snön kommer först senare: "på gång" som förut.
      expect(tip([0, 0, 0.4], temperature: 0), endsWith(tr.tipBeanie));
    },
  );

  test('regntipset efter när det regnar', () {
    List<double> at(int i) => [for (var j = 0; j <= i; j++) j == i ? 1 : 0];
    // Kl. 19 och 20: två blöta timmar på kvällen.
    bool cozy(String s) => [...cozyEvenings, gardenEvening].any(s.endsWith);
    expect(cozy(summary(hours([0, 0, 0, 1, 1]), now)), isTrue);
    // Bara en blöt timme (kl. 21): ingen regnkväll.
    expect(cozy(summary(hours(at(5)), now)), isFalse);
    // Kl. 3: natten, ingen filt och te.
    expect(
      summary(hours(at(11)), now),
      'Regnet kommer inatt runt kl. 3, runt 1 mm. '
      'Det mesta faller medan du sover.',
    );
    // Kl. 0: midnatt, inte "kl. 0".
    expect(
      summary(hours(at(8)), now),
      startsWith('Regnet kommer runt midnatt'),
    );
    // Kl. 7 imorgon: morgonen, men paraplyet först från kl. 17.
    expect(summary(hours(at(15)), now), isNot(contains('paraplyet')));
    expect(
      summary(hours(at(15)), DateTime(2026, 10, 25, 17, 3)),
      endsWith('Lägg fram paraplyet till imorgon bitti.'),
    );
  });

  test(
    'på morgonen med regn först inatt: uppehåll hela dagen (2026-11-10)',
    () {
      final morning = DateTime(2026, 10, 25, 8, 3);
      final from = DateTime(2026, 10, 25, 8);
      // Regn kl. 5–7 nästa morgon.
      final night = hours([
        for (var i = 0; i < 24; i++) i >= 21 ? 1 : 0,
      ], from: from);
      expect(
        summary(night, morning),
        'Uppehåll hela dagen, men regnet kommer inatt runt kl. 5. '
        'Det mesta faller medan du sover.',
      );
      // Med radarn (torr) samma mening.
      final dryRadar = Nowcast(morning, [
        for (var i = 0; i < 24; i++)
          (DateTime(2026, 10, 25, 8, 5).add(Duration(minutes: 5 * i)), 0.0),
      ], temperature: 9);
      expect(
        summary(night, morning, radar: dryRadar),
        startsWith('Uppehåll hela dagen, men regnet kommer inatt runt kl. 5.'),
      );
      // Regn i eftermiddag: inte hela dagen torr.
      expect(
        summary(
          hours([for (var i = 0; i < 24; i++) i == 6 ? 1 : 0], from: from),
          morning,
        ),
        startsWith('Regnet kommer i eftermiddag runt kl. 14'),
      );
      // Kl. 16: de närmaste timmarna som förut.
      expect(
        summary(hours([for (var i = 0; i < 24; i++) i == 13 ? 1 : 0]), now),
        startsWith('Regnet kommer inatt runt kl. 5'),
      );
    },
  );

  test('upprepar sig aldrig: tipset säger inte samma sak igen', () {
    // Skärmdumpen 2026-11-01: "… regnet kommer ikväll runt kl. 21. Ikväll
    // regnar det. Soffan …".
    expect(
      saysAgain(
        'Uppehåll de närmaste timmarna, men regnet kommer ikväll runt kl. 21.',
        'Ikväll regnar det.',
      ),
      isTrue,
    );
    expect(saysAgain('Regnigt resten av dygnet.', 'Regn ikväll igen.'), isTrue);
    // Uppehållet ikväll är inte regn ikväll.
    expect(
      saysAgain(
        'Det regnar nu, men det blir uppehåll ikväll runt kl. 20.',
        'Regn ikväll igen.',
      ),
      isFalse,
    );
    expect(
      saysAgain('Regnet kommer ikväll runt kl. 21.', 'Blåsigt ikväll.'),
      isFalse,
    );
    // Alla mysiga kvällstips håller sig ifrån det första meningen sagt.
    for (final t in [...cozyEvenings, gardenEvening]) {
      expect(
        saysAgain('Regnet kommer ikväll runt kl. 21.', t),
        isFalse,
        reason: t,
      );
    }
    for (final t in [...snowEvenings, adventEvening]) {
      expect(
        saysAgain('Snön kommer ikväll runt kl. 21.', t),
        isFalse,
        reason: t,
      );
    }
  });

  // Spärren ska också slå till: samma väder vid samma tid är en upprepning,
  // på varje språk (orden från repeat* i lib/l10n). Byggt av texterna, så
  // att det gäller alla färdiga språk utan att skriva meningarna för hand.
  for (final lang in Language.ready) {
    test('upprepningsspärren fångar samma väder ikväll ($lang)', () {
      Language.force(lang);
      addTearDown(() => Language.force('sv'));
      final evening = tr.whenToday('evening', clockHour(21));
      expect(
        saysAgain(tr.sumDryThen('rain', evening), tr.tipRainAgain1),
        isTrue,
      );
      expect(saysAgain(tr.sumComes('rain', evening), tr.tipRainAgain2), isTrue);
      expect(saysAgain(tr.sumMaybe('rain', evening), tr.tipRainAgain2), isTrue);
      expect(
        saysAgain(tr.sumDryMaybe('snow', evening), tr.tipSnowAgain1),
        isTrue,
      );
      expect(saysAgain(tr.sumRestOfDay('rain'), tr.tipRainAgain1), isTrue);
      expect(saysAgain(tr.sumComes('snow', evening), tr.tipSnowAgain1), isTrue);
      // Uppehållet ikväll är inte regn ikväll.
      expect(
        saysAgain(
          tr.sumNowUntil('rain', tr.whenToday('evening', clockHour(20))),
          tr.tipRainAgain1,
        ),
        isFalse,
      );
      for (final t in [...cozyEvenings, gardenEvening]) {
        expect(saysAgain(tr.sumComes('rain', evening), t), isFalse, reason: t);
      }
      for (final t in [...snowEvenings, adventEvening]) {
        expect(saysAgain(tr.sumComes('snow', evening), t), isFalse, reason: t);
      }
    });
  }

  for (final lang in Language.ready) {
    test(
      'svep ($lang): ingen mening upprepar en tidigare, i tusentals lägen',
      () {
        Language.force(lang);
        addTearDown(() => Language.force('sv'));
        List<String> sentences(String s) => s
            .split(RegExp(r'(?<=[.?!])\s+'))
            .where((x) => x.isNotEmpty)
            .toList();
        var checked = 0;
        for (final hour in [0, 3, 6, 8, 12, 15, 17, 18, 19, 21, 23]) {
          for (final snow in [false, true]) {
            for (var start = 0; start < 24; start += 2) {
              for (final len in [1, 2, 3, 5, 24]) {
                for (final withRadar in [false, true]) {
                  for (var day = 0; day < 3; day++) {
                    CozyStreaks.reset();
                    // Några dagar i följd så att de korta formerna kommer med.
                    for (var d = 0; d <= day; d++) {
                      final from = DateTime(2026, 11, 2 + d, hour);
                      final at = from.add(const Duration(minutes: 3));
                      final rain = [
                        for (var i = 0; i < 24; i++)
                          i >= start && i < start + len ? 1.5 : 0.0,
                      ];
                      var h = hours(
                        rain,
                        snow: snow ? 1 : 0,
                        temperature: snow ? -3 : 6,
                        from: from,
                      );
                      // Varannan start osäkert och lite ("kan komma").
                      if (start % 4 == 2) {
                        h = [
                          for (final x in h)
                            x.precipitation > 0 ? x.withRain(0.15, 0.25) : x,
                        ];
                      }
                      final r = withRadar
                          ? Nowcast(at, [
                              for (var i = 0; i < 24; i++)
                                (
                                  at.add(Duration(minutes: 2 + 5 * i)),
                                  start == 0 && i < 12 ? 2.0 : 0.0,
                                ),
                            ], temperature: snow ? -3 : 6)
                          : null;
                      final s = sentences(summary(h, at, radar: r));
                      for (var i = 0; i < s.length; i++) {
                        for (var j = i + 1; j < s.length; j++) {
                          expect(
                            saysAgain(s[i], s[j]),
                            isFalse,
                            reason: s.join(' '),
                          );
                        }
                      }
                      checked++;
                    }
                  }
                }
              }
            }
          }
        }
        expect(checked, greaterThan(5000));
      },
    );
  }

  group('engelska', () {
    setUp(() => Language.force('en'));
    tearDown(() => Language.force('sv'));

    test('första meningen', () {
      expect(
        summary(hours([1, 1, 1, 1]), now),
        startsWith("It's raining now, but it stops this evening around 20:00."),
      );
      final s = summary(
        hours([1, 1, 1, 1]),
        now,
        radar: radar([2, 2, 2, 2, 2, 2]),
      );
      expect(s, startsWith("It's raining now, but it stops in about 30 min."));
      expect(s, contains('More rain this evening around 19:00.'));
      expect(
        summary(hours([]), now, radar: radar([0, 0, 0, 0, 1, 1, 1])),
        startsWith('Rain arrives in about 20 min.'),
      );
      expect(
        summary(hours([1, 1, 0, 0, 0, 1]), now, radar: radar([])),
        startsWith(
          'Dry for the next few hours, but rain arrives this evening around 21:00.',
        ),
      );
      expect(
        summary(hours([1]), now, radar: radar([])),
        startsWith('Grey but dry.'),
      );
      List<double> at(int i) => [for (var j = 0; j <= i; j++) j == i ? 1 : 0];
      expect(
        summary(hours(at(11)), now),
        'Rain arrives overnight around 03:00, about 1 mm. '
        'Most of it falls while you sleep.',
      );
      expect(
        summary(hours(at(8)), now),
        startsWith('Rain arrives around midnight'),
      );
      expect(
        summary(hours(at(15)), DateTime(2026, 10, 25, 17, 3)),
        endsWith('Put the umbrella out for tomorrow morning.'),
      );
    });

    test('tipsen', () {
      expect(
        summary(hours([], gusts: [16, 15]), now),
        endsWith('Windy now with gusts up to 16 m/s, hold on to your hat.'),
      );
      final morning = DateTime(2026, 7, 10, 10, 3);
      expect(
        summary(
          hours([], temperature: 31, from: DateTime(2026, 7, 10, 10)),
          morning,
        ),
        endsWith(
          'Very hot today, up to 31°. Drink plenty and find shade when the '
          'sun is at its strongest.',
        ),
      );
      expect(coldDays(true).first, "Cold tomorrow, don't forget your hat!");
      bool cozy(String s) => [...cozyEvenings, gardenEvening].any(s.endsWith);
      expect(cozy(summary(hours([0, 0, 0, 1, 1]), now)), isTrue);
    });

    test('upprepar sig aldrig', () {
      expect(
        saysAgain(
          'Dry for the next few hours, but rain arrives this evening around 21:00.',
          'Rain again tonight.',
        ),
        isTrue,
      );
      expect(
        saysAgain('Rainy for the rest of the day.', 'Rain again tonight.'),
        isTrue,
      );
      // Uppehållet ikväll är inte regn ikväll.
      expect(
        saysAgain(
          "It's raining now, but it stops this evening around 20:00.",
          'Rain again tonight.',
        ),
        isFalse,
      );
      for (final t in [...cozyEvenings, gardenEvening]) {
        expect(
          saysAgain('Rain arrives this evening around 21:00.', t),
          isFalse,
          reason: t,
        );
      }
      for (final t in [...snowEvenings, adventEvening]) {
        expect(
          saysAgain('Snow arrives this evening around 21:00.', t),
          isFalse,
          reason: t,
        );
      }
    });
  });

  test('engelska med 12-timmarsklocka', () {
    Language.force('en', clock: ClockFormat.h12);
    addTearDown(() => Language.force('sv'));
    expect(
      summary(hours([1, 1, 1, 1]), now),
      startsWith(
        "It's raining now, but it stops this evening around 8\u00A0PM.",
      ),
    );
    // Svenskan har alltid 24 h, vad som än är valt.
    Language.force('sv', clock: ClockFormat.h12);
    expect(
      summary(hours([1, 1, 1, 1]), now),
      startsWith('Det regnar nu, men det blir uppehåll ikväll runt kl. 20.'),
    );
  });

  test('byarna i vald enhet, också mph', () {
    addTearDown(() => AppSettings.notifier.value = const AppSettings());
    AppSettings.notifier.value = const AppSettings(wind: WindUnit.mph);
    Language.force('en');
    addTearDown(() => Language.force('sv'));
    expect(
      summary(hours([], gusts: [16, 15]), now),
      endsWith('Windy now with gusts up to 36 mph, hold on to your hat.'),
    );
    AppSettings.notifier.value = const AppSettings(wind: WindUnit.kmh);
    expect(windValue(10), '36');
    expect(windUnitLabel, 'km/h');
  });
  group('timraden följer radarn', () {
    test('radarn torr: timmarna den ser blir 0 %, senare orörda', () {
      final h = radar([]).over(hours([1, 1, 1, 1, 0, 1]), now);
      expect([for (final x in h.take(2)) x.rainChance], [0, 0]);
      expect([for (final x in h.take(2)) x.precipitation], [0, 0]);
      expect(h[2].rainChance, 0); // 18: radarns sista steg är 18:00
      expect(h[3].precipitation, 1); // 19: modellerna
      expect(h[5].rainChance, 0.9);
    });

    test('radarn ser regn: timmen blir blöt fast modellerna är torra', () {
      final h = radar([0, 0, 0.6, 0.6]).over(hours([]), now);
      expect(h[0].rainChance, 0.9);
      expect(h[0].precipitation, closeTo(1.2 / 11, 1e-9)); // 16:05–16:55
      expect(h[1].rainChance, 0);
    });

    test('utan täckning eller för få steg: modellernas timmar', () {
      final hs = hours([1, 1]);
      final none = Nowcast(now, radar([]).steps, coverage: false);
      expect(none.over(hs, now)[0].rainChance, 0.9);
      expect(
        Nowcast(
          now,
          radar([]).steps.take(3).toList(),
        ).over(hs, now)[0].precipitation,
        1,
      );
    });
  });
  test('mulen eftermiddag, klar kväll: inte "Sol" (2026-11-02 12:41)', () {
    final clouds = <double>[95, 80, 80, 60, 0, 0, 0, 0, 0, 0, 0, 0];
    final hs = [
      for (final (i, h) in hours([], from: DateTime(2026, 11, 2, 12)).indexed)
        Hour(
          time: h.time,
          models: 13,
          temperature: 6,
          tempLow: 5,
          tempHigh: 7,
          precipitation: 0,
          rainChance: 0,
          wind: 3,
          gusts: 6,
          windFrom: 0,
          cloud: i < clouds.length ? clouds[i] : 0.0,
          snowShare: 0,
        ),
    ];
    bool night(DateTime t) => t.hour < 7 || t.hour >= 16;
    final at = DateTime(2026, 11, 2, 12, 41);
    expect(summary(hs, at, isNight: night), startsWith(tr.sumDryGrey));
    // Efter mörkret räknas kvällen: klart.
    expect(
      summary(hs, DateTime(2026, 11, 2, 17, 10), isNight: night),
      startsWith(tr.sumDryStarry),
    );
  });

  List<Hour> clouds(List<double> cs, DateTime from) => [
    for (final (i, h) in hours([], from: from).indexed)
      Hour(
        time: h.time,
        models: 13,
        temperature: -3,
        tempLow: -4,
        tempHigh: -2,
        precipitation: 0,
        rainChance: 0,
        wind: 2,
        gusts: 4,
        windFrom: 0,
        cloud: i < cs.length ? cs[i] : 0.0,
        snowShare: 0,
      ),
  ];

  test('mulet nu, klart senare ikväll: säg båda (2026-11-26 20:50)', () {
    // Nu-timmen 100 % (stationen), 21 halvklart, sedan klart: snittet blev
    // "klart" och det stod "Torrt och stjärnklart." under "Mulet".
    final hs = clouds([100, 40, 5, 5, 5, 5], DateTime(2026, 11, 26, 20));
    bool night(DateTime t) => t.hour >= 16 || t.hour < 8;
    expect(
      summary(hs, DateTime(2026, 11, 26, 20, 50), isNight: night),
      startsWith('Mulet nu, men torrt och stjärnklart inom kort.'),
    );
    expect(
      summary(hs, DateTime(2026, 11, 26, 20, 10), isNight: night),
      startsWith('Mulet nu, men torrt och stjärnklart ikväll runt kl. 22.'),
    );
  });

  test('sol nu, mulnar på i eftermiddag', () {
    final hs = clouds([5, 10, 80, 95, 95, 95], DateTime(2026, 11, 26, 10));
    expect(
      summary(hs, DateTime(2026, 11, 26, 10, 5), isNight: (t) => t.hour >= 16),
      startsWith('Sol nu, men det mulnar på i eftermiddag runt kl. 12.'),
    );
  });

  test('kort glimt av klart räknas inte som omslag', () {
    final hs = clouds([
      100,
      100,
      100,
      100,
      10,
      100,
    ], DateTime(2026, 11, 26, 20));
    expect(
      summary(
        hs,
        DateTime(2026, 11, 26, 20, 50),
        isNight: (t) => t.hour >= 16 || t.hour < 8,
      ),
      startsWith(tr.sumDryGrey),
    );
  });
}
