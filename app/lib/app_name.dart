import 'data/language.dart';

/// Namnet användaren ser, i appens egna texter: "Himla" är varumärket på
/// alla språk, ordet för väder översätts (Himla Väder, Himla Weather, Himla
/// Vær, Himla Vejr, Himla Sää; nyckeln appName i lib/l10n). Namnet under
/// ikonen är app_name i android/app/src/main/res/values*/strings.xml och
/// följer telefonens språk; det läggs in för ett språk först när språket är
/// färdigt (TODO.md, Språk). iPhone: ios/Runner/Info.plist. Paketnamnet
/// (com.himlaweather.app) är fast och ändras inte med namnet.
String get appName => tr.appName;

/// Upphovsraden längst ner och på sidan Om appen.
const appCopyright = '© 2026 Mikael Sjösten';
