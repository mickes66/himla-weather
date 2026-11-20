import 'package:flutter/material.dart';

import '../app_name.dart';
import '../data/app_info.dart';
import '../data/app_update.dart';
import '../data/changelog.dart';
import 'daily_ask.dart';
import '../data/language.dart';

/// Vid start: rutan med det som är nytt efter en uppdatering, annars
/// rutan om att en nyare version finns att hämta.
Future<void> announce(BuildContext context) async {
  // Först: den gamla appen (annat app-id före 1.6.1-alpha) finns kvar.
  if (await oldAppInstalled() ?? false) {
    if (!context.mounted) return;
    await showOldApp(context);
    if (!context.mounted) return;
  }
  final news = await newsSinceLastOpen();
  if (!context.mounted) return;
  if (news.isNotEmpty) {
    await showWhatsNew(context, news);
    if (context.mounted) await askDailyOnce(context);
    return;
  }
  await askDailyOnce(context);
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

/// Den gamla appen finns kvar bredvid den nya: be om att ta bort den, med
/// en knapp som öppnar Androids avinstallation. "Senare" visar rutan igen
/// nästa gång appen startar.
Future<void> showOldApp(BuildContext context) => showDialog(
  context: context,
  barrierDismissible: false,
  builder: (context) => AlertDialog(
    title: Text(tr.oldAppTitle),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr.oldAppReset,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Text(tr.oldAppText),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(tr.oldAppLater),
      ),
      FilledButton(
        onPressed: () {
          Navigator.pop(context);
          removeOldApp();
        },
        child: Text(tr.oldAppRemove),
      ),
    ],
  ),
);

/// "Nytt i Himla Väder 1.3.0" med punkterna ur ändringsloggen och OK. Efter
/// en uppdatering stängs den bara med OK, så att ett tryck bredvid inte tar
/// bort den av misstag; från sidan Om ([all]) hela loggen, som stängs som
/// vanligt.
Future<void> showWhatsNew(
  BuildContext context,
  List<ChangeEntry> news, {
  bool all = false,
}) {
  final theme = Theme.of(context);
  return showDialog(
    context: context,
    barrierDismissible: all,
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
              for (final line in e.lines) _line(line, theme),
            ],
          ],
        ),
      ),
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
