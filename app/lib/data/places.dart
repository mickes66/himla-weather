import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'open_meteo.dart' show coarse;
import 'language.dart';

/// En sparad eller sökt plats.
class SavedPlace {
  const SavedPlace(this.name, this.lat, this.lon, {this.detail});

  /// Det användaren ser: "Hem", "Stugan" eller ortnamnet.
  final String name;
  final double lat, lon;

  /// Län och land från sökningen ("Södermanland, Sverige").
  final String? detail;

  SavedPlace renamed(String name) => SavedPlace(name, lat, lon, detail: detail);

  Map<String, Object?> toJson() => {
    'name': name,
    'lat': lat,
    'lon': lon,
    'detail': detail,
  };

  static SavedPlace fromJson(Map<String, dynamic> m) => SavedPlace(
    m['name'] as String,
    (m['lat'] as num).toDouble(),
    (m['lon'] as num).toDouble(),
    detail: m['detail'] as String?,
  );
}

/// De sparade platserna och vilken som visas ([selected] null = min
/// position). [notifier] meddelar ändringar, så att startsidan byter plats.
class Places {
  const Places(this.saved, this.selected);

  final List<SavedPlace> saved;

  /// Index i [saved], eller null för telefonens position.
  final int? selected;

  SavedPlace? get current => selected == null ? null : saved[selected!];

  static final notifier = ValueNotifier<Places>(const Places([], null));
  static Places get now => notifier.value;

  static const _key = 'platser';

  static Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final saved = [
        for (final p in m['saved'] as List)
          SavedPlace.fromJson(p as Map<String, dynamic>),
      ];
      final selected = m['selected'] as int?;
      notifier.value = Places(
        saved,
        selected != null && selected < saved.length ? selected : null,
      );
    } catch (_) {
      // Trasigt: börja om med bara min position.
    }
  }

  Future<void> _save() async {
    notifier.value = this;
    await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode({
        'saved': [for (final p in saved) p.toJson()],
        'selected': selected,
      }),
    );
  }

  /// Visar [index] (null = min position).
  Future<void> select(int? index) => Places(saved, index)._save();

  /// Sparar [place] (eller väljer den om den redan finns) och visar den.
  Future<void> add(SavedPlace place) {
    final same = saved.indexWhere(
      (p) =>
          coarse(p.lat) == coarse(place.lat) &&
          coarse(p.lon) == coarse(place.lon),
    );
    if (same >= 0) return select(same);
    return Places([...saved, place], saved.length)._save();
  }

  Future<void> rename(int index, String name) => Places([
    for (final (i, p) in saved.indexed) i == index ? p.renamed(name) : p,
  ], selected)._save();

  /// Lägger tillbaka en borttagen plats (Ångra) på samma ställe.
  Future<void> restore(int index, SavedPlace place, {required bool wasShown}) {
    final next = [...saved]..insert(index, place);
    final sel = wasShown
        ? index
        : selected != null && selected! >= index
        ? selected! + 1
        : selected;
    return Places(next, sel)._save();
  }

  Future<void> remove(int index) {
    final next = [...saved]..removeAt(index);
    final sel = selected == null || selected == index
        ? null
        : selected! > index
        ? selected! - 1
        : selected;
    return Places(next, sel)._save();
  }
}

/// Orter som matchar [query], från Open-Meteos ortsökning (namnen på appens
/// språk: "Göteborg" / "Gothenburg"). Null när sökningen inte gick att göra
/// (inget nät, tjänsten svarade inte): sidan sa förut "Hittar ingen ort"
/// även då, och "London" såg ut att inte finnas (AI-testrundan 2026-11-29).
Future<List<SavedPlace>?> searchPlaces(String query) async {
  if (query.trim().length < 2) return const [];
  try {
    final response = await http
        .get(
          Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
            'name': query.trim(),
            'count': '10',
            'language': Language.current,
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) return null;
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return [
      for (final r in (json['results'] as List?) ?? const [])
        SavedPlace(
          r['name'] as String,
          (r['latitude'] as num).toDouble(),
          (r['longitude'] as num).toDouble(),
          detail: [
            r['admin1'],
            r['country'],
          ].whereType<String>().where((s) => s.isNotEmpty).join(', '),
        ),
    ];
  } catch (_) {
    return null;
  }
}
