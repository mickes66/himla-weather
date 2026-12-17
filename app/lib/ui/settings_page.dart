import 'package:flutter/material.dart';

import '../data/app_info.dart';
import '../data/app_settings.dart';
import '../data/country.dart';
import '../data/follow.dart';
import '../data/tips.dart';
import 'favourites_page.dart';
import 'home_tiles_page.dart';
import 'look.dart';
import 'settings_kit.dart';
import '../data/language.dart';
import '../data/links.dart';

/// Inställningarna: platsen (Följ med i bakgrunden), vägarna,
/// favoritvädret (egen sida, favourites_page.dart), tipsen,
/// helgdagarna, utseendet (ljust/mörkt, rörlig himmel, årstidsfigurer,
/// appikon), språket och enheterna. Notiserna har en egen sida
/// (notifications_page.dart).
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.sky});

  /// Himlens palett just nu; sidan följer inställningen Ljust/mörkt.
  final Palette sky;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with WidgetsBindingObserver {
  /// Appikonen ("light" eller "dark"); null utan Android.
  String? _icon;

  /// Följ med i bakgrunden på och tillåten; null utan Android.
  bool? _follow;

  /// Landets namn när landet där man är inte är ett av de fyra
  /// ("Nederländerna"), på appens språk; null utan Android.
  String? _otherCountry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppSettings.notifier.addListener(_changed);
    _load();
  }

  @override
  void dispose() {
    AppSettings.notifier.removeListener(_changed);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
    // Ett annat språk: landets namn på det.
    _loadCountryName();
  }

  Future<void> _loadCountryName() async {
    final code = HomeCountry.current.otherCode;
    final name = code == null
        ? null
        : await countryDisplayName(code, Language.current);
    if (mounted && name != _otherCountry) {
      setState(() => _otherCountry = name);
    }
  }

  /// Tillbaka från telefonens inställningar: läs om platsen nu tillåts.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final icon = await appIcon();
    final follow = await Follow.isOn();
    await _loadCountryName();
    if (mounted) {
      setState(() {
        _icon = icon;
        _follow = follow;
      });
    }
  }

  /// Byter appikon efter en varning: en del hemskärmar tar bort ikonen från
  /// hemskärmen vid bytet.
  Future<void> _changeIcon(String icon) async {
    if (icon == _icon) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.setIconDialogTitle),
        content: Text(tr.setIconDialogText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.setIconDialogChange),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await setAppIcon(icon);
    if (mounted) setState(() => _icon = icon);
  }

  /// Vad Följ med i bakgrunden gör och vad som lämnar telefonen: från
  /// (i)-knappen, och alltid innan Android frågar om platsen hela tiden
  /// ([offer]: knappen Slå på). Svarar true om den ska slås på.
  Future<bool?> _followInfo({required bool offer}) => showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr.setFollow),
      content: SingleChildScrollView(child: Text(tr.setFollowText)),
      actions: [
        if (offer) ...[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.setFollowTurnOn),
          ),
        ] else
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.welcomeClose),
          ),
      ],
    ),
  );

  /// [explained]: rutan har redan visats (från (i)-knappen).
  Future<void> _setFollow(bool on, {bool explained = false}) async {
    if (!on) {
      setState(() => _follow = false);
      await Follow.set(false);
      return;
    }
    if (!explained && await _followInfo(offer: true) != true) return;
    final r = await Follow.set(true);
    if (!mounted) return;
    setState(() => _follow = r.on);
    // Nekat, eller appens inställningar öppnades: säg var den ges.
    if (!r.on) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr.setFollowNeedsAlways)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppSettings.current;
    final k = SettingsKit(widget.sky);
    final p = k.p;
    final accent = k.accent;
    final style = k.style;
    final heading = k.heading;
    final toggle = k.toggle;
    final chip = k.chip;
    final chips = k.chips;
    // Högtiderna: landet där man är och länderna som visas.
    final home = HomeCountry.current;
    final calendar = app.calendarCountries(home);
    final general = app.holidaysHere ? home.general : null;
    return Scaffold(
      backgroundColor: k.background,
      appBar: k.appBar(tr.menuSettings),
      body: ListView(
        children: [
          if (_follow case final follow?) ...[
            heading(tr.setLocationHeading),
            ListTile(
              contentPadding: const EdgeInsets.only(left: 16, right: 24),
              title: Text(tr.setFollow, style: style(17, FontWeight.w800)),
              subtitle: Text(
                follow ? tr.setFollowOn : tr.setFollowOff,
                style: style(14, FontWeight.w600, soft: true),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    // Namnet också på ikonen: skärmläsaren och Androids
                    // tillgänglighetskoll läser inte alltid tooltip.
                    icon: Icon(
                      Icons.info_outline_rounded,
                      color: p.inkSoft,
                      semanticLabel: tr.setFollowInfo,
                    ),
                    tooltip: tr.setFollowInfo,
                    onPressed: () async {
                      if (await _followInfo(offer: !follow) == true) {
                        await _setFollow(true, explained: true);
                      }
                    },
                  ),
                  Switch(
                    value: follow,
                    activeThumbColor: Colors.white,
                    activeTrackColor: accent,
                    onChanged: _setFollow,
                  ),
                ],
              ),
              onTap: () => _setFollow(!follow),
            ),
          ],
          heading(tr.setRoadsHeading),
          toggle(
            tr.setRoads,
            tr.setRoadsHint,
            app.roads,
            (v) => app.copyWith(roads: v).save(),
          ),
          heading(tr.favTitle),
          ListTile(
            contentPadding: const EdgeInsets.only(left: 16, right: 24),
            title: Text(tr.favRow, style: style(17, FontWeight.w800)),
            subtitle: Text(
              favouriteNames(app.favourites) ?? tr.favRowNone,
              style: style(14, FontWeight.w600, soft: true),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: p.inkSoft),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => FavouritesPage(sky: widget.sky),
              ),
            ),
          ),
          heading(tr.setTipsHeading),
          for (final (kind, title, text) in [
            (TipKind.car, tr.setTipCar, tr.setTipCarHint),
            (TipKind.garden, tr.setTipGarden, tr.setTipGardenHint),
            (TipKind.aurora, tr.setTipAurora, tr.setTipAuroraHint),
            (TipKind.mushroom, tr.setTipMushroom, tr.setTipMushroomHint),
          ])
            toggle(
              title,
              text,
              app.tips.contains(kind),
              (v) => app
                  .copyWith(
                    tips: v
                        ? {...app.tips, kind}
                        : ({...app.tips}..remove(kind)),
                  )
                  .save(),
            ),
          heading(tr.setHolidaysHeading),
          toggle(
            tr.setHolidaysHere,
            tr.setHolidaysHereHint(
              home.country?.name ??
                  (home.general == GeneralCalendar.newYear
                      ? 'newYear'
                      : 'other'),
              home.abroad ? 'yes' : 'no',
              _otherCountry ?? tr.setHolidaysOtherCountry,
            ),
            app.holidaysHere,
            (v) => app.copyWith(holidaysHere: v).save(),
          ),
          chips(tr.setHolidaysAlso, tr.setHolidaysAlsoHint, [
            for (final c in Country.values)
              chip(
                tr.countryName(c.name),
                app.holidayCountries.contains(c),
                () => app
                    .copyWith(
                      holidayCountries: app.holidayCountries.contains(c)
                          ? ({...app.holidayCountries}..remove(c))
                          : {...app.holidayCountries, c},
                    )
                    .save(),
              ),
          ]),
          // Temadagarna: de nordiska bara med ett nordiskt land; utanför
          // Norden bara alla hjärtans dag, och ingen ruta där bara nyåret
          // visas.
          if (calendar.isNotEmpty ||
              (general != null && general != GeneralCalendar.newYear))
            toggle(
              tr.setThemeDays,
              tr.setThemeDaysHint(calendar.isNotEmpty ? 'nordic' : 'other'),
              app.themeDays,
              (v) => app.copyWith(themeDays: v).save(),
            ),
          heading(tr.setLookHeading),
          ListTile(
            contentPadding: const EdgeInsets.only(left: 16, right: 24),
            title: Text(tr.setHomeTiles, style: style(17, FontWeight.w800)),
            subtitle: Text(
              tr.setHomeTilesHint,
              style: style(14, FontWeight.w600, soft: true),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: p.inkSoft),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => HomeTilesPage(sky: widget.sky),
              ),
            ),
          ),
          k.choice(
            tr.setTheme,
            switch (app.appearance) {
              Appearance.sky => tr.setThemeSkyHint,
              Appearance.light => tr.setThemeLightHint,
              Appearance.dark => tr.setThemeDarkHint,
            },
            [
              (Appearance.sky, tr.setThemeSky),
              (Appearance.light, tr.setThemeLight),
              (Appearance.dark, tr.setThemeDark),
            ],
            app.appearance,
            (v) => app.copyWith(appearance: v).save(),
          ),
          toggle(
            tr.setMotion,
            app.motion ? tr.setMotionOn : tr.setMotionOff,
            app.motion,
            (v) => app.copyWith(motion: v).save(),
          ),
          toggle(
            tr.setFigures,
            tr.setFiguresHint,
            app.figures,
            (v) => app.copyWith(figures: v).save(),
          ),
          if (_icon case final icon?)
            k.choice(
              tr.setIcon,
              icon == 'dark' ? tr.setIconDarkHint : tr.setIconLightHint,
              [('light', tr.setIconLight), ('dark', tr.setIconDark)],
              icon,
              _changeIcon,
            ),
          // Språket: bara när fler än ett är färdigt (TODO.md, Språk).
          if (Language.ready.length > 1) ...[
            heading(tr.settingsLanguage),
            k.choice<String?>(
              tr.settingsLanguage,
              // Språk på prov (finskan): säg det och be om feedback.
              Language.trial.contains(Language.current)
                  ? (testerBuild
                        ? tr.settingsLanguageTrial
                        : tr.settingsLanguageTrialPublic)
                  : tr.settingsLanguageHint,
              [for (final l in Language.ready) (l, Language.names[l]!)],
              app.language,
              (v) => app.copyWith(language: () => v).save(),
            ),
          ],
          // 12 eller 24 h: bara på engelska, de nordiska språken har 24 h.
          if (Language.current == 'en')
            k.choice<ClockFormat>(
              tr.settingsClock,
              tr.settingsClockHint,
              [
                (ClockFormat.system, tr.settingsLanguageSystem),
                (ClockFormat.h24, tr.settingsClock24),
                (ClockFormat.h12, tr.settingsClock12),
              ],
              app.clock,
              (v) => app.copyWith(clock: v).save(),
            ),
          heading(tr.setUnitsHeading),
          k.choice(
            tr.setWind,
            tr.setWindHint,
            [
              (WindUnit.ms, 'm/s'),
              (WindUnit.kmh, 'km/h'),
              // mph på engelska (eller om det redan är valt).
              if (Language.current == 'en' || app.wind == WindUnit.mph)
                (WindUnit.mph, 'mph'),
            ],
            app.wind,
            (v) => app.copyWith(wind: v).save(),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
