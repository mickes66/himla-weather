import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Länderna appen har högtider och däckregler för (TODO.md, Högtider och
/// däcktips efter land). Språket väljer bara orden: en dansk i Sverige kan
/// ha appen på danska med svenska högtider.
enum Country { se, no, dk, fi }

/// Landskoden från ortnamnstjänsten eller telefonen ("SE", "no" …) som ett
/// av appens länder, eller null. Åland (AX) räknas som Finland och Svalbard
/// (SJ) som Norge.
Country? countryFromCode(String? code) => switch (code?.toLowerCase()) {
  'se' => Country.se,
  'no' || 'sj' => Country.no,
  'dk' => Country.dk,
  'fi' || 'ax' => Country.fi,
  _ => null,
};

/// Kalendern i ett land utanför de fyra (dagens extra): västerländsk (jul,
/// påsk, nyår och alla hjärtans dag), ortodox (samma men påsken efter den
/// julianska kalendern) eller bara nyår (länder där jul och påsk inte är
/// stora helger, eller där julen firas 7 januari).
enum GeneralCalendar { western, orthodox, newYear }

/// Länder där julen 24–25 december och den västliga påsken är stora helger:
/// resten av Europa, Amerika, Oceanien, Filippinerna och Sydafrika.
const _western = {
  'ad', 'at', 'be', 'ch', 'cz', 'de', 'ee', 'es', 'fo', 'fr', 'gb', 'gl', //
  'hr', 'hu', 'ie', 'is', 'it', 'li', 'lt', 'lu', 'lv', 'mc', 'mt', 'nl', //
  'pl', 'pt', 'si', 'sk', 'sm', 'va', //
  'us', 'ca', 'mx', 'gt', 'cr', 'pa', 'cu', 'do', 'pr', 'co', 've', 'ec', //
  'pe', 'bo', 'br', 'py', 'uy', 'ar', 'cl', //
  'au', 'nz', 'ph', 'za',
};

/// Jul 25 december men ortodox påsk (Ukraina sedan 2023).
const _orthodox = {'gr', 'cy', 'ro', 'bg', 'ua', 'md'};

/// Kalendern för en landskod utanför de fyra; okänt land: västerländsk
/// (appens användare finns mest i Europa).
GeneralCalendar generalCalendar(String? code) {
  final c = code?.toLowerCase();
  if (c == null || _western.contains(c)) return GeneralCalendar.western;
  if (_orthodox.contains(c)) return GeneralCalendar.orthodox;
  return GeneralCalendar.newYear;
}

/// Däckreglerna skiljer sig inom Norge: i Nordland, Troms och Finnmark får
/// dubbdäcken (piggdekk) sitta på 16 oktober–30 april.
enum TyreRegion { se, no, noNorth, dk, fi }

/// Nordland börjar ungefär vid 65° N (Bindal); de få orterna nära gränsen
/// mot Trøndelag kan hamna fel.
const northNorwayLat = 65.0;

/// Landet där man är: från telefonens senaste position (landskoden från
/// ortnamnstjänsten, se place.dart), annars telefonens region (Inställningar
/// → Språk och region). Positionens land sparas, så att det gäller även när
/// en sparad plats visas.
class HomeCountry {
  const HomeCountry({this.code, this.lat, this.region});

  /// Positionens landskod ("se", "de" …), null om den inte är känd.
  final String? code;

  /// Positionens breddgrad (norra Norge).
  final double? lat;

  /// Telefonens region ("SE"), när positionens land saknas.
  final String? region;

  static final notifier = ValueNotifier<HomeCountry>(const HomeCountry());
  static HomeCountry get current => notifier.value;

  /// Landet där man är, eller null om det inte är ett av appens länder.
  /// Positionen i ett annat land (en resa) ger telefonens region: en svensk
  /// i Spanien får de svenska högtiderna.
  Country? get country => countryFromCode(code) ?? countryFromCode(region);

  /// Kommer landet från positionen (inte telefonens region)?
  bool get fromPosition => countryFromCode(code) != null;

  /// Positionen är utanför Norden men telefonens region nordisk: landet
  /// ovan är regionens (en svensk på resa, eller som bor utomlands).
  bool get abroad =>
      code != null &&
      countryFromCode(code) == null &&
      countryFromCode(region) != null;

  /// Landskoden när landet inte är ett av de fyra ("nl"), annars null.
  String? get otherCode =>
      country != null ? null : (code ?? region)?.toLowerCase();

  /// Kalendern när landet inte är ett av de fyra (positionen och telefonens
  /// region är något annat), annars null.
  GeneralCalendar? get general =>
      country != null ? null : generalCalendar(code ?? region);

  /// Däckreglerna som gäller där man är, eller null (ett annat land:
  /// däcktipset utan regler, inga påminnelser). Här gäller positionen även
  /// utanför Norden: en svensk i Tyskland ska inte få de svenska reglerna.
  TyreRegion? get tyres =>
      switch (code != null ? countryFromCode(code) : countryFromCode(region)) {
        Country.se => TyreRegion.se,
        Country.no =>
          code != null && (lat ?? 0) >= northNorwayLat
              ? TyreRegion.noNorth
              : TyreRegion.no,
        Country.dk => TyreRegion.dk,
        Country.fi => TyreRegion.fi,
        null => null,
      };

  static Future<void> load() async {
    String? code;
    double? lat;
    try {
      final prefs = await SharedPreferences.getInstance();
      code = prefs.getString('land.kod');
      lat = prefs.getDouble('land.lat');
    } catch (_) {}
    notifier.value = HomeCountry(
      code: code,
      lat: lat,
      region: PlatformDispatcher.instance.locale.countryCode,
    );
    await _sync();
  }

  /// Positionens land, från ortnamnstjänsten.
  static Future<void> update(String code, double lat) async {
    final c = code.toLowerCase();
    final old = current;
    if (old.code == c && old.lat == lat) return;
    notifier.value = HomeCountry(code: c, lat: lat, region: old.region);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('land.kod', c);
      await prefs.setDouble('land.lat', lat);
    } catch (_) {}
    if (old.tyres != current.tyres) await _sync();
  }

  /// Däckreglerna till Android (påminnelsen i bakgrunden, RainCheck.kt):
  /// "se", "no", "noNorth", "dk", "fi" eller tomt (inget av länderna).
  static Future<void> _sync() async {
    try {
      await const MethodChannel('vader/rain')
          .invokeMethod('saveSettings', {'land': current.tyres?.name ?? ''});
    } on MissingPluginException {
      // Inte Android (testerna).
    } catch (_) {}
  }
}

final _names = <String, String?>{};

/// Landets namn på språket [lang] ("Nederländerna", "Netherlands"), från
/// Android (Locale.getDisplayCountry, finns utan nät), eller null.
Future<String?> countryDisplayName(String code, String lang) async {
  final key = '$lang:$code';
  if (_names.containsKey(key)) return _names[key];
  String? name;
  try {
    name = await const MethodChannel('vader/position')
        .invokeMethod<String>('countryName', {'code': code, 'lang': lang});
  } on MissingPluginException {
    // Inte Android (testerna).
  } catch (_) {}
  return _names[key] = name;
}
