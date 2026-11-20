import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'open_meteo.dart' show coarse;
import 'language.dart';

const _channel = MethodChannel('vader/position');

/// Ortnamnet för en position (stadsnivå, på appens språk: "Göteborg" eller
/// "Gothenburg"): från telefonens egen tjänst (Androids Geocoder), och bara
/// om telefonen saknar den eller inte har någon ort från OpenStreetMaps
/// Nominatim (på bynivå: "Ärla"), vars villkor inte
/// tål många användare. Sparas per avrundad position och språk, så att samma
/// plats bara slås upp en gång. null om det inte går.
Future<String?> placeName(double lat, double lon) async {
  final lang = Language.current;
  // "ort2": sparade namn från före 1.6.1 kan vara kommunen i stället för
  // byn (OpenStreetMap på stadsnivå gav "Eskilstuna" i Ärla) eller länet;
  // de slås upp en gång till.
  final key = lang == 'sv'
      ? 'ort2:${coarse(lat)},${coarse(lon)}'
      : 'ort2:$lang:${coarse(lat)},${coarse(lon)}';
  final prefs = await SharedPreferences.getInstance();
  final cached = prefs.getString(key);
  if (cached != null && !isRegion(cached)) return shortPlaceName(cached);
  String? name;
  var present = false;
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
    present = m?['present'] == true;
    name = m?['name'] as String?;
    await _saveCountry(prefs, lat, lon, m?['country'] as String?);
  } on MissingPluginException {
    // iPhone: inte byggt än
  } on PlatformException {
    // tjänsten svarade inte
  } on TimeoutException {
    // tjänsten svarade inte i tid: OpenStreetMap nedan
  }
  // Utan ort från telefonen (eller bara länet, från appar före 1.6.1):
  // OpenStreetMap.
  if (!present || name == null || isRegion(name)) {
    final (osmName, country) = await _nominatim(lat, lon, lang);
    name = osmName ?? name;
    await _saveCountry(prefs, lat, lon, country);
  }
  if (name != null && name.isNotEmpty) await prefs.setString(key, name);
  return name == null ? null : shortPlaceName(name);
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
          Uri.https(apiHost, '/v1/place', {
            'lat': '${coarse(lat)}',
            'lon': '${coarse(lon)}',
            if (lang != 'sv') 'lang': lang,
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) return (null, null);
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final a = (json['address'] as Map?)?.cast<String, dynamic>() ?? {};
    final name =
        (a['city'] ??
                a['town'] ??
                a['village'] ??
                a['municipality'] ??
                json['name'])
            as String?;
    return (name, a['country_code'] as String?);
  } catch (_) {
    return (null, null);
  }
}
