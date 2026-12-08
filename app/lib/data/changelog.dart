import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_info.dart';
import 'language.dart';

/// Ett stycke i ändringsloggen: en punkt (nivå 0 eller 1) eller vanlig
/// text (nivå null). Texten kan ha **fetstil** och *kursiv*.
class ChangeLine {
  const ChangeLine(this.text, this.level);
  final String text;
  final int? level;

  /// Punktens rubrik: den fetstilta början utan kolon ("**Vädret på
  /// låsskärmen:** regnvarningen …" → "Vädret på låsskärmen"); null utan.
  String? get headline {
    final m = RegExp(r'^\*\*(.+?)\*\*').firstMatch(text);
    return m?[1]!.replaceFirst(RegExp(r':$'), '').trim();
  }
}

/// Den korta versionen för rutan efter en uppdatering: punkternas rubriker,
/// vanlig text som den är (till exempel "Första offentliga versionen."),
/// utan underpunkter. Resten under Läs mer och Om → Nytt i appen.
List<ChangeLine> shortLines(ChangeEntry e) => [
  for (final line in e.lines)
    if (line.level == null)
      line
    else if (line.level == 0)
      ChangeLine(line.headline ?? line.text, 0),
];

/// En version i CHANGELOG.md ("## 1.2.1-alpha (2026-10-26)").
class ChangeEntry {
  const ChangeEntry(this.version, this.date, this.lines);
  final String version;
  final String? date;
  final List<ChangeLine> lines;
}

final _heading = RegExp(r'^## (\S+)(?: \((.+)\))?');
final _bullet = RegExp(r'^( *)- (.*)');

/// Versionerna i CHANGELOG.md, nyast först (som i filen).
List<ChangeEntry> parseChangelog(String md) {
  final entries = <ChangeEntry>[];
  String? version, date;
  var lines = <ChangeLine>[];
  void close() {
    if (version != null) entries.add(ChangeEntry(version, date, lines));
  }

  // Raden innan var tom: en ny rad utan streck börjar ett nytt stycke.
  var blank = true;
  for (final raw in md.split('\n')) {
    final h = _heading.firstMatch(raw);
    if (h != null) {
      close();
      version = h[1];
      date = h[2];
      lines = [];
      blank = true;
      continue;
    }
    if (version == null) continue;
    if (raw.trim().isEmpty) {
      blank = true;
      continue;
    }
    final b = _bullet.firstMatch(raw);
    if (b != null) {
      lines.add(ChangeLine(b[2]!, b[1]!.length >= 2 ? 1 : 0));
    } else if (!blank && lines.isNotEmpty) {
      // Fortsättning på raden ovanför.
      final last = lines.removeLast();
      lines.add(ChangeLine('${last.text} ${raw.trim()}', last.level));
    } else {
      lines.add(ChangeLine(raw.trim(), null));
    }
    blank = false;
  }
  close();
  return entries;
}

/// Versionerna som är nyare än [seen] men inte nyare än [current].
List<ChangeEntry> unseen(
  List<ChangeEntry> entries,
  String current,
  String seen,
) => [
  for (final e in entries)
    if (isNewer(e.version, seen) && !isNewer(e.version, current)) e,
];

const _seenKey = 'nytt.sett';

/// Hela ändringsloggen som följer med appen, nyast först: på svenska
/// CHANGELOG.md, på norska, danska, finska och spanska CHANGELOG.nb.md /
/// .da.md / .fi.md / .es.md (från versionen där språken kom; finskan från
/// 1.7.0, spanskan från 2.0.0), annars den engelska (CHANGELOG.en.md, från
/// versionen efter 1.5.1-alpha; appen fanns bara på svenska innan).
Future<List<ChangeEntry>> loadChangelog() async => parseChangelog(
  await rootBundle.loadString(changelogAsset(Language.current)),
);

/// Ändringsloggens fil för språket [lang].
String changelogAsset(String lang) => switch (lang) {
  'sv' => 'assets/CHANGELOG.md',
  'nb' || 'da' || 'fi' || 'es' => 'assets/CHANGELOG.$lang.md',
  _ => 'assets/CHANGELOG.en.md',
};

/// Det som är nytt sedan appen öppnades förra gången, nyast först; tomt
/// efter en ny installation eller om inget ändrats. Sparar att det är sett.
Future<List<ChangeEntry>> newsSinceLastOpen() async {
  final current = await appVersion();
  if (current == null) return const [];
  final prefs = await SharedPreferences.getInstance();
  final seen = prefs.getString(_seenKey);
  await prefs.setString(_seenKey, current);
  if (seen == null) {
    if (await newInstall() ?? true) return const [];
  } else if (!isNewer(current, seen)) {
    return const [];
  }
  final all = await loadChangelog();
  // Uppdaterad från en version innan rutan fanns: bara den nya versionen.
  return seen == null
      ? all.where((e) => e.version == current).toList()
      : unseen(all, current, seen);
}
