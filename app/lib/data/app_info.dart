import 'package:flutter/services.dart';

const _channel = MethodChannel('vader/app');

/// Appens version ("0.5.0-alpha") från Android; null utan (iPhone: inte
/// byggt än).
Future<String?> appVersion() async {
  try {
    return await _channel.invokeMethod<String>('version');
  } on MissingPluginException {
    return null;
  }
}

/// Sant om appen är nyinstallerad (aldrig uppdaterad); null utan Android.
Future<bool?> newInstall() async {
  try {
    return await _channel.invokeMethod<bool>('newInstall');
  } on MissingPluginException {
    return null;
  }
}

/// Sant om den gamla appen (se.mickes66.vader, före 1.6.1-alpha) finns kvar
/// på telefonen; null utan Android.
Future<bool?> oldAppInstalled() async {
  try {
    return await _channel.invokeMethod<bool>('oldApp');
  } on MissingPluginException {
    return null;
  }
}

/// Öppnar Androids fråga om att avinstallera den gamla appen.
Future<void> removeOldApp() async {
  try {
    await _channel.invokeMethod('removeOldApp');
  } on MissingPluginException {
    // Ingen gammal app i testerna.
  }
}

/// Öppnar [url] i webbläsaren.
Future<void> openLink(String url) async {
  try {
    await _channel.invokeMethod('open', {'url': url});
  } on MissingPluginException {
    // Ingen webbläsare att öppna i testerna.
  }
}

/// Appikonen i appmenyn: "light" eller "dark"; null utan Android (då visas
/// inget val).
Future<String?> appIcon() async {
  try {
    return await _channel.invokeMethod<String>('icon');
  } on MissingPluginException {
    return null;
  }
}

/// Byter appikon ("light" eller "dark").
Future<void> setAppIcon(String icon) async {
  try {
    await _channel.invokeMethod('setIcon', {'icon': icon});
  } on MissingPluginException {
    // Inget att byta i testerna.
  }
}

/// Sant om versionen [a] ("1.3.0-alpha") är nyare än [b]; bara siffrorna
/// räknas, inte "-alpha".
bool isNewer(String a, String b) {
  List<int> parts(String v) => [
    for (final p in v.split('-').first.split('.')) int.tryParse(p) ?? 0,
  ];
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d > 0;
  }
  return false;
}
