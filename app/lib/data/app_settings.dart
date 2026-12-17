import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'country.dart';
import 'favourites.dart';
import 'home_tiles.dart';
import 'language.dart';
import 'notify_settings.dart';
import 'tips.dart';

/// Rutornas utseende: som himlen (ljust på dagen, mörkt på natten), alltid
/// ljust eller alltid mörkt. Himlen själv följer alltid vädret och tiden.
enum Appearance { sky, light, dark }

/// Vindens enhet; mph väljs på engelska (Storbritannien).
enum WindUnit { ms, kmh, mph }

/// Appens egna inställningar (notisernas sparas i Android, se
/// notify_settings.dart). [notifier] meddelar ändringar, så att skärmen
/// ritas om direkt.
class AppSettings {
  const AppSettings({
    this.motion = true,
    this.figures = true,
    this.appearance = Appearance.sky,
    this.wind = WindUnit.ms,
    this.roads = true,
    this.tips = const {...TipKind.values},
    this.language,
    this.clock = ClockFormat.system,
    this.holidaysHere = true,
    this.holidayCountries = const {},
    this.themeDays = true,
    this.tiles = HomeTile.values,
    this.hiddenTiles = const {},
    this.favourites = const {},
  });

  /// Himlen rör sig (moln, regn, stjärnor …); annars står den still.
  final bool motion;

  /// Årstidens figurer: löv, fåglar, blomblad, snödrivor och äng.
  final bool figures;

  final Appearance appearance;
  final WindUnit wind;

  /// Vägväder: varningar för halka och besvärligt väglag (Trafikverket).
  final bool roads;

  /// Vardagstipsen som visas (bilen, trädgården, norrsken, svampväder).
  final Set<TipKind> tips;

  /// Valt språk ("sv", "en" …); tomt = telefonens. Se [Language].
  final String? language;

  /// Klockan på engelska: som telefonen, 24 eller 12 h (Language.use24).
  final ClockFormat clock;

  /// Högtiderna i landet där man är (HomeCountry), i dagens extra.
  final bool holidaysHere;

  /// Fler länders högtider ("Även" i Inställningar), t.ex. hemlandets.
  final Set<Country> holidayCountries;

  /// Temadagarna: alla hjärtans dag, våffeldagen, kanelbullens dag.
  final bool themeDays;

  /// Startsidans rutor under Kommande dagar i vald ordning (alla, även de
  /// dolda), och de som är dolda (Inställningar → Startsidan).
  final List<HomeTile> tiles;
  final Set<HomeTile> hiddenTiles;

  /// Favoritväder (Inställningar → Favoritväder); tomt = inga egna rader.
  final Set<Favourite> favourites;

  /// Rutorna som visas, i vald ordning.
  List<HomeTile> get shownTiles => [
    for (final t in tiles)
      if (!hiddenTiles.contains(t)) t,
  ];

  /// Länderna vars högtider visas, där man är ([home]) först.
  Set<Country> calendarCountries(HomeCountry home) => {
    if (holidaysHere && home.country != null) home.country!,
    ...holidayCountries,
  };

  static final notifier = ValueNotifier<AppSettings>(const AppSettings());
  static AppSettings get current => notifier.value;

  AppSettings copyWith({
    bool? motion,
    bool? figures,
    Appearance? appearance,
    WindUnit? wind,
    bool? roads,
    Set<TipKind>? tips,
    String? Function()? language,
    ClockFormat? clock,
    bool? holidaysHere,
    Set<Country>? holidayCountries,
    bool? themeDays,
    List<HomeTile>? tiles,
    Set<HomeTile>? hiddenTiles,
    Set<Favourite>? favourites,
  }) => AppSettings(
    motion: motion ?? this.motion,
    figures: figures ?? this.figures,
    appearance: appearance ?? this.appearance,
    wind: wind ?? this.wind,
    roads: roads ?? this.roads,
    tips: tips ?? this.tips,
    language: language == null ? this.language : language(),
    clock: clock ?? this.clock,
    holidaysHere: holidaysHere ?? this.holidaysHere,
    holidayCountries: holidayCountries ?? this.holidayCountries,
    themeDays: themeDays ?? this.themeDays,
    tiles: tiles ?? this.tiles,
    hiddenTiles: hiddenTiles ?? this.hiddenTiles,
    favourites: favourites ?? this.favourites,
  );

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      notifier.value = AppSettings(
        motion: prefs.getBool('set.motion') ?? true,
        figures: prefs.getBool('set.figures') ?? true,
        appearance:
            Appearance.values.asNameMap()[prefs.getString('set.appearance')] ??
            Appearance.sky,
        wind:
            WindUnit.values.asNameMap()[prefs.getString('set.wind')] ??
            WindUnit.ms,
        roads: prefs.getBool('set.roads') ?? true,
        tips: switch (prefs.getStringList('set.tips')) {
          null => {...TipKind.values},
          final names => {
            for (final n in names) ?TipKind.values.asNameMap()[n],
          },
        },
        language: prefs.getString('set.language'),
        clock:
            ClockFormat.values.asNameMap()[prefs.getString('set.clock')] ??
            ClockFormat.system,
        holidaysHere: prefs.getBool('set.hogtidHar') ?? true,
        holidayCountries: {
          for (final n in prefs.getStringList('set.hogtidLand') ?? const [])
            ?Country.values.asNameMap()[n],
        },
        themeDays: prefs.getBool('set.temadagar') ?? true,
        tiles: tileOrder(prefs.getStringList('set.rutor')),
        hiddenTiles: {
          for (final n in prefs.getStringList('set.rutorDolda') ?? const [])
            ?HomeTile.values.asNameMap()[n],
        },
        favourites: {
          for (final n in prefs.getStringList('set.favoriter') ?? const [])
            ?Favourite.values.asNameMap()[n],
        },
      );
    } catch (_) {
      // Standardvärdena.
    }
    // Första gången: telefonens språk (engelska om appen inte har det)
    // sparas som valet och ändras sedan bara i Inställningar. Valet "Som
    // telefonen" togs bort 2026-11-07 (användarens beslut).
    if (current.language == null) {
      notifier.value = current.copyWith(language: () => Language.resolve(null));
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('set.language', current.language!);
      } catch (_) {}
    }
    Language.use(current.language);
    Language.syncClock(current.clock);
    NotifySettings.syncAurora(current.tips.contains(TipKind.aurora));
  }

  Future<void> save() async {
    if (language != current.language) Language.use(language);
    if (clock != current.clock) Language.syncClock(clock);
    notifier.value = this;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('set.motion', motion);
    await prefs.setBool('set.figures', figures);
    await prefs.setString('set.appearance', appearance.name);
    await prefs.setString('set.wind', wind.name);
    await prefs.setBool('set.roads', roads);
    await prefs.setStringList('set.tips', [for (final t in tips) t.name]);
    await prefs.setString('set.clock', clock.name);
    await prefs.setBool('set.hogtidHar', holidaysHere);
    await prefs.setStringList('set.hogtidLand', [
      for (final c in Country.values)
        if (holidayCountries.contains(c)) c.name,
    ]);
    await prefs.setBool('set.temadagar', themeDays);
    await prefs.setStringList('set.rutor', [for (final t in tiles) t.name]);
    await prefs.setStringList('set.rutorDolda', [
      for (final t in tiles)
        if (hiddenTiles.contains(t)) t.name,
    ]);
    await prefs.setStringList('set.favoriter', [
      for (final f in Favourite.values)
        if (favourites.contains(f)) f.name,
    ]);
    if (language == null) {
      await prefs.remove('set.language');
    } else {
      await prefs.setString('set.language', language!);
    }
    await NotifySettings.syncAurora(tips.contains(TipKind.aurora));
  }
}

/// Vinden i vald enhet, avrundad ("7", "25").
String windValue(double ms) => switch (AppSettings.current.wind) {
  WindUnit.ms => ms,
  WindUnit.kmh => ms * 3.6,
  WindUnit.mph => ms * 2.23694,
}.round().toString();

String get windUnitLabel => switch (AppSettings.current.wind) {
  WindUnit.ms => 'm/s',
  WindUnit.kmh => 'km/h',
  WindUnit.mph => 'mph',
};

/// Samma för skärmläsaren.
String get windUnitSpoken => switch (AppSettings.current.wind) {
  WindUnit.ms => tr.msSpoken,
  WindUnit.kmh => tr.kmhSpoken,
  WindUnit.mph => tr.mphSpoken,
};
