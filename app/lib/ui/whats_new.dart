import 'package:flutter/material.dart';

import '../app_name.dart';
import '../data/app_info.dart';
import '../data/app_update.dart';
import '../data/changelog.dart';
import 'daily_ask.dart';
import 'play_test.dart';
import '../data/language.dart';

/// Vid start: rutan med det som är nytt efter en uppdatering, annars
/// rutan om att en nyare version finns att hämta.
Future<void> announce(BuildContext context) async {
  final news = await newsSinceLastOpen();
  if (!context.mounted) return;
  if (news.isNotEmpty) {
    await showWhatsNew(context, news);
    if (context.mounted && thankTesters(news)) await showTesterThanks(context);
    if (context.mounted) await askDailyOnce(context);
    if (context.mounted) await invitePlayTestOnce(context);
    return;
  }
  await askDailyOnce(context);
  if (!context.mounted) return;
  await invitePlayTestOnce(context);
  if (!context.mounted) return;
  await announceUpdate(context);
}

bool _updateShowing = false;

/// Rutan om en nyare version, om det finns en och den inte visats den
/// senaste halvtimmen (shouldAnnounce). Vid start (announce) och när appen
/// kommer tillbaka från bakgrunden (home_page), eftersom Android oftast
/// låter appen ligga kvar och "starta" då bara tar fram den.
Future<void> announceUpdate(BuildContext context) async {
  if (_updateShowing) return;
  final update = await checkForUpdate();
  if (update == null || !await shouldAnnounce(update) || !context.mounted) {
    return;
  }
  _updateShowing = true;
  try {
    await showUpdate(context, update);
  } finally {
    _updateShowing = false;
  }
}

/// "Nytt i Himla Väder 1.3.0" efter en uppdatering: bara punkternas
/// rubriker, Läs mer för hela texten och en rad om att allt finns under Om
/// (användaren 2026-12-02: rutan var lång för den offentliga versionen).
/// Stängs bara med OK eller Läs mer, så att ett tryck bredvid inte tar bort
/// den av misstag. Från sidan Om ([all]) hela loggen, som stängs som vanligt.
Future<void> showWhatsNew(
  BuildContext context,
  List<ChangeEntry> news, {
  bool all = false,
}) async {
  if (all) {
    await _news(context, news, all: true);
    return;
  }
  final more = await _news(context, news, short: true);
  if (more == true && context.mounted) await _news(context, news);
}

/// Rutan själv; [short]: rubrikerna, och svaret är sant för Läs mer.
Future<bool?> _news(
  BuildContext context,
  List<ChangeEntry> news, {
  bool all = false,
  bool short = false,
}) {
  final theme = Theme.of(context);
  return showDialog<bool>(
    context: context,
    barrierDismissible: !short,
    builder: (context) => AlertDialog(
      title: Text(
        all
            ? tr.newsTitle(appName)
            : tr.newsTitleVersion(appName, news.first.version.split('-').first),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final e in news) ...[
              // Flera versioner sedan sist: en rubrik för varje.
              if (news.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Text(
                    [
                      e.version,
                      if (DateTime.tryParse(e.date ?? '') case final d?)
                        longDate(d),
                    ].join(' · '),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              for (final line in short ? shortLines(e) : e.lines)
                _line(line, theme),
            ],
            if (short)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  tr.newsInAbout(appName),
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (short)
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.newsMore),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

/// Testarna får tack efter Nytt i 2.0.0 (det offentliga släppet), en gång:
/// rutan Nytt visas bara en gång per version, och 2.0.0 finns med också för
/// den som hoppar direkt till en senare version.
bool thankTesters(List<ChangeEntry> news, {bool tester = testerBuild}) =>
    tester && news.any((e) => e.version == '2.0.0');

/// Tack till testarna: appen är släppt, Play är på gång.
Future<void> showTesterThanks(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(tr.testerThanksTitle),
      content: SingleChildScrollView(child: Text(tr.testerThanksText(appName))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

Widget _line(ChangeLine line, ThemeData theme) {
  final text = Text.rich(
    TextSpan(children: _inline(line.text)),
    style: theme.textTheme.bodyMedium,
  );
  final level = line.level;
  if (level == null) {
    return Padding(padding: const EdgeInsets.only(bottom: 6), child: text);
  }
  return Padding(
    padding: EdgeInsets.only(left: 16.0 * level, bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 14, child: Text(level == 0 ? '•' : '–')),
        Expanded(child: text),
      ],
    ),
  );
}

final _emphasis = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|`(.+?)`');

/// **fetstil**, *kursiv* och `kod` (visas som vanlig text).
List<TextSpan> _inline(String s) {
  final spans = <TextSpan>[];
  var at = 0;
  for (final m in _emphasis.allMatches(s)) {
    if (m.start > at) spans.add(TextSpan(text: s.substring(at, m.start)));
    spans.add(
      m[1] != null
          ? TextSpan(
              text: m[1],
              style: const TextStyle(fontWeight: FontWeight.w800),
            )
          : m[2] != null
          ? TextSpan(
              text: m[2],
              style: const TextStyle(fontStyle: FontStyle.italic),
            )
          : TextSpan(text: m[3]),
    );
    at = m.end;
  }
  if (at < s.length) spans.add(TextSpan(text: s.substring(at)));
  return spans;
}

/// "Ny version finns" med Senare och Hämta (öppnar testarnas mapp).
Future<void> showUpdate(BuildContext context, NewVersion update) {
  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr.updateTitle),
      content: Text(tr.updateText(appName, update.version.split('-').first)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr.later),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            openLink(updateFolder);
          },
          child: Text(tr.download),
        ),
      ],
    ),
  );
}
