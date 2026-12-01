import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/changelog.dart';
import 'package:vader/ui/whats_new.dart';

ChangeEntry v(String version) => ChangeEntry(version, null, const []);

void main() {
  test('tacket till testarna kommer med 2.0.0, bara i testarnas bygge', () {
    expect(thankTesters([v('2.0.0')], tester: true), isTrue);
    expect(thankTesters([v('2.0.1'), v('2.0.0')], tester: true), isTrue);
    expect(thankTesters([v('2.0.0')], tester: false), isFalse);
    expect(thankTesters([v('2.0.1')], tester: true), isFalse);
    expect(thankTesters([v('1.9.5-alpha')], tester: true), isFalse);
  });
}
