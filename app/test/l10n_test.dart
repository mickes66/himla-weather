import 'dart:convert';
import 'dart:io';
import 'dart:math' show max;
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/language.dart';

/// Språkens spärrar (TODO.md, Språk):
/// - färdiga språk har alla texter, i Dart och i Android;
/// - antalet hårdkodade texter i koden får inte öka. Det ska bara gå neråt
///   när texterna flyttas in i lib/l10n/app_sv.arb (Dart) eller
///   res/values/strings.xml (Kotlin); sänk då siffran nedan.
const hardcodedDart = 14;
const hardcodedKotlin = 5;

Map<String, dynamic> arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> keys(Map<String, dynamic> m) => {
  for (final k in m.keys)
    if (!k.startsWith('@')) k,
};

Set<String> androidKeys(String dir) => {
  for (final m in RegExp(r'<string name="(\w+)"').allMatches(
    File('android/app/src/main/res/$dir/strings.xml').readAsStringSync(),
  ))
    m.group(1)!,
};

/// Rader med en sträng som ser ut som text för användaren: svenska bokstäver
/// eller minst två ord. Kommentarer och loggrader räknas inte.
Map<String, int> hardcoded(String dir, String ext, String quote) {
  final text = RegExp(
    '$quote[^$quote\\n]*([åäöÅÄÖ]|[A-Za-z]{2,} [a-z]{2,})[^$quote\\n]*$quote',
  );
  final counts = <String, int>{};
  for (final f in Directory(dir).listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith(ext)) continue;
    if (f.path.contains('/l10n/')) continue;
    // Väderkontrollen finns bara i utvecklarens eget bygge (OBS_CHECK), på
    // svenska.
    if (f.path.endsWith('/obs_sheet.dart') || f.path.endsWith('/ObsCheck.kt')) {
      continue;
    }
    var n = 0;
    // Öppna parenteser i ett loggande anrop som fortsätter på nästa rad.
    var inLog = 0;
    int depth(String s) => '('.allMatches(s).length - ')'.allMatches(s).length;
    for (final line in f.readAsLinesSync()) {
      final t = line.trimLeft();
      if (inLog > 0) {
        inLog += depth(t);
        continue;
      }
      if (t.startsWith('//') || t.startsWith('*') || t.startsWith('/*')) {
        continue;
      }
      if (t.startsWith('import ') || t.startsWith('part ')) continue;
      // Loggen (regnloggen på telefonen) läses bara av oss, även raderna
      // där anropet fortsätter.
      if (RegExp(r'\blog\(').hasMatch(t)) {
        inLog = max(0, depth(t));
        continue;
      }
      // En kommentar efter koden ("// under "Tyst på natten"") är inte text.
      final code = line.replaceFirst(RegExp(r'\s//\s.*'), '');
      if (text.hasMatch(code)) n++;
    }
    if (n > 0) counts[f.path] = n;
  }
  return counts;
}

void ratchet(String what, Map<String, int> counts, int baseline) {
  final total = counts.values.fold(0, (a, b) => a + b);
  final top = (counts.entries.toList()..sort((a, b) => b.value - a.value))
      .take(8)
      .map((e) => '  ${e.value} ${e.key}')
      .join('\n');
  expect(
    total,
    baseline,
    reason: total > baseline
        ? 'Ny hårdkodad text i $what ($total, var $baseline). Lägg texten '
              'i översättningsfilen i stället.\n$top'
        : 'Färre hårdkodade texter i $what: sänk siffran i l10n_test.dart '
              'till $total.\n$top',
  );
}

void main() {
  final template = keys(arb('sv'));

  test('alla språk har en fil, färdiga språk alla texter', () {
    for (final lang in Language.all) {
      final m = arb(lang);
      expect(m['@@locale'], lang);
      // Inga texter som mallen inte har.
      expect(keys(m).difference(template), isEmpty, reason: lang);
    }
    for (final lang in Language.ready) {
      expect(
        template.difference(keys(arb(lang))),
        isEmpty,
        reason: '$lang är färdigt men saknar texter',
      );
    }
  });

  // Androids resurser: values/ är reservspråket (Language.fallback),
  // övriga språk i values-<språk>/.
  String dirOf(String lang) =>
      lang == Language.fallback ? 'values' : 'values-$lang';

  test('appens namn: samma i appen och under ikonen', () {
    String? androidName(String dir) =>
        RegExp(r'<string name="app_name">([^<]+)<')
            .firstMatch(
              File('android/app/src/main/res/$dir/strings.xml')
                  .readAsStringSync(),
            )
            ?.group(1);
    expect(androidName('values'), arb(Language.fallback)['appName']);
    for (final lang in Language.all.where((l) => l != Language.fallback)) {
      final name = androidName(dirOf(lang));
      if (Language.ready.contains(lang)) {
        // Färdigt språk: ikonen heter som appen (Himla Weather …).
        expect(name, arb(lang)['appName'], reason: lang);
      } else {
        // Inte färdigt: ikonen heter som den svenska appen tills vidare.
        expect(name, isNull, reason: '$lang är inte färdigt');
      }
      expect(arb(lang)['appName'], startsWith('Himla '), reason: lang);
    }
  });

  test('Android: färdiga språk har alla texter', () {
    final all = androidKeys('values')..remove('app_name');
    for (final lang in Language.all.where((l) => l != Language.fallback)) {
      final missing = all.difference(androidKeys(dirOf(lang)));
      if (Language.ready.contains(lang)) {
        expect(missing, isEmpty, reason: '$lang är färdigt men saknar texter');
      }
    }
  });

  test('språket löses upp till ett färdigt', () {
    expect(Language.resolve(null, const Locale('sv')), 'sv');
    expect(Language.resolve(null, const Locale('en')), 'en');
    expect(Language.resolve(null, const Locale('de')), 'en');
    expect(Language.resolve('xx', const Locale('sv')), 'sv');
    expect(Language.resolve('en', const Locale('sv')), 'en');
    // Norska (alla varianter) och danska: eget språk när det är färdigt,
    // annars svenska; finska engelska.
    expect(
      Language.resolve(null, const Locale('nn')),
      Language.ready.contains('nb') ? 'nb' : 'sv',
    );
    expect(
      Language.resolve(null, const Locale('da')),
      Language.ready.contains('da') ? 'da' : 'sv',
    );
    expect(
      Language.resolve(null, const Locale('fi')),
      Language.ready.contains('fi') ? 'fi' : 'en',
    );
    expect(
      Language.resolve(null, const Locale('es')),
      Language.ready.contains('es') ? 'es' : 'en',
    );
  });

  test('texterna följer språket', () {
    Language.use('sv');
    expect(tr.menuSettings, 'Inställningar');
    expect(Language.current, 'sv');
  });

  test('inga nya hårdkodade texter (Dart)', () {
    ratchet('Dart', hardcoded('lib', '.dart', "'"), hardcodedDart);
  });

  test('inga nya hårdkodade texter (Kotlin)', () {
    ratchet(
      'Kotlin',
      hardcoded('android/app/src/main/kotlin', '.kt', '"'),
      hardcodedKotlin,
    );
  });

  // Regnets meningar finns två gånger: appens ruta (lib/l10n, nc*) och
  // notisen (Androids strings.xml, nc_*). De ska säga exakt samma sak.
  test('regnet och varningarna: samma i appen och i notisen', () {
    const mark = '◊';
    String norm(String s) =>
        s.replaceAll(RegExp(r'%\d\$[sd]'), mark).replaceAll('777', mark);
    Map<String, String> android(String dir) => {
      for (final m
          in RegExp(
            r'<string name="(\w+)">(.*?)</string>',
            dotAll: true,
          ).allMatches(
            File('android/app/src/main/res/$dir/strings.xml')
                .readAsStringSync(),
          ))
        m.group(1)!: m.group(2)!.replaceAll(r"\'", "'"),
    };
    final pairs = <String, String Function()>{
      'nc_light_rain': () => tr.ncLightRain,
      'nc_rain': () => tr.ncRain,
      'nc_heavy_rain': () => tr.ncHeavyRain,
      'nc_light_sleet': () => tr.ncLightSleet,
      'nc_sleet': () => tr.ncSleet,
      'nc_light_snow': () => tr.ncLightSnow,
      'nc_snow': () => tr.ncSnow,
      'nc_heavy_snow': () => tr.ncHeavySnow,
      'nc_now_lasting': () => tr.ncNowLasting(mark),
      for (final k in ['rain', 'sleet', 'snow']) ...{
        'nc_stops_soon_$k': () => tr.ncStopsSoon(k),
        'nc_shower_$k': () => tr.ncShower(k, mark, 777),
      },
      'nc_now_stops': () => tr.ncNowStops(mark, mark),
      'nc_lasting': () => tr.ncLasting(mark, mark),
      'nc_lasts': () => tr.ncLasts(mark, mark, 777),
      'nc_lasts_until': () => tr.ncLastsUntil(mark, mark, mark),
      'nc_soon': () => tr.ncSoon,
      'nc_in_minutes': () => tr.ncInMinutes(777),
      'nc_around': () => tr.ncAround(mark),
      // Varningens tid (warningTime / WarningCheck.timeText) och timmen.
      'warn_until_further': () => tr.warnUntilFurther,
      'warn_now_until': () => tr.warnNowUntil(mark),
      'warn_from': () => tr.warnFrom(mark),
      'warn_day_time': () => tr.warnDayTime(mark, mark),
      'warn_range_same_day': () => tr.warnRangeSameDay(mark, mark),
      'warn_range': () => tr.warnRange(mark, mark),
      'day_today': () => tr.dayToday,
      'day_tomorrow': () => tr.dayTomorrow,
      'weekday_in': () => tr.weekdayInSentence(mark),
      'clock_hour': () => tr.clockHour(777),
    };
    addTearDown(() => Language.force('sv'));
    for (final lang in Language.ready) {
      Language.force(lang);
      final texts = {
        ...android('values'),
        if (lang != Language.fallback) ...android(dirOf(lang)),
      };
      for (final MapEntry(key: name, value: dart) in pairs.entries) {
        expect(norm(texts[name]!), norm(dart()), reason: '$lang $name');
      }
    }
  });
}
