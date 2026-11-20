import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/app_update.dart';

void main() {
  test('versionen tas ur APK:ns namn i testarnas mapp', () {
    expect(
      versionFromNames(['version.json', 'himla-vader-1.3.3-alpha.apk']),
      '1.3.3-alpha',
    );
    expect(versionFromNames(['himla-vader-1.3.3-alpha.apk.tmp']), isNull);
    expect(versionFromNames(['annat.apk']), isNull);
  });

  test('rutan om en ny version kommer igen efter en halvtimme, tills appen är uppdaterad', () async {
    SharedPreferences.setMockInitialValues({});
    const v = NewVersion('1.8.1-alpha');
    final t = DateTime(2026, 11, 9, 17);
    expect(await shouldAnnounce(v, now: t), isTrue);
    // "Senare" och appen öppnas igen strax efter: inte nu.
    expect(
      await shouldAnnounce(v, now: t.add(const Duration(minutes: 10))),
      isFalse,
    );
    // Efter bilresan: igen (inte först nästa dygn).
    expect(
      await shouldAnnounce(v, now: t.add(const Duration(minutes: 31))),
      isTrue,
    );
    // En ännu nyare version visas direkt.
    expect(
      await shouldAnnounce(
        const NewVersion('1.8.2-alpha'),
        now: t.add(const Duration(minutes: 32)),
      ),
      isTrue,
    );
  });
}
