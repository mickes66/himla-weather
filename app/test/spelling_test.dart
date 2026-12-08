// Stavningskontroll av översättningarna med Hunspell (TODO.md, Språk):
// alla texter i lib/l10n/app_<språk>.arb och res/values-<språk>/strings.xml.
// Fångar slarvfel, inte grammatik. Ord som ordlistan inte känner (namn,
// förkortningar) står i test/stavning/<språk>.txt, ett per rad.
//
// Ordlistorna kommer från LibreOffice (github.com/LibreOffice/dictionaries:
// no/nb_NO, da_DK, es/es_ES) och läggs i ~/.local/share/hunspell/ eller
// /usr/share/hunspell/. Saknas hunspell eller ordlistan hoppas testet över.
//
// Finskan kontrolleras med Voikko (Archs libvoikko, via Python), som
// klarar finskans böjningar och sammansättningar. Ordlistan (dict.zip från
// voikko.puimula.org, katalogen 5/mor-standard/) läggs i
// ~/.local/share/voikko/ eller /usr/share/voikko/; saknas något hoppas
// testet över.
//
// Den norska ordlistan saknar många sammansättningar och genitiv-s
// ("farevarsel", "telefonens"): ett ord godkänns också om det utan s, eller
// delat i två kända ord (med eller utan fog-s/-e), är känt. Spanskan bygger
// inte ord så, där räknas bara hela ord.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Språk och Hunspells namn på ordlistan.
const _dictionaries = {'nb': 'nb_NO', 'da': 'da_DK', 'es': 'es_ES'};

/// Språk där ett okänt ord får läsas som sammansättning (_readings).
const _compounds = {'nb', 'da'};

/// Texter som inte visas (upprepningsspärrens ordstammar) och källistan
/// (bara namn och licenser).
const _skip = {
  'repeatWeather',
  'repeatTimes',
  'repeatAllDay',
  'repeatPause',
  'aboutSources',
};

/// Katalogen med Voikkos finska ordlista, eller null.
String? _voikko() {
  final home = Platform.environment['HOME'];
  for (final dir in [
    if (home != null) '$home/.local/share/voikko',
    '/usr/share/voikko',
    '/usr/lib/voikko',
  ]) {
    if (Directory('$dir/5/mor-standard').existsSync()) return dir;
  }
  return null;
}

/// Orden Voikko inte känner igen. Via Voikkos Python-bindning (följer med
/// libvoikko): voikkospell klistrar ibland ihop två ord vid gränsen för sin
/// läsbuffert ("ooli"), bindningen kollar ett ord i taget.
Future<Set<String>> _unknownFinnish(String dir, Iterable<String> words) async {
  const script = """
import sys, libvoikko
v = libvoikko.Voikko('fi', path=sys.argv[1])
for w in sys.stdin.read().split('\\n'):
    if w and not v.spell(w):
        print(w)
v.terminate()
""";
  final p = await Process.start('python3', ['-I', '-c', script, dir]);
  p.stdin.write(words.join('\n'));
  await p.stdin.close();
  final out = await p.stdout.transform(utf8.decoder).join();
  final err = await p.stderr.transform(utf8.decoder).join();
  if (await p.exitCode != 0) throw StateError(err);
  return out.split('\n').where((w) => w.isNotEmpty).toSet();
}

String? _dictionary(String name) {
  final home = Platform.environment['HOME'];
  for (final dir in [
    if (home != null) '$home/.local/share/hunspell',
    '/usr/share/hunspell',
  ]) {
    if (File('$dir/$name.dic').existsSync()) return '$dir/$name';
  }
  return null;
}

/// Orden i alla texter på språket, utan platshållare och ICU-syntax.
Set<String> _words(String lang) {
  final texts = <String>[];
  final arb = jsonDecode(
    File('lib/l10n/app_$lang.arb').readAsStringSync(),
  ) as Map<String, dynamic>;
  for (final MapEntry(:key, :value) in arb.entries) {
    if (key.startsWith('@') || _skip.contains(key)) continue;
    texts.add(value as String);
  }
  final xml = File('android/app/src/main/res/values-$lang/strings.xml')
      .readAsStringSync();
  texts.addAll([
    for (final m in RegExp(
      r'<string name="\w+">(.*?)</string>',
      dotAll: true,
    ).allMatches(xml))
      m[1]!,
  ]);
  final word = RegExp(
    r'[A-Za-zÆØÅæøåÄÖäöÉéÜüÁáÍíÓóÚúÑñ]+(?:-[A-Za-zÆØÅæøåÄÖäöÁáÉéÍíÓóÚúÑñ]+)*',
  );
  return {
    for (var t in texts)
      for (final w in word.allMatches(
        t
            .replaceAll(RegExp(r'\{\w+, (select|plural), '), ' ')
            .replaceAll(RegExp(r'(=\d|\w+)\{'), ' ')
            .replaceAll(RegExp(r'\{\w+\}'), ' ')
            .replaceAll(RegExp(r'%\d\$[sd]'), ' ')
            .replaceAll('}', ' '),
      ))
        w[0]!,
  };
}

/// Orden Hunspell inte känner igen.
Future<Set<String>> _unknown(String dictionary, Iterable<String> words) async {
  final p = await Process.start('hunspell', ['-d', dictionary, '-l']);
  p.stdin.write(words.join('\n'));
  await p.stdin.close();
  final out = await p.stdout.transform(utf8.decoder).join();
  await p.exitCode;
  return out.split('\n').where((w) => w.isNotEmpty).toSet();
}

/// Sätt att läsa ett okänt ord som kända delar: utan genitiv-s, eller två
/// ord med eller utan fog-s/-e ("vær|modeller", "nordlys|aktivitet").
List<List<String>> _readings(String word) {
  final w = word.toLowerCase();
  final out = <List<String>>[
    if (w.endsWith('s')) [w.substring(0, w.length - 1)],
  ];
  for (var i = 3; i <= w.length - 3; i++) {
    final a = w.substring(0, i), b = w.substring(i);
    final as = [
      a,
      if (a.endsWith('s') || a.endsWith('e')) a.substring(0, i - 1),
    ];
    final bs = [b, if (b.endsWith('s')) b.substring(0, b.length - 1)];
    for (final x in as) {
      for (final y in bs) {
        if (x.length >= 3 && y.length >= 3) out.add([x, y]);
      }
    }
  }
  return out;
}

List<String> _allowed(String lang) =>
    File('test/stavning/$lang.txt')
        .readAsLinesSync()
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !l.startsWith('#'))
        .toList();

void main() {
  test('stavningen på fi', () async {
    final dir = _voikko();
    final voikko = Process.runSync('python3', ['-I', '-c', 'import libvoikko']);
    if (voikko.exitCode != 0 || dir == null) {
      markTestSkipped('libvoikko eller den finska ordlistan saknas');
      return;
    }
    final allowed = _allowed('fi').toSet();
    final wrong = [
      for (final w in await _unknownFinnish(dir, _words('fi')))
        if (!allowed.contains(w)) w,
    ]..sort();
    expect(
      wrong,
      isEmpty,
      reason:
          'Okända ord på fi. Rätta stavningen, eller lägg namn och '
          'förkortningar i test/stavning/fi.txt.',
    );
  });

  final hunspell = Process.runSync('sh', ['-c', 'command -v hunspell']);
  for (final MapEntry(key: lang, value: name) in _dictionaries.entries) {
    test('stavningen på $lang', () async {
      final dictionary = _dictionary(name);
      if (hunspell.exitCode != 0 || dictionary == null) {
        markTestSkipped('hunspell eller ordlistan $name saknas');
        return;
      }
      final allowed = File('test/stavning/$lang.txt')
          .readAsLinesSync()
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty && !l.startsWith('#'))
          .toSet();
      final bad = await _unknown(dictionary, _words(lang));
      final readings = {
        for (final w in bad)
          w: _compounds.contains(lang) ? _readings(w) : const <List<String>>[],
      };
      final parts = {
        for (final r in readings.values)
          for (final alt in r) ...alt,
      };
      final unknownParts = await _unknown(dictionary, parts);
      final wrong = [
        for (final w in bad)
          if (!allowed.contains(w) &&
              !readings[w]!.any(
                (alt) => alt.every((p) => !unknownParts.contains(p)),
              ))
            w,
      ]..sort();
      expect(
        wrong,
        isEmpty,
        reason:
            'Okända ord på $lang. Rätta stavningen, eller lägg namn och '
            'förkortningar i test/stavning/$lang.txt.',
      );
    });
  }
}
