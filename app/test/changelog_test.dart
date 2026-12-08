import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/app_info.dart';
import 'package:vader/data/changelog.dart';

void main() {
  test('isNewer jämför siffrorna, inte -alpha', () {
    expect(isNewer('1.3.0-alpha', '1.2.1-alpha'), isTrue);
    expect(isNewer('1.10.0', '1.9.3'), isTrue);
    expect(isNewer('1.2.1-alpha', '1.2.1-alpha'), isFalse);
    expect(isNewer('1.2.0-alpha', '1.2.1-alpha'), isFalse);
    expect(isNewer('2.0.0', '1.99.99'), isTrue);
  });

  test('punkter, underpunkter, fortsättningsrader och stycken', () {
    final entries = parseChangelog('''
# Ändringar

## 1.3.0-alpha (2026-10-27)

- **Rutan** med det nya,
  som fortsätter här.
  - *Under:* en punkt
    på två rader.
- En till.

## 1.2.0-alpha

Ett stycke
på två rader.
''');
    expect(entries.map((e) => e.version), ['1.3.0-alpha', '1.2.0-alpha']);
    expect(entries[0].date, '2026-10-27');
    expect(entries[1].date, isNull);
    final lines = entries[0].lines;
    expect(lines.map((l) => l.text), [
      '**Rutan** med det nya, som fortsätter här.',
      '*Under:* en punkt på två rader.',
      'En till.',
    ]);
    expect(lines.map((l) => l.level), [0, 1, 0]);
    expect(entries[1].lines.single.text, 'Ett stycke på två rader.');
    expect(entries[1].lines.single.level, isNull);
  });

  test('bara versionerna sedan sist, inte nyare än appen', () {
    final entries = parseChangelog('''
## 1.4.0
- d
## 1.3.0
- c
## 1.2.1
- b
## 1.2.0
- a
''');
    expect(unseen(entries, '1.3.0', '1.2.0').map((e) => e.version), [
      '1.3.0',
      '1.2.1',
    ]);
    expect(unseen(entries, '1.2.0', '1.2.0'), isEmpty);
  });

  test('den riktiga CHANGELOG.md går att läsa', () {
    final entries = parseChangelog(
      File('assets/CHANGELOG.md').readAsStringSync(),
    );
    expect(entries.length, greaterThan(5));
    for (final e in entries) {
      expect(e.lines, isNotEmpty, reason: e.version);
      expect(e.lines.any((l) => l.text.contains('\n')), isFalse);
    }
  });

  // Från versionen efter 1.5.1-alpha finns varje version på båda språken
  // (den engelska visas när appen är på engelska). "Kommande" heter
  // "Upcoming" på engelska.
  test('den engelska ändringsloggen har samma versioner', () {
    List<String> versions(String file) => [
      for (final e in parseChangelog(File(file).readAsStringSync()))
        if (const {
          'Kommande',
          'Upcoming',
          'Kommende',
          'Tulossa',
          'Próximamente',
        }.contains(e.version))
          'next'
        else if (isNewer(e.version, '1.5.1-alpha'))
          e.version,
    ];
    final en = parseChangelog(
      File('assets/CHANGELOG.en.md').readAsStringSync(),
    );
    for (final e in en) {
      expect(e.lines, isNotEmpty, reason: e.version);
    }
    expect(versions('assets/CHANGELOG.en.md'), versions('assets/CHANGELOG.md'));
  });

  // Norskan och danskan börjar med versionen efter 1.6.1-alpha (där de
  // kom), finskan också (1.7.0 översatt i efterhand, för testarna); från
  // den finns varje version i alla filer.
  for (final lang in ['nb', 'da', 'fi']) {
    test('ändringsloggen på $lang har samma versioner', () {
      List<String> versions(String file) => [
        for (final e in parseChangelog(File(file).readAsStringSync()))
          if (const {'Kommande', 'Kommende', 'Tulossa'}.contains(e.version))
            'next'
          else if (isNewer(e.version, '1.6.1-alpha'))
            e.version,
      ];
      final file = changelogAsset(lang);
      for (final e in parseChangelog(File(file).readAsStringSync())) {
        expect(e.lines, isNotEmpty, reason: e.version);
      }
      expect(versions(file), versions('assets/CHANGELOG.md'));
    });
  }

  // Spanskan börjar med versionen efter 2.0.4 (där den kom).
  test('ändringsloggen på es har samma versioner', () {
    List<String> versions(String file) => [
      for (final e in parseChangelog(File(file).readAsStringSync()))
        if (const {'Kommande', 'Próximamente'}.contains(e.version))
          'next'
        else if (isNewer(e.version, '2.0.4'))
          e.version,
    ];
    final file = changelogAsset('es');
    expect(file, 'assets/CHANGELOG.es.md');
    for (final e in parseChangelog(File(file).readAsStringSync())) {
      expect(e.lines, isNotEmpty, reason: e.version);
    }
    expect(versions(file), versions('assets/CHANGELOG.md'));
  });

  // Efter en uppdatering bara rubrikerna, inte hela texten
  // (användaren 2026-12-02: de flesta vill bara se kort vad som hänt).
  test('den korta versionen: rubrikerna, styckena, inga underpunkter', () {
    final e = parseChangelog('''
## 2.0.1 (2026-12-02)

Första raden.

- **Vädret på låsskärmen:** regnvarningen syns
  hela på låsskärmen.
  - en underpunkt
- En punkt utan rubrik.
''').single;
    final lines = shortLines(e);
    expect(lines.map((l) => l.text), [
      'Första raden.',
      'Vädret på låsskärmen',
      'En punkt utan rubrik.',
    ]);
    expect(lines.map((l) => l.level), [null, 0, 0]);
    expect(e.lines[1].headline, 'Vädret på låsskärmen');
    expect(e.lines.last.headline, isNull);
  });

  test('alla punkter i 2.0.1 har en rubrik, på alla språk', () {
    for (final f in [
      'assets/CHANGELOG.md',
      'assets/CHANGELOG.en.md',
      'assets/CHANGELOG.nb.md',
      'assets/CHANGELOG.da.md',
      'assets/CHANGELOG.fi.md',
    ]) {
      final e = parseChangelog(File(f).readAsStringSync())
          .firstWhere((e) => e.version == '2.0.1');
      for (final l in e.lines.where((l) => l.level == 0)) {
        expect(l.headline, isNotNull, reason: '$f: ${l.text}');
      }
    }
  });
}
