import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_name.dart';
import '../data/app_info.dart';
import '../data/language.dart';
import '../data/links.dart';

/// Dagen rutan visades senast, och om Google Play öppnats från den.
const _shown = 'playFlyttVisad', _opened = 'playFlyttOppnad';

/// Tack till testarna och flytten till Google Play (2.1.1, den sista
/// versionen i testmappen): i testarnas bygge, efter Nytt, högst en gång om
/// dagen tills de öppnat Google Play (annars får de inga fler versioner);
/// finns också i menyn. De andra byggena har tacket i Nytt (CHANGELOG).
Future<void> thankAndMove(
  BuildContext context, {
  bool tester = testerBuild,
  DateTime? now,
}) async {
  if (!tester) return;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_opened) ?? false) return;
  final t = now ?? DateTime.now();
  final today = '${t.year}-${t.month}-${t.day}';
  if (prefs.getString(_shown) == today) return;
  await prefs.setString(_shown, today);
  if (context.mounted) await showPlayMove(context);
}

/// Rutan: tacket, vad som ska göras och knappen till Play Butik. Play
/// signerar med vår egen nyckel (bytt 2026-12-02), samma som testarnas, så
/// Play-versionen tar över den installerade med platser och inställningar
/// kvar. Stängs bara med knapparna, inte med bakåt eller ett tryck bredvid,
/// så att den inte försvinner av misstag (användaren 2026-12-23).
Future<void> showPlayMove(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(tr.playMoveTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr.playMoveText(appName)),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () async {
                  Navigator.pop(context);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool(_opened, true);
                  await openLink(playStoreUrl);
                },
                child: Text(tr.playMoveOpen),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr.later),
          ),
        ],
      ),
    ),
  );
}
