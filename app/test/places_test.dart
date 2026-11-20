import 'package:flutter_test/flutter_test.dart';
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
}
