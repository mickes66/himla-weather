import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/favourites.dart';
import '../data/language.dart';
import '../data/obs_check.dart';
import 'icons.dart';
import 'insets.dart';
import 'look.dart';
import 'obs_sheet.dart';
import 'settings_kit.dart';
import 'summary_text.dart';

/// Vädrets namn ("Snöfall").
String favouriteName(Favourite f) => tr.favNames(f.name);

/// De valda i en rad: "Sol, kyla, snöfall"; null när inget är valt.
String? favouriteNames(Set<Favourite> chosen) {
  final names = [
    for (final f in Favourite.values)
      if (chosen.contains(f)) favouriteName(f),
  ];
  if (names.isEmpty) return null;
  return [
    names.first,
    for (final n in names.skip(1)) n.toLowerCase(),
  ].join(', ');
}

Widget _icon(Favourite f) => switch (f) {
  Favourite.sun => const WeatherIcon(Look(Cover.clear, Fall.none), size: 36),
  Favourite.warmth => const FavouriteIconView(FavouriteIcon.warmth, size: 36),
  Favourite.cold => const FavouriteIconView(FavouriteIcon.cold, size: 36),
  Favourite.snow => const WeatherIcon(
    Look(Cover.overcast, Fall.snow),
    size: 36,
  ),
  Favourite.rain => const WeatherIcon(
    Look(Cover.overcast, Fall.rain),
    size: 36,
  ),
  Favourite.wind => const Padding(
    padding: EdgeInsets.all(2),
    child: GlyphIcon(Glyph.wind, size: 32),
  ),
  Favourite.thunder => const WeatherIcon(
    Look(Cover.overcast, Fall.rain, thunder: true),
    size: 36,
  ),
};

/// Inställningar → Favoritväder: ett hjärta per väder. När det verkligen
/// blir sådant väder får sammanfattningen på startsidan ibland en egen rad
/// (favourites.dart). Inget valt = inga rader.
class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key, required this.sky});

  final Palette sky;

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  /// Vädret som exemplet visar: det senast valda.
  Favourite? _latest;

  @override
  void initState() {
    super.initState();
    AppSettings.notifier.addListener(_changed);
  }

  @override
  void dispose() {
    AppSettings.notifier.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _toggle(Favourite f) {
    final app = AppSettings.current;
    final chosen = {...app.favourites};
    if (chosen.remove(f)) {
      if (_latest == f) _latest = null;
    } else {
      chosen.add(f);
      _latest = f;
    }
    app.copyWith(favourites: chosen).save();
  }

  @override
  Widget build(BuildContext context) {
    final k = SettingsKit(widget.sky);
    final chosen = AppSettings.current.favourites;
    final shown =
        _latest ??
        Favourite.values.where(chosen.contains).firstOrNull ??
        Favourite.snow;
    final example = favouriteExamples(shown).first;
    final card = k.p.dark ? const Color(0xFF1A2038) : Colors.white;
    return Scaffold(
      backgroundColor: k.background,
      appBar: k.appBar(tr.favTitle),
      body: ListView(
        padding: EdgeInsets.only(bottom: bottomRoom(context)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Text(
              tr.favIntro,
              style: k.style(15, FontWeight.w600, soft: true),
            ),
          ),
          for (final f in Favourite.values)
            _row(k, f, card, chosen: chosen.contains(f)),
          k.heading(tr.favExample),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: SummaryText(
                    example.text,
                    icon: example.icon,
                    style: k.style(16, FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Text(
              tr.favPrivacy,
              style: k.style(14, FontWeight.w600, soft: true),
            ),
          ),
          if (obsCheck) FavouriteDemo(k),
        ],
      ),
    );
  }

  /// Hela raden går att trycka på.
  Widget _row(
    SettingsKit k,
    Favourite f,
    Color card, {
    required bool chosen,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    child: Material(
      color: card,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: MergeSemantics(
        child: Semantics(
          toggled: chosen,
          child: ListTile(
            contentPadding: const EdgeInsets.only(left: 14, right: 20),
            leading: ExcludeSemantics(child: _icon(f)),
            title: Text(favouriteName(f), style: k.style(17, FontWeight.w800)),
            trailing: Icon(
              chosen ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 28,
              color: chosen ? const Color(0xFFE8607A) : k.p.inkSoft,
            ),
            onTap: () => _toggle(f),
          ),
        ),
      ),
    ),
  );
}
