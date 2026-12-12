/// Himla Väders egen server (Cloudflare Worker, `worker/` i repot): MET:s
/// nowcast, Trafikverkets väglag, ortnamn och grannländernas moln går via
/// den, så att svaren cachas för alla i samma ruta och nycklarna inte ligger
/// i appen; feedbacken skickas som mejl därifrån. Open-Meteo och SMHI
/// hämtar appen själv.
///
/// Adressen står inte i koden utan läggs till när appen byggs
/// (`--dart-define=API_HOST=api.himlaweather.com`, som byggskripten i
/// scripts/ gör; F-Droid i sitt byggrecept). Servern är bara till för Himla
/// Väder: en fork som byggs rakt av får ingen server, och det som går via
/// den (radarn i Norden, väglaget, varningarna utanför Sverige, molnen,
/// ortnamnen, feedbacken) uteblir tills man sätter upp en egen (README).
/// Gradle läser samma värde till BuildConfig.API_HOST för Kotlin-delarna.
library;

const apiHost = String.fromEnvironment('API_HOST');

/// Kännetecknet servern känner igen appen på; samma som Kotlin-delarna
/// skickar (Api.kt).
const apiUserAgent = 'HimlaVader/1.0 https://himlaweather.com';

/// Ingen server i det här bygget (API_HOST saknas).
class NoServer implements Exception {
  const NoServer();
}

/// Adressen på servern; kastar [NoServer] om bygget saknar den, så att
/// anropen faller tillbaka som när nätet inte svarar.
Uri apiUri(String path, [Map<String, String>? query]) {
  if (apiHost.isEmpty) throw const NoServer();
  return Uri.https(apiHost, path, query);
}

/// Huvudena till servern: kännetecknet plus [extra].
Map<String, String> apiHeaders([Map<String, String> extra = const {}]) => {
  'User-Agent': apiUserAgent,
  ...extra,
};
