import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/places.dart';

const hem = SavedPlace('Hem', 59.37, 16.51);
const stugan = SavedPlace('Stugan', 60.10, 15.20);
const jobb = SavedPlace('Jobb', 59.33, 18.07);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Places.notifier.value = const Places([], null);
  });

  test('spara visar platsen, samma plats sparas inte två gånger', () async {
    await Places.now.add(hem);
    await Places.now.add(stugan);
    expect(Places.now.saved.map((p) => p.name), ['Hem', 'Stugan']);
    expect(Places.now.current?.name, 'Stugan');
    await Places.now.add(const SavedPlace('Eskilstuna', 59.371, 16.509));
    expect(Places.now.saved.length, 2);
    expect(Places.now.current?.name, 'Hem');
  });

  test('ta bort håller rätt plats vald', () async {
    await Places.now.add(hem);
    await Places.now.add(stugan);
    await Places.now.add(jobb); // Jobb vald (index 2)
    await Places.now.remove(0);
    expect(Places.now.current?.name, 'Jobb');
    await Places.now.remove(1); // den valda tas bort: min position
    expect(Places.now.selected, isNull);
    expect(Places.now.saved.map((p) => p.name), ['Stugan']);
  });

  test('döp om och läs tillbaka efter omstart', () async {
    await Places.now.add(hem);
    await Places.now.rename(0, 'Lägenheten');
    await Places.now.select(null);
    Places.notifier.value = const Places([], null);
    await Places.load();
    expect(Places.now.saved.single.name, 'Lägenheten');
    expect(Places.now.selected, isNull);
  });

  test('ångra lägger tillbaka platsen på samma ställe', () async {
    await Places.now.add(hem);
    await Places.now.add(stugan);
    await Places.now.add(jobb);
    await Places.now.select(1);
    await Places.now.remove(1);
    await Places.now.restore(1, stugan, wasShown: true);
    expect(Places.now.saved.map((p) => p.name), ['Hem', 'Stugan', 'Jobb']);
    expect(Places.now.current?.name, 'Stugan');
  });

  // Ett fel hos ortsökningen är inte samma sak som "ingen ort": "London"
  // såg ut att inte finnas när tjänsten inte svarade (AI-testrundan).
  test('sökningen skiljer på fel och inga träffar', () async {
    Future<List<SavedPlace>?> search(int status, String body) =>
        http.runWithClient(
          () => searchPlaces('London'),
          () => MockClient((_) async => http.Response(body, status)),
        );
    expect(await search(429, ''), isNull);
    expect(await search(200, '{}'), isEmpty);
    final found = await search(
      200,
      '{"results":[{"name":"London","latitude":51.5,"longitude":-0.13,'
      '"admin1":"England","country":"United Kingdom"}]}',
    );
    expect(found!.single.name, 'London');
    expect(found.single.detail, 'England, United Kingdom');
  });
}
