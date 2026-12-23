// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get menuPlaces => 'Platser';

  @override
  String get menuPlacesHint => 'Sök ort, eller spara hem, jobb och stuga';

  @override
  String get menuSettings => 'Inställningar';

  @override
  String get menuSettingsHint => 'Plats, tema, tips och enheter';

  @override
  String get menuNotificationsHint => 'Regn, varningar och dagens väder';

  @override
  String get notifyFollowOff =>
      'Notiserna gäller platsen där du senast öppnade appen. Ska de följa med dig, slå på Följ med i bakgrunden under Inställningar.';

  @override
  String get notifyFollowOn =>
      'Notiserna följer med dig (Följ med i bakgrunden under Inställningar).';

  @override
  String get menuWidgets => 'Widgetar';

  @override
  String get menuWidgetsHint => 'Vädret på hemskärmen';

  @override
  String get menuFeedback => 'Feedback';

  @override
  String get menuFeedbackHint => 'Tyck till om appen, fel eller idéer';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLanguageHint => 'Appens språk';

  @override
  String get settingsLanguageSystem => 'Som telefonen';

  @override
  String get settingsLanguageTrial =>
      'Översättningen är på prov: säg gärna till under Feedback om något låter fel.';

  @override
  String get cancel => 'Avbryt';

  @override
  String get notNow => 'Inte nu';

  @override
  String get openSettings => 'Öppna inställningar';

  @override
  String get setIconDialogTitle => 'Byta appikon?';

  @override
  String get setIconDialogText =>
      'På en del telefoner försvinner ikonen från hemskärmen när den byts. Den finns kvar bland apparna och kan läggas dit igen. Appen kan också stängas en gång. Widgetarna påverkas inte.';

  @override
  String get setIconDialogChange => 'Byt';

  @override
  String get setExactDialogTitle => 'Notisen på minuten?';

  @override
  String get setExactDialogText =>
      'För Dagens väder behöver appen tillståndet Alarm och påminnelser (i telefonens inställningar), så att notiserna kommer på tiden. Utan det kommer de inom en timme efter tiden.';

  @override
  String get setNotificationsHeading => 'Notiser';

  @override
  String get setNotificationsAndroidOnly =>
      'Notiser finns än så länge bara på Android.';

  @override
  String get setNotificationsOff => 'Notiser är avstängda för appen';

  @override
  String get setNotificationsOffHint =>
      'Tryck för att slå på dem i telefonens inställningar';

  @override
  String get setWarnings => 'Vädervarningar';

  @override
  String get setWarningsHint =>
      'När vädertjänsten varnar där du är (Sverige, Norge, Finland, Danmark): gul, orange eller röd varning';

  @override
  String get setRain => 'Regnvarning';

  @override
  String get setRainHint => 'När radarn ser regn på väg';

  @override
  String get setStop => 'Snart uppehåll';

  @override
  String get setStopHint => 'När regnet håller på att sluta';

  @override
  String get setLead => 'Hur långt innan';

  @override
  String get setLeadHint => 'Ungefär så långt innan regnet kommer eller slutar';

  @override
  String get setLeadHour => '1 timme';

  @override
  String get setSensitivity => 'Känslighet';

  @override
  String get setSensitivityLight => 'Varnar även för lätt regn och dugg';

  @override
  String get setSensitivityRain => 'Varnar bara när det blir riktigt regn';

  @override
  String get setSensitivityLightOption => 'Även dugg';

  @override
  String get setSensitivityRainOption => 'Bara regn';

  @override
  String get setDaily => 'Dagens väder';

  @override
  String get setDailyHint =>
      'En kort notis med temperatur, väder och en väderbild. Under Tyst på natten kommer den utan ljud.';

  @override
  String get setDailyMorning => 'Förmiddag';

  @override
  String get setDailyMorningHint => 'Förmiddagen, och regn senare på dagen';

  @override
  String get setDailyMidday => 'Eftermiddag';

  @override
  String get setDailyMiddayHint => 'Eftermiddagen, och regn ikväll';

  @override
  String get setDailyEvening => 'Kväll';

  @override
  String get setDailyEveningHint => 'Kvällen, natten och imorgon, månen';

  @override
  String get setDailyEveningHintAurora =>
      'Kvällen, natten och imorgon, månen och norrsken';

  @override
  String get setNotExact => 'Kommer inom en timme efter tiden';

  @override
  String get setNotExactHint =>
      'Tryck för att låta appen ställa larm på minuten';

  @override
  String get setBattery => 'Notiserna kan bli sena';

  @override
  String get setBatteryHint =>
      'Telefonen sparar batteri på appen. Tryck och sätt appens batteriförbrukning till Obegränsad';

  @override
  String get setTyres => 'Däckbyte';

  @override
  String setTyresHint(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'En vecka innan: 9 april (dubbdäcken av) och 24 november (vinterdäck krävs)',
      'no': 'En vecka innan: 25 oktober (dubbdäck tillåtna) och annandag påsk (dubbdäcken av en vecka senare)',
      'noNorth': 'En vecka innan: 9 oktober (dubbdäck tillåtna) och 24 april (dubbdäcken av)',
      'dk': 'En vecka innan: 25 oktober (dubbdäck tillåtna) och 9 april (dubbdäcken av)',
      'fi': 'En vecka innan: 25 oktober (vinterdäck krävs) och 25 mars (dubbdäcken av)',
      'other': 'Bara i Sverige, Norge, Danmark och Finland',
    });
    return '$_temp0';
  }

  @override
  String get setStatusTemp => 'Temperaturen i statusfältet';

  @override
  String get setStatusTempHint =>
      'Temperaturen bredvid klockan, som en tyst notis som ligger kvar';

  @override
  String get setHolidaysHeading => 'Högtider';

  @override
  String get setHolidaysHere => 'Landet där du är';

  @override
  String setHolidaysHereHint(String country, String abroad, String name) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Sverige',
      'no': 'Norge',
      'dk': 'Danmark',
      'fi': 'Finland',
      'newYear': '$name (nyår)',
      'other': '$name (jul, påsk och nyår)',
    });
    String _temp1 = intl.Intl.selectLogic(abroad, {
      'yes': ' (telefonens region, du är utomlands)',
      'other': '',
    });
    return 'Högtiderna byter till landet där du är. Just nu: $_temp0$_temp1';
  }

  @override
  String get setHolidaysOtherCountry => 'ett annat land';

  @override
  String get setHolidaysAlso => 'Även';

  @override
  String get setHolidaysAlsoHint =>
      'Fler länders högtider, till exempel hemlandets när du bor någon annanstans';

  @override
  String countryName(String country) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Sverige',
      'no': 'Norge',
      'dk': 'Danmark',
      'fi': 'Finland',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get setThemeDays => 'Temadagar';

  @override
  String setThemeDaysHint(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'nordic': 'Alla hjärtans dag, våffeldagen och kanelbullens dag',
      'other': 'Alla hjärtans dag',
    });
    return '$_temp0';
  }

  @override
  String get setQuiet => 'Tyst på natten';

  @override
  String setQuietOn(String from, String to) {
    return 'Inga notiser $from–$to';
  }

  @override
  String get setQuietOff => 'Notiser dygnet runt';

  @override
  String get setQuietFrom => 'Från';

  @override
  String get setQuietTo => 'Till';

  @override
  String get setDemo => 'Visa en exempelnotis';

  @override
  String get setNotificationsAbout =>
      'Telefonen kollar regnradarn ungefär var 15:e minut, och var 10:e när det regnar.\n\nUtanför Norden når inte radarn. I stora delar av Väst- och Centraleuropa (ungefär från Irland, England och Madrid till Polen och Rom) används en prognos i stället: bara riktigt regn, och regnvarningen kommer en halvtimme tidigare eftersom prognosen kan slå fel på tiden. Längre bort kommer inga regnnotiser.';

  @override
  String get setLocationHeading => 'Plats';

  @override
  String get setFollow => 'Följ med i bakgrunden';

  @override
  String get setFollowOff =>
      'Widgetarna och notiserna gäller där du senast öppnade appen';

  @override
  String get setFollowOn => 'Widgetarna och notiserna gäller där du är';

  @override
  String get setFollowInfo => 'Mer om Följ med i bakgrunden';

  @override
  String get setFollowText =>
      'Med den här på läser appen telefonens plats även när appen är stängd, ungefär var 15:e minut och när en annan app ändå tagit fram platsen. Då gäller widgetarna, regnnotisen, vädervarningarna och dagens väder där du är, inte där du senast öppnade appen.\n\nPlatsen avrundas till ungefär en kilometer innan den lämnar telefonen, och appen byter plats först när du flyttat dig ett par kilometer. Prognosen hämtas direkt från Open-Meteo, som får den avrundade platsen. Regnradarn, varningarna och ortnamnen hämtas anonymt via appens egen server. Appen sparar ingen platshistorik och startar aldrig GPS:en själv för det här.\n\nAndroid frågar om appen får använda platsen hela tiden. Det går att stänga av här eller i telefonens inställningar när du vill.';

  @override
  String get setFollowTurnOn => 'Slå på';

  @override
  String get setFollowNeedsAlways =>
      'Följ med i bakgrunden behöver att appen får använda platsen hela tiden: Behörigheter → Plats i telefonens inställningar för appen.';

  @override
  String get widgetFollowOff =>
      'Widgetarna visar vädret där du senast öppnade appen. Ska de följa med dig, slå på Följ med i bakgrunden under Inställningar.';

  @override
  String get widgetFollowOn =>
      'Widgetarna följer med dig (Följ med i bakgrunden under Inställningar).';

  @override
  String get setRoadsHeading => 'Vägar';

  @override
  String get setRoads => 'Vägväder';

  @override
  String get setRoadsHint =>
      'Varnar för halka och besvärligt väglag i närheten';

  @override
  String get setTipsHeading => 'Vardagstips';

  @override
  String get setTipCar => 'Bilen';

  @override
  String get setTipCarHint =>
      'När det är dags att byta till vinter- eller sommardäck';

  @override
  String get setTipGarden => 'Trädgården';

  @override
  String get setTipGardenHint =>
      'Beskärning av äppelträd och frost som kan ta plantorna';

  @override
  String get setTipAurora => 'Norrsken';

  @override
  String get setTipAuroraHint =>
      'När det är klart och chans till norrsken på natten';

  @override
  String get setTipMushroom => 'Svampväder';

  @override
  String get setTipMushroomHint =>
      'Efter regn och milt väder på sensommaren och hösten';

  @override
  String get setLookHeading => 'Utseende';

  @override
  String get setTheme => 'Tema';

  @override
  String get setThemeSkyHint => 'Ljust på dagen, mörkt på natten';

  @override
  String get setThemeLightHint => 'Alltid ljust';

  @override
  String get setThemeDarkHint => 'Alltid mörkt';

  @override
  String get setThemeSky => 'Följer dygnet';

  @override
  String get setThemeLight => 'Ljust';

  @override
  String get setThemeDark => 'Mörkt';

  @override
  String get setMotion => 'Rörlig himmel';

  @override
  String get setMotionOn => 'Moln, regn och stjärnor rör sig';

  @override
  String get setMotionOff => 'Himlen står still (sparar lite batteri)';

  @override
  String get setFigures => 'Årstidsfigurer';

  @override
  String get setFiguresHint =>
      'Höstlöv, vårfåglar, sommaräng och snögubbe på drivan';

  @override
  String get setIcon => 'Appikon';

  @override
  String get setIconDarkHint => 'Mörk himmel, passar mörka teman';

  @override
  String get setIconLightHint => 'Ljus himmel';

  @override
  String get setIconLight => 'Ljus';

  @override
  String get setIconDark => 'Mörk';

  @override
  String get setUnitsHeading => 'Enheter';

  @override
  String get setWind => 'Vind';

  @override
  String get setWindHint => 'Vindstyrka och byar';

  @override
  String aboutRights(String copyright) {
    return '$copyright. Alla rättigheter förbehållna.';
  }

  @override
  String aboutTitle(String app) {
    return 'Om $app';
  }

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutHeading => 'Om appen';

  @override
  String aboutText(String app) {
    return '$app väger ihop upp till 13 vädermodeller i stället för att lita på en enda, och visar regnradarn de närmaste två timmarna. Hur modellerna vägs ihop bygger på ett eget test mot SMHI:s mätningar i Eskilstuna, Göteborg och Stockholm.';
  }

  @override
  String get aboutFeaturesHeading => 'Det här kan appen';

  @override
  String get aboutRadar => 'Regnradar.';

  @override
  String get aboutRadarText =>
      'Regnet de närmaste två timmarna: \"Lätt regn om 15 min\". Utanför Norden en prognos i kvartssteg i stället, och i de flesta länder säger EUMETNET:s radarbild hur det är just nu.';

  @override
  String get aboutWarnings => 'Vädervarningar';

  @override
  String get aboutWarningsText =>
      'från SMHI, MET Norway, FMI och DMI i Norden och från vädertjänsterna i resten av Europa (via MeteoAlarm, i Tyskland från DWD) där du är: gul, orange och röd, med hela texten ett tryck bort.';

  @override
  String get aboutNotifications => 'Notiser';

  @override
  String get aboutNotificationsText =>
      'vid vädervarningar, när regnet är på väg eller snart slutar och när det är dags att byta däck. Tyst på natten.';

  @override
  String get aboutDaily => 'Dagens väder';

  @override
  String get aboutDailyText =>
      'som notis för förmiddagen, eftermiddagen och kvällen, med väderbild: temperatur och väder, frost och halka, och chans till norrsken på kvällen.';

  @override
  String get aboutRoads => 'Vägväder';

  @override
  String get aboutRoadsText =>
      'från Trafikverkets stationer i Sverige, Fintraffics i Finland, Vejdirektoratets i Danmark och Statens vegvesens i Norge: halka och besvärligt väglag i närheten.';

  @override
  String get aboutTips => 'Vardagstips';

  @override
  String get aboutTipsText =>
      'som dyker upp när de passar: vinterdäck och sommardäck, beskära äppelträden, täcka plantorna, norrsken och svampväder.';

  @override
  String get aboutFavourites => 'Favoritväder:';

  @override
  String get aboutFavouritesText =>
      'sätt hjärta på väder du tycker om, så får du ibland en egen rad på startsidan när det kommer.';

  @override
  String get aboutExtra => 'Dagens extra';

  @override
  String get aboutExtraText =>
      'på själva dagen: högtider, fullmåne, meteorregn, förmörkelser och årets första frost eller sommardag.';

  @override
  String get aboutTemperature => 'Temperaturen just nu';

  @override
  String get aboutTemperatureText =>
      'rättad med SMHI:s stationer i närheten, plus pollen, luftfuktighet, känns som, och sol och måne med en kalender dag för dag.';

  @override
  String get aboutWidgets => 'Widgetar';

  @override
  String get aboutWidgetsText =>
      'på hemskärmen i fem varianter, med vädret nu, nästa regn, timmarna och dygnen. Och om du vill, temperaturen bredvid klockan i statusfältet.';

  @override
  String get aboutPlaces => 'Platser:';

  @override
  String get aboutPlacesText =>
      'din position, sparade platser och sök efter ort.';

  @override
  String get aboutFeedback => 'Feedback:';

  @override
  String get aboutFeedbackText => 'skriv vad du tycker direkt från menyn.';

  @override
  String get aboutSettings => 'Inställningar:';

  @override
  String get aboutSettingsText =>
      'allt ovan går att slå av eller ändra, liksom tema, rörlig himmel och rutornas ordning på startsidan.';

  @override
  String get aboutPrivacyHeading => 'Integritet';

  @override
  String get aboutPrivacy =>
      'Platsen avrundas till ungefär en kilometer i telefonen innan den skickas, även när du gett appen exakt plats. Inget konto och ingen spårning. Slår du på Följ med i bakgrunden (av från början) läses platsen även när appen är stängd, ungefär var 15:e minut och när en annan app ändå tagit fram platsen, avrundad på samma sätt. Regnradarn, vädervarningarna utanför Sverige, väglaget, molnen just nu och ortnamn hämtas anonymt via appens egen server (api.himlaweather.com). Utanför Norden hämtar telefonen regnradarn direkt från EUMETNET, som bara ser vilken del av Europa det gäller (en ruta på ungefär 100 mil), inte var du är. Feedback du skickar mejlas därifrån till den som gör appen.';

  @override
  String get aboutSourcesHeading => 'Källor';

  @override
  String get aboutSources =>
      'Prognoser: Open-Meteo (CC BY 4.0), med modeller från ECMWF, DWD, NOAA, Météo-France, UK Met Office, MET Norway, DMI, KNMI, ECCC, JMA och CMA. Mätningar: SMHI (CC BY 4.0). Vädervarningar: SMHI, MET Norway och FMI (CC BY 4.0), DMI och resten av Europa via MeteoAlarm (EUMETNET, CC BY 4.0), Tyskland DWD; varningsområdena Eurostat GISCO, © EuroGeographics för de administrativa gränserna. Molnen just nu i grannländerna: DMI, FMI och MET Norway (CC BY 4.0). Satellitbilden för molnen: innehåller modifierad EUMETSAT Meteosat-data 2026 (CC BY 4.0). Regnradar: MET Norway (CC BY 4.0), utanför Norden EUMETNET OPERA (CC BY 4.0) för regnet just nu och Open-Meteos kvartsprognos framåt. Pollen: CAMS via Open-Meteo. Vägväder: Trafikverket, i Finland Fintraffic / digitraffic.fi (CC BY 4.0), i Danmark Vejdirektoratet (vd.dk, CC BY 4.0), i Norge Statens vegvesen (NLOD). Norrsken: NOAA Space Weather Prediction Center. Förmörkelser: USNO och NASA. Ortnamn: telefonens egen tjänst, annars OpenStreetMap.';

  @override
  String get aboutNews => 'Nytt i appen';

  @override
  String get aboutNewsHint => 'Vad som ändrats i varje version';

  @override
  String get aboutLicenses => 'Licenser';

  @override
  String get aboutLicensesHint =>
      'Typsnittet och de öppna paket appen bygger på';

  @override
  String footerText(String app) {
    return '$app väger ihop upp till 13 vädermodeller efter en egen formel för temperatur, vind och nederbörd.';
  }

  @override
  String footerMore(String app) {
    return 'Läs mer om $app';
  }

  @override
  String get moonNew => 'Nymåne';

  @override
  String get moonWaxingCrescent => 'Tilltagande skära';

  @override
  String get moonFirstQuarter => 'Första kvarteret';

  @override
  String get moonWaxingGibbous => 'Tilltagande måne';

  @override
  String get moonFull => 'Fullmåne';

  @override
  String get moonWaningGibbous => 'Avtagande måne';

  @override
  String get moonLastQuarter => 'Sista kvarteret';

  @override
  String get moonWaningCrescent => 'Avtagande skära';

  @override
  String get detPrecipitation => 'Nederbörd';

  @override
  String get detDry => 'Torrt';

  @override
  String detPrecipitationChance(int percent) {
    return 'närmaste dygnet, risk upp till $percent%';
  }

  @override
  String get detNoRain => 'inget regn närmaste dygnet';

  @override
  String get detModels => 'Modellerna';

  @override
  String get detModelsAgree => 'Överens';

  @override
  String get detModelsMostlyAgree => 'Ganska överens';

  @override
  String get detModelsDisagree => 'Oense';

  @override
  String detModelsSay(int count, String temperature) {
    return '$count modeller säger $temperature just nu';
  }

  @override
  String get detHumidity => 'Luftfuktighet';

  @override
  String get detPullToRefresh => 'dra nedåt för att hämta';

  @override
  String get detMuggy => 'kvavt';

  @override
  String get detSlightlyMuggy => 'lite kvavt';

  @override
  String get detVeryHumid => 'mycket fuktig luft';

  @override
  String get detHumid => 'fuktig luft';

  @override
  String get detPleasant => 'behaglig luft';

  @override
  String get detDryAir => 'torr luft';

  @override
  String detDewPoint(String feel, int dew) {
    return '$feel, daggpunkt $dew°';
  }

  @override
  String get detFeelsLike => 'Känns som';

  @override
  String detFeelsColder(int degrees) {
    return 'blåsten gör att det känns $degrees° kallare';
  }

  @override
  String detFeelsWarmer(int degrees) {
    return 'fukten gör att det känns $degrees° varmare';
  }

  @override
  String get detFeelsSame => 'precis som termometern visar';

  @override
  String get uvLow => 'Låg';

  @override
  String get uvModerate => 'Måttlig';

  @override
  String get uvHigh => 'Hög';

  @override
  String get uvVeryHigh => 'Mycket hög';

  @override
  String get uvExtreme => 'Extrem';

  @override
  String get uvIndex => 'UV-index';

  @override
  String get detCouldNotFetch => 'kunde inte hämta';

  @override
  String get uvNoSun => 'ingen sol att tala om';

  @override
  String uvPeakNoProtection(String time, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'högst runt kl. $time $_temp0, inget solskydd behövs';
  }

  @override
  String uvProtection(String from, String to, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'solskydd rekommenderas kl. $from–$to $_temp0';
  }

  @override
  String get detWind => 'Vind';

  @override
  String detGusts(String speed) {
    return 'byar upp till $speed';
  }

  @override
  String get detSunMoon => 'Sol och måne';

  @override
  String get detPolarNight => 'Polarnatt';

  @override
  String get detMidnightSun => 'Midnattssol';

  @override
  String detDayLength(int hours, int minutes) {
    return 'dagen är $hours h $minutes min';
  }

  @override
  String get moonUpAllDay => 'Uppe hela dygnet';

  @override
  String moonSets(String time) {
    return 'Ner $time';
  }

  @override
  String get moonNotToday => 'Syns inte idag';

  @override
  String moonRises(String time) {
    return 'Upp $time';
  }

  @override
  String moonFullest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dagar',
      one: 'imorgon',
      zero: 'inatt',
    );
    return 'som fullast $_temp0';
  }

  @override
  String moonDarkest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dagar',
      one: 'imorgon',
      zero: 'inatt',
    );
    return 'som mörkast $_temp0';
  }

  @override
  String moonNextFull(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dagar',
      one: 'imorgon',
      zero: 'inatt',
    );
    return 'fullmåne $_temp0';
  }

  @override
  String moonNextNew(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dagar',
      one: 'imorgon',
      zero: 'inatt',
    );
    return 'nymåne $_temp0';
  }

  @override
  String get pollen => 'Pollen';

  @override
  String get pollenLow => 'Låga halter';

  @override
  String get pollenModerate => 'Måttliga halter';

  @override
  String get pollenHigh => 'Höga halter';

  @override
  String get pollenVeryHigh => 'Mycket höga halter';

  @override
  String get pollenMissing => 'Saknas';

  @override
  String get pollenCouldNotFetch => 'kunde inte hämta pollenprognosen';

  @override
  String get pollenNone => 'Ingen pollen';

  @override
  String get pollenNoneHint => 'inga halter att tala om idag';

  @override
  String get widgetSmall => 'Liten';

  @override
  String get widgetSmallText =>
      'Vädret nu, dagens högsta och lägsta och nästa regn.';

  @override
  String get widgetStrip => 'Smal rad';

  @override
  String get widgetStripText => 'Samma på en rad, med vinden. Tar minst plats.';

  @override
  String get widgetMedium => 'Mellan';

  @override
  String get widgetMediumText => 'Vädret nu och de fem närmaste timmarna.';

  @override
  String get widgetDays => 'Mellan med dygn';

  @override
  String get widgetDaysText =>
      'Som Stor fast tätare: nu, timmarna och två dygn framåt.';

  @override
  String get widgetLarge => 'Stor';

  @override
  String get widgetLargeText => 'Nu, timmarna och tre dygn framåt.';

  @override
  String get widgetCannotAdd =>
      'Hemskärmen kan inte ta emot widgetar från appen. Lägg till den från hemskärmen i stället.';

  @override
  String get widgetIntro =>
      'Lägg vädret på hemskärmen. Alla fem går att dra större eller mindre, och visar då mer eller mindre. De uppdateras av sig själva.';

  @override
  String get widgetLook => 'Utseende';

  @override
  String get widgetBackground => 'Bakgrund';

  @override
  String get widgetSolidHint => 'Täcker helt';

  @override
  String get widgetGlassHint => 'Bakgrundsbilden anas svagt';

  @override
  String get widgetClearHint => 'Bakgrundsbilden syns igenom';

  @override
  String get widgetSolid => 'Tät';

  @override
  String get widgetGlass => 'Halvtät';

  @override
  String get widgetClear => 'Genomskinlig';

  @override
  String get widgetNone => 'Ingen';

  @override
  String get widgetNoneHint => 'Bara text och ikoner. Välj Ljust för mörk text';

  @override
  String widgetExample(String name) {
    return 'Exempel på widgeten $name';
  }

  @override
  String get widgetAdd => 'Lägg till';

  @override
  String get widgetFromHome => 'Från hemskärmen';

  @override
  String widgetFromHomeText(String app) {
    return 'Håll fingret på en tom yta på hemskärmen, välj Widgetar och leta upp $app.';
  }

  @override
  String get save => 'Spara';

  @override
  String get undo => 'Ångra';

  @override
  String get placesNameHint => 'Till exempel Hem';

  @override
  String get placesNoPosition => 'Hittar ingen position just nu';

  @override
  String get placesSaveHere => 'Spara min position';

  @override
  String get placesSaveHereHint => 'Till exempel som Hem eller Jobb';

  @override
  String get placesSearch => 'Sök ort';

  @override
  String get placesClear => 'Rensa';

  @override
  String get placesNotFound => 'Hittar ingen ort som heter så.';

  @override
  String get placesSearchFailed =>
      'Kunde inte söka just nu. Kolla nätet och försök igen.';

  @override
  String get placesSearchRetry => 'Försök igen';

  @override
  String get placesMyPosition => 'Min position';

  @override
  String get placesMyPositionHint => 'Där du är just nu';

  @override
  String get placesSaved => 'Sparade platser';

  @override
  String placesRemove(String name) {
    return 'Ta bort $name';
  }

  @override
  String placesRemoved(String name) {
    return '$name borttagen';
  }

  @override
  String get placesRename => 'Döp om';

  @override
  String get placesAbout =>
      'Tryck på en plats för att se vädret där, håll inne för att döpa om den. Notiserna gäller alltid där du är, även när du tittar på en sparad plats.';

  @override
  String get now => 'Nu';

  @override
  String get hourlyHint => 'visar timmarna framåt';

  @override
  String get hourlyPullToRefresh => 'Dra nedåt på startsidan för att hämta.';

  @override
  String get hourlyRainAbout =>
      'Närmaste dygnet. Stapeln visar risken för regn, siffran hur mycket.';

  @override
  String get hourlyUvAbout =>
      'Timmarna med sol närmaste dygnet. Från UV 3 rekommenderas solskydd.';

  @override
  String get hourlyAbout => 'Närmaste dygnet, timme för timme';

  @override
  String hourlyGusts(String speed) {
    return 'byar $speed';
  }

  @override
  String hourlyDewPoint(int dew) {
    return 'dp $dew°';
  }

  @override
  String hourlyFeelsColder(String span) {
    return 'Blåsten gör att det känns $span kallare än termometern visar.';
  }

  @override
  String hourlyFeelsWarmer(String span) {
    return 'Fukten gör att det känns $span varmare.';
  }

  @override
  String get hourlyFeelsSame =>
      'Det känns som termometern visar närmaste dygnet.';

  @override
  String get hourlyLegendFeels => 'känns som';

  @override
  String get hourlyLegendThermometer => 'termometern';

  @override
  String get lookThunderShowers => 'Åskskurar';

  @override
  String get lookThunder => 'Åska';

  @override
  String get lookFog => 'Dimma';

  @override
  String get lookStarry => 'Stjärnklart';

  @override
  String get lookSun => 'Sol';

  @override
  String get lookPartly => 'Halvklart';

  @override
  String get lookMostlyCloudy => 'Mest moln';

  @override
  String get lookOvercast => 'Mulet';

  @override
  String get lookLightShowers => 'Lätta skurar';

  @override
  String get lookDrizzle => 'Duggregn';

  @override
  String get lookRainShowers => 'Regnskurar';

  @override
  String get lookRain => 'Regn';

  @override
  String get lookSleet => 'Snöblandat';

  @override
  String get lookSnowShowers => 'Snöbyar';

  @override
  String get lookSnow => 'Snö';

  @override
  String get windCalm => 'Lugnt';

  @override
  String get windLight => 'Svag vind';

  @override
  String get windModerate => 'Måttlig vind';

  @override
  String get windFresh => 'Frisk vind';

  @override
  String get windStrong => 'Hård vind';

  @override
  String get windStorm => 'Storm';

  @override
  String get windHurricane => 'Orkan';

  @override
  String get menu => 'Meny';

  @override
  String get menuAboutHint => 'Version, källor, integritet och licenser';

  @override
  String homeChangePlace(String place) {
    return '$place, byt plats';
  }

  @override
  String homeMaxMin(int high, int low) {
    return 'Max $high°, min $low°';
  }

  @override
  String homeDayNight(int high, int low) {
    return 'Dag $high°   Natt $low°';
  }

  @override
  String get homeComingDays => 'Kommande dagar';

  @override
  String get homeRightNow => 'Just nu';

  @override
  String get homeSummary => 'Sammanfattning';

  @override
  String get homeHourly => 'Timme för timme';

  @override
  String get noThanks => 'Nej tack';

  @override
  String get dailyAskText =>
      'En kort notis med vädret för förmiddagen, eftermiddagen och kvällen, kl. 06, 12 och 18 (tiderna ändrar du under Notiser).\n\nFör notiserna behöver appen tillståndet Alarm och påminnelser, så att de kommer på tiden.';

  @override
  String get dailyAskYes => 'Ja, ge tillstånd';

  @override
  String get warningTapForMore => 'Tryck för att läsa mer.';

  @override
  String get readMore => 'Läs mer';

  @override
  String warningSource(String source) {
    return 'Källa: $source';
  }

  @override
  String newsTitle(String app) {
    return 'Nytt i $app';
  }

  @override
  String get newsMore => 'Läs mer';

  @override
  String newsInAbout(String app) {
    return 'Mer om varje ändring under Om $app → Nytt i appen.';
  }

  @override
  String newsTitleVersion(String app, String version) {
    return 'Nytt i $app $version';
  }

  @override
  String get updateTitle => 'Ny version finns';

  @override
  String updateText(String app, String version) {
    return '$app $version finns att hämta. Ladda ner filen och öppna den för att uppdatera. Platser och inställningar finns kvar.';
  }

  @override
  String get testerThanksTitle => 'Tack för att du har testat!';

  @override
  String testerThanksText(String app) {
    return 'Stort tack för att du har varit med och testat $app! Nu är appen släppt för alla på GitHub och himlaweather.com, och snart finns den också i IzzyOnDroid och F-Droid.\n\nEn version för Google Play är på gång. För att bli godkänd där måste appen först testas en tid i Googles eget test, och vi blir glada om du vill vara med. Mer information kommer när det är dags.\n\nDu behöver inte göra något nu. Din app uppdateras som vanligt.';
  }

  @override
  String get playTestTitle => 'Var med i Google Play-testet';

  @override
  String playTestText(String app) {
    return '$app ska ut på Google Play. Innan Google godkänner appen måste minst 12 personer testa den där i 14 dagar, och vi blir jätteglada om du vill vara en av dem.\n\n1. Gå med i testgruppen med det Google-konto som Play Butik på telefonen använder.\n2. Öppna testsidan och tryck Bli testare.\n3. I Play Butik står det Öppna, eftersom du redan har appen. Då är du klar. Står det Installera, tryck på det: den ersätter appen du har nu, och dina platser och inställningar finns kvar.\n\nBehåll appen i minst 14 dagar. Uppdateringarna kommer sedan via Play.\n\nNär du går med i gruppen ser vi din e-postadress, men ingen annan i gruppen gör det.';
  }

  @override
  String get playTestGroup => '1. Gå med i testgruppen';

  @override
  String get playTestJoin => '2. Bli testare';

  @override
  String get menuPlayTest => 'Google Play-testet';

  @override
  String get menuPlayTestHint => 'Hjälp appen att bli godkänd på Play';

  @override
  String get later => 'Senare';

  @override
  String get download => 'Hämta';

  @override
  String get rainNoneTwoHours => 'Inget regn de närmaste två timmarna';

  @override
  String get rainRadar => 'Regnradar';

  @override
  String get rainForecastTitle => 'Regn närmaste timmarna';

  @override
  String rainRadarSource(String time) {
    return 'Radar från MET Norway, $time';
  }

  @override
  String rainForecastSource(String time) {
    return 'Prognos från Open-Meteo i kvartssteg, $time';
  }

  @override
  String rainObservedSource(String radar, String time) {
    return 'Radarn nu från EUMETNET, $radar. Prognos från Open-Meteo, $time';
  }

  @override
  String get rainLight => 'lätt';

  @override
  String get rainHeavy => 'kraftigt';

  @override
  String homeError(String error) {
    return 'Kunde inte hämta vädret. Dra nedåt för att försöka igen.\n\n$error';
  }

  @override
  String homeNoPosition(String place) {
    return 'Ingen position, visar $place';
  }

  @override
  String homeLocationOff(String place) {
    return 'Platsen är avstängd i telefonen, visar $place';
  }

  @override
  String get homeLocationTurnOn => 'Tryck här för att slå på platsen';

  @override
  String get homeLocationSettings => 'Öppna platsinställningarna';

  @override
  String get homeUpdating => 'Uppdaterar…';

  @override
  String get homeFindingPlace => 'Hittar din plats…';

  @override
  String homeUpdateFailed(String time) {
    return 'Kunde inte uppdatera, visar $time';
  }

  @override
  String homeUpdated(String time) {
    return 'Uppdaterad $time';
  }

  @override
  String homeClockThere(String time) {
    return 'Klockan är $time där';
  }

  @override
  String get homeYourPlace => 'Din plats';

  @override
  String get feedbackFailed =>
      'Det gick inte att skicka. Kolla nätet och försök igen.';

  @override
  String get feedbackThanks => 'Tack för din feedback!';

  @override
  String get feedbackPrivacy => 'Appens version skickas med, inget annat.';

  @override
  String get feedbackSend => 'Sänd';

  @override
  String get today => 'Idag';

  @override
  String get tomorrow => 'Imorgon';

  @override
  String get night => 'Natt';

  @override
  String daySpoken(
    String day,
    String weather,
    String high,
    String low,
    int rain,
  ) {
    return '$day: $weather, högst $high, lägst $low, regnrisk $rain procent';
  }

  @override
  String partSpoken(String part, String weather, String temp, int rain) {
    return '$part: $weather, $temp, regnrisk $rain procent';
  }

  @override
  String get warningYellow => 'Gul varning';

  @override
  String get warningOrange => 'Orange varning';

  @override
  String get warningRed => 'Röd varning';

  @override
  String get roadsSevere => 'Mycket besvärligt på vägarna';

  @override
  String get roadsSlippery => 'Risk för halka på vägarna';

  @override
  String roadsSlipperySurface(String surface) {
    return 'Risk för halka: vägbanan $surface';
  }

  @override
  String roadsSurface(String surface, String station) {
    return 'Vägbanan $surface ($station)';
  }

  @override
  String roadsSurfaceAir(String surface, String air, String station) {
    return 'Vägbanan $surface, luften $air ($station)';
  }

  @override
  String get pollenAlder => 'Al';

  @override
  String get pollenBirch => 'Björk';

  @override
  String get pollenGrass => 'Gräs';

  @override
  String get pollenMugwort => 'Gråbo';

  @override
  String get tipDismiss => 'Visa inte det här tipset igen';

  @override
  String roadsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count sträckor till',
      one: '+ 1 sträcka till',
    );
    return '$_temp0';
  }

  @override
  String get roadsSource => 'Källa: Trafikverket';

  @override
  String get roadsSourceFintraffic =>
      'Källa: Fintraffic / digitraffic.fi, licens CC BY 4.0';

  @override
  String get roadsSourceVejdirektoratet =>
      'Källa: Vejdirektoratet (vd.dk), licens CC BY 4.0';

  @override
  String get roadsSourceVegvesen => 'Källa: Statens vegvesen, licens NLOD';

  @override
  String roadsObserved(String state, String station) {
    return '$state på vägbanan ($station)';
  }

  @override
  String get roadsRiskLine => 'Risk för besvärligt väglag';

  @override
  String get roadsVeryDifficultLine => 'Mycket besvärligt väglag';

  @override
  String roadsSince(String when, String time, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'today': 'sedan $time',
      'yesterday': 'sedan igår $time',
      'other': 'sedan $day $time',
    });
    return '$_temp0';
  }

  @override
  String get kmhSpoken => 'kilometer i timmen';

  @override
  String get msSpoken => 'meter per sekund';

  @override
  String hourSpoken(int hour, String temp, int rain, String wind) {
    return 'Klockan $hour, $temp, regnrisk $rain procent, vind $wind';
  }

  @override
  String hourSpokenRain(
    int hour,
    String temp,
    String mm,
    int rain,
    String wind,
  ) {
    return 'Klockan $hour, $temp, $mm millimeter, regnrisk $rain procent, vind $wind';
  }

  @override
  String degreesSpoken(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value grader',
      one: '$value grad',
    );
    return '$_temp0';
  }

  @override
  String get compassNorth => 'N';

  @override
  String get compassEast => 'Ö';

  @override
  String get compassSouth => 'S';

  @override
  String get compassWest => 'V';

  @override
  String get appName => 'Himla Väder';

  @override
  String get whenSoon => 'inom kort';

  @override
  String get whenNow => 'nu';

  @override
  String get whenMidnight => 'runt midnatt';

  @override
  String whenNight(String time) {
    return 'inatt runt kl. $time';
  }

  @override
  String whenToday(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'på morgonen',
      'morning': 'i förmiddag',
      'afternoon': 'i eftermiddag',
      'other': 'ikväll',
    });
    return '$_temp0 runt kl. $time';
  }

  @override
  String whenTomorrow(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'bitti',
      'morning': 'förmiddag',
      'afternoon': 'eftermiddag',
      'other': 'kväll',
    });
    return 'imorgon $_temp0 runt kl. $time';
  }

  @override
  String whenInDays(int days) {
    return 'om $days dagar';
  }

  @override
  String get radarSoon => 'strax';

  @override
  String radarInMinutes(int minutes) {
    return 'om ca $minutes min';
  }

  @override
  String radarAt(String time) {
    return 'runt kl. $time';
  }

  @override
  String sumRestOfDay(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snöigt',
      'other': 'Regnigt',
    });
    return '$_temp0 resten av dygnet.';
  }

  @override
  String sumNowUntil(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Det snöar',
      'other': 'Det regnar',
    });
    return '$_temp0 nu, men det blir uppehåll $when.';
  }

  @override
  String sumNowHours(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Det snöar',
      'other': 'Det regnar',
    });
    return '$_temp0 nu och ett par timmar framåt.';
  }

  @override
  String sumComes(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snön',
      'other': 'Regnet',
    });
    return '$_temp0 kommer $when.';
  }

  @override
  String sumComesAmount(String kind, String when, int mm) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snön',
      'other': 'Regnet',
    });
    return '$_temp0 kommer $when, runt $mm mm.';
  }

  @override
  String sumDryThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snön',
      'other': 'regnet',
    });
    return 'Uppehåll de närmaste timmarna, men $_temp0 kommer $when.';
  }

  @override
  String sumDryDayThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snön',
      'other': 'regnet',
    });
    return 'Uppehåll hela dagen, men $_temp0 kommer $when.';
  }

  @override
  String sumMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lite snö',
      'other': 'Lite regn',
    });
    return '$_temp0 kan komma $when.';
  }

  @override
  String sumDryMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lite snö',
      'other': 'lite regn',
    });
    return 'Uppehåll de närmaste timmarna, men $_temp0 kan komma $when.';
  }

  @override
  String sumDryDayMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lite snö',
      'other': 'lite regn',
    });
    return 'Uppehåll hela dagen, men $_temp0 kan komma $when.';
  }

  @override
  String sumMoreMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snö',
      'other': 'regn',
    });
    return 'Lite mer $_temp0 kan komma $when.';
  }

  @override
  String sumMore(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snö',
      'other': 'regn',
    });
    return 'Mer $_temp0 $when.';
  }

  @override
  String get sumDryStarry => 'Torrt och stjärnklart.';

  @override
  String get sumDrySunny => 'Sol och uppehåll.';

  @override
  String get sumDryPartly => 'Växlande moln och uppehåll.';

  @override
  String sumJustWet(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snön, några flingor kan dröja sig kvar',
      'other': 'regnet, några droppar kan komma',
    });
    return 'Uppehåll efter $_temp0.';
  }

  @override
  String sumFallingNear(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lätt snöfall i närheten, några flingor kan komma hit också',
      'sleet': 'Lätt snöblandat regn i närheten, lite kan komma hit också',
      'other': 'Lätt regn i närheten, några droppar kan komma hit också',
    });
    return '$_temp0.';
  }

  @override
  String get sumDryGrey => 'Grått men torrt.';

  @override
  String sumDryClearing(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'stjärnklart',
      'other': 'soligt',
    });
    return 'Mulet nu, men torrt och $_temp0 $when.';
  }

  @override
  String sumDryClouding(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'Stjärnklart',
      'other': 'Sol',
    });
    return '$_temp0 nu, men det mulnar på $when.';
  }

  @override
  String get repeatWeather => 'regn;snö;skur;dugg';

  @override
  String get repeatTimes => 'kväll;natt;morgon;idag';

  @override
  String get repeatAllDay => 'resten av dygnet';

  @override
  String get repeatPause => 'uppehåll';

  @override
  String get tipCozy1 => 'Perfekt kväll för en riktigt bra film.';

  @override
  String get tipCozy2 => 'En god bok i soffan passar fint ikväll.';

  @override
  String get tipCozy3 => 'Inneväder ikväll, kanske dags för ett trevligt spel?';

  @override
  String get tipCozy4 => 'Bra kväll att laga något gott som får puttra länge.';

  @override
  String get tipCozy5 => 'Soffan och en film med lite popcorn kanske?';

  @override
  String get tipGardenEvening =>
      'Trädgården får vatten ikväll, så du kan ta det lugnt.';

  @override
  String get tipSnowEvening1 => 'Perfekt kväll för en kopp varm choklad.';

  @override
  String get tipSnowEvening2 =>
      'Tänd ett ljus ikväll och njut av utsikten genom fönstret.';

  @override
  String get tipSnowEvening3 => 'En fin kväll för en filt och en bra serie.';

  @override
  String get tipSnowEvening4 => 'Mysigt inne och vackert ute ikväll.';

  @override
  String get tipSnowEvening5 => 'Dags för en snögubbe imorgon?';

  @override
  String get tipAdventEvening =>
      'Kanske dags för glögg och pepparkakor ikväll?';

  @override
  String get tipRainAgain1 => 'Regn ikväll igen.';

  @override
  String get tipRainAgain2 => 'Regnet fortsätter ikväll.';

  @override
  String get tipSnowAgain1 => 'Snö ikväll igen.';

  @override
  String get tipSnowAgain2 => 'Mer snö ikväll.';

  @override
  String get tipMittens => 'Vantväder på gång.';

  @override
  String get tipBeanie => 'Snö på gång, mössan är bra att ha.';

  @override
  String get tipMittens2 => 'Snö på gång, plocka fram vantarna.';

  @override
  String get tipMittens3 => 'Snön är på väg, halsduk och vantar passar bra.';

  @override
  String get tipMittens4 => 'Dags för vantarna, det blir snö.';

  @override
  String get tipBoots => 'Mycket snö på gång, ta fram kängorna.';

  @override
  String get tipMittensNow1 => 'Vantväder idag.';

  @override
  String get tipMittensNow2 => 'Plocka fram vantarna idag.';

  @override
  String get tipMittensNow3 => 'Halsduk och vantar passar bra idag.';

  @override
  String get tipMittensNow4 => 'Dags för vantarna.';

  @override
  String get tipBeanieNow => 'Mössan är bra att ha idag.';

  @override
  String tipCold1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Kallt $_temp0, glöm inte mössan!';
  }

  @override
  String tipCold2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Brrr, halsduksväder $_temp0.';
  }

  @override
  String tipColdAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Kallt $_temp0 igen.';
  }

  @override
  String tipColdAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Fortsatt kallt $_temp0.';
  }

  @override
  String tipHot1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Riktigt varmt $_temp0, glöm inte vattenflaskan!';
  }

  @override
  String tipHot2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Sommarvärme $_temp0, perfekt för ett dopp?';
  }

  @override
  String tipHotAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Varmt $_temp0 igen.';
  }

  @override
  String tipHotAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Fortsatt sommarvärme $_temp0.';
  }

  @override
  String tipSunnyAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Soligt och varmt $_temp0 igen.';
  }

  @override
  String tipSunnyAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Fortsatt härligt väder $_temp0.';
  }

  @override
  String tipHeat(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Mycket varmt $_temp0, upp till $temp°. Drick ordentligt och sök skugga när solen är som starkast.';
  }

  @override
  String tipHeatAgain(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'imorgon',
      'other': 'idag',
    });
    return 'Fortsatt mycket varmt $_temp0, upp till $temp°.';
  }

  @override
  String get tipFrostMorning => 'Frost på morgonen, så skrapan kan behövas.';

  @override
  String get tipFrostTonight =>
      'Frost inatt, så skrapan kan behövas imorgon bitti.';

  @override
  String tipWindy(String when, String gusts) {
    return 'Blåsigt $when med byar upp till $gusts, håll i mössan.';
  }

  @override
  String tipWindyNight(String when, String gusts) {
    return 'Blåsigt $when med byar upp till $gusts, håll i mössan om du är ute då.';
  }

  @override
  String tipWindyAgain(String gusts) {
    return 'Blåsigt igen, byar upp till $gusts.';
  }

  @override
  String get tipUmbrellaToday => 'Paraplyet är en bra följeslagare idag.';

  @override
  String get tipUmbrellaTomorrow => 'Lägg fram paraplyet till imorgon.';

  @override
  String get tipUmbrellaMorning => 'Paraplyet kan behövas på morgonen.';

  @override
  String get tipUmbrellaTomorrowMorning =>
      'Lägg fram paraplyet till imorgon bitti.';

  @override
  String get tipWhileYouSleep => 'Det mesta faller medan du sover.';

  @override
  String tipLovely(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Härligt väder imorgon, passa på att vara ute!',
      'other': 'Härligt väder, passa på att vara ute!',
    });
    return '$_temp0';
  }

  @override
  String tipFreshAir(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Klar och frisk luft imorgon, fint promenadväder.',
      'other': 'Klar och frisk luft, fint promenadväder.',
    });
    return '$_temp0';
  }

  @override
  String get ncLightRain => 'Lätt regn';

  @override
  String get ncRain => 'Regn';

  @override
  String get ncHeavyRain => 'Kraftigt regn';

  @override
  String get ncLightSleet => 'Lätt snöblandat regn';

  @override
  String get ncSleet => 'Snöblandat regn';

  @override
  String get ncLightSnow => 'Lätt snöfall';

  @override
  String get ncSnow => 'Snöfall';

  @override
  String get ncHeavySnow => 'Kraftigt snöfall';

  @override
  String ncNowLasting(String word) {
    return '$word nu, ser ut att hålla i sig';
  }

  @override
  String ncStopsSoon(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snöfallet',
      'sleet': 'Det snöblandade regnet',
      'other': 'Regnet',
    });
    return '$_temp0 slutar strax';
  }

  @override
  String ncNowStops(String word, String at) {
    return '$word nu, uppehåll $at';
  }

  @override
  String ncMore(String text, String kind, String at) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snöfall',
      'other': 'regn',
    });
    return '$text, men nytt $_temp0 $at';
  }

  @override
  String ncLasting(String word, String when) {
    return '$word $when, verkar ihållande';
  }

  @override
  String ncShower(String kind, String when, int minutes) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Kortare snöby',
      'sleet': 'Kort snöblandad skur',
      'other': 'Kortare skur',
    });
    return '$_temp0 $when, varar ca $minutes min';
  }

  @override
  String ncLasts(String word, String when, int minutes) {
    return '$word $when, varar ca $minutes min';
  }

  @override
  String ncLastsUntil(String word, String when, String time) {
    return '$word $when, varar till runt $time';
  }

  @override
  String get ncSoon => 'strax';

  @override
  String ncInMinutes(int minutes) {
    return 'om $minutes min';
  }

  @override
  String ncAround(String time) {
    return 'runt $time';
  }

  @override
  String clockHour(int hour) {
    return '$hour';
  }

  @override
  String get dayToday => 'idag';

  @override
  String get dayTomorrow => 'imorgon';

  @override
  String weekdayInSentence(String day) {
    return '$day';
  }

  @override
  String get warnUntilFurther => 'Gäller tills vidare';

  @override
  String warnNowUntil(String time) {
    return 'Gäller nu till $time';
  }

  @override
  String warnFrom(String from) {
    return 'Från $from';
  }

  @override
  String warnDayTime(String day, String time) {
    return '$day $time';
  }

  @override
  String warnRangeSameDay(String from, String to) {
    return '$from–$to';
  }

  @override
  String warnAgain(String time) {
    return 'Igen $time';
  }

  @override
  String warnRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String tipWhen(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'tonight': 'inatt',
      'thisEvening': 'ikväll',
      'today': 'idag',
      'tomorrowMorning': 'imorgon bitti',
      'tomorrowEvening': 'imorgon kväll',
      'tomorrow': 'imorgon',
      'morning': '$day morgon',
      'evening': '$day kväll',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String tipWinterTyres(String what, String when) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'snow': 'Snö',
      'risk': 'Risk för minusgrader',
      'other': 'Minusgrader',
    });
    return '$_temp0 $when, dags att byta till vinterdäck?';
  }

  @override
  String get tipSummerTyres =>
      'Inga frostnätter i sikte, dags för sommardäcken?';

  @override
  String tipTyreRulesWinter(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Dubbdäck är tillåtna från 1 oktober, och vinterdäck krävs 1 december–31 mars när det är vinterväglag.',
      'no': 'Från 1 november är dubbdäck tillåtna, och däcken ska ha minst 3 mm mönster.',
      'noNorth': 'Från 16 oktober är dubbdäck tillåtna, och däcken ska ha minst 3 mm mönster.',
      'dk': 'Från 1 november är dubbdäck tillåtna. Vinterdäck krävs inte, men däcken får inte vara uppenbart olämpliga för väglaget.',
      'fi': 'Från 1 november krävs vinterdäck när vädret eller väglaget kräver det, och dubbdäck är tillåtna.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tipTyreRulesSummer(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se':
          'Från 16 april ska dubbdäcken vara av, om det inte är vinterväglag.',
      'no': 'Från måndagen efter annandag påsk ska dubbdäcken vara av, om inte väglaget kräver dem.',
      'noNorth':
          'Från 1 maj ska dubbdäcken vara av, om inte väglaget kräver dem.',
      'dk': 'Från 16 april ska dubbdäcken vara av.',
      'fi': 'Från 1 april ska dubbdäcken vara av, om inte vädret eller väglaget kräver dem.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tipPruneSpring =>
      'Bra dag att beskära äppelträden: torrt och ingen kraftig frost. Vårvintern passar unga träd som ska få form.';

  @override
  String get tipPruneSummer =>
      'Bra dag för sommarbeskärning av äppelträden: torrt väder. Juli–september dämpar växten hos äldre träd.';

  @override
  String tipFrostPlants(String temp) {
    return 'Frostrisk inatt, ner mot $temp: täck över eller ta in känsliga plantor.';
  }

  @override
  String tipAurora(int kp) {
    return 'Chans till norrsken inatt: klart väder och hög norrskensaktivitet (Kp $kp). Titta mot norr, bort från gatlyktorna.';
  }

  @override
  String tipMushrooms(int mm) {
    return 'Bra svampväder: $mm mm regn de senaste dagarna och milt framöver. Svampen brukar komma några dagar efter regnet.';
  }

  @override
  String get calChristmasEve => 'God Jul!';

  @override
  String get calChristmasDay => 'God Jul! Juldagen idag';

  @override
  String get calNewYearsEve => 'Nyårsafton, Gott Nytt År!';

  @override
  String get calNewYear => 'Gott Nytt År!';

  @override
  String get calLucia => 'Glad Lucia!';

  @override
  String calAdvent(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Första',
      '2': 'Andra',
      '3': 'Tredje',
      'other': 'Fjärde',
    });
    return '$_temp0 advent';
  }

  @override
  String get calEaster => 'Glad Påsk!';

  @override
  String calShroveTuesday(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Fettisdagen, dags för semla!',
      'other': 'Fettisdagen i Sverige och Finland, dags för semla!',
    });
    return '$_temp0';
  }

  @override
  String calMidsummer(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Glad Midsommar!',
      'other': 'Midsommarafton i Sverige och Finland',
    });
    return '$_temp0';
  }

  @override
  String calNationalDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Sveriges nationaldag',
      'other': 'Sveriges nationaldag',
    });
    return '$_temp0';
  }

  @override
  String calWalpurgis(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Valborg, vårbrasorna tänds ikväll',
      'other': 'Valborg i Sverige, vårbrasorna tänds ikväll',
    });
    return '$_temp0';
  }

  @override
  String get calValentine => 'Alla hjärtans dag';

  @override
  String calWaffle(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Våffeldagen',
      'other': 'Våffeldagen i Sverige och Norge',
    });
    return '$_temp0';
  }

  @override
  String calCinnamonBun(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Kanelbullens dag',
      'other': 'Kanelbullens dag i Sverige och Finland',
    });
    return '$_temp0';
  }

  @override
  String calMothersDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mors dag',
      'other': 'Mors dag i Sverige',
    });
    return '$_temp0';
  }

  @override
  String calFathersDay(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Fars dag',
      'other': 'Fars dag i Sverige, Norge och Finland',
    });
    return '$_temp0';
  }

  @override
  String calAllSaints(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Alla helgons dag',
      'other': 'Alla helgons dag i Sverige och Finland',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Norges nationaldag, grattis Norge!',
      'other': 'Norges nationaldag',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Grundlovsdag och fars dag',
      'other': 'Grundlovsdag och fars dag i Danmark',
    });
    return '$_temp0';
  }

  @override
  String calIndependenceDayFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Finlands självständighetsdag',
      'other': 'Finlands självständighetsdag',
    });
    return '$_temp0';
  }

  @override
  String calFastelavn(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Fastlagssöndagen, dags för fastlagsbulle!',
      'other': 'Fastlagssöndagen i Norge och Danmark',
    });
    return '$_temp0';
  }

  @override
  String calStHans(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Sankthansafton, brasorna tänds ikväll',
      'other': 'Sankthansafton i Norge och Danmark',
    });
    return '$_temp0';
  }

  @override
  String calVappuEve(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Vappenafton, glad vappen!',
      'other': 'Vappenafton i Finland',
    });
    return '$_temp0';
  }

  @override
  String calVappu(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Glad vappen!',
      'other': 'Vappen i Finland',
    });
    return '$_temp0';
  }

  @override
  String calRuneberg(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Runebergsdagen, dags för runebergstårta!',
      'other': 'Runebergsdagen i Finland, dags för runebergstårta!',
    });
    return '$_temp0';
  }

  @override
  String calMortensaften(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mårtensafton, dags för stekt anka!',
      'other': 'Mårtensafton i Danmark, dags för stekt anka!',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mors dag',
      'other': 'Mors dag i Norge',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayDkFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mors dag',
      'other': 'Mors dag i Danmark och Finland',
    });
    return '$_temp0';
  }

  @override
  String calAllSaintsNoDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Alla helgons dag',
      'other': 'Alla helgons dag i Norge och Danmark',
    });
    return '$_temp0';
  }

  @override
  String get calSummerTime => 'Sommartid inatt, klockan ställs fram en timme';

  @override
  String get calWinterTime =>
      'Vintertid inatt, klockan ställs tillbaka en timme';

  @override
  String skyLunarEclipse(String kind, String when, String time) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'total': 'Total månförmörkelse',
      'other': 'Delvis månförmörkelse',
    });
    String _temp1 = intl.Intl.selectLogic(when, {
      'evening': 'ikväll',
      'day': 'idag',
      'other': 'inatt',
    });
    return '$_temp0 $_temp1, som störst $time';
  }

  @override
  String skySolarEclipse(int percent, String time) {
    return 'Solförmörkelse idag: $percent % av solen täcks, som mest $time';
  }

  @override
  String skyMeteors(String name, String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': ', och det blir klart',
      'some': ', med lite moln',
      'cloudy': ', men det ser molnigt ut',
      'other': '',
    });
    return '$name inatt: stjärnfall$_temp0';
  }

  @override
  String get meteorQuadrantids => 'Kvadrantiderna';

  @override
  String get meteorLyrids => 'Lyriderna';

  @override
  String get meteorPerseids => 'Perseiderna';

  @override
  String get meteorOrionids => 'Orioniderna';

  @override
  String get meteorLeonids => 'Leoniderna';

  @override
  String get meteorGeminids => 'Geminiderna';

  @override
  String get skySpringEquinox => 'Vårdagjämning, dag och natt är lika långa';

  @override
  String get skyAutumnEquinox => 'Höstdagjämning, dag och natt är lika långa';

  @override
  String get skyWinterSolstice => 'Vintersolstånd, nu blir dagarna längre';

  @override
  String get skySummerSolstice => 'Sommarsolstånd, årets längsta dag';

  @override
  String get moonFullToday => 'Fullmåne idag';

  @override
  String get moonNewToday => 'Nymåne idag';

  @override
  String get moonSuperToday => 'Supermåne idag, fullmånen är extra nära';

  @override
  String recFirstHotDay(String temp) {
    return 'Årets första högsommardag, upp mot $temp';
  }

  @override
  String recFirstSummerDay(String temp) {
    return 'Årets första sommardag, upp mot $temp';
  }

  @override
  String recWarmestDay(String temp) {
    return 'Årets varmaste dag hittills, upp mot $temp';
  }

  @override
  String get recTropicalNight => 'Tropisk natt inatt, över 20° hela natten';

  @override
  String get recFirstFrost => 'Höstens första frostnatt inatt';

  @override
  String recFirstMinus10(String temp) {
    return 'Säsongens första natt med −10°, ner mot $temp';
  }

  @override
  String recColdestNight(String temp) {
    return 'Vinterns kallaste natt hittills, ner mot $temp';
  }

  @override
  String get recFirstIceDay => 'Vinterns första isdag, minusgrader hela dagen';

  @override
  String get recFirstSnow => 'Första snön för säsongen!';

  @override
  String errForecastStatus(int code) {
    return 'Open-Meteo svarade $code';
  }

  @override
  String get errForecastBad => 'Oväntat svar från Open-Meteo';

  @override
  String get settingsClock => 'Klocka';

  @override
  String get settingsClockHint => '24 eller 12 timmar';

  @override
  String get settingsClock24 => '24 h';

  @override
  String get settingsClock12 => '12 h';

  @override
  String get roadNormal => 'Normalt';

  @override
  String get roadDifficultRisk => 'Besvärligt (risk för)';

  @override
  String get roadDifficult => 'Besvärligt';

  @override
  String get roadVeryDifficult => 'Mycket besvärligt';

  @override
  String get roadIceSnow => 'Is- och snövägbana';

  @override
  String get roadSlipperyRisk => 'Risk för halka';

  @override
  String get roadSlippery => 'Halka';

  @override
  String get roadFallingTemp => 'Fallande temperatur';

  @override
  String get roadFrost => 'Frost';

  @override
  String get roadHoarFrost => 'Rimfrost';

  @override
  String get roadSnowfall => 'Snöfall';

  @override
  String get roadFreezingRain => 'Underkylt regn';

  @override
  String get roadDriftingSnow => 'Snödrev';

  @override
  String get roadSlush => 'Snömodd';

  @override
  String get roadIce => 'Is';

  @override
  String get roadSnow => 'Snö';

  @override
  String get roadRain => 'Regn';

  @override
  String get mphSpoken => 'engelska mil i timmen';

  @override
  String get roadSlipperySurface => 'Hal vägbana';

  @override
  String get roadFog => 'Dimma';

  @override
  String get roadMeltwater => 'Smältvatten';

  @override
  String get roadStrongWinds => 'Hårda vindar';

  @override
  String get roadSnowSmoke => 'Snörök';

  @override
  String get roadPartlyIcy => 'Fläckvis is';

  @override
  String get pollenAbout =>
      'Dygnets högsta halt per sort, enligt Europas pollenprognos (CAMS)';

  @override
  String get pollenHint => 'visar dygnen framåt';

  @override
  String welcomeTitle(String app) {
    return 'Välkommen till $app';
  }

  @override
  String get welcomeText =>
      'Prognosen väger ihop 13 vädermodeller i stället för att lita på en enda, vägda efter hur bra de träffar i Sverige. Det här är en testversion: säg gärna vad du tycker under Feedback i menyn.';

  @override
  String get welcomeUseTitle => 'Dra och tryck';

  @override
  String get welcomeUseText =>
      'Dra nedåt på startsidan för att hämta det senaste. Tryck på inforutorna för mer: timme för timme, dagarna framåt, regnet och pollen. Under Platser i menyn byter du ort eller sparar fler.';

  @override
  String get welcomeAskTitle => 'Plats och notiser';

  @override
  String get welcomeAskText =>
      'Strax frågar telefonen om din plats och om notiser. Välj gärna exakt plats, så hänger appen med när du till exempel kör bil. Den exakta platsen stannar i telefonen. För din integritet avrundas den till ungefär en kilometer innan något skickas, så servrarna får bara en ungefärlig och anonym plats och sparar inget om dig.\n\nNotiserna säger till när regn är på väg, vid vädervarningar och när det är dags att byta däck, och ger dagens väder morgon, middag och kväll. Allt går att ändra under Notiser i menyn.';

  @override
  String get welcomeSkip => 'Hoppa över';

  @override
  String get welcomeNext => 'Nästa';

  @override
  String get welcomeStart => 'Kom igång';

  @override
  String get welcomeClose => 'Stäng';

  @override
  String get aboutWelcome => 'Introduktion';

  @override
  String get aboutWelcomeHint => 'sidorna som visades första gången';

  @override
  String get welcomeTextPublic =>
      'Prognosen väger ihop 13 vädermodeller i stället för att lita på en enda, vägda efter hur bra de träffar i Sverige.';

  @override
  String get settingsLanguageTrialPublic =>
      'Översättningen är på prov: säg gärna till via Hjälp och support i menyn om något låter fel.';

  @override
  String get menuHelp => 'Hjälp och support';

  @override
  String get menuHelpHint => 'Vanliga frågor och hur du når oss';

  @override
  String get aboutLinksHeading => 'Länkar';

  @override
  String get aboutRate => 'Betygsätt appen';

  @override
  String get aboutRateHint => 'Skriv gärna en recension på Google Play';

  @override
  String get menuShare => 'Dela appen';

  @override
  String get menuShareHint => 'Skicka en länk till en vän';

  @override
  String shareText(Object app, Object url) {
    return '$app, en gratis väderapp utan reklam, med regnradar, vädervarningar och widgetar: $url';
  }

  @override
  String get aboutWebsite => 'Hemsidan';

  @override
  String get aboutPrivacyLink => 'Integritetspolicy';

  @override
  String get aboutPrivacyLinkHint => 'Hela policyn på hemsidan';

  @override
  String get aboutSourceCode => 'Källkoden';

  @override
  String get aboutSourceCodeHint => 'Öppen källkod på GitHub (LGPL-3.0)';

  @override
  String get aboutCoffee => 'Bjud på en kaffe';

  @override
  String get aboutCoffeeHint => 'Stötta appen via Buy Me a Coffee';

  @override
  String get aboutPrivacyPublic =>
      'Platsen avrundas till ungefär en kilometer i telefonen innan den skickas, även när du gett appen exakt plats. Inget konto och ingen spårning. Slår du på Följ med i bakgrunden (av från början) läses platsen även när appen är stängd, ungefär var 15:e minut och när en annan app ändå tagit fram platsen, avrundad på samma sätt. Regnradarn, vädervarningarna utanför Sverige, väglaget, molnen just nu och ortnamn hämtas anonymt via appens egen server (api.himlaweather.com). Utanför Norden hämtar telefonen regnradarn direkt från EUMETNET, som bara ser vilken del av Europa det gäller (en ruta på ungefär 100 mil), inte var du är.';

  @override
  String placeNorth(String city) {
    return 'Norra $city';
  }

  @override
  String placeSouth(String city) {
    return 'Södra $city';
  }

  @override
  String placeEast(String city) {
    return 'Östra $city';
  }

  @override
  String placeWest(String city) {
    return 'Västra $city';
  }

  @override
  String placeNorthEast(String city) {
    return 'Nordöstra $city';
  }

  @override
  String placeNorthWest(String city) {
    return 'Nordvästra $city';
  }

  @override
  String placeSouthEast(String city) {
    return 'Sydöstra $city';
  }

  @override
  String placeSouthWest(String city) {
    return 'Sydvästra $city';
  }

  @override
  String placeCentre(String city) {
    return '$city centrum';
  }

  @override
  String get setHomeTiles => 'Startsidan';

  @override
  String get setHomeTilesHint => 'Ordningen på rutorna och vilka som visas';

  @override
  String get homeTilesIntro =>
      'Dra i greppet för att flytta en ruta och tryck på ögat för att visa eller dölja den. Rutorna ordnar sig själva två och två. Vädervarningar, regnradarn och väglaget visas överst när de behövs. Ett långt tryck på en ruta på startsidan tar dig hit.';

  @override
  String get homeTilesReset => 'Återställ';

  @override
  String homeTilesShow(String tile) {
    return 'Visa $tile';
  }

  @override
  String homeTilesHide(String tile) {
    return 'Dölj $tile';
  }

  @override
  String get homeTilesHidden => 'Dold';

  @override
  String get homeTilesPollenNote => 'Visas där det finns pollenmätningar';

  @override
  String get sunCalHint => 'visar soluppgång och solnedgång dag för dag';

  @override
  String get sunCalAbout =>
      'Soluppgång och solnedgång dag för dag, med dagens längd och månens faser. Dubbeltryck för att komma tillbaka till idag.';

  @override
  String sunCalLength(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String sunCalChange(String change) {
    return '$change min';
  }

  @override
  String sunCalEvent(String event, String time) {
    return '$event $time';
  }

  @override
  String sunCalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get sunCalSpringEquinox => 'Vårdagjämning';

  @override
  String get sunCalSummerSolstice => 'Sommarsolstånd';

  @override
  String get sunCalAutumnEquinox => 'Höstdagjämning';

  @override
  String get sunCalWinterSolstice => 'Vintersolstånd';

  @override
  String get favTitle => 'Favoritväder';

  @override
  String get favRow => 'Väder du tycker om';

  @override
  String get favRowNone =>
      'Välj ett eller flera för en egen rad ibland på startsidan';

  @override
  String get favIntro =>
      'Tryck på hjärtat för väder du tycker om, ett eller flera. När det verkligen blir sådant väder får du ibland en egen rad på startsidan.';

  @override
  String get favExample => 'Så kan det se ut';

  @override
  String get favPrivacy =>
      'Dina val stannar i telefonen och skickas aldrig någonstans.';

  @override
  String favNames(String weather) {
    String _temp0 = intl.Intl.selectLogic(weather, {
      'sun': 'Sol',
      'warmth': 'Värme',
      'cold': 'Kyla',
      'snow': 'Snöfall',
      'rain': 'Regn',
      'wind': 'Blåst',
      'other': 'Åska',
    });
    return '$_temp0';
  }

  @override
  String get favSun1 => 'Ditt favvoväder idag, ut och sola!';

  @override
  String get favSun2 => 'Din sorts dag: solen skiner från morgon till kväll.';

  @override
  String get favSun3 => 'Idag får du precis det du gillar, sol hela dagen!';

  @override
  String get favSun4 => 'Solen skiner hela dagen idag, ta vara på ljuset!';

  @override
  String favWarmth1(int degrees) {
    return 'Härlig värme idag, upp mot $degrees°!';
  }

  @override
  String get favWarmth2 => 'Riktig sommarvärme idag. En glass passar perfekt!';

  @override
  String get favWarmth3 => 'Varmt och skönt hela dagen, perfekt för ett dopp!';

  @override
  String get favCold1 =>
      'Frisk luft och riktig kyla idag, precis som du gillar det!';

  @override
  String favCold2(int degrees) {
    return 'Krispigt kallt idag, ner mot $degrees minus. Ut och njut av den friska luften!';
  }

  @override
  String get favCold3 =>
      'Äntligen kallt på riktigt! Fram med mössan och ta en promenad.';

  @override
  String get favCold4 =>
      'Riktig vinterkyla idag. Efteråt smakar en kopp te extra gott!';

  @override
  String get favSunCold1 => 'Kallt och soligt idag, en härlig vinterdag!';

  @override
  String get favSunCold2 =>
      'Sol och frisk kyla hela dagen, två favoriter på en gång!';

  @override
  String favSunCold3(int degrees) {
    return 'Solen skiner och det är ner mot $degrees minus. Klä dig varmt och njut!';
  }

  @override
  String get favSunWarmth1 => 'Underbart, sol och värme hela dagen idag!';

  @override
  String get favSunWarmth2 => 'Varmt och soligt idag, en härlig sommardag!';

  @override
  String favSunWarmth3(int degrees) {
    return 'Sol från morgon till kväll och upp mot $degrees°, två favoriter på en gång!';
  }

  @override
  String get favSnow1 => 'Äntligen massa snö, perfekt för snöänglar och pulka!';

  @override
  String favSnow2(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'Ikväll snöar det, så imorgon vaknar du upp till ett härligt vinterparadis!',
      'night': 'Inatt snöar det, så imorgon vaknar du upp till ett härligt vinterparadis!',
      'both': 'Ikväll och inatt snöar det, så imorgon vaknar du upp till ett härligt vinterparadis!',
      'other': 'Imorgon vaknar du upp till ett härligt vinterparadis!',
    });
    return '$_temp0';
  }

  @override
  String get favSnow3 => 'Vantarna på, idag blir det riktigt med snö.';

  @override
  String get favRain1 => 'Ditt favoritväder idag, regn hela dagen!';

  @override
  String get favRain2 => 'Härligt, ett riktigt regn idag!';

  @override
  String get favRain3 =>
      'Regn mot rutan hela dagen, precis som du vill ha det.';

  @override
  String get favRain4 =>
      'Fram med stövlarna, idag blir det härliga pölar att hoppa i!';

  @override
  String get favWind1 => 'Äntligen blåser det för fullt idag!';

  @override
  String get favWind2 =>
      'Nu blåser det upp ordentligt, precis som du vill ha det!';

  @override
  String get favWind3 =>
      'Håll i mössan, idag viner det äntligen runt knutarna!';

  @override
  String get favWind4 => 'Vilken blåst idag! Skönast är den inifrån.';

  @override
  String favThunder1(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'ikväll',
      'other': 'idag',
    });
    return 'Muller och blixtar, ett underbart skådespel $_temp0!';
  }

  @override
  String get favThunder2 =>
      'Åska ikväll! Sätt dig vid fönstret och njut av ljusshowen.';

  @override
  String get favThunder3 =>
      'Det drar ihop sig till åska, precis som du gillar det.';

  @override
  String get favThunder4 =>
      'Blixt och dunder idag. Bästa platsen är inne vid fönstret.';
}
