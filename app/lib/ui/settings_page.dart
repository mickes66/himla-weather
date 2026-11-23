import 'package:flutter/material.dart';

import '../data/app_info.dart';
import '../data/app_settings.dart';
import '../data/country.dart';
import '../data/follow.dart';
import '../data/notify_settings.dart';
import '../data/tips.dart';
import 'look.dart';
import '../data/language.dart';
import '../data/links.dart';

/// Inställningarna: notiserna (regnvarning, snart uppehåll, känslighet, hur
/// långt innan, tysta nätter), platsen (Följ med i bakgrunden), utseendet (ljust/mörkt, rörlig himmel,
/// årstidsfigurer, appikon) och enheterna.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.sky});

  /// Himlens palett just nu; sidan följer inställningen Ljust/mörkt.
  final Palette sky;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with WidgetsBindingObserver {
  NotifySettings? _s;
  bool _loaded = false;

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

  /// Tillbaka från telefonens inställningar: läs om notiserna nu är på.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final s = await NotifySettings.load();
    final icon = await appIcon();
    final follow = await Follow.isOn();
    await _loadCountryName();
    if (mounted) {
      setState(() {
        _s = s;
        _icon = icon;
        _follow = follow;
        _loaded = true;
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

  void _set(NotifySettings s) {
    setState(() => _s = s);
    s.save();
  }

  /// Dagens väder slogs på men appen får inte ställa larm på minuten: fråga
  /// om telefonens inställning (annars kommer notisen inom en timme).
  Future<void> _askExact() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.setExactDialogTitle),
        content: Text(tr.setExactDialogText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.notNow),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.openSettings),
          ),
        ],
      ),
    );
    if (open == true) await NotifySettings.openExactAlarmSettings();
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

  Future<int?> _pickTime(int minutes) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  static String _clock(int m) => hhmm(DateTime(2000, 1, 1, m ~/ 60, m % 60));

  @override
  Widget build(BuildContext context) {
    final app = AppSettings.current;
    final p = widget.sky.forAppearance(app.appearance);
    final background = p.dark
        ? const Color(0xFF12172C)
        : const Color(0xFFF2F5FA);
    final accent = p.dark ? const Color(0xFFFFC46B) : const Color(0xFF3D6A96);
    TextStyle style(double size, FontWeight w, {bool soft = false}) =>
        TextStyle(
          fontFamily: 'Nunito',
          fontSize: size,
          fontWeight: w,
          color: soft ? p.inkSoft : p.ink,
          height: 1.3,
        );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(text, style: style(14, FontWeight.w800, soft: true)),
    );
    Widget toggle(
      String title,
      String text,
      bool value,
      ValueChanged<bool> onChanged,
    ) => SwitchListTile(
      title: Text(title, style: style(17, FontWeight.w800)),
      subtitle: Text(text, style: style(14, FontWeight.w600, soft: true)),
      value: value,
      activeThumbColor: Colors.white,
      activeTrackColor: accent,
      onChanged: onChanged,
    );
    // En knapp i ett val: fylld när den är vald.
    Widget chip(String label, bool on, VoidCallback onTap) => Semantics(
      selected: on,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: on ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent, width: 1.5),
          ),
          child: Text(
            label,
            style: style(15, FontWeight.w800).copyWith(
              color: on
                  ? (p.dark ? const Color(0xFF12172C) : Colors.white)
                  : p.ink,
            ),
          ),
        ),
      ),
    );
    // Rubrik, förklaring och knappar i rad.
    Widget chips(
      String title,
      String text,
      List<Widget> buttons, {
      bool indent = false,
    }) => Padding(
      padding: EdgeInsets.fromLTRB(indent ? 40 : 16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: style(indent ? 16 : 17, FontWeight.w800)),
          Text(text, style: style(14, FontWeight.w600, soft: true)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: buttons),
        ],
      ),
    );
    // Ett val bland några.
    Widget choice<T>(
      String title,
      String text,
      List<(T, String)> options,
      T value,
      ValueChanged<T> onChanged, {
      bool indent = false,
    }) => chips(title, text, [
      for (final (option, label) in options)
        chip(label, option == value, () => onChanged(option)),
    ], indent: indent);

    final s = _s;
    // Högtiderna: landet där man är och länderna som visas.
    final home = HomeCountry.current;
    final calendar = app.calendarCountries(home);
    final general = app.holidaysHere ? home.general : null;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        title: Text(tr.menuSettings, style: style(20, FontWeight.w800)),
      ),
      body: ListView(
        children: [
          heading(tr.setNotificationsHeading.toUpperCase()),
          if (!_loaded)
            const SizedBox(height: 48)
          else if (s == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                tr.setNotificationsAndroidOnly,
                style: style(16, FontWeight.w600),
              ),
            )
          else ...[
            if (!s.allowed)
              ListTile(
                leading: Icon(Icons.notifications_off_rounded, color: accent),
                title: Text(
                  tr.setNotificationsOff,
                  style: style(16, FontWeight.w800),
                ),
                subtitle: Text(
                  tr.setNotificationsOffHint,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                onTap: NotifySettings.openSystemSettings,
              ),
            // Bara när det behövs: någon notis på och telefonen sparar
            // batteri på appen (bakgrundsjobben kan då bli timmar sena).
            if (s.allowed &&
                s.optimized &&
                (s.warnings ||
                    s.rain ||
                    s.stop ||
                    s.dayMorning ||
                    s.dayMidday ||
                    s.dayEvening))
              ListTile(
                leading: Icon(Icons.battery_alert_rounded, color: accent),
                title: Text(tr.setBattery, style: style(16, FontWeight.w800)),
                subtitle: Text(
                  tr.setBatteryHint,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                onTap: NotifySettings.openBatterySettings,
              ),
            toggle(
              tr.setWarnings,
              tr.setWarningsHint,
              s.warnings,
              (v) => _set(s.copyWith(warnings: v)),
            ),
            toggle(
              tr.setRain,
              tr.setRainHint,
              s.rain,
              (v) => _set(s.copyWith(rain: v)),
            ),
            toggle(
              tr.setStop,
              tr.setStopHint,
              s.stop,
              (v) => _set(s.copyWith(stop: v)),
            ),
            if (s.rain || s.stop) ...[
              choice(
                tr.setLead,
                tr.setLeadHint,
                [(15, '15 min'), (30, '30 min'), (60, tr.setLeadHour)],
                s.lead,
                (v) => _set(s.copyWith(lead: v)),
                indent: true,
              ),
              choice(
                tr.setSensitivity,
                s.light ? tr.setSensitivityLight : tr.setSensitivityRain,
                [
                  (true, tr.setSensitivityLightOption),
                  (false, tr.setSensitivityRainOption),
                ],
                s.light,
                (v) => _set(s.copyWith(light: v)),
                indent: true,
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr.setDaily, style: style(17, FontWeight.w800)),
                  Text(
                    tr.setDailyHint,
                    style: style(14, FontWeight.w600, soft: true),
                  ),
                ],
              ),
            ),
            for (final (title, text, on, at, set, setAt) in [
              (
                tr.setDailyMorning,
                tr.setDailyMorningHint,
                s.dayMorning,
                s.dayMorningAt,
                (bool v) => s.copyWith(dayMorning: v),
                (int m) => s.copyWith(dayMorningAt: m),
              ),
              (
                tr.setDailyMidday,
                tr.setDailyMiddayHint,
                s.dayMidday,
                s.dayMiddayAt,
                (bool v) => s.copyWith(dayMidday: v),
                (int m) => s.copyWith(dayMiddayAt: m),
              ),
              (
                tr.setDailyEvening,
                app.tips.contains(TipKind.aurora)
                    ? tr.setDailyEveningHintAurora
                    : tr.setDailyEveningHint,
                s.dayEvening,
                s.dayEveningAt,
                (bool v) => s.copyWith(dayEvening: v),
                (int m) => s.copyWith(dayEveningAt: m),
              ),
            ])
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 24),
                title: Text(title, style: style(16, FontWeight.w700)),
                subtitle: Text(
                  text,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () async {
                        final m = await _pickTime(at);
                        if (m != null) _set(setAt(m));
                      },
                      child: Text(
                        _clock(at),
                        style: style(
                          16,
                          FontWeight.w800,
                        ).copyWith(color: on ? p.ink : p.inkSoft),
                      ),
                    ),
                    Switch(
                      value: on,
                      activeThumbColor: Colors.white,
                      activeTrackColor: accent,
                      onChanged: (v) {
                        _set(set(v));
                        if (v && !s.exact) _askExact();
                      },
                    ),
                  ],
                ),
              ),
            if (!s.exact && (s.dayMorning || s.dayMidday || s.dayEvening))
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 24),
                leading: Icon(Icons.schedule_rounded, color: accent),
                title: Text(tr.setNotExact, style: style(15, FontWeight.w800)),
                subtitle: Text(
                  tr.setNotExactHint,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                onTap: NotifySettings.openExactAlarmSettings,
              ),
            toggle(
              tr.setTyres,
              tr.setTyresHint(HomeCountry.current.tyres?.name ?? 'other'),
              s.tyres,
              (v) => _set(s.copyWith(tyres: v)),
            ),
            toggle(
              tr.setQuiet,
              s.quiet
                  ? tr.setQuietOn(_clock(s.quietFrom), _clock(s.quietTo))
                  : tr.setQuietOff,
              s.quiet,
              (v) => _set(s.copyWith(quiet: v)),
            ),
            if (s.quiet) ...[
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 24),
                title: Text(tr.setQuietFrom, style: style(16, FontWeight.w700)),
                trailing: Text(
                  _clock(s.quietFrom),
                  style: style(17, FontWeight.w800),
                ),
                onTap: () async {
                  final m = await _pickTime(s.quietFrom);
                  if (m != null) _set(s.copyWith(quietFrom: m));
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 24),
                title: Text(tr.setQuietTo, style: style(16, FontWeight.w700)),
                trailing: Text(
                  _clock(s.quietTo),
                  style: style(17, FontWeight.w800),
                ),
                onTap: () async {
                  final m = await _pickTime(s.quietTo);
                  if (m != null) _set(s.copyWith(quietTo: m));
                },
              ),
            ],
            ListTile(
              leading: Icon(Icons.notifications_active_rounded, color: accent),
              title: Text(tr.setDemo, style: style(16, FontWeight.w800)),
              onTap: NotifySettings.demo,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                tr.setNotificationsAbout,
                style: style(14, FontWeight.w600, soft: true),
              ),
            ),
          ],
          if (_follow case final follow?) ...[
            heading(tr.setLocationHeading.toUpperCase()),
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
                    icon: Icon(Icons.info_outline_rounded, color: p.inkSoft),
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
          heading(tr.setRoadsHeading.toUpperCase()),
          toggle(
            tr.setRoads,
            tr.setRoadsHint,
            app.roads,
            (v) => app.copyWith(roads: v).save(),
          ),
          heading(tr.setTipsHeading.toUpperCase()),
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
          heading(tr.setHolidaysHeading.toUpperCase()),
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
          heading(tr.setLookHeading.toUpperCase()),
          choice(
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
            choice(
              tr.setIcon,
              icon == 'dark' ? tr.setIconDarkHint : tr.setIconLightHint,
              [('light', tr.setIconLight), ('dark', tr.setIconDark)],
              icon,
              _changeIcon,
            ),
          // Språket: bara när fler än ett är färdigt (TODO.md, Språk).
          if (Language.ready.length > 1) ...[
            heading(tr.settingsLanguage.toUpperCase()),
            choice<String?>(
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
            choice<ClockFormat>(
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
          heading(tr.setUnitsHeading.toUpperCase()),
          choice(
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
