import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/blend.dart';
import '../data/sun.dart';
import '../data/language.dart';

enum Cover { clear, partly, mostly, overcast }

enum Fall { none, drizzle, rain, sleet, snow }

/// Hur vädret ser ut: molnighet, nederbörd, åska, dimma och om det är natt.
/// Ritas av WeatherIcon (icons.dart) och sägs med ord.
class Look {
  const Look(
    this.cover,
    this.fall, {
    this.night = false,
    this.thunder = false,
    this.fog = false,
  });

  final Cover cover;
  final Fall fall;
  final bool night;

  /// Minst 30 % av modellerna ger åska.
  final bool thunder;

  /// Minst hälften av modellerna ger dimma (och inget faller).
  final bool fog;

  static Cover coverFor(double cloud) => cloud < 25
      ? Cover.clear
      : cloud < 65
      ? Cover.partly
      : cloud < 90
      ? Cover.mostly
      : Cover.overcast;

  static Fall _fall(
    double amount,
    double light,
    double none,
    double snowShare,
  ) {
    if (amount < none) return Fall.none;
    if (snowShare >= 0.7) return Fall.snow;
    if (snowShare >= 0.3) return Fall.sleet;
    return amount < light ? Fall.drizzle : Fall.rain;
  }

  factory Look.hour(Hour h, {required bool night}) {
    final fall = _fall(h.precipitation, 0.5, rainHour, h.snowShare);
    return Look(
      coverFor(h.cloud),
      fall,
      night: night,
      thunder: h.thunderShare >= 0.3,
      fog: fall == Fall.none && h.fogShare >= 0.5,
    );
  }

  /// En del av dygnet (några timmar): molnen i snitt, regnet summerat
  /// (under 0,3 mm uppehåll, under 2 mm lätt), åska och dimma som för
  /// timmarna.
  factory Look.period(List<Hour> hs, {required bool night}) {
    final amount = hs.fold(0.0, (a, h) => a + h.precipitation);
    final wet = hs.where((h) => h.precipitation >= rainHour);
    final fall = _fall(
      amount,
      2,
      0.3,
      wet.isEmpty
          ? 0
          : wet.map((h) => h.snowShare).reduce((a, b) => a + b) / wet.length,
    );
    return Look(
      coverFor(hs.map((h) => h.cloud).reduce((a, b) => a + b) / hs.length),
      fall,
      night: night,
      thunder: hs.any((h) => h.thunderShare >= 0.3),
      fog:
          fall == Fall.none &&
          hs.where((h) => h.fogShare >= 0.5).length * 2 >= hs.length,
    );
  }

  /// Dagen (molnen 06–18, regnet 06–20): under 1 mm räknas som uppehåll,
  /// under 4 mm som lätt. [night]: polarnatt, solen går inte upp alls; då
  /// måne i stället för sol (mørketid i Tromsø, AI-testrundan 2026-11-29).
  factory Look.day(Day d, {bool night = false}) => Look(
    coverFor(d.cloud),
    _fall(d.precipitation, 4, rainDay, d.snowShare),
    night: night,
    thunder: d.thunderShare >= 0.3,
  );

  /// Samma väder men med nederbörden just nu från radarn ([rate] mm/h),
  /// som vet bättre än modellerna vad som faller nu.
  Look withRadar(double rate, {bool snow = false, bool sleet = false}) => Look(
    cover,
    rate < rainHour
        ? Fall.none
        : snow
        ? Fall.snow
        : sleet
        ? Fall.sleet
        : rate < 0.5
        ? Fall.drizzle
        : Fall.rain,
    night: night,
    thunder: thunder,
    fog: fog && rate < rainHour,
  );

  bool get _showers => cover == Cover.clear || cover == Cover.partly;
  String get text => thunder
      ? (_showers ? tr.lookThunderShowers : tr.lookThunder)
      : fog
      ? tr.lookFog
      : switch (fall) {
          Fall.none => switch (cover) {
            Cover.clear => night ? tr.lookStarry : tr.lookSun,
            Cover.partly => tr.lookPartly,
            Cover.mostly => tr.lookMostlyCloudy,
            Cover.overcast => tr.lookOvercast,
          },
          Fall.drizzle => _showers ? tr.lookLightShowers : tr.lookDrizzle,
          Fall.rain => _showers ? tr.lookRainShowers : tr.lookRain,
          Fall.sleet => tr.lookSleet,
          Fall.snow => _showers ? tr.lookSnowShowers : tr.lookSnow,
        };
}

/// Färgerna för en himmel och det som ligger på den.
class Palette {
  const Palette({
    required this.skyTop,
    required this.skyBottom,
    required this.dark,
  });

  final Color skyTop, skyBottom;

  /// Mörk himmel: ljus text och nattens ark.
  final bool dark;

  Color get ink => dark ? const Color(0xFFF2EEE8) : const Color(0xFF22304A);
  Color get inkSoft => ink.withValues(alpha: 0.68);
  Color get inkFaint => ink.withValues(alpha: 0.12);
  Color get warm => dark ? const Color(0xFFFFC46B) : const Color(0xFFF2A03D);
  Color get rain => dark ? const Color(0xFF7DB3FF) : const Color(0xFF3B79D6);

  /// Arket är frostat glas: halvgenomskinligt över en suddig himmel.
  Color get sheet => dark ? const Color(0xC7161C36) : const Color(0xCCF7FAFD);

  /// Arkets eget bläck (arket är alltid ljust på dagen och mörkt på natten,
  /// oavsett himlens ton i skymningen).
  Color get sheetInk => ink;

  /// Rutornas palett efter inställningen: som himlen, alltid ljus eller
  /// alltid mörk (himlen själv ritas alltid med sin egen).
  Palette forAppearance(Appearance a) => switch (a) {
    Appearance.sky => this,
    Appearance.light => Palette(
      skyTop: skyTop,
      skyBottom: skyBottom,
      dark: false,
    ),
    Appearance.dark => Palette(
      skyTop: skyTop,
      skyBottom: skyBottom,
      dark: true,
    ),
  };

  /// Himlen för vädret just nu och var solen står.
  static Palette sky(Look look, DateTime now, SunTimes sun) {
    final wet = look.fall != Fall.none;
    final grey = look.cover == Cover.mostly || look.cover == Cover.overcast;
    Duration? from(DateTime? t) => t == null ? null : now.difference(t).abs();
    final nearRise =
        (from(sun.rise) ?? const Duration(days: 1)) <
        const Duration(minutes: 50);
    final nearSet =
        (from(sun.set) ?? const Duration(days: 1)) <
        const Duration(minutes: 50);
    if (nearRise && !wet) {
      return const Palette(
        skyTop: Color(0xFFEFA48C),
        skyBottom: Color(0xFFFBE2B6),
        dark: false,
      );
    }
    if (nearSet && !wet) {
      return const Palette(
        skyTop: Color(0xFF6E5BA8),
        skyBottom: Color(0xFFE9A58E),
        dark: true,
      );
    }
    if (sun.isNight(now)) {
      if (wet) {
        return const Palette(
          skyTop: Color(0xFF10132A),
          skyBottom: Color(0xFF2A2548),
          dark: true,
        );
      }
      if (grey) {
        return const Palette(
          skyTop: Color(0xFF12161F),
          skyBottom: Color(0xFF2A2E3D),
          dark: true,
        );
      }
      return const Palette(
        skyTop: Color(0xFF060C22),
        skyBottom: Color(0xFF221D45),
        dark: true,
      );
    }
    if (look.thunder) {
      return const Palette(
        skyTop: Color(0xFF26264A),
        skyBottom: Color(0xFF64628F),
        dark: true,
      );
    }
    if (look.fog) {
      return const Palette(
        skyTop: Color(0xFF8E9FB3),
        skyBottom: Color(0xFFCBD3DC),
        dark: false,
      );
    }
    return switch ((look.fall, look.cover)) {
      (Fall.snow || Fall.sleet, _) => const Palette(
        skyTop: Color(0xFF6F86AC),
        skyBottom: Color(0xFFC3D0E2),
        dark: false,
      ),
      // Regn: mörk blå med en dragning åt lila, ovädersmoln ovanpå.
      (Fall.rain || Fall.drizzle, _) => const Palette(
        skyTop: Color(0xFF3B4674),
        skyBottom: Color(0xFF7A84B2),
        dark: true,
      ),
      // Mulet: grått, solen syns inte.
      (_, Cover.overcast) => const Palette(
        skyTop: Color(0xFF6E7787),
        skyBottom: Color(0xFFB9BFC8),
        dark: false,
      ),
      // Mest moln: blått skymtar fortfarande mellan molnen.
      (_, Cover.mostly) => const Palette(
        skyTop: Color(0xFF6A88AE),
        skyBottom: Color(0xFFBCC9DA),
        dark: false,
      ),
      (_, Cover.partly) => const Palette(
        skyTop: Color(0xFF79B7E4),
        skyBottom: Color(0xFFF4E2D1),
        dark: false,
      ),
      _ => const Palette(
        skyTop: Color(0xFF5DB2EE),
        skyBottom: Color(0xFFFDE5C9),
        dark: false,
      ),
    };
  }
}

/// Semantisk värmeskala för temperaturstaplarna.
Color temperatureColor(double c) {
  const stops = [
    (-15.0, Color(0xFF5B7FE0)),
    (-5.0, Color(0xFF6FA8EE)),
    (2.0, Color(0xFF8CCFE6)),
    (9.0, Color(0xFF9FD6A4)),
    (15.0, Color(0xFFF4D06A)),
    (22.0, Color(0xFFF4A247)),
    (30.0, Color(0xFFEA6B4C)),
  ];
  if (c <= stops.first.$1) return stops.first.$2;
  for (var i = 1; i < stops.length; i++) {
    if (c <= stops[i].$1) {
      final (a, ca) = stops[i - 1];
      final (b, cb) = stops[i];
      return Color.lerp(ca, cb, (c - a) / (b - a))!;
    }
  }
  return stops.last.$2;
}

/// SMHI:s vindskala i ord.
String windWord(double ms) => ms < 0.3
    ? tr.windCalm
    : ms < 3.4
    ? tr.windLight
    : ms < 8
    ? tr.windModerate
    : ms < 14
    ? tr.windFresh
    : ms < 24.5
    ? tr.windStrong
    : ms < 32.7
    ? tr.windStorm
    : tr.windHurricane;
