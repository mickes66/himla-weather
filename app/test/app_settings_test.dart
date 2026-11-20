import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/app_settings.dart';
import 'package:vader/data/language.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Language.force('sv'));

  // 2026-11-07: "Som telefonen" togs bort. Första gången sparas telefonens
  // språk (testmiljön: engelska) som valet; ett sparat val står kvar.
  test('språket väljs efter telefonen första gången och sparas', () async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('set.language'), Language.resolve(null));
    expect(AppSettings.current.language, Language.resolve(null));
  });

  test('ett sparat språk står kvar', () async {
    SharedPreferences.setMockInitialValues({'set.language': 'da'});
    await AppSettings.load();
    expect(AppSettings.current.language, 'da');
    expect(Language.current, 'da');
  });
}
