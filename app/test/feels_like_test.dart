import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/blend.dart';

void main() {
  test('blåsten kyler när det är kallt', () {
    // SMHI:s tabell: 0° och 5 m/s känns som ungefär −5°.
    expect(feelsLike(0, 5, 90), closeTo(-4.9, 0.1));
  });

  test('stilla luft eller milt väder: som termometern', () {
    expect(feelsLike(0, 1, 90), 0);
    expect(feelsLike(15, 10, 60), 15);
  });

  test('fukten värmer när det är hett', () {
    // NOAA:s tabell: 30 °C (86 °F) och 70 % ger runt 35 °C.
    expect(feelsLike(30, 2, 70), closeTo(35, 1));
    expect(feelsLike(30, 2, null), 30);
  });
}
