import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app_info.dart';

/// Testarnas mapp med APK:n (`himla-vader-<version>.apk`), som öppnas med
/// Hämta, och mappens innehåll som JSON (`{"metadata": {"contents":
/// [{"name": …}]}}`), som appen läser versionen ur. Båda ges bara när
/// testarnas version byggs (`--dart-define=TESTER_UPDATE_URL=…` och
/// `TESTER_UPDATE_API=…`) och finns inte i källkoden; utan dem (GitHub,
/// F-Droid, Play) letar appen aldrig efter nya versioner.
const updateFolder = String.fromEnvironment('TESTER_UPDATE_URL');
const updateListing = String.fromEnvironment('TESTER_UPDATE_API');

/// Testarnas bygge, med egen koll efter nya versioner.
const testerBuild = updateFolder != '' && updateListing != '';

/// En nyare version i testarnas mapp.
class NewVersion {
  const NewVersion(this.version);

  /// "1.3.0-alpha".
  final String version;
}

const _key = 'uppdatering';

/// Kollar om testarnas mapp har en nyare version än appen (högst var sjätte
/// timme, svaret sparas däremellan); null om inte, om det inte går eller
/// utanför testarnas bygge.
Future<NewVersion?> checkForUpdate() async {
  if (!testerBuild) return null;
  final current = await appVersion();
  if (current == null) return null;
  final prefs = await SharedPreferences.getInstance();
  var latest = prefs.getString(_key);
  final at = DateTime.tryParse(prefs.getString('$_key.tid') ?? '');
  if (at == null || DateTime.now().difference(at) > const Duration(hours: 6)) {
    final fetched = await _latestVersion();
    if (fetched != null) {
      latest = fetched;
      await prefs.setString(_key, fetched);
      await prefs.setString('$_key.tid', DateTime.now().toIso8601String());
    }
  }
  return latest != null && isNewer(latest, current) ? NewVersion(latest) : null;
}

/// Versionen i namnet på mappens APK (himla-vader-1.3.0-alpha.apk), ur
/// mappens innehåll ([updateListing]).
Future<String?> _latestVersion() async {
  try {
    final response = await http
        .get(Uri.parse(updateListing))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return null;
    final folder =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final files = (folder['metadata']?['contents'] as List?) ?? const [];
    return versionFromNames(
      files.cast<Map<String, dynamic>>().map((f) => '${f['name']}'),
    );
  } catch (_) {
    return null;
  }
}

/// Versionen ur första filnamnet som ser ut som `himla-vader-<version>.apk`.
String? versionFromNames(Iterable<String> names) {
  final apk = RegExp(r'^himla-vader-(.+)\.apk$');
  for (final name in names) {
    final m = apk.firstMatch(name);
    if (m != null) return m.group(1);
  }
  return null;
}

/// Hur länge rutan om en ny version håller sig borta efter "Senare".
const announceAgainAfter = Duration(minutes: 30);

/// Ska rutan om [v] visas nu? Varje gång appen öppnas tills den är
/// uppdaterad (en testare tryckte "Senare" i bilen och fick den sedan inte
/// igen, 2026-11-09), men inte igen inom [announceAgainAfter], så att den
/// inte kommer vid varje växling mellan appar. Sparar visningen.
Future<bool> shouldAnnounce(NewVersion v, {DateTime? now}) async {
  final prefs = await SharedPreferences.getInstance();
  final time = now ?? DateTime.now();
  final shown = prefs.getString('$_key.visad')?.split('|');
  if (shown != null && shown.length == 2 && shown[0] == v.version) {
    final at = DateTime.tryParse(shown[1]);
    if (at != null && time.difference(at) < announceAgainAfter) {
      return false;
    }
  }
  await prefs.setString(
    '$_key.visad',
    '${v.version}|${time.toIso8601String()}',
  );
  return true;
}
