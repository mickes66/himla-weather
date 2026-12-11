import 'package:flutter/services.dart';

const _channel = MethodChannel('vader/rain');

/// Notisinställningarna. De sparas i Android (RainCheck.kt), där
/// bakgrundskontrollen läser dem.
class NotifySettings {
  const NotifySettings({
    this.rain = true,
    this.stop = true,
    this.quiet = true,
    this.quietFrom = 22 * 60,
    this.quietTo = 7 * 60,
    this.light = true,
    this.lead = 15,
    this.tyres = true,
    this.warnings = true,
    this.dayMorning = true,
    this.dayMorningAt = 6 * 60,
    this.dayMidday = true,
    this.dayMiddayAt = 12 * 60,
    this.dayEvening = true,
    this.dayEveningAt = 18 * 60,
    this.statusTemp = false,
    this.allowed = true,
    this.exact = true,
    this.optimized = false,
  });

  /// Regnvarning: en kvart innan regnet kommer.
  final bool rain;

  /// Snart uppehåll: en kvart innan regnet slutar.
  final bool stop;

  /// Tyst mellan [quietFrom] och [quietTo] (minuter efter midnatt).
  final bool quiet;
  final int quietFrom, quietTo;

  /// Känslighet: även lätt regn och dugg (annars bara regn, ≥ 0,5 mm/h).
  final bool light;

  /// Hur långt innan (minuter): 15, 30 eller 60.
  final int lead;

  /// Däckpåminnelse en vecka innan reglerna gäller.
  final bool tyres;

  /// Vädervarningar: när SMHI varnar där man är (gul, orange, röd).
  final bool warnings;

  /// Dagens väder (DailyNotice.kt): morgon, middag och kväll var för sig,
  /// med tiden i minuter efter midnatt.
  final bool dayMorning, dayMidday, dayEvening;
  final int dayMorningAt, dayMiddayAt, dayEveningAt;

  /// Temperaturen i statusfältet (StatusTemp.kt): en notis som ligger kvar
  /// med temperaturen som ikon. Av från början.
  final bool statusTemp;

  /// Telefonen tillåter appens notiser.
  final bool allowed;

  /// Appen får ställa larm på minuten (Alarm och påminnelser); annars kommer
  /// Dagens väder inom en timme efter tiden.
  final bool exact;

  /// Telefonen batterioptimerar appen: bakgrundsjobben (regnkollen,
  /// varningarna, Dagens väders reserv) kan då hållas tillbaka i timmar,
  /// som av Sonys Smart batteri.
  final bool optimized;

  NotifySettings copyWith({
    bool? rain,
    bool? stop,
    bool? quiet,
    int? quietFrom,
    int? quietTo,
    bool? light,
    int? lead,
    bool? tyres,
    bool? warnings,
    bool? dayMorning,
    int? dayMorningAt,
    bool? dayMidday,
    int? dayMiddayAt,
    bool? dayEvening,
    int? dayEveningAt,
    bool? statusTemp,
  }) => NotifySettings(
    rain: rain ?? this.rain,
    stop: stop ?? this.stop,
    quiet: quiet ?? this.quiet,
    quietFrom: quietFrom ?? this.quietFrom,
    quietTo: quietTo ?? this.quietTo,
    light: light ?? this.light,
    lead: lead ?? this.lead,
    tyres: tyres ?? this.tyres,
    warnings: warnings ?? this.warnings,
    dayMorning: dayMorning ?? this.dayMorning,
    dayMorningAt: dayMorningAt ?? this.dayMorningAt,
    dayMidday: dayMidday ?? this.dayMidday,
    dayMiddayAt: dayMiddayAt ?? this.dayMiddayAt,
    dayEvening: dayEvening ?? this.dayEvening,
    dayEveningAt: dayEveningAt ?? this.dayEveningAt,
    statusTemp: statusTemp ?? this.statusTemp,
    allowed: allowed,
    exact: exact,
    optimized: optimized,
  );

  /// null utan Android (iPhone: inte byggt än).
  static Future<NotifySettings?> load() async {
    try {
      final m = await _channel.invokeMapMethod<String, dynamic>('settings');
      if (m == null) return null;
      return NotifySettings(
        rain: m['rain'] as bool,
        stop: m['stop'] as bool,
        quiet: m['quiet'] as bool,
        quietFrom: m['quietFrom'] as int,
        quietTo: m['quietTo'] as int,
        light: m['light'] as bool,
        lead: m['lead'] as int,
        tyres: m['tyres'] as bool,
        warnings: m['warnings'] as bool? ?? true,
        dayMorning: m['dayMorning'] as bool? ?? true,
        dayMorningAt: m['dayMorningAt'] as int? ?? 6 * 60,
        dayMidday: m['dayMidday'] as bool? ?? true,
        dayMiddayAt: m['dayMiddayAt'] as int? ?? 12 * 60,
        dayEvening: m['dayEvening'] as bool? ?? true,
        dayEveningAt: m['dayEveningAt'] as int? ?? 18 * 60,
        statusTemp: m['statusTemp'] as bool? ?? false,
        allowed: m['allowed'] as bool,
        exact: m['exact'] as bool? ?? true,
        optimized: m['optimized'] as bool? ?? false,
      );
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> save() => _channel.invokeMethod('saveSettings', {
    'rain': rain,
    'stop': stop,
    'quiet': quiet,
    'quietFrom': quietFrom,
    'quietTo': quietTo,
    'light': light,
    'lead': lead,
    'tyres': tyres,
    'warnings': warnings,
    'dayMorning': dayMorning,
    'dayMorningAt': dayMorningAt,
    'dayMidday': dayMidday,
    'dayMiddayAt': dayMiddayAt,
    'dayEvening': dayEvening,
    'dayEveningAt': dayEveningAt,
    'statusTemp': statusTemp,
  });

  /// Tipset Norrsken (AppSettings) speglas till kvällens notis, som bara
  /// nämner norrsken när tipset är på.
  static Future<void> syncAurora(bool on) async {
    try {
      await _channel.invokeMethod('saveSettings', {'dayAurora': on});
    } on MissingPluginException {
      // Inte Android (testerna).
    }
  }

  static Future<void> demo() => _channel.invokeMethod('demo');

  static Future<void> openExactAlarmSettings() =>
      _channel.invokeMethod('openExactAlarmSettings');

  /// Appinformationen, där appens batteriförbrukning ställs (Obegränsad).
  static Future<void> openBatterySettings() =>
      _channel.invokeMethod('openBatterySettings');

  static Future<void> openSystemSettings() =>
      _channel.invokeMethod('openSystemSettings');
}
