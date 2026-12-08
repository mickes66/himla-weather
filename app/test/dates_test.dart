import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/data/language.dart';

void main() {
  setUpAll(() => initializeDateFormatting());
  tearDown(() => Language.force('sv'));

  // Dygnslistans datum: snedstreck på svenska, engelska och danska, punkt
  // på finska och norska (2026-11-08). Klockslaget med punkt på finska.
  test('kort datum och klockslag per språk', () {
    final t = DateTime(2026, 11, 9, 7, 36);
    final want = {
      'sv': ('9/11', '07:36', 'måndag'),
      'en': ('9/11', '07:36', 'Monday'),
      'da': ('9/11', '07:36', 'mandag'),
      'nb': ('9.11.', '07:36', 'mandag'),
      'fi': ('9.11.', '7.36', 'maanantaina'),
      'es': ('9/11', '07:36', 'el lunes'),
    };
    for (final MapEntry(key: lang, value: (date, clock, day)) in want.entries) {
      Language.force(lang);
      expect(shortDate(t), date, reason: lang);
      expect(hhmm(t), clock, reason: lang);
      expect(weekdayIn(t), day, reason: lang);
    }
  });

  // Engelska: samma "04:00" i meningarna som i övriga klockslag (förut
  // "4:00" och "09:00" på samma skärm, AI-testrundan 2026-11-29).
  test('timmen i en mening per språk', () {
    final want = {
      'sv': '4',
      'en': '04:00',
      'da': '4',
      'nb': '4',
      'fi': '4',
      'es': 'las 4:00',
    };
    for (final MapEntry(key: lang, value: hour) in want.entries) {
      Language.force(lang);
      expect(clockHour(4), hour, reason: lang);
    }
    // Spanskan har artikeln med, och klockan ett i singular.
    Language.force('es');
    expect(clockHour(1), 'la 1:00');
    expect(tr.whenNight(clockHour(1)), 'esta madrugada hacia la 1:00');
    Language.force('en', clock: ClockFormat.h12);
    expect(clockHour(16), '4\u00A0PM');
  });

  test('långt datum: punkt på norska, danska och finska, "de" på spanska', () {
    final t = DateTime(2026, 11, 8);
    final want = {
      'sv': '8 november',
      'nb': '8. november',
      'da': '8. november',
      'fi': '8. marraskuuta',
      'es': '8 de noviembre',
    };
    for (final MapEntry(key: lang, value: text) in want.entries) {
      Language.force(lang);
      expect(longDate(t), text, reason: lang);
    }
  });
}
