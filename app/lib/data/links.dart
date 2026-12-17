import 'language.dart';

import 'app_update.dart' show testerBuild;

export 'app_update.dart' show testerBuild;

/// Byggvarianterna:
///
/// - **Testarnas** (`scripts/bygg-testversion.sh`, [testerBuild]): letar
///   efter nya versioner, har Feedback i menyn och säger "testversion" i
///   välkomsten.
/// - **Den offentliga** (GitHub, F-Droid; ett vanligt release-bygge): ingen
///   uppdateringskoll och ingen Feedback; i stället Hjälp och support
///   (hemsidans supportsida) och länkarna på Om appen.
/// - **Play** (`--dart-define=PLAY=true`): som den offentliga, men utan
///   kaffelänken (Googles regler för betalningar) och med Feedback i menyn.
const playBuild = bool.fromEnvironment('PLAY');

/// Googles stängda test pågår. Vid släppet på Play: byt till false här, så
/// försvinner Feedback ur Play-bygget och Betygsätt appen kommer fram
/// (`--dart-define=CLOSED_TEST=false` visar det i förväg).
const closedTest = bool.fromEnvironment('CLOSED_TEST', defaultValue: true);

/// Feedback i menyn: hos testarna, och i Play-bygget, som under Googles
/// stängda test har testare som inte når oss på annat sätt (2026-12-05:
/// inlägget och testtjänsten hänvisade dem till Feedback, som bara fanns i
/// testarnas bygge). Bara under det stängda testet ([closedTest]). Det
/// offentliga bygget har Hjälp och support i stället.
const showFeedback = testerBuild || (playBuild && closedTest);

/// Betygsätt appen på Om appen: bara i Play-bygget, och först efter det stängda testet
/// (testare kan inte skriva offentliga recensioner).
const showRating = playBuild && !closedTest;

/// Kaffelänken: inte i Play-bygget.
const showCoffee = !playBuild;

/// Hemsidan på appens språk: svenska sidor på svenska, annars engelska
/// (hemsidan finns bara på de två).
String _page(String sv, String en) =>
    '$_site/${Language.current == 'sv' ? sv : en}';

/// Hemsidan och källkoden är ute (himlaweather.com och det offentliga
/// GitHub-förrådet publiceras samtidigt, se TODO). Innan dess döljs
/// länkarna dit i testarnas bygge, så att de inte får en sida som inte
/// finns, och det offentliga bygget går till testsidan (samma sidor, se
/// site/testsida.sh). Sätt true när hemsidan publiceras.
const siteLive = true;

/// Länkarna till hemsidan, supporten, integriteten och koden på Om appen:
/// alltid i de offentliga byggena (så ser de ut vid släppet), hos testarna
/// först när hemsidan är ute.
const showSiteLinks = siteLive || !testerBuild;

const _site = siteLive
    ? 'https://himlaweather.com'
    : 'https://himlaweather-test.mickes66.workers.dev';

String get websiteUrl => _page('sv/', '');
String get supportUrl => _page('sv/support/', 'support/');
String get privacyUrl => _page('sv/integritet/', 'privacy/');

const sourceUrl = 'https://github.com/mickes66/himla-weather';

/// Appens sida på Google Play, där betyget sätts; öppnas i Play-appen.
const playStoreUrl =
    'https://play.google.com/store/apps/details?id=com.himlaweather.app';
const coffeeUrl = 'https://buymeacoffee.com/himlaweather';

/// Bakom versionsnumret på Om appen och längst ner, så att det alltid syns
/// vilket bygge som är installerat: "1.8.3-alpha (test)", "(Play)"; det
/// offentliga har inget tillägg.
const variantSuffix = testerBuild ? ' (test)' : (playBuild ? ' (Play)' : '');

/// Bygget i feedbackens versionsrad ("2.0.4-play"), så att det syns i
/// mejlet vem som skrev: en testare eller någon i Googles test.
String feedbackVersion(
  String version, {
  bool tester = testerBuild,
  bool play = playBuild,
}) => tester ? '$version-test' : (play ? '$version-play' : version);
