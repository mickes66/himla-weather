import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import '../l10n/app_localizations.dart';

/// Klockan på engelska: som telefonen, 24 eller 12 h.
enum ClockFormat { system, h24, h12 }

/// Appens språk: vilka som finns, vilka som är färdiga och vilket som
/// gäller just nu. Se TODO.md (Språk) för stegen.
///
/// Texterna nås via [tr], även utan `BuildContext` (sammanfattningen,
/// notiserna, testerna).
abstract final class Language {
  /// Språken med en översättningsfil (`lib/l10n/app_<kod>.arb`).
  static const all = ['sv', 'en', 'nb', 'da', 'fi', 'es'];

  /// Språken som är färdiga nog att väljas eller följa telefonen. Ett
  /// språk läggs till här först när alla texter är översatta (testet
  /// l10n_test.dart kräver det).
  static const ready = ['sv', 'en', 'nb', 'da', 'fi', 'es'];

  /// Färdiga språk som ännu är på prov: ingen med språket som modersmål har
  /// granskat översättningen, så appen säger det och ber om feedback
  /// (finskan, användarens beslut 2026-11-07; spanskan 2026-12-08).
  static const trial = ['fi', 'es'];

  /// När telefonens språk inte är färdigt (sedan 2026-11-01 engelska;
  /// grannspråken nedan får svenska).
  static const fallback = 'en';

  /// Grannspråk som läser svenska lättare än engelska, tills deras eget
  /// språk är färdigt.
  static const _neighbours = {'nb': 'sv', 'da': 'sv'};

  /// Namnen i språkvalet, på respektive språk.
  static const names = {
    'sv': 'Svenska',
    'en': 'English',
    'nb': 'Norsk',
    'da': 'Dansk',
    'fi': 'Suomi',
    'es': 'Español',
  };

  // Svenska tills inställningarna lästs in (use()); testerna utgår från det.
  static String _current = 'sv';
  static AppLocalizations _tr = lookupAppLocalizations(const Locale('sv'));

  /// Språkkoden som gäller ("sv", "en" …), för datum och klockslag.
  static String get current => _current;

  /// Valt språk ([chosen], tomt = telefonens) upplöst till ett färdigt.
  static String resolve(String? chosen, [Locale? system]) {
    if (chosen != null && ready.contains(chosen)) return chosen;
    final code =
        switch ((system ?? PlatformDispatcher.instance.locale).languageCode) {
          // Norska: bokmål för alla varianter.
          'no' || 'nn' => 'nb',
          final c => c,
        };
    if (ready.contains(code)) return code;
    final near = _neighbours[code];
    return near != null && ready.contains(near) ? near : fallback;
  }

  /// Byter språk i hela appen; Android får veta (notiserna i bakgrunden).
  static void use(String? chosen, [Locale? system]) {
    _current = resolve(chosen, system);
    _tr = lookupAppLocalizations(Locale(_current));
    _sync(_current);
  }

  /// Tvingar fram ett språk, även ett som inte är färdigt (skärmbilderna
  /// och testerna, SCREENSHOT_LANG), med [clock] (24 h om inget sägs).
  static void force(String code, {ClockFormat clock = ClockFormat.h24}) {
    _current = code;
    _tr = lookupAppLocalizations(Locale(code));
    Language.clock = clock;
  }

  /// Klockan på engelska (AppSettings.clock): som telefonen, 24 eller 12 h.
  /// Övriga språk har alltid 24 h.
  static ClockFormat clock = ClockFormat.system;

  /// 24-timmarsklocka just nu.
  static bool get use24 =>
      _current != 'en' ||
      switch (clock) {
        ClockFormat.h24 => true,
        ClockFormat.h12 => false,
        ClockFormat.system => PlatformDispatcher.instance.alwaysUse24HourFormat,
      };

  /// Sparar klockvalet i Android (notiserna och widgetarna, Lang.use24).
  static Future<void> syncClock(ClockFormat c) async {
    clock = c;
    try {
      await const MethodChannel('vader/rain').invokeMethod('saveSettings', {
        'klocka': switch (c) {
          ClockFormat.h24 => '24',
          ClockFormat.h12 => '12',
          ClockFormat.system => 'system',
        },
      });
    } on MissingPluginException {
      // Inte Android (testerna).
    } catch (_) {}
  }

  static Future<void> _sync(String code) async {
    try {
      await const MethodChannel('vader/rain')
          .invokeMethod('saveSettings', {'sprak': code});
    } on MissingPluginException {
      // Inte Android (testerna).
    } catch (_) {}
  }
}

/// Appens texter på det språk som gäller.
AppLocalizations get tr => Language._tr;

/// En temperatur för skärmläsaren med rätt böjning: "1 grad", "−1 grad",
/// "2 grader" (förut "1 grader").
String spokenDegrees(int n) => tr.degreesSpoken(n.abs(), '$n');

/// Ett tal med [digits] decimaler på språkets sätt ("2,5" eller "2.5").
String dec(num v, [int digits = 1]) => NumberFormat.decimalPatternDigits(
  locale: Language.current,
  decimalDigits: digits,
).format(v);

/// Klockslaget, "15:20" eller "3:20 PM" ([Language.use24]); på finska
/// "15.20" och "7.36" (punkt, ingen nolla först, som Kotlins Words.time).
/// Alla klockslag i appen går hit eller till [clockHour] och [Clock.hours].
String hhmm(DateTime t) => _nbsp(
  DateFormat(
    !Language.use24
        ? 'h:mm a'
        : Language.current == 'fi'
        ? 'H.mm'
        : 'HH:mm',
  ).format(t),
);

/// Veckodagen förkortad, "mån", "Mon", "ons": utan punkten som norska och
/// danska får av intl ("ons.", "tirs."), så att dygnslistans "ons 11/11"
/// ryms på en rad (2026-11-07).
String shortWeekday(DateTime t) =>
    DateFormat('EEE', Language.current).format(t).replaceAll('.', '');

/// Veckodagen inne i en mening, "på måndag": "måndag", "Monday", på finska
/// "maanantaina" (intl ger grundformen "maanantai"; Androids "EEEE" ger
/// redan "maanantaina", som varningarnas tider i notisen), på spanska med
/// artikeln, "el lunes" (weekdayInSentence, weekday_in i Android).
String weekdayIn(DateTime t) {
  final day = DateFormat('EEEE', Language.current).format(t);
  return tr.weekdayInSentence(
    Language.current == 'fi' && !day.endsWith('na') ? '${day}na' : day,
  );
}

/// Dag och månad i dygnslistan: "11/11" (svenska, engelska, danska), på
/// finska och norska "11.11." (aldrig snedstreck i Finland, testare
/// 2026-11-08; punkt är Språkrådets norm i Norge, användarens val
/// 2026-11-08).
String shortDate(DateTime t) => DateFormat(
  const {'fi', 'nb'}.contains(Language.current) ? 'd.M.' : 'd/M',
  Language.current,
).format(t);

/// Dag och månad utskrivna: "8 november", på norska, danska och finska med
/// punkt efter dagen ("8. november", "8. marraskuuta"), på spanska "8 de
/// noviembre".
String longDate(DateTime t) => DateFormat(switch (Language.current) {
  'nb' || 'da' || 'fi' => 'd. MMMM',
  'es' => "d 'de' MMMM",
  _ => 'd MMMM',
}, Language.current).format(t);

/// Hårt mellanslag före AM/PM, så att "4 PM" aldrig delas på två rader.
String _nbsp(String s) => s.replaceAll(' ', '\u00A0');

/// Timmen i en mening: "15" (svenska "kl. 15"), "15:00" eller "3 PM".
/// Engelska med 24 timmar som övriga klockslag, "04:00": förut stod "4:00"
/// och "09:00" på samma skärm (AI-testrundan 2026-11-29).
String clockHour(int h) => !Language.use24
    ? _nbsp(DateFormat('h a').format(DateTime(2000, 1, 1, h)))
    : Language.current == 'en'
    ? hhmm(DateTime(2000, 1, 1, h))
    : tr.clockHour(h);

/// Som DateFormat för klockslag, så att `_clock.format(t)` fungerar som förut.
class Clock {
  const Clock() : _hours = false;

  /// Bara timmen, för timraderna: "15" eller "3 PM".
  const Clock.hours() : _hours = true;

  final bool _hours;

  String format(DateTime t) => _hours
      ? _nbsp(DateFormat(Language.use24 ? 'HH' : 'h a').format(t))
      : hhmm(t);
}
