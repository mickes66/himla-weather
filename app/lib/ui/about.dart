import 'package:flutter/material.dart';

import '../app_name.dart';
import '../data/app_info.dart';
import '../data/app_settings.dart';
import '../data/changelog.dart';
import 'look.dart';
import 'welcome.dart';
import 'whats_new.dart';
import '../data/language.dart';
import '../data/links.dart';
import 'insets.dart';

/// Licenserna för typsnittet och de öppna paketen appen bygger på
/// (Flutters egen sida), med ikonen, namn, version och upphov överst.
void showLicenses(BuildContext context, String? version) => showLicensePage(
  context: context,
  applicationIcon: Padding(
    padding: const EdgeInsets.all(12),
    child: Image.asset('assets/om-appen.png', width: 96, height: 96),
  ),
  applicationName: appName,
  applicationVersion: version,
  applicationLegalese: tr.aboutRights(appCopyright),
);

/// Sidan Om Himla Väder (menyn, och länken längst ner): ikonen, version,
/// upphov, vad appen gör och kan, integritet, källor, ändringsloggen och
/// licenserna. Plats för mer om hur appen kom till.
class AboutPage extends StatefulWidget {
  const AboutPage({super.key, required this.sky});

  /// Himlens palett just nu; sidan följer inställningen Tema.
  final Palette sky;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String? _version;

  @override
  void initState() {
    super.initState();
    appVersion().then((v) {
      if (mounted) setState(() => _version = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.sky.forAppearance(AppSettings.current.appearance);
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
          height: 1.4,
        );
    Widget section(String heading, String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: style(14, FontWeight.w800, soft: true)),
          const SizedBox(height: 6),
          Text(text, style: style(15.5, FontWeight.w600)),
        ],
      ),
    );
    Widget feature(IconData icon, String title, String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$title ',
                    style: style(15.5, FontWeight.w800),
                  ),
                  TextSpan(text: text),
                ],
              ),
              style: style(15.5, FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        // Krymper hellre än kapas ("Tietoja sovelluksesta …", stor text).
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            tr.aboutTitle(appName),
            style: style(20, FontWeight.w800),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: bottomRoom(context)),
        children: [
          const SizedBox(height: 12),
          Center(
            child: Image.asset('assets/om-appen.png', width: 112, height: 112),
          ),
          const SizedBox(height: 12),
          Center(child: Text(appName, style: style(26, FontWeight.w800))),
          if (_version != null)
            Center(
              child: Text(
                tr.aboutVersion('$_version$variantSuffix'),
                style: style(14, FontWeight.w700, soft: true),
              ),
            ),
          Center(
            child: Text(
              appCopyright,
              style: style(14, FontWeight.w700, soft: true),
            ),
          ),
          section(tr.aboutHeading.toUpperCase(), tr.aboutText(appName)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Text(
              tr.aboutFeaturesHeading.toUpperCase(),
              style: style(14, FontWeight.w800, soft: true),
            ),
          ),
          feature(Icons.water_drop_rounded, tr.aboutRadar, tr.aboutRadarText),
          feature(
            Icons.warning_amber_rounded,
            tr.aboutWarnings,
            tr.aboutWarningsText,
          ),
          feature(
            Icons.notifications_active_rounded,
            tr.aboutNotifications,
            tr.aboutNotificationsText,
          ),
          feature(Icons.wb_twilight_rounded, tr.aboutDaily, tr.aboutDailyText),
          feature(
            Icons.directions_car_rounded,
            tr.aboutRoads,
            tr.aboutRoadsText,
          ),
          feature(Icons.lightbulb_rounded, tr.aboutTips, tr.aboutTipsText),
          feature(
            Icons.favorite_rounded,
            tr.aboutFavourites,
            tr.aboutFavouritesText,
          ),
          feature(Icons.celebration_rounded, tr.aboutExtra, tr.aboutExtraText),
          feature(
            Icons.thermostat_rounded,
            tr.aboutTemperature,
            tr.aboutTemperatureText,
          ),
          feature(Icons.widgets_outlined, tr.aboutWidgets, tr.aboutWidgetsText),
          feature(Icons.place_rounded, tr.aboutPlaces, tr.aboutPlacesText),
          if (showFeedback)
            feature(
              Icons.chat_bubble_outline_rounded,
              tr.aboutFeedback,
              tr.aboutFeedbackText,
            ),
          feature(Icons.tune_rounded, tr.aboutSettings, tr.aboutSettingsText),
          // Betyget (bara i Play), hemsidan, support, integritet, källkoden
          // och (inte i Play) kaffet.
          if (showSiteLinks || showCoffee)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Text(
                tr.aboutLinksHeading.toUpperCase(),
                style: style(14, FontWeight.w800, soft: true),
              ),
            ),
          for (final (icon, title, hint, url) in [
            if (showRating)
              (
                Icons.star_outline_rounded,
                tr.aboutRate,
                tr.aboutRateHint,
                playStoreUrl,
              ),
            if (showSiteLinks)
              (
                Icons.public_rounded,
                tr.aboutWebsite,
                'himlaweather.com',
                websiteUrl,
              ),
            if (showSiteLinks)
              (
                Icons.help_outline_rounded,
                tr.menuHelp,
                tr.menuHelpHint,
                supportUrl,
              ),
            if (showSiteLinks)
              (
                Icons.privacy_tip_outlined,
                tr.aboutPrivacyLink,
                tr.aboutPrivacyLinkHint,
                privacyUrl,
              ),
            if (showSiteLinks)
              (
                Icons.code_rounded,
                tr.aboutSourceCode,
                tr.aboutSourceCodeHint,
                sourceUrl,
              ),
            if (showCoffee)
              (
                Icons.local_cafe_outlined,
                tr.aboutCoffee,
                tr.aboutCoffeeHint,
                coffeeUrl,
              ),
          ])
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: Icon(icon, color: accent),
              title: Text(title, style: style(16, FontWeight.w800)),
              subtitle: Text(
                hint,
                style: style(14, FontWeight.w600, soft: true),
              ),
              trailing: Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: accent,
              ),
              onTap: () => openLink(url),
            ),
          // Integritet och källor efter länkarna, så att kaffet syns tidigt.
          section(
            tr.aboutPrivacyHeading.toUpperCase(),
            showFeedback ? tr.aboutPrivacy : tr.aboutPrivacyPublic,
          ),
          section(tr.aboutSourcesHeading.toUpperCase(), tr.aboutSources),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(Icons.new_releases_outlined, color: accent),
            title: Text(tr.aboutNews, style: style(16, FontWeight.w800)),
            subtitle: Text(
              tr.aboutNewsHint,
              style: style(14, FontWeight.w600, soft: true),
            ),
            onTap: () async {
              final news = await loadChangelog();
              if (context.mounted) showWhatsNew(context, news, all: true);
            },
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(Icons.waving_hand_outlined, color: accent),
            title: Text(tr.aboutWelcome, style: style(16, FontWeight.w800)),
            subtitle: Text(
              tr.aboutWelcomeHint,
              style: style(14, FontWeight.w600, soft: true),
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WelcomePage(again: true)),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(Icons.description_outlined, color: accent),
            title: Text(tr.aboutLicenses, style: style(16, FontWeight.w800)),
            subtitle: Text(
              tr.aboutLicensesHint,
              style: style(14, FontWeight.w600, soft: true),
            ),
            onTap: () => showLicenses(context, _version),
          ),
        ],
      ),
    );
  }
}

/// Längst ner på skärmen: "Himla Väder 0.7.0-alpha · © 2026 …", en mening
/// om hur prognosen görs och en knapp till sidan Om Himla Väder, där
/// källorna står.
class AboutFooter extends StatefulWidget {
  const AboutFooter(this.p, {super.key});

  final Palette p;

  @override
  State<AboutFooter> createState() => _AboutFooterState();
}

class _AboutFooterState extends State<AboutFooter> {
  String? _version;

  @override
  void initState() {
    super.initState();
    appVersion().then((v) {
      if (mounted) setState(() => _version = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    TextStyle style(FontWeight w, {bool soft = true}) => TextStyle(
      fontFamily: 'Nunito',
      fontSize: 13,
      fontWeight: w,
      color: soft ? p.inkSoft : p.ink,
      height: 1.3,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${[appName, ?_version].join(' ')}$variantSuffix · $appCopyright',
          style: style(FontWeight.w800, soft: false),
        ),
        const SizedBox(height: 6),
        Text(tr.footerText(appName), style: style(FontWeight.w600)),
        const SizedBox(height: 12),
        // En tydlig knapp, inte bara understruken text, och bredvid
        // "Bjud på en kaffe" i samma dämpade stil (inte i Play-bygget).
        // Centrerad; blir raden för lång (engelska, stor text) hamnar
        // kaffet på en egen rad, också centrerad.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Material(
                color: p.inkFaint,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => AboutPage(sky: widget.p),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 14, 0),
                    // Minst 48 dp högt att trycka på.
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: p.ink,
                          ),
                          const SizedBox(width: 6),
                          // Får radbrytas: längre på engelska och med stor text.
                          Flexible(
                            child: Text(
                              tr.footerMore(appName),
                              style: style(FontWeight.w800, soft: false),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (showCoffee)
                Material(
                  color: p.inkFaint,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => openLink(coffeeUrl),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 14, 0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_cafe_outlined,
                              size: 18,
                              color: p.ink,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                tr.aboutCoffee,
                                style: style(FontWeight.w800, soft: false),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
