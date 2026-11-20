import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/notify_settings.dart';
import '../data/language.dart';

/// En gång vid start: Dagens väder är på från början, men notiserna behöver
/// tillståndet "Alarm och påminnelser" för att komma på tiden. Ja öppnar
/// telefonens inställning, Nej tack stänger av alla tre (slås de på igen i
/// Inställningar frågar den sidan på nytt).
Future<void> askDailyOnce(BuildContext context) async {
  const key = 'set.dagensFragad';
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(key) ?? false) return;
  final s = await NotifySettings.load();
  if (s == null || !(s.dayMorning || s.dayMidday || s.dayEvening)) return;
  // Redan tillåtet: inget att fråga om.
  if (s.exact) return;
  await prefs.setBool(key, true);
  if (!context.mounted) return;
  final yes = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(tr.setDaily),
      content: Text(tr.dailyAskText),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(tr.noThanks),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(tr.dailyAskYes),
        ),
      ],
    ),
  );
  if (yes == true) {
    await NotifySettings.openExactAlarmSettings();
  } else {
    await s
        .copyWith(dayMorning: false, dayMidday: false, dayEvening: false)
        .save();
  }
}
