import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/home_tiles.dart';
import '../data/language.dart';
import 'icons.dart';
import 'look.dart';
import 'settings_kit.dart';
import 'insets.dart';

/// Rutans namn, samma som rubriken i rutan på startsidan.
String homeTileName(HomeTile t) => switch (t) {
  HomeTile.wind => tr.detWind,
  HomeTile.uv => tr.uvIndex,
  HomeTile.sun => tr.detSunMoon,
  HomeTile.rain => tr.detPrecipitation,
  HomeTile.models => tr.detModels,
  HomeTile.humidity => tr.detHumidity,
  HomeTile.feelsLike => tr.detFeelsLike,
  HomeTile.pollen => tr.pollen,
};

Glyph _glyph(HomeTile t) => switch (t) {
  HomeTile.wind => Glyph.wind,
  HomeTile.uv => Glyph.uv,
  HomeTile.sun => Glyph.sunrise,
  HomeTile.rain => Glyph.umbrella,
  HomeTile.models => Glyph.thermometer,
  HomeTile.humidity => Glyph.drop,
  HomeTile.feelsLike => Glyph.feelsLike,
  HomeTile.pollen => Glyph.pollen,
};

/// Inställningar → Startsidan: rutorna under Kommande dagar i en lista att
/// dra i ordning, med ett öga för att visa eller dölja var och en. Också
/// från ett långt tryck på en ruta på startsidan. Ändringarna sparas och
/// syns på startsidan direkt.
class HomeTilesPage extends StatefulWidget {
  const HomeTilesPage({super.key, required this.sky});

  final Palette sky;

  @override
  State<HomeTilesPage> createState() => _HomeTilesPageState();
}

class _HomeTilesPageState extends State<HomeTilesPage> {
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

  void _move(int from, int to) {
    final app = AppSettings.current;
    final tiles = [...app.tiles];
    // onReorderItem har redan räknat bort raden som flyttas.
    tiles.insert(to, tiles.removeAt(from));
    app.copyWith(tiles: tiles).save();
  }

  void _toggle(HomeTile t) {
    final app = AppSettings.current;
    final hidden = {...app.hiddenTiles};
    if (!hidden.remove(t)) hidden.add(t);
    app.copyWith(hiddenTiles: hidden).save();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppSettings.current;
    final k = SettingsKit(widget.sky);
    final p = k.p;
    final standard =
        app.hiddenTiles.isEmpty &&
        List.generate(
          HomeTile.values.length,
          (i) => app.tiles[i] == HomeTile.values[i],
        ).every((same) => same);
    return Scaffold(
      backgroundColor: k.background,
      appBar: k.appBar(tr.setHomeTiles),
      body: ReorderableListView(
        // Greppen ritas här (till höger, stora nog att träffa); utan dem
        // flyttas en rad med ett långt tryck var som helst på raden.
        buildDefaultDragHandles: false,
        padding: EdgeInsets.only(bottom: bottomRoom(context)),
        header: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Text(
            tr.homeTilesIntro,
            style: k.style(15, FontWeight.w600, soft: true),
          ),
        ),
        footer: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: standard
                  ? null
                  : () => app
                        .copyWith(tiles: HomeTile.values, hiddenTiles: {})
                        .save(),
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(tr.homeTilesReset),
              style: TextButton.styleFrom(
                foregroundColor: k.accent,
                textStyle: k.style(16, FontWeight.w800),
              ),
            ),
          ),
        ),
        onReorderItem: _move,
        proxyDecorator: (child, _, _) => Material(
          color: p.dark ? const Color(0xFF1E2542) : Colors.white,
          elevation: 6,
          borderRadius: BorderRadius.circular(14),
          child: child,
        ),
        children: [
          for (final (i, t) in app.tiles.indexed)
            _row(k, i, t, hidden: app.hiddenTiles.contains(t)),
        ],
      ),
    );
  }

  Widget _row(SettingsKit k, int i, HomeTile t, {required bool hidden}) {
    final p = k.p;
    final name = homeTileName(t);
    final note = t == HomeTile.pollen ? tr.homeTilesPollenNote : null;
    return Padding(
      key: ValueKey(t),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      // Material, inte en dekorerad ruta: tryckets krusning syns då.
      child: Material(
        color: p.dark ? const Color(0xFF1A2038) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 14, right: 4),
          leading: Opacity(
            opacity: hidden ? 0.35 : 1,
            child: GlyphIcon(_glyph(t), size: 30),
          ),
          title: Text(
            name,
            style: k
                .style(17, FontWeight.w800)
                .copyWith(color: hidden ? p.inkSoft : null),
          ),
          subtitle: hidden || note != null
              ? Text(
                  [if (hidden) tr.homeTilesHidden, ?note].join(' · '),
                  style: k.style(14, FontWeight.w600, soft: true),
                )
              : null,
          onTap: () => _toggle(t),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: hidden ? p.inkSoft : k.accent,
                  semanticLabel: hidden
                      ? tr.homeTilesShow(name)
                      : tr.homeTilesHide(name),
                ),
                tooltip: hidden
                    ? tr.homeTilesShow(name)
                    : tr.homeTilesHide(name),
                onPressed: () => _toggle(t),
              ),
              ReorderableDragStartListener(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(Icons.drag_handle_rounded, color: p.inkSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
