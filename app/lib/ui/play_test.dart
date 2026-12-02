import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_name.dart';
import '../data/app_info.dart';
import '../data/language.dart';
import '../data/links.dart';

/// Googles slutna test inför Play (2026-12-02): minst 12 testare i 14
/// dagar. Testarna går med själva i Google-gruppen (vem som helst får gå
/// med, bara ägarna ser medlemmarna) och sedan i testet; appen samlar inte
/// in någon adress.
const playGroupUrl = 'https://groups.google.com/g/himla-testers';
const playTestUrl = 'https://play.google.com/apps/testing/com.himlaweather.app';

const _asked = 'playTestFragad';

/// Rutan en gång i testarnas bygge, efter Nytt; sedan finns den i menyn.
Future<void> invitePlayTestOnce(
  BuildContext context, {
  bool tester = testerBuild,
}) async {
  if (!tester) return;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_asked) ?? false) return;
  await prefs.setBool(_asked, true);
  if (context.mounted) await showPlayTest(context);
}

/// Inbjudan till testet: vad det är och två knappar (gruppen, testsidan).
/// Play signerar med vår egen nyckel (bytt 2026-12-02), samma som testarnas
/// och GitHubs, så Play-versionen tar över den installerade med platser och
/// inställningar kvar.
Future<void> showPlayTest(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr.playTestTitle),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr.playTestText(appName)),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () => openLink(playGroupUrl),
              child: Text(tr.playTestGroup),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () => openLink(playTestUrl),
              child: Text(tr.playTestJoin),
            ),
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
