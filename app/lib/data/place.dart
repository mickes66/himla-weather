import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'open_meteo.dart' show coarse;
import 'language.dart';

const _channel = MethodChannel('vader/position');

/// Ortnamnet för en position på appens språk ("Göteborg" eller "Gothenburg",
/// i de stora städerna stadsområdet: "Hisingen", se osmPlaceName): från
/// OpenStreetMaps Nominatim via appens server, som sparar svaret så att
/// Nominatims gräns räcker. Telefonens egen tjänst (Androids Geocoder) bara
/// när servern inte svarar: Googles minsta ort är ofta en liten stadsdel
/// ("Tuve" vid Hisings Backa, "Solhem" i Mölndal), och med en position som
/// är ungefärlig på ett par kilometer blev det ofta grannens (en testare
/// 2026-11-20). Sparas per avrundad position och språk, så att samma plats
/// bara slås upp en gång. null om det inte går.
Future<String?> placeName(double lat, double lon) async {
  final lang = Language.current;
  // "ort3": sparade namn från före 1.9.1 kan vara Googles små stadsdelar
  // (och från före 1.6.1 kommunen eller länet); de slås upp en gång till.
  final key = lang == 'sv'
      ? 'ort3:${coarse(lat)},${coarse(lon)}'
      : 'ort3:$lang:${coarse(lat)},${coarse(lon)}';
  final prefs = await SharedPreferences.getInstance();
  final cached = prefs.getString(key);
  if (cached != null && !isRegion(cached)) return shortPlaceName(cached);
  final (osmName, country) = await _nominatim(lat, lon, lang);
  if (osmName != null && osmName.isNotEmpty) {
    await _saveCountry(prefs, lat, lon, country);
    await prefs.setString(key, osmName);
    return shortPlaceName(osmName);
  }
  // Servern svarade inte: telefonens tjänst, men namnet sparas inte, så att
  // nästa gång frågar servern igen.
  String? name;
  try {
    // Med tidsgräns: microG:s Geocoder (LineageOS utan Google) svarade
    // aldrig, och appen visade "Din plats" för alltid (2026-11-10).
    final m = await _channel
        .invokeMapMethod<String, dynamic>('placeName', {
          'lat': coarse(lat),
          'lon': coarse(lon),
          'lang': lang,
        })
        .timeout(const Duration(seconds: 8));
    name = m?['name'] as String?;
    await _saveCountry(prefs, lat, lon, m?['country'] as String?);
  } on MissingPluginException {
    // iPhone: inte byggt än
  } on PlatformException {
    // tjänsten svarade inte
  } on TimeoutException {
    // tjänsten svarade inte i tid
  }
  if (name == null || name.isEmpty || isRegion(name)) return null;
  return shortPlaceName(name);
}

/// Städerna där OpenStreetMaps city_district är kommunens stadsområden,
/// stora nog för en position som är ungefärlig på ett par kilometer
/// (Göteborgs fyra, Stockholms stadsdelsområden, Malmös fem), på appens
/// språk. Inte andra städer: Linköping har kyrkodistrikt där
/// ("Linköpings domkyrkodistrikt"), Umeå "Centrala stan" (2026-11-20).
const _districtCities = {
  'G\u00f6teborg',
  'Gothenburg',
  'Stockholm',
  'Tukholma',
  'Malm\u00f6',
  'Malm\u00f8',
};

/// Ortnamnet ur Nominatims adress: stadsområdet i Göteborg, Stockholm och
/// Malmö ("Hisingen", "Södermalm", "Norra Malmö"), annars staden, byn eller
/// kommunen ("Mölndal", "Ärla"), sist [fallback] (svarets namn).
String? osmPlaceName(Map<String, dynamic> address, {String? fallback}) {
  final city = address['city'] as String?;
  final district = address['city_district'] as String?;
  if (city != null &&
      district != null &&
      address['country_code'] == 'se' &&
      _districtCities.contains(city)) {
    return districtName(district, city);
  }
  return (address['city'] ??
          address['town'] ??
          address['village'] ??
          address['municipality'] ??
          fallback)
      as String?;
}

/// Stadsområdets namn som ett ortnamn: väderstrecken och centrum med
/// stadens namn ("Norr" ensamt ser ut som ett fel), Stockholms
/// "Södermalms stadsdelsområde" som "Södermalm", resten som det står.
String districtName(String district, String city) {
  final d = district.trim();
  switch (d.toLowerCase()) {
    case 'norr':
      return tr.placeNorth(city);
    case 's\u00f6der':
      return tr.placeSouth(city);
    case '\u00f6ster':
      return tr.placeEast(city);
    case 'v\u00e4ster':
      return tr.placeWest(city);
    case 'nordost':
      return tr.placeNorthEast(city);
    case 'nordv\u00e4st':
      return tr.placeNorthWest(city);
    case 'sydost':
      return tr.placeSouthEast(city);
    case 'sydv\u00e4st':
      return tr.placeSouthWest(city);
    case 'centrum':
    case 'innerstaden':
      return tr.placeCentre(city);
  }
  const suffix = ' stadsdelsomr\u00e5de';
  if (d.endsWith(suffix)) {
    // Genitiv-s bort: "Kungsholmens" → "Kungsholmen". Inget av Stockholms
    // stadsdelsområden slutar på s på riktigt.
    final base = d.substring(0, d.length - suffix.length);
    return base.endsWith('s') ? base.substring(0, base.length - 1) : base;
  }
  return d;
}

/// Ett län eller en region, inte en ort: "Södermanlands län",
/// "Västra Götaland County", "Region Skåne".
bool isRegion(String name) {
  final n = name.trim();
  // ' l\u00e4n' = ' län' (ett mönster, ingen text i appen).
  return n.endsWith(' l\u00e4n') ||
      n.endsWith(' County') ||
      n.startsWith('Region ');
}

/// Ortnamn som slutar på s på riktigt (inte genitiv som "Stockholms kommun").
const _endsWithS = {
  'Bengtsfors',
  'Bollnäs',
  'Borås',
  'Degerfors',
  'Grums',
  'Hofors',
  'Höganäs',
  'Kramfors',
  'Mönsterås',
  'Robertsfors',
  'Sotenäs',
  'Vännäs',
  'Västerås',
};

/// "Eskilstuna kommun" → "Eskilstuna", "Stockholms kommun" → "Stockholm",
/// "Västerås stad" → "Västerås", "Eskilstuna Municipality" → "Eskilstuna":
/// telefonens adresstjänst och Nominatim ger kommunen när positionen ligger
/// utanför en ort.
String shortPlaceName(String name) {
  final english = RegExp(r'^(.+?) Municipality$').firstMatch(name.trim());
  if (english != null) return english.group(1)!;
  final m = RegExp(r'^(.+?) (kommun|stad|Stad)$').firstMatch(name.trim());
  if (m == null) return name;
  final base = m.group(1)!;
  if (base == 'Falu') return 'Falun';
  if (base.endsWith('s') && !_endsWithS.contains(base)) {
    return base.substring(0, base.length - 1);
  }
  return base;
}

String _countryKey(double lat, double lon) =>
    'land:${coarse(lat)},${coarse(lon)}';

Future<void> _saveCountry(
  SharedPreferences prefs,
  double lat,
  double lon,
  String? code,
) async {
  if (code != null && code.isNotEmpty) {
    await prefs.setString(_countryKey(lat, lon), code.toLowerCase());
  }
}

/// Landskoden ("se", "de" …) för en position, från samma tjänster som
/// ortnamnet (telefonens Geocoder, annars OpenStreetMap via appens server),
/// för högtiderna och däckreglerna (country.dart). Sparas per avrundad
/// position; placeName sparar den också när den slår upp ett namn. null om
/// det inte går (inget nät, mitt ute på havet).
Future<String?> placeCountry(double lat, double lon) async {
  final prefs = await SharedPreferences.getInstance();
  final cached = prefs.getString(_countryKey(lat, lon));
  if (cached != null) return cached;
  String? code;
  try {
    final m = await _channel
        .invokeMapMethod<String, dynamic>('placeName', {
          'lat': coarse(lat),
          'lon': coarse(lon),
          'lang': Language.current,
        })
        .timeout(const Duration(seconds: 8));
    code = m?['country'] as String?;
  } on MissingPluginException {
    // iPhone: inte byggt än
  } on PlatformException {
    // tjänsten svarade inte
  } on TimeoutException {
    // tjänsten svarade inte i tid: OpenStreetMap nedan
  }
  if (code == null || code.isEmpty) {
    code = (await _nominatim(lat, lon, Language.current)).$2;
  }
  await _saveCountry(prefs, lat, lon, code);
  return code?.toLowerCase();
}

/// Ortnamnet och landskoden ur Nominatim, eller null.
Future<(String?, String?)> _nominatim(
  double lat,
  double lon,
  String lang,
) async {
  try {
    final response = await http
        .get(
          // Nominatims reverse (zoom 14, appens språk) via appens server,
          // som cachar svaret: Nominatim tillåter ett anrop i sekunden för
          // hela appen. Äldre server utan lang svarar på svenska.
          apiUri('/v1/place', {
            'lat': '${coarse(lat)}',
            'lon': '${coarse(lon)}',
            if (lang != 'sv') 'lang': lang,
          }),
          headers: apiHeaders(),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) return (null, null);
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final a = (json['address'] as Map?)?.cast<String, dynamic>() ?? {};
    final name = osmPlaceName(a, fallback: json['name'] as String?);
    return (name, a['country_code'] as String?);
  } catch (_) {
    return (null, null);
  }
}
