import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/api.dart';

void main() {
  // Testerna byggs utan --dart-define=API_HOST, som en fork rakt av.
  test('utan API_HOST finns ingen server, anropen faller tillbaka', () {
    expect(apiHost, isEmpty);
    expect(() => apiUri('/v1/place'), throwsA(isA<NoServer>()));
  });

  test('huvudena har kännetecknet och behåller de egna', () {
    final h = apiHeaders({'If-Modified-Since': 'igår'});
    expect(h['User-Agent'], startsWith('HimlaVader/'));
    expect(h['If-Modified-Since'], 'igår');
  });
}
