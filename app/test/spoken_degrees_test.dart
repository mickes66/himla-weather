import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/language.dart';

/// Skärmläsaren sa "1 grader" (AI-testrundan 2026-11-29).
void main() {
  tearDown(() => Language.force('sv'));

  test('grader med rätt böjning på alla språk', () {
    for (final (lang, one, minusOne, two) in [
      ('sv', '1 grad', '-1 grad', '2 grader'),
      ('en', '1 degree', '-1 degree', '2 degrees'),
      ('nb', '1 grad', '-1 grad', '2 grader'),
      ('da', '1 grad', '-1 grad', '2 grader'),
      ('fi', '1 aste', '-1 aste', '2 astetta'),
      ('es', '1 grado', '-1 grado', '2 grados'),
    ]) {
      Language.force(lang);
      expect(spokenDegrees(1), one, reason: lang);
      expect(spokenDegrees(-1), minusOne, reason: lang);
      expect(spokenDegrees(2), two, reason: lang);
      expect(spokenDegrees(0), isNot(one), reason: lang);
    }
  });
}
