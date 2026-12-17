import 'dart:convert';

import 'package:flutter/services.dart';

import 'app_info.dart';
import 'favourites.dart';

/// Väderkontrollen: bara i bygget för utvecklarens egen telefon
/// (`OBS_CHECK=1 scripts/bygg-offentlig.sh`). En notis kl 10 varje dag
/// (ObsCheck.kt) frågar om vädret stämmer med appen; svaren blir facit för
/// molnen just nu (STRÅNG och stationerna såg sol 16 nov när det var
/// gråmulet i Eskilstuna). Inget av det här finns i andra byggen.
const obsCheck = bool.fromEnvironment('OBS_CHECK');

const _channel = MethodChannel('vader/app');

/// Favoritvädrets rad på prov på startsidan (FavouriteDemo i obs_sheet.dart),
/// tills appen startas om; null: raden efter det riktiga vädret.
FavouriteLine? favouriteDemo;

/// Det appen visade senast för platsen just nu (hemskärmen sätter det).
Map<String, Object?>? obsShown;

/// Slår på klockan kl 10 i det här bygget (och av i alla andra, om en
/// tidigare installation haft den).
Future<void> obsEnable() async {
  try {
    await _channel.invokeMethod('obsEnable', {'on': obsCheck});
  } on MissingPluginException {
    // iPhone: inte byggt.
  }
}

/// Sant en gång efter att notisen tryckts.
Future<bool> obsPending() async {
  if (!obsCheck) return false;
  try {
    return await _channel.invokeMethod<bool>('obsPending') ?? false;
  } on MissingPluginException {
    return false;
  }
}

/// Sparar svaret med det appen visade; sant om det gick.
Future<bool> obsSave(Map<String, Object?> answer) async {
  final line = jsonEncode({
    'svarat': DateTime.now().toIso8601String(),
    'version': await appVersion(),
    'appen': obsShown,
    ...answer,
  });
  try {
    return await _channel.invokeMethod<bool>('obsSave', {'line': line}) ??
        false;
  } on MissingPluginException {
    return false;
  }
}
