import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart'
    show HapticFeedback, SystemUiOverlayStyle;

import '../data/blend.dart';
import '../app_name.dart';
import '../data/app_settings.dart';
import '../data/favourites.dart';
import '../data/obs_check.dart';
import '../data/place_time.dart';
import '../data/highlights.dart';
import '../data/home_tiles.dart';
import '../data/moon.dart';
import '../data/nowcast.dart';
import '../data/pollen.dart';
import '../data/roads.dart';
import '../data/tips.dart';
import '../data/warnings.dart';
import '../data/repository.dart';
import '../data/sun.dart';
import 'days.dart';
import 'details.dart';
import 'feedback_page.dart';
import 'home_tiles_page.dart';
import 'sun_sheet.dart';
import 'play_test.dart';
import 'horizon.dart';
import 'icons.dart';
import 'about.dart';
import 'look.dart';
import 'places_page.dart';
import 'rain_now.dart';
import 'road_now.dart';
import 'hourly_sheet.dart';
import 'tips_tile.dart';
import 'warning_now.dart';
import 'widgets_page.dart';
import 'notifications_page.dart';
import 'settings_page.dart';
import 'sky_scene.dart';
import 'summary.dart';
import 'summary_text.dart';
import '../data/app_info.dart';
import '../data/language.dart';
import '../data/links.dart';

/// Gränssnitten att välja mellan (samma data, samma ikoner).
enum Layout {
  /// A: himlen över hela skärmen, timmarna på himlen, ett ark i glas.
  sky,

  /// B: Material-kort med rubrik och ikon, som i Breezy, på en lugn
  /// färgton under himlen.
  cards,

  /// C: rutor i olika storlek och färg (bento) direkt på himlen.
  bento,

  /// C2: som bento, men första skärmen är fri himmel med vädret direkt på
  /// den; rutorna glider upp över himlen när man scrollar.
  bentoOpen,

  /// D: pastellfärger efter vädret, centrerad temperatur, vita kort.
  pastel,

  /// C3: som bento, men nu-rutan är klart glas där solen eller månen syns
  /// igenom (i stället för ikonen), och fåglar, löv och blomblad flyger
  /// framför rutorna.
  bentoGlass,
}

/// Visar himlen en sol eller måne (som i så fall kan ersätta ikonen)?
bool skyHasBody(Look look) =>
    look.fall == Fall.none &&
    !look.thunder &&
    !look.fog &&
    (look.cover == Cover.clear || look.cover == Cover.partly);

/// Allt en layout behöver, räknat en gång.
class ScreenData {
  ScreenData({
    required this.forecast,
    required this.now,
    required this.h0,
    required this.look,
    required this.sky,
    required this.days,
    required this.today,
    required this.upcoming,
    required this.sunNow,
    required this.sunFor,
    required this.place,
    required this.status,
    this.onStatus,
    this.clock,
    required this.animate,
    required this.openDay,
    required this.pollen,
    this.nowcast,
    this.roads,
    this.warnings = const [],
    this.tips = const [],
    this.highlights = const [],
    this.skyTime,
    this.season,
  });

  final Forecast forecast;
  final DateTime now;
  final Hour h0;
  final Look look;
  final Palette sky;
  final List<Day> days;
  final Day? today;
  final List<Hour> upcoming;

  /// Närmaste dygnet, timme för timme.
  List<Hour> get next24 => upcoming.take(24).toList();
  final SunTimes sunNow;
  final SunTimes Function(DateTime) sunFor;
  final String place, status;

  /// Ett tryck på statusraden (platstjänsten avstängd: öppnar
  /// platsinställningarna); null: raden öppnar Platser som ortnamnet.
  final VoidCallback? onStatus;

  /// "Klockan är 10:56 där" när platsen har en annan tid än telefonen.
  final String? clock;
  final bool animate;
  final int? openDay;

  /// null: pollen kunde inte hämtas.
  final Pollen? pollen;

  /// Regnradarn (MET Norway); null om den inte gått att hämta.
  final Nowcast? nowcast;

  /// Vägvädret (Trafikverket); null om det är avstängt eller saknas.
  final RoadReport? roads;

  /// SMHI:s varningar för platsen, den allvarligaste först.
  final List<Warning> warnings;

  /// Vardagstipsen som gäller nu och inte avfärdats.
  final List<Tip> tips;

  /// Dagens extra i nu-rutan (högtider, himlen, väderhändelser).
  final List<Highlight> highlights;

  /// Himlens tid i sekunder när den står still (bilder bild för bild).
  final double? skyTime;

  /// Årstiden; utan värde räknas den från datum och latitud.
  final Season? season;

  Season get seasonNow => season ?? seasonOf(now, lat: forecast.lat);

  /// Himlen rör sig (inställningen Rörlig himmel, och inte i bilderna).
  bool get skyMotion => animate && AppSettings.current.motion;

  bool get figures => AppSettings.current.figures;

  /// Rutornas palett (inställningen Ljust/mörkt); texten direkt på himlen
  /// använder [sky].
  Palette get ui => sky.forAppearance(AppSettings.current.appearance);

  /// Meningen räknar med samma moln just nu som rutan (stationens mätning
  /// vägd in, se cloudNow), annars kunde det stå "Stjärnklart" ovanför
  /// "Grått men torrt." (2026-11-14). Bilden hör till favoritvädrets rad.
  late final ({String text, FavouriteIcon? icon}) summaryLine = () {
    final u0 = upcoming.isEmpty ? null : upcoming.first;
    final hours = [
      for (final h in forecast.hours)
        u0 != null && h.time == u0.time ? h.withCloud(u0.cloud) : h,
    ];
    final line = _favouriteLine(hours);
    final text = summary(
      hours,
      now,
      radar: nowcast,
      isNight: (t) => sunFor(t).isNight(t),
      personal: line == null
          ? null
          : (first) => line.short != null && saysAgain(first, line.text)
                ? line.short
                : line.text,
    );
    return (text: text, icon: line?.icon);
  }();

  /// Favoritvädrets rad idag, eller null. Aldrig när vädret är allvar:
  /// orange eller röd varning idag, eller mycket besvärligt väglag.
  FavouriteLine? _favouriteLine(List<Hour> hours) {
    if (favouriteDemo case final demo? when obsCheck) return demo;
    final chosen = AppSettings.current.favourites;
    if (chosen.isEmpty) return null;
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 6);
    if (warnings.any(
          (w) =>
              w.level != WarningLevel.yellow &&
              PlaceTime.of(w.start).isBefore(tomorrow),
        ) ||
        (roads?.stretches.any((s) => s.code == 3) ?? false)) {
      return null;
    }
    return FavouriteLog.pick(
      favouriteMatches(
        // Radarns regn där den når, som timraden och tipsen.
        nowcast?.over(hours, now) ?? hours,
        now,
        isNight: (t) => sunFor(t).isNight(t),
        high: today?.high,
      ),
      chosen,
      now,
    );
  }
}

/// Sammanfattningen, med favoritvädrets bild efter sista ordet.
Widget _summary(ScreenData v, TextStyle style, {TextAlign? align}) =>
    SummaryText(
      v.summaryLine.text,
      icon: v.summaryLine.icon,
      style: style,
      align: align,
    );

TextStyle textStyle(
  Palette p,
  double size,
  FontWeight w, {
  bool soft = false,
}) => TextStyle(
  fontFamily: 'Nunito',
  fontSize: size,
  fontWeight: w,
  color: soft ? p.inkSoft : p.ink,
  height: 1.3,
);

Widget buildLayout(
  Layout layout,
  ScreenData v,
  Future<void> Function() onRefresh,
) {
  final body = switch (layout) {
    Layout.sky => _skyLayout(v),
    Layout.cards => _cardsLayout(v),
    Layout.bento => _bento(v),
    Layout.bentoOpen => _bento(v, open: true),
    Layout.pastel => _pastelLayout(v),
    Layout.bentoGlass => _bento(v, glass: true),
  };
  final background = switch (layout) {
    Layout.sky || Layout.bento || Layout.bentoOpen => SkyBackground(
      palette: v.sky,
      look: v.look,
      animate: v.skyMotion,
      moonPhase: moonPhase(v.now),
      season: v.seasonNow,
      figures: v.figures,
    ),
    Layout.cards => SkyBackground(
      palette: v.sky,
      look: v.look,
      surface: _surface(v.sky),
      animate: v.skyMotion,
      moonPhase: moonPhase(v.now),
      season: v.seasonNow,
      figures: v.figures,
    ),
    Layout.pastel => SkyBackground(
      palette: pastel(v.look, v.sky.dark),
      look: v.look,
      decor: false,
      animate: v.skyMotion,
    ),
    Layout.bentoGlass => null,
  };
  // Statusfältets ikoner efter himlen överst. Startsidan säger det själv,
  // annars låg förra sidans kvar: Platser har en rubrikrad i förra ortens
  // färger, och Bergens ljusa himmel gav mörka ikoner över Tromsøs
  // polarnatt (2026-12-12). Vita på alla vanliga himlar (de ljusaste,
  // dagens blå och solnedgången, har luminans under 0,47), mörka bara på
  // pastellens ljusa.
  final top = layout == Layout.pastel
      ? pastel(v.look, v.sky.dark).skyTop
      : v.sky.skyTop;
  final lightTop = top.computeLuminance() > 0.5;
  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle(
      statusBarIconBrightness: lightTop ? Brightness.dark : Brightness.light,
      statusBarBrightness: lightTop ? Brightness.light : Brightness.dark,
    ),
    child: _screen(layout, v, body, background, onRefresh),
  );
}

Widget _screen(
  Layout layout,
  ScreenData v,
  Widget body,
  Widget? background,
  Future<void> Function() onRefresh,
) {
  return Scaffold(
    body: Builder(
      builder: (context) {
        // C3: solen eller månen står där den syns genom nu-rutan, till
        // höger om temperaturen (rutans mitt, räknat från listans början).
        final bodyAt = Offset(0.8, MediaQuery.paddingOf(context).top + 170);
        SkyBackground sky(SkyLayer layer) => SkyBackground(
          palette: v.sky,
          look: v.look,
          animate: v.skyMotion,
          moonPhase: moonPhase(v.now),
          season: v.seasonNow,
          figures: v.figures,
          layer: layer,
          bodyAt: bodyAt,
          stillAt: v.skyTime ?? 13.7,
        );
        return Stack(
          children: [
            Positioned.fill(child: background ?? sky(SkyLayer.all)),
            SafeArea(
              bottom: false,
              // Ingen stretch i kanterna: Android-stretchen ritar listan i
              // ett eget lager, och där ser suddningen bakom menyknappen och
              // glasrutorna inte himlen (molnet syntes skarpt en halv
              // sekund när listan slog i toppen). Dra ner för att uppdatera
              // fungerar som förut.
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(overscroll: false),
                child: RefreshIndicator(onRefresh: onRefresh, child: body),
              ),
            ),
          ],
        );
      },
    ),
  );
}

// ---------------------------------------------------------------- delar

Widget _placeAndStatus(
  ScreenData v,
  Palette p, {
  bool center = false,
  Palette? sheet,
}) {
  // Ett tryck på ortnamnet öppnar Platser (som i menyn).
  final text = Builder(
    builder: (context) => Semantics(
      button: true,
      label: tr.homeChangePlace(v.place),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => PlacesPage(sky: v.sky)),
        ),
        // Minst 48 dp högt att trycka på (var 46).
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: center
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Text(v.place, style: textStyle(p, 22, FontWeight.w700)),
              if (v.clock case final clock?)
                Text(clock, style: textStyle(p, 14, FontWeight.w700)),
              if (v.onStatus case final tap?)
                // Platsen avstängd: statusraden och under den en rad som
                // säger att man kan trycka (användaren 2026-12-02: bara en
                // understruken rad syntes inte som något att trycka på).
                Semantics(
                  button: true,
                  label: tr.homeLocationSettings,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: tap,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: center
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        Text(
                          v.status,
                          style: textStyle(p, 13, FontWeight.w600, soft: true),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: textStyle(p, 13, FontWeight.w700).color,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  tr.homeLocationTurnOn,
                                  style: textStyle(p, 13, FontWeight.w700)
                                      .copyWith(
                                        decoration: TextDecoration.underline,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  v.status,
                  style: textStyle(p, 13, FontWeight.w600, soft: true),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  return Row(
    children: [
      // Lika bred tom yta till vänster, så att centrerad text hamnar mitt på.
      if (center) const SizedBox(width: 48),
      Expanded(child: center ? Center(child: text) : text),
      MenuButton(palette: p, sheet: sheet),
    ],
  );
}

/// Menyknappen uppe till höger: platser och inställningar.
class MenuButton extends StatelessWidget {
  const MenuButton({super.key, required this.palette, this.sheet});

  /// Knappen står på himlen; menyn och inställningarna följer rutornas
  /// palett ([sheet], annars samma).
  final Palette palette;
  final Palette? sheet;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.white.withValues(alpha: p.dark ? 0.12 : 0.55),
          child: InkWell(
            onTap: () => _openMenu(context, sheet ?? p, sky: p),
            child: SizedBox.square(
              dimension: 48,
              child: Icon(
                Icons.menu_rounded,
                color: p.ink,
                semanticLabel: tr.menu,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openMenu(BuildContext context, Palette p, {required Palette sky}) {
    final sheet = p.dark ? const Color(0xFF1F2850) : const Color(0xFFF7FAFD);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: sheet,
      showDragHandle: true,
      // Annars får arket bara 9/16 av höjden, och på låga skärmar (Fold,
      // liggande) klipptes Hjälp och Om bort. Nu får det ta höjden det
      // behöver och rullar när inte ens hela skärmen räcker.
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (icon, title, text, open) in [
                (
                  Icons.place_rounded,
                  tr.menuPlaces,
                  tr.menuPlacesHint,
                  (BuildContext context) => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => PlacesPage(sky: sky),
                    ),
                  ),
                ),
                (
                  Icons.notifications_none_rounded,
                  tr.setNotificationsHeading,
                  tr.menuNotificationsHint,
                  (BuildContext context) => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => NotificationsPage(sky: sky),
                    ),
                  ),
                ),
                (
                  Icons.tune_rounded,
                  tr.menuSettings,
                  tr.menuSettingsHint,
                  (BuildContext context) => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsPage(sky: sky),
                    ),
                  ),
                ),
                (
                  Icons.widgets_outlined,
                  tr.menuWidgets,
                  tr.menuWidgetsHint,
                  (BuildContext context) => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => WidgetsPage(sky: sky),
                    ),
                  ),
                ),
                // Testarnas bygge: Googles test inför Play (play_test.dart).
                if (testerBuild)
                  (
                    Icons.shop_outlined,
                    tr.menuPlayTest,
                    tr.menuPlayTestHint,
                    (BuildContext context) => showPlayTest(context),
                  ),
                // Feedback hos testarna och i Play (links.dart showFeedback);
                // hemsidans supportsida överallt utom hos testarna.
                if (showFeedback)
                  (
                    Icons.chat_bubble_outline_rounded,
                    tr.menuFeedback,
                    tr.menuFeedbackHint,
                    (BuildContext context) => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => FeedbackPage(sky: sky),
                      ),
                    ),
                  ),
                if (!testerBuild)
                  (
                    Icons.help_outline_rounded,
                    tr.menuHelp,
                    tr.menuHelpHint,
                    (BuildContext context) => openLink(supportUrl),
                  ),
                if (showRating)
                  (
                    Icons.star_outline_rounded,
                    tr.menuRate,
                    tr.menuRateHint,
                    (BuildContext context) => openLink(playStoreUrl),
                  ),
                (
                  Icons.share_rounded,
                  tr.menuShare,
                  tr.menuShareHint,
                  (BuildContext context) =>
                      shareText(tr.shareText(appName, websiteUrl)),
                ),
                (
                  Icons.info_outline_rounded,
                  tr.aboutTitle(appName),
                  tr.menuAboutHint,
                  (BuildContext context) => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => AboutPage(sky: sky),
                    ),
                  ),
                ),
              ])
                ListTile(
                  leading: Icon(
                    icon,
                    color: p.dark
                        ? const Color(0xFFFFC46B)
                        : const Color(0xFF3D6A96),
                  ),
                  title: Text(title, style: textStyle(p, 16, FontWeight.w800)),
                  subtitle: Text(
                    text,
                    style: textStyle(p, 13, FontWeight.w600, soft: true),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onTap: () {
                    final outer = Navigator.of(context);
                    outer.pop();
                    open(outer.context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Temperaturen med ikon; [icon] av när himlens sol eller måne syns genom
/// rutan i stället (C3), och då hålls platsen till höger fri för den.
Widget _heroRow(ScreenData v, Palette p, {bool icon = true}) => Row(
  children: [
    if (icon) ...[WeatherIcon(v.look, size: 120), const SizedBox(width: 8)],
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Krymper hellre än bryter: med stor text i telefonen hamnade
          // gradtecknet på en egen rad.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '${v.h0.temperature.round()}°',
              maxLines: 1,
              style: textStyle(p, 88, FontWeight.w300).copyWith(height: 1),
            ),
          ),
          Text(v.look.text, style: textStyle(p, 22, FontWeight.w700)),
          if (v.today != null)
            Text(
              tr.homeMaxMin(v.today!.high.round(), v.today!.low.round()),
              style: textStyle(p, 16, FontWeight.w600, soft: true),
            ),
        ],
      ),
    ),
  ],
);

Widget _strip(ScreenData v, Palette p) => HorizonStrip(
  hours: v.upcoming.take(48).toList(),
  palette: p,
  sunFor: v.sunFor,
  animate: v.animate,
  nowLook: v.look,
);

Widget _daysList(ScreenData v, Palette p) => DaysList(
  days: v.days,
  palette: p,
  sunFor: v.sunFor,
  now: v.now,
  animate: v.animate,
  initiallyOpen: v.openDay,
);

/// Vädret direkt på himlen (C2): fri himmel ovanför, så att solen, månen,
/// molnen och fåglarna får plats, och temperaturen nere till vänster med en
/// mjuk skugga som håller texten läsbar över rörelserna.
Widget _openSky(ScreenData v, Palette p) => Builder(
  builder: (context) {
    final height = MediaQuery.sizeOf(context).height;
    final shadow = [
      Shadow(
        color: (p.dark ? Colors.black : Colors.white).withValues(alpha: 0.45),
        blurRadius: 12,
      ),
    ];
    TextStyle on(TextStyle t) => t.copyWith(shadows: shadow);
    return SizedBox(
      height: height * 0.42,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${v.h0.temperature.round()}°',
                  style: on(
                    textStyle(p, 96, FontWeight.w300).copyWith(height: 1),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: WeatherIcon(v.look, size: 64),
                ),
              ],
            ),
            Text(v.look.text, style: on(textStyle(p, 22, FontWeight.w700))),
            if (v.today != null)
              Text(
                tr.homeMaxMin(v.today!.high.round(), v.today!.low.round()),
                style: on(textStyle(p, 16, FontWeight.w600)),
              ),
            const SizedBox(height: 8),
            _summary(v, on(textStyle(p, 16, FontWeight.w600))),
          ],
        ),
      ),
    );
  },
);

/// Ett kort med rubrik och ikon (B och D).
Widget _card(
  Palette p, {
  String? title,
  Widget? icon,
  required Widget child,
  EdgeInsets padding = const EdgeInsets.all(16),
  Color? color,
}) => Container(
  margin: const EdgeInsets.only(bottom: 12),
  padding: padding,
  decoration: BoxDecoration(
    color:
        color ??
        (p.dark
            ? const Color(0xFF1F2850)
            : Colors.white.withValues(alpha: 0.94)),
    borderRadius: BorderRadius.circular(28),
    boxShadow: [
      BoxShadow(
        color: (p.dark ? Colors.black : const Color(0xFF5B7BA6)).withValues(
          alpha: 0.14,
        ),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title != null) ...[
        Row(
          children: [
            if (icon != null) ...[icon, const SizedBox(width: 8)],
            Text(title, style: textStyle(p, 16, FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 12),
      ],
      child,
    ],
  ),
);

Widget _symbol(IconData icon, Palette p) => Icon(
  icon,
  size: 22,
  color: p.dark ? const Color(0xFFFFC46B) : const Color(0xFF3D6A96),
);

// ------------------------------------------------------------ A: himmel

Widget _skyLayout(ScreenData v) {
  final p = v.sky;
  return ListView(
    padding: EdgeInsets.zero,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _placeAndStatus(v, p),
            const SizedBox(height: 16),
            _heroRow(v, p),
            const SizedBox(height: 16),
            _summary(v, textStyle(p, 16, FontWeight.w600)),
          ],
        ),
      ),
      _strip(v, p),
      const SizedBox(height: 24),
      ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            color: p.sheet,
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr.homeComingDays,
                  style: textStyle(p, 22, FontWeight.w700),
                ),
                const SizedBox(height: 8),
                _daysList(v, p),
                const SizedBox(height: 40),
                Text(tr.homeRightNow, style: textStyle(p, 22, FontWeight.w700)),
                const SizedBox(height: 16),
                Details(
                  clock: v.now,
                  now: v.h0,
                  today: v.today,
                  next24: v.next24,
                  sun: v.sunNow,
                  palette: p,
                  lat: v.forecast.lat,
                  lon: v.forecast.lon,
                ),
                const SizedBox(height: 40),
                AboutFooter(p),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

// ------------------------------------------------------------- B: kort

/// Den lugna färgtonen under himlen i B: himlens ton, ljus på dagen och
/// djup på natten.
Color _surface(Palette p) => p.dark
    ? Color.lerp(p.skyTop, const Color(0xFF0E1328), 0.55)!
    : Color.lerp(p.skyTop, Colors.white, 0.86)!;

Widget _cardsLayout(ScreenData v) {
  final p = v.sky;
  return ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _placeAndStatus(v, p),
            const SizedBox(height: 16),
            _heroRow(v, p),
          ],
        ),
      ),
      _card(
        p,
        title: tr.homeSummary,
        icon: _symbol(Icons.chat_bubble_outline_rounded, p),
        child: _summary(v, textStyle(p, 16, FontWeight.w600)),
      ),
      _card(
        p,
        title: tr.homeHourly,
        icon: _symbol(Icons.schedule_rounded, p),
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
        child: _strip(v, p),
      ),
      _card(
        p,
        title: tr.homeComingDays,
        icon: _symbol(Icons.calendar_month_rounded, p),
        child: _daysList(v, p),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: HourlyTap(
              Hourly.wind,
              v.next24,
              p,
              child: _card(p, child: WindDial(v.h0, p)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _card(
              p,
              child: SunArc(
                v.sunNow,
                v.now,
                p,
                lat: v.forecast.lat,
                lon: v.forecast.lon,
              ),
            ),
          ),
        ],
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: HourlyTap(
              Hourly.rain,
              v.next24,
              p,
              child: _card(p, child: InfoBlock.rain(v.next24, p)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: _card(p, child: InfoBlock.models(v.h0, p))),
        ],
      ),
      Padding(padding: const EdgeInsets.all(8), child: AboutFooter(p)),
    ],
  );
}

// ------------------------------------------------------------ C: rutor

/// Rutans färg på mörk botten: nattblått med en aning av rutans ton. Varma
/// toner (sol, pollen) tar ut blåtonen och blev gråsvarta, så alla får
/// samma färgmättnad som de blå.
Color _darkTile(Color tint) {
  final hsl = HSLColor.fromColor(
    Color.lerp(const Color(0xFF0D1229), tint, 0.1)!,
  );
  return hsl.withSaturation(max(hsl.saturation, 0.3)).toColor();
}

/// En ruta i C: halvgenomskinlig med en egen färgton. [clear] gör den till
/// klart glas där himlen och rörelserna syns tydligt igenom.
Widget _tile(
  Palette p,
  Color tint,
  Widget child, {
  EdgeInsets padding = const EdgeInsets.all(16),
  bool clear = false,
  Widget? overlay,
}) => ClipRRect(
  borderRadius: BorderRadius.circular(24),
  child: Stack(
    // Rutan fyller höjden den får (lika höga rutor i ett par).
    fit: StackFit.passthrough,
    children: [
      // Ingen oskärpa av himlen bakom: den räknades om i varje bild när
      // himlen rörde sig och fick scrollningen att hacka. Lite tätare färg
      // i stället.
      Container(
        padding: padding,
        decoration: BoxDecoration(
          color: p.dark
              ? _darkTile(tint).withValues(alpha: clear ? 0.34 : 0.9)
              : Color.lerp(
                  Colors.white,
                  tint,
                  0.28,
                )!.withValues(alpha: clear ? 0.24 : 0.84),
          borderRadius: BorderRadius.circular(24),
          border: clear
              ? Border.all(
                  color: Colors.white.withValues(alpha: p.dark ? 0.18 : 0.6),
                  width: 1.2,
                )
              : null,
        ),
        child: child,
      ),
      // Ovanpå rutans innehåll, klippt till rutan (figurerna i C3).
      if (overlay != null) Positioned.fill(child: overlay),
    ],
  ),
);

/// Rutorna i par bredvid varandra, eller under varandra när telefonens
/// text är stor (över 140 %): i en halv bredd bröts orden mitt i
/// ("Fullmån-e") på en liten telefon med 200 % text.
Widget _bento(ScreenData v, {bool open = false, bool glass = false}) => Builder(
  builder: (context) => _bentoLayout(
    v,
    open: open,
    glass: glass,
    stacked: MediaQuery.textScalerOf(context).scale(10) > 14,
  ),
);

Widget _bentoLayout(
  ScreenData v, {
  bool open = false,
  bool glass = false,
  bool stacked = false,
}) {
  // Rutorna efter inställningen Ljust/mörkt; det som står direkt på himlen
  // (ortnamnet, glasrutan, texten längst ner) efter himlen.
  final p = v.ui;
  final sky = v.sky;
  const gap = SizedBox(width: 10, height: 10);
  // Rutorna i ett par blir lika höga (den högsta bestämmer), så att det inte
  // blir glapp under den kortare.
  Widget pair(Widget a, Widget b) => stacked
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [a, gap, b],
        )
      : IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: a),
              gap,
              Expanded(child: b),
            ],
          ),
        );
  Widget fill(Widget w) => stacked ? w : Expanded(child: w);
  Widget tile(HomeTile t) => _homeTile(v, p, t);
  // Vädret nu, timmarna, kommande dagar, sedan resten.
  return ListView(
    // Alla rutor byggs och ritas direkt (de är få): annars ritades varje
    // ruta första gången när den rullade in, och just den bilden blev sen.
    scrollCacheExtent: const ScrollCacheExtent.pixels(4000),
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 14),
        child: _placeAndStatus(v, sky, sheet: p),
      ),
      if (open)
        _openSky(v, sky)
      else
        Builder(
          builder: (context) {
            final hero = glass ? sky : p;
            return _tile(
              hero,
              const Color(0xFFFFE3A6),
              clear: glass,
              // Fåglar, löv och blomblad flyger framför glaset (bara här, så
              // att de andra rutorna går att läsa).
              overlay: glass
                  ? SkyBackground(
                      palette: sky,
                      look: v.look,
                      animate: v.skyMotion,
                      stillAt: v.skyTime ?? 13.7,
                      season: v.seasonNow,
                      figures: v.figures,
                      layer: SkyLayer.front,
                    )
                  : null,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _heroRow(v, hero, icon: !(glass && skyHasBody(v.look))),
                  const SizedBox(height: 12),
                  _summary(v, textStyle(hero, 16, FontWeight.w600)),
                  // Dagens extra: bara när något händer (högtid, fullmåne …).
                  for (final h in v.highlights.take(2)) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SizedBox.square(
                          dimension: 24,
                          child: h.moonPhase != null
                              ? CustomPaint(painter: MoonPainter(h.moonPhase!))
                              : DayIconView(h.icon!, size: 24),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            h.text,
                            style: textStyle(hero, 15, FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      // SMHI:s varningar först under nu-rutan (högst tre).
      for (final w in v.warnings.take(3)) ...[
        gap,
        _tile(
          p,
          warningTint(w.level),
          WarningNow(w, v.now, p),
          padding: const EdgeInsets.all(8),
        ),
      ],
      // Regnradarn direkt under, men bara när det regnar eller ska regna
      // inom två timmar.
      if (v.nowcast?.rainAhead(v.now) ?? false) ...[
        gap,
        _tile(p, const Color(0xFFC7D8FF), RainNow(v.nowcast!, v.now, p)),
      ],
      // Vägvädret under radarn, bara när det finns något att varna för.
      if (AppSettings.current.roads && (v.roads?.warns ?? false)) ...[
        gap,
        _tile(p, const Color(0xFFFFE9A8), RoadNow(v.roads!, v.place, v.now, p)),
      ],
      gap,
      _tile(
        p,
        const Color(0xFFBFE3FF),
        _strip(v, p),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      // Vardagstipsen efter timmarna, bara när något är aktuellt.
      if (v.tips.isNotEmpty) ...[
        gap,
        _tile(p, const Color(0xFFD9F2C4), TipsTile(v.tips, p)),
      ],
      gap,
      _tile(p, const Color(0xFFE2DBFF), _daysList(v, p)),
      // Rutorna som går att flytta och dölja (Inställningar → Startsidan),
      // i vald ordning; pollen bara där det finns mätningar.
      for (final row in tileRows([
        for (final t in AppSettings.current.shownTiles)
          if (t != HomeTile.pollen ||
              pollenCovers(v.forecast.lat, v.forecast.lon))
            t,
      ])) ...[
        gap,
        switch (row) {
          PairRow(:final a, :final b) => pair(tile(a), tile(b)),
          WideRow(:final tile) => _homeTile(v, p, tile, wide: true),
          SunRow(:final sun, :final beside, :final sunFirst) => () {
            // Den första lilla fyller ut höjden bredvid Sol och måne; under
            // varandra finns ingen höjd att fylla.
            final column = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                fill(tile(beside.first)),
                for (final t in beside.skip(1)) ...[gap, tile(t)],
              ],
            );
            return sunFirst ? pair(tile(sun), column) : pair(column, tile(sun));
          }(),
        },
      ],
      // Om appen sist, som en egen ruta.
      gap,
      _tile(p, const Color(0xFFE4E8F0), AboutFooter(p)),
    ],
  );
}

/// En av rutorna som går att flytta och dölja. Ett långt tryck öppnar
/// Inställningar → Startsidan. [wide]: ensam över hela bredden.
Widget _homeTile(ScreenData v, Palette p, HomeTile t, {bool wide = false}) {
  final child = switch (t) {
    HomeTile.wind => HourlyTap(
      Hourly.wind,
      v.next24,
      p,
      child: _tile(
        p,
        const Color(0xFFCDE8FF),
        WindDial(v.h0, p, compact: !wide),
      ),
    ),
    HomeTile.uv => HourlyTap(
      Hourly.uv,
      v.next24,
      p,
      uv: v.pollen?.uv ?? const {},
      child: _tile(p, const Color(0xFFFFE7A8), UvBlock(v.pollen, v.now, p)),
    ),
    HomeTile.sun => SunCalendarTap(
      v.now,
      p,
      lat: v.forecast.lat,
      lon: v.forecast.lon,
      child: _tile(
        p,
        const Color(0xFFFFD9B0),
        SunArc(v.sunNow, v.now, p, lat: v.forecast.lat, lon: v.forecast.lon),
      ),
    ),
    HomeTile.rain => HourlyTap(
      Hourly.rain,
      v.next24,
      p,
      child: _tile(p, const Color(0xFFD6CCFF), InfoBlock.rain(v.next24, p)),
    ),
    HomeTile.models => _tile(
      p,
      const Color(0xFFC9F0DD),
      InfoBlock.models(v.h0, p),
    ),
    HomeTile.humidity => HourlyTap(
      Hourly.humidity,
      v.next24,
      p,
      child: _tile(p, const Color(0xFFCFEFFA), InfoBlock.humidity(v.h0, p)),
    ),
    HomeTile.feelsLike => HourlyTap(
      Hourly.feelsLike,
      v.next24,
      p,
      child: _tile(p, const Color(0xFFFFD6D6), InfoBlock.feelsLike(v.h0, p)),
    ),
    HomeTile.pollen => PollenTap(
      v.pollen,
      v.now,
      p,
      child: _tile(p, const Color(0xFFFFF0A8), PollenBlock(v.pollen, v.now, p)),
    ),
  };
  return Builder(
    builder: (context) => GestureDetector(
      onLongPress: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => HomeTilesPage(sky: v.sky)),
        );
      },
      child: child,
    ),
  );
}

// ---------------------------------------------------------- D: pastell

/// Pastellhimlen i D: persika vid sol, ljusblått vid halvklart, mint vid
/// moln, lavendel vid regn, isblått vid snö; plommon på natten.
Palette pastel(Look look, bool dark) {
  if (dark) {
    return const Palette(
      skyTop: Color(0xFF3A2F66),
      skyBottom: Color(0xFF1C2142),
      dark: true,
    );
  }
  if (look.thunder) {
    return const Palette(
      skyTop: Color(0xFFC7C2EC),
      skyBottom: Color(0xFFEDEBF8),
      dark: false,
    );
  }
  return switch ((look.fall, look.cover)) {
    (Fall.snow || Fall.sleet, _) => const Palette(
      skyTop: Color(0xFFDCE9FA),
      skyBottom: Color(0xFFF8FBFF),
      dark: false,
    ),
    (Fall.rain || Fall.drizzle, _) => const Palette(
      skyTop: Color(0xFFD9D4F7),
      skyBottom: Color(0xFFF3F1FC),
      dark: false,
    ),
    (_, Cover.mostly || Cover.overcast) => const Palette(
      skyTop: Color(0xFFCDEBE0),
      skyBottom: Color(0xFFF2F8F5),
      dark: false,
    ),
    (_, Cover.partly) => const Palette(
      skyTop: Color(0xFFCFE6FF),
      skyBottom: Color(0xFFFFF1E6),
      dark: false,
    ),
    _ => const Palette(
      skyTop: Color(0xFFFFD6B3),
      skyBottom: Color(0xFFFFF4E8),
      dark: false,
    ),
  };
}

Widget _pastelLayout(ScreenData v) {
  final p = pastel(v.look, v.sky.dark);
  return ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
    children: [
      _placeAndStatus(v, p, center: true),
      const SizedBox(height: 8),
      Center(child: WeatherIcon(v.look, size: 150)),
      Center(
        child: Text(
          '${v.h0.temperature.round()}°',
          style: textStyle(p, 88, FontWeight.w300).copyWith(height: 1),
        ),
      ),
      Center(
        child: Text(v.look.text, style: textStyle(p, 22, FontWeight.w700)),
      ),
      if (v.today != null)
        Center(
          child: Text(
            tr.homeDayNight(v.today!.high.round(), v.today!.low.round()),
            style: textStyle(p, 16, FontWeight.w600, soft: true),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: _summary(
          v,
          textStyle(p, 16, FontWeight.w600),
          align: TextAlign.center,
        ),
      ),
      _card(
        p,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: _strip(v, p),
      ),
      _card(p, title: tr.homeComingDays, child: _daysList(v, p)),
      _card(
        p,
        title: tr.homeRightNow,
        child: Details(
          clock: v.now,
          now: v.h0,
          today: v.today,
          next24: v.next24,
          sun: v.sunNow,
          palette: p,
          lat: v.forecast.lat,
          lon: v.forecast.lon,
        ),
      ),
      Padding(padding: const EdgeInsets.all(8), child: AboutFooter(p)),
    ],
  );
}
