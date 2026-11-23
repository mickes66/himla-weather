import 'package:flutter/services.dart';

const _channel = MethodChannel('vader/position');

/// Följ med i bakgrunden (Follow.kt): telefonens plats läses även när appen
/// är stängd, så att widgetarna och notiserna gäller där man är. Av från
/// början; kräver att appen får platsen hela tiden.
class Follow {
  /// På och tillåten; null utan Android.
  static Future<bool?> isOn() async {
    try {
      return await _channel.invokeMethod<bool>('follow');
    } on MissingPluginException {
      return null;
    }
  }

  /// Slår på (Android frågar om platsen hela tiden) eller av. Svarar om den
  /// är på, och om appens inställningar öppnades i stället för en fråga
  /// (Android frågar inte igen efter att man nekat).
  static Future<({bool on, bool settings})> set(bool on) async {
    try {
      final m = await _channel.invokeMapMethod<String, bool>('setFollow', {
        'on': on,
      });
      return (on: m?['on'] ?? false, settings: m?['settings'] ?? false);
    } on MissingPluginException {
      return (on: false, settings: false);
    }
  }
}
