// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get menuPlaces => 'Steder';

  @override
  String get menuPlacesHint =>
      'Søk etter sted, eller lagre hjem, jobb og hytte';

  @override
  String get menuSettings => 'Innstillinger';

  @override
  String get menuSettingsHint => 'Posisjon, tema, tips og enheter';

  @override
  String get menuNotificationsHint => 'Regn, farevarsler og dagens vær';

  @override
  String get notifyFollowOff =>
      'Varslene gjelder stedet der du sist åpnet appen. Skal de følge med deg, slå på Følg med i bakgrunnen under Innstillinger.';

  @override
  String get notifyFollowOn =>
      'Varslene følger med deg (Følg med i bakgrunnen under Innstillinger).';

  @override
  String get menuWidgets => 'Moduler';

  @override
  String get menuWidgetsHint => 'Været på startskjermen';

  @override
  String get menuFeedback => 'Tilbakemelding';

  @override
  String get menuFeedbackHint => 'Si hva du synes, feil eller ideer';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLanguageHint => 'Appens språk';

  @override
  String get settingsLanguageSystem => 'Som telefonen';

  @override
  String get settingsLanguageTrial =>
      'Oversettelsen er på prøve: si gjerne fra under Tilbakemelding hvis noe høres feil ut.';

  @override
  String get cancel => 'Avbryt';

  @override
  String get notNow => 'Ikke nå';

  @override
  String get openSettings => 'Åpne innstillinger';

  @override
  String get setIconDialogTitle => 'Bytte appikon?';

  @override
  String get setIconDialogText =>
      'På noen telefoner forsvinner ikonet fra startskjermen når det byttes. Det finnes fortsatt blant appene og kan legges dit igjen. Appen kan også lukkes én gang. Modulene påvirkes ikke.';

  @override
  String get setIconDialogChange => 'Bytt';

  @override
  String get setExactDialogTitle => 'Varselet på minuttet?';

  @override
  String get setExactDialogText =>
      'For Dagens vær trenger appen tillatelsen Alarmer og påminnelser (i telefonens innstillinger), slik at varslene kommer i tide. Uten den kommer de innen en time etter tiden.';

  @override
  String get setNotificationsHeading => 'Varsler';

  @override
  String get setNotificationsAndroidOnly =>
      'Varsler finnes foreløpig bare på Android.';

  @override
  String get setNotificationsOff => 'Varsler er slått av for appen';

  @override
  String get setNotificationsOffHint =>
      'Trykk for å slå dem på i telefonens innstillinger';

  @override
  String get setWarnings => 'Farevarsler';

  @override
  String get setWarningsHint =>
      'Når værtjenesten varsler der du er (Sverige, Norge, Finland, Danmark): gult, oransje eller rødt farevarsel';

  @override
  String get setRain => 'Regnvarsel';

  @override
  String get setRainHint => 'Når radaren ser regn på vei';

  @override
  String get setStop => 'Snart opphold';

  @override
  String get setStopHint => 'Når regnet holder på å gi seg';

  @override
  String get setLead => 'Hvor lenge før';

  @override
  String get setLeadHint => 'Omtrent så lenge før regnet kommer eller gir seg';

  @override
  String get setLeadHour => '1 time';

  @override
  String get setSensitivity => 'Følsomhet';

  @override
  String get setSensitivityLight => 'Varsler også for lett regn og duskregn';

  @override
  String get setSensitivityRain => 'Varsler bare når det blir ordentlig regn';

  @override
  String get setSensitivityLightOption => 'Også duskregn';

  @override
  String get setSensitivityRainOption => 'Bare regn';

  @override
  String get setDaily => 'Dagens vær';

  @override
  String get setDailyHint =>
      'Et kort varsel med temperatur, vær og et værbilde. Under Stille om natten kommer det uten lyd.';

  @override
  String get setDailyMorning => 'Formiddag';

  @override
  String get setDailyMorningHint => 'Formiddagen, og regn senere på dagen';

  @override
  String get setDailyMidday => 'Ettermiddag';

  @override
  String get setDailyMiddayHint => 'Ettermiddagen, og regn i kveld';

  @override
  String get setDailyEvening => 'Kveld';

  @override
  String get setDailyEveningHint => 'Kvelden, natten og i morgen, månen';

  @override
  String get setDailyEveningHintAurora =>
      'Kvelden, natten og i morgen, månen og nordlys';

  @override
  String get setNotExact => 'Kommer innen en time etter tiden';

  @override
  String get setNotExactHint =>
      'Trykk for å la appen stille alarmer på minuttet';

  @override
  String get setBattery => 'Varslene kan komme for sent';

  @override
  String get setBatteryHint =>
      'Telefonen sparer batteri på appen. Trykk og sett appens batteribruk til Ubegrenset';

  @override
  String get setTyres => 'Dekkskift';

  @override
  String setTyresHint(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'En uke før: 9. april (piggdekkene av) og 24. november (krav om vinterdekk)',
      'no': 'En uke før: 25. oktober (piggdekk tillatt) og 2. påskedag (piggdekkene av en uke senere)',
      'noNorth': 'En uke før: 9. oktober (piggdekk tillatt) og 24. april (piggdekkene av)',
      'dk': 'En uke før: 25. oktober (piggdekk tillatt) og 9. april (piggdekkene av)',
      'fi': 'En uke før: 25. oktober (krav om vinterdekk) og 25. mars (piggdekkene av)',
      'other': 'Bare i Sverige, Norge, Danmark og Finland',
    });
    return '$_temp0';
  }

  @override
  String get setStatusTemp => 'Temperaturen i statusfeltet';

  @override
  String get setStatusTempHint =>
      'Temperaturen ved siden av klokken, som et lydløst varsel som blir liggende';

  @override
  String get setHolidaysHeading => 'Høytider';

  @override
  String get setHolidaysHere => 'Landet du er i';

  @override
  String setHolidaysHereHint(String country, String abroad, String name) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Sverige',
      'no': 'Norge',
      'dk': 'Danmark',
      'fi': 'Finland',
      'newYear': '$name (nyttår)',
      'other': '$name (jul, påske og nyttår)',
    });
    String _temp1 = intl.Intl.selectLogic(abroad, {
      'yes': ' (telefonens region, du er i utlandet)',
      'other': '',
    });
    return 'Høytidene bytter til landet du er i. Akkurat nå: $_temp0$_temp1';
  }

  @override
  String get setHolidaysOtherCountry => 'et annet land';

  @override
  String get setHolidaysAlso => 'Også';

  @override
  String get setHolidaysAlsoHint =>
      'Flere lands høytider, for eksempel hjemlandets når du bor et annet sted';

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
  String get setThemeDays => 'Temadager';

  @override
  String setThemeDaysHint(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'nordic': 'Valentinsdagen, vaffeldagen og kanelbollens dag',
      'other': 'Valentinsdagen',
    });
    return '$_temp0';
  }

  @override
  String get setQuiet => 'Stille om natten';

  @override
  String setQuietOn(String from, String to) {
    return 'Ingen varsler $from–$to';
  }

  @override
  String get setQuietOff => 'Varsler hele døgnet';

  @override
  String get setQuietFrom => 'Fra';

  @override
  String get setQuietTo => 'Til';

  @override
  String get setDemo => 'Vis et eksempelvarsel';

  @override
  String get setNotificationsAbout =>
      'Telefonen sjekker regnradaren omtrent hvert 15. minutt, og hvert 10. når det regner.\n\nUtenfor Norden når ikke radaren frem. I store deler av Vest- og Sentral-Europa (omtrent fra Irland, England og Madrid til Polen og Roma) brukes en prognose i stedet: bare ordentlig regn, og regnvarselet kommer en halvtime tidligere fordi prognosen kan bomme på tiden. Lenger unna kommer ingen regnvarsler.';

  @override
  String get setLocationHeading => 'Sted';

  @override
  String get setFollow => 'Følg med i bakgrunnen';

  @override
  String get setFollowOff =>
      'Modulene og varslene gjelder der du sist åpnet appen';

  @override
  String get setFollowOn => 'Modulene og varslene gjelder der du er';

  @override
  String get setFollowInfo => 'Mer om Følg med i bakgrunnen';

  @override
  String get setFollowText =>
      'Når denne er på, leser appen telefonens posisjon også når appen er lukket, omtrent hvert 15. minutt og når en annen app likevel har hentet den. Da gjelder modulene, regnvarselet, farevarslene og dagens vær der du er, ikke der du sist åpnet appen.\n\nPosisjonen avrundes til omtrent én kilometer før den forlater telefonen, og appen bytter sted først når du har flyttet deg et par kilometer. Prognosen hentes direkte fra Open-Meteo, som får den avrundede posisjonen. Regnradaren, farevarslene og stedsnavnene hentes anonymt via appens egen server. Appen lagrer ingen posisjonshistorikk og starter aldri GPS-en selv for dette.\n\nAndroid spør om appen får bruke posisjonen hele tiden. Du kan slå dette av her eller i telefonens innstillinger når du vil.';

  @override
  String get setFollowTurnOn => 'Slå på';

  @override
  String get setFollowNeedsAlways =>
      'Følg med i bakgrunnen krever at appen får bruke posisjonen hele tiden: Tillatelser → Posisjon i telefonens innstillinger for appen.';

  @override
  String get widgetFollowOff =>
      'Modulene viser været der du sist åpnet appen. Skal de følge med deg, slå på Følg med i bakgrunnen under Innstillinger.';

  @override
  String get widgetFollowOn =>
      'Modulene følger med deg (Følg med i bakgrunnen under Innstillinger).';

  @override
  String get setRoadsHeading => 'Veier';

  @override
  String get setRoads => 'Veivær';

  @override
  String get setRoadsHint =>
      'Varsler om glatte veier og vanskelig føre i nærheten';

  @override
  String get setTipsHeading => 'Hverdagstips';

  @override
  String get setTipCar => 'Bilen';

  @override
  String get setTipCarHint =>
      'Når det er på tide å bytte til vinter- eller sommerdekk';

  @override
  String get setTipGarden => 'Hagen';

  @override
  String get setTipGardenHint =>
      'Beskjæring av epletrær og frost som kan ta plantene';

  @override
  String get setTipAurora => 'Nordlys';

  @override
  String get setTipAuroraHint =>
      'Når det er klarvær og sjanse for nordlys om natten';

  @override
  String get setTipMushroom => 'Soppvær';

  @override
  String get setTipMushroomHint =>
      'Etter regn og mildt vær på sensommeren og høsten';

  @override
  String get setLookHeading => 'Utseende';

  @override
  String get setTheme => 'Tema';

  @override
  String get setThemeSkyHint => 'Lyst om dagen, mørkt om natten';

  @override
  String get setThemeLightHint => 'Alltid lyst';

  @override
  String get setThemeDarkHint => 'Alltid mørkt';

  @override
  String get setThemeSky => 'Følger døgnet';

  @override
  String get setThemeLight => 'Lyst';

  @override
  String get setThemeDark => 'Mørkt';

  @override
  String get setMotion => 'Levende himmel';

  @override
  String get setMotionOn => 'Skyer, regn og stjerner beveger seg';

  @override
  String get setMotionOff => 'Himmelen står stille (sparer litt batteri)';

  @override
  String get setFigures => 'Årstidsfigurer';

  @override
  String get setFiguresHint =>
      'Høstløv, vårfugler, sommereng og snømann i snøfonnene';

  @override
  String get setIcon => 'Appikon';

  @override
  String get setIconDarkHint => 'Mørk himmel, passer til mørke temaer';

  @override
  String get setIconLightHint => 'Lys himmel';

  @override
  String get setIconLight => 'Lys';

  @override
  String get setIconDark => 'Mørk';

  @override
  String get setUnitsHeading => 'Enheter';

  @override
  String get setWind => 'Vind';

  @override
  String get setWindHint => 'Vindstyrke og vindkast';

  @override
  String aboutRights(String copyright) {
    return '$copyright. Alle rettigheter forbeholdt.';
  }

  @override
  String aboutTitle(String app) {
    return 'Om $app';
  }

  @override
  String aboutVersion(String version) {
    return 'Versjon $version';
  }

  @override
  String get aboutHeading => 'Om appen';

  @override
  String aboutText(String app) {
    return '$app veier sammen opptil 13 værmodeller i stedet for å stole på én enkelt, og viser regnradaren de neste to timene. Hvordan modellene veies sammen, bygger på en egen test mot SMHIs målinger i Eskilstuna, Göteborg og Stockholm.';
  }

  @override
  String get aboutFeaturesHeading => 'Dette kan appen';

  @override
  String get aboutRadar => 'Regnradar.';

  @override
  String get aboutRadarText =>
      'Regnet de neste to timene: «Lett regn om 15 min». Utenfor Norden en prognose i kvarterssteg i stedet, og i de fleste land viser EUMETNETs radarbilde hvordan det er akkurat nå.';

  @override
  String get aboutWarnings => 'Farevarsler';

  @override
  String get aboutWarningsText =>
      'fra SMHI, MET Norway, FMI og DMI i Norden og fra værtjenestene i resten av Europa (via MeteoAlarm, i Tyskland fra DWD) der du er: gult, oransje og rødt, med hele teksten ett trykk unna.';

  @override
  String get aboutNotifications => 'Varsler';

  @override
  String get aboutNotificationsText =>
      'ved farevarsler, når regnet er på vei eller snart gir seg og når det er på tide å bytte dekk. Stille om natten.';

  @override
  String get aboutDaily => 'Dagens vær';

  @override
  String get aboutDailyText =>
      'som varsel for formiddagen, ettermiddagen og kvelden, med værbilde: temperatur og vær, frost og glatte veier, og sjanse for nordlys om kvelden.';

  @override
  String get aboutRoads => 'Veivær';

  @override
  String get aboutRoadsText =>
      'fra svenske Trafikverkets, finske Fintraffics, danske Vejdirektoratets og Statens vegvesens stasjoner: glatte veier og vanskelig føre i nærheten.';

  @override
  String get aboutTips => 'Hverdagstips';

  @override
  String get aboutTipsText =>
      'som dukker opp når de passer: vinterdekk og sommerdekk, beskjære epletrærne, dekke til plantene, nordlys og soppvær.';

  @override
  String get aboutFavourites => 'Favorittvær:';

  @override
  String get aboutFavouritesText =>
      'sett hjerte på vær du liker, så får du av og til en egen linje på startsiden når det kommer.';

  @override
  String get aboutExtra => 'Dagens ekstra';

  @override
  String get aboutExtraText =>
      'på selve dagen: høytider, fullmåne, meteorsvermer, formørkelser og årets første frost eller sommerdag.';

  @override
  String get aboutTemperature => 'Temperaturen akkurat nå';

  @override
  String get aboutTemperatureText =>
      'justert med SMHIs stasjoner i nærheten, pluss pollen, luftfuktighet, føles som, og sol og måne med en kalender dag for dag.';

  @override
  String get aboutWidgets => 'Moduler';

  @override
  String get aboutWidgetsText =>
      'på startskjermen i fem varianter, med været nå, neste regn, timene og døgnene. Og om du vil, temperaturen ved siden av klokken i statusfeltet.';

  @override
  String get aboutPlaces => 'Steder:';

  @override
  String get aboutPlacesText =>
      'din posisjon, lagrede steder og søk etter sted.';

  @override
  String get aboutFeedback => 'Tilbakemelding:';

  @override
  String get aboutFeedbackText => 'skriv hva du synes rett fra menyen.';

  @override
  String get aboutSettings => 'Innstillinger:';

  @override
  String get aboutSettingsText =>
      'alt over kan slås av eller endres, i likhet med tema, levende himmel og rekkefølgen på rutene på startsiden.';

  @override
  String get aboutPrivacyHeading => 'Personvern';

  @override
  String get aboutPrivacy =>
      'Posisjonen rundes av til omtrent én kilometer på telefonen før den sendes, også når du har gitt appen nøyaktig posisjon. Ingen konto og ingen sporing. Slår du på Følg med i bakgrunnen (av som standard), leses posisjonen også når appen er lukket, omtrent hvert 15. minutt og når en annen app likevel har hentet den, avrundet på samme måte. Regnradaren, farevarslene utenfor Sverige, føret, skydekket akkurat nå og stedsnavn hentes anonymt via appens egen server (api.himlaweather.com). Utenfor Norden henter telefonen regnradaren direkte fra EUMETNET, som bare ser hvilken del av Europa det gjelder (en rute på omtrent 1000 km), ikke hvor du er. Tilbakemeldinger du sender, går derfra på e-post til den som lager appen.';

  @override
  String get aboutSourcesHeading => 'Kilder';

  @override
  String get aboutSources =>
      'Prognoser: Open-Meteo (CC BY 4.0), med modeller fra ECMWF, DWD, NOAA, Météo-France, UK Met Office, MET Norway, DMI, KNMI, ECCC, JMA og CMA. Målinger: SMHI (CC BY 4.0). Farevarsler: SMHI, MET Norway og FMI (CC BY 4.0), DMI og resten av Europa via MeteoAlarm (EUMETNET, CC BY 4.0), Tyskland DWD; varselområdene Eurostat GISCO, © EuroGeographics for de administrative grensene. Skyene akkurat nå i nabolandene: DMI, FMI og MET Norway (CC BY 4.0). Satellittbildet for skyene: inneholder modifiserte EUMETSAT Meteosat-data 2026 (CC BY 4.0). Regnradar: MET Norway (CC BY 4.0), utenfor Norden EUMETNET OPERA (CC BY 4.0) for nedbøren akkurat nå og Open-Meteos kvartersprognose fremover. Pollen: CAMS via Open-Meteo. Veivær: Trafikverket, i Finland Fintraffic / digitraffic.fi (CC BY 4.0), i Danmark Vejdirektoratet (vd.dk, CC BY 4.0), i Norge Statens vegvesen (NLOD). Nordlys: NOAA Space Weather Prediction Center. Formørkelser: USNO og NASA. Stedsnavn: telefonens egen tjeneste, ellers OpenStreetMap.';

  @override
  String get aboutNews => 'Nytt i appen';

  @override
  String get aboutNewsHint => 'Hva som er endret i hver versjon';

  @override
  String get aboutLicenses => 'Lisenser';

  @override
  String get aboutLicensesHint =>
      'Skrifttypen og de åpne pakkene appen bygger på';

  @override
  String footerText(String app) {
    return '$app veier sammen opptil 13 værmodeller etter en egen formel for temperatur, vind og nedbør.';
  }

  @override
  String footerMore(String app) {
    return 'Les mer om $app';
  }

  @override
  String get moonNew => 'Nymåne';

  @override
  String get moonWaxingCrescent => 'Voksende månesigd';

  @override
  String get moonFirstQuarter => 'Første kvarter';

  @override
  String get moonWaxingGibbous => 'Voksende måne';

  @override
  String get moonFull => 'Fullmåne';

  @override
  String get moonWaningGibbous => 'Minkende måne';

  @override
  String get moonLastQuarter => 'Siste kvarter';

  @override
  String get moonWaningCrescent => 'Minkende månesigd';

  @override
  String get detPrecipitation => 'Nedbør';

  @override
  String get detDry => 'Tørt';

  @override
  String detPrecipitationChance(int percent) {
    return 'neste døgn, sjanse opptil $percent%';
  }

  @override
  String get detNoRain => 'ikke noe regn neste døgn';

  @override
  String get detModels => 'Modellene';

  @override
  String get detModelsAgree => 'Enige';

  @override
  String get detModelsMostlyAgree => 'Ganske enige';

  @override
  String get detModelsDisagree => 'Uenige';

  @override
  String detModelsSay(int count, String temperature) {
    return '$count modeller sier $temperature akkurat nå';
  }

  @override
  String get detHumidity => 'Luftfuktighet';

  @override
  String get detPullToRefresh => 'dra ned for å hente';

  @override
  String get detMuggy => 'trykkende';

  @override
  String get detSlightlyMuggy => 'litt trykkende';

  @override
  String get detVeryHumid => 'svært fuktig luft';

  @override
  String get detHumid => 'fuktig luft';

  @override
  String get detPleasant => 'behagelig luft';

  @override
  String get detDryAir => 'tørr luft';

  @override
  String detDewPoint(String feel, int dew) {
    return '$feel, duggpunkt $dew°';
  }

  @override
  String get detFeelsLike => 'Føles som';

  @override
  String detFeelsColder(int degrees) {
    return 'vinden gjør at det føles $degrees° kaldere';
  }

  @override
  String detFeelsWarmer(int degrees) {
    return 'fuktigheten gjør at det føles $degrees° varmere';
  }

  @override
  String get detFeelsSame => 'akkurat som termometeret viser';

  @override
  String get uvLow => 'Lav';

  @override
  String get uvModerate => 'Moderat';

  @override
  String get uvHigh => 'Høy';

  @override
  String get uvVeryHigh => 'Svært høy';

  @override
  String get uvExtreme => 'Ekstrem';

  @override
  String get uvIndex => 'UV-indeks';

  @override
  String get detCouldNotFetch => 'kunne ikke hente';

  @override
  String get uvNoSun => 'ingen sol å snakke om';

  @override
  String uvPeakNoProtection(String time, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'høyest rundt kl. $time $_temp0, ingen solbeskyttelse trengs';
  }

  @override
  String uvProtection(String from, String to, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'solbeskyttelse anbefales kl. $from–$to $_temp0';
  }

  @override
  String get detWind => 'Vind';

  @override
  String detGusts(String speed) {
    return 'vindkast opptil $speed';
  }

  @override
  String get detSunMoon => 'Sol og måne';

  @override
  String get detPolarNight => 'Mørketid';

  @override
  String get detMidnightSun => 'Midnattssol';

  @override
  String detDayLength(int hours, int minutes) {
    return 'dagen er $hours t $minutes min';
  }

  @override
  String get moonUpAllDay => 'Oppe hele døgnet';

  @override
  String moonSets(String time) {
    return 'Ned $time';
  }

  @override
  String get moonNotToday => 'Synes ikke i dag';

  @override
  String moonRises(String time) {
    return 'Opp $time';
  }

  @override
  String moonFullest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dager',
      one: 'i morgen',
      zero: 'i natt',
    );
    return 'som fullest $_temp0';
  }

  @override
  String moonDarkest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dager',
      one: 'i morgen',
      zero: 'i natt',
    );
    return 'som mørkest $_temp0';
  }

  @override
  String moonNextFull(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dager',
      one: 'i morgen',
      zero: 'i natt',
    );
    return 'fullmåne $_temp0';
  }

  @override
  String moonNextNew(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dager',
      one: 'i morgen',
      zero: 'i natt',
    );
    return 'nymåne $_temp0';
  }

  @override
  String get pollen => 'Pollen';

  @override
  String get pollenLow => 'Lave nivåer';

  @override
  String get pollenModerate => 'Moderate nivåer';

  @override
  String get pollenHigh => 'Høye nivåer';

  @override
  String get pollenVeryHigh => 'Svært høye nivåer';

  @override
  String get pollenMissing => 'Mangler';

  @override
  String get pollenCouldNotFetch => 'kunne ikke hente pollenvarselet';

  @override
  String get pollenNone => 'Ingen pollen';

  @override
  String get pollenNoneHint => 'ingen nivåer å snakke om i dag';

  @override
  String get widgetSmall => 'Liten';

  @override
  String get widgetSmallText =>
      'Været nå, dagens høyeste og laveste og neste regn.';

  @override
  String get widgetStrip => 'Smal rad';

  @override
  String get widgetStripText =>
      'Det samme på én linje, med vinden. Tar minst plass.';

  @override
  String get widgetMedium => 'Middels';

  @override
  String get widgetMediumText => 'Været nå og de fem nærmeste timene.';

  @override
  String get widgetDays => 'Middels med døgn';

  @override
  String get widgetDaysText =>
      'Som Stor, men tettere: nå, timene og to døgn fremover.';

  @override
  String get widgetLarge => 'Stor';

  @override
  String get widgetLargeText => 'Nå, timene og tre døgn fremover.';

  @override
  String get widgetCannotAdd =>
      'Startskjermen kan ikke ta imot moduler fra appen. Legg den til fra startskjermen i stedet.';

  @override
  String get widgetIntro =>
      'Legg været på startskjermen. Alle fem kan dras større eller mindre, og viser da mer eller mindre. De oppdaterer seg selv.';

  @override
  String get widgetLook => 'Utseende';

  @override
  String get widgetBackground => 'Bakgrunn';

  @override
  String get widgetSolidHint => 'Dekker helt';

  @override
  String get widgetGlassHint => 'Bakgrunnsbildet anes svakt';

  @override
  String get widgetClearHint => 'Bakgrunnsbildet synes gjennom';

  @override
  String get widgetSolid => 'Tett';

  @override
  String get widgetGlass => 'Halvtett';

  @override
  String get widgetClear => 'Gjennomsiktig';

  @override
  String get widgetNone => 'Ingen';

  @override
  String get widgetNoneHint => 'Bare tekst og ikoner. Velg Lyst for mørk tekst';

  @override
  String widgetExample(String name) {
    return 'Eksempel på modulen $name';
  }

  @override
  String get widgetAdd => 'Legg til';

  @override
  String get widgetFromHome => 'Fra startskjermen';

  @override
  String widgetFromHomeText(String app) {
    return 'Hold fingeren på en tom flate på startskjermen, velg Moduler og finn $app.';
  }

  @override
  String get save => 'Lagre';

  @override
  String get undo => 'Angre';

  @override
  String get placesNameHint => 'For eksempel Hjem';

  @override
  String get placesNoPosition => 'Finner ingen posisjon akkurat nå';

  @override
  String get placesSaveHere => 'Lagre min posisjon';

  @override
  String get placesSaveHereHint => 'For eksempel som Hjem eller Jobb';

  @override
  String get placesSearch => 'Søk etter sted';

  @override
  String get placesClear => 'Tøm';

  @override
  String get placesNotFound => 'Finner ikke noe sted som heter det.';

  @override
  String get placesSearchFailed =>
      'Kunne ikke søke akkurat nå. Sjekk nettforbindelsen og prøv igjen.';

  @override
  String get placesSearchRetry => 'Prøv igjen';

  @override
  String get placesMyPosition => 'Min posisjon';

  @override
  String get placesMyPositionHint => 'Der du er akkurat nå';

  @override
  String get placesSaved => 'Lagrede steder';

  @override
  String placesRemove(String name) {
    return 'Fjern $name';
  }

  @override
  String placesRemoved(String name) {
    return '$name fjernet';
  }

  @override
  String get placesRename => 'Gi nytt navn';

  @override
  String get placesAbout =>
      'Trykk på et sted for å se været der, hold inne for å gi det nytt navn. Varslene gjelder alltid der du er, også når du ser på et lagret sted.';

  @override
  String get now => 'Nå';

  @override
  String get hourlyHint => 'viser timene fremover';

  @override
  String get hourlyPullToRefresh => 'Dra ned på startsiden for å hente.';

  @override
  String get hourlyRainAbout =>
      'Neste døgn. Søylen viser sjansen for regn, tallet hvor mye.';

  @override
  String get hourlyUvAbout =>
      'Timene med sol neste døgn. Fra UV 3 anbefales solbeskyttelse.';

  @override
  String get hourlyAbout => 'Neste døgn, time for time';

  @override
  String hourlyGusts(String speed) {
    return 'kast $speed';
  }

  @override
  String hourlyDewPoint(int dew) {
    return 'dp $dew°';
  }

  @override
  String hourlyFeelsColder(String span) {
    return 'Vinden gjør at det føles $span kaldere enn termometeret viser.';
  }

  @override
  String hourlyFeelsWarmer(String span) {
    return 'Fuktigheten gjør at det føles $span varmere.';
  }

  @override
  String get hourlyFeelsSame => 'Det føles som termometeret viser neste døgn.';

  @override
  String get hourlyLegendFeels => 'føles som';

  @override
  String get hourlyLegendThermometer => 'termometeret';

  @override
  String get lookThunderShowers => 'Tordenbyger';

  @override
  String get lookThunder => 'Torden';

  @override
  String get lookFog => 'Tåke';

  @override
  String get lookStarry => 'Stjerneklart';

  @override
  String get lookSun => 'Sol';

  @override
  String get lookPartly => 'Delvis skyet';

  @override
  String get lookMostlyCloudy => 'Skyet';

  @override
  String get lookOvercast => 'Overskyet';

  @override
  String get lookLightShowers => 'Lette regnbyger';

  @override
  String get lookDrizzle => 'Duskregn';

  @override
  String get lookRainShowers => 'Regnbyger';

  @override
  String get lookRain => 'Regn';

  @override
  String get lookSleet => 'Sludd';

  @override
  String get lookSnowShowers => 'Snøbyger';

  @override
  String get lookSnow => 'Snø';

  @override
  String get windCalm => 'Stille';

  @override
  String get windLight => 'Svak vind';

  @override
  String get windModerate => 'Lett bris';

  @override
  String get windFresh => 'Frisk bris';

  @override
  String get windStrong => 'Kuling';

  @override
  String get windStorm => 'Storm';

  @override
  String get windHurricane => 'Orkan';

  @override
  String get menu => 'Meny';

  @override
  String get menuAboutHint => 'Versjon, kilder, personvern og lisenser';

  @override
  String homeChangePlace(String place) {
    return '$place, bytt sted';
  }

  @override
  String homeMaxMin(int high, int low) {
    return 'Maks $high°, min $low°';
  }

  @override
  String homeDayNight(int high, int low) {
    return 'Dag $high°   Natt $low°';
  }

  @override
  String get homeComingDays => 'Kommende dager';

  @override
  String get homeRightNow => 'Akkurat nå';

  @override
  String get homeSummary => 'Sammendrag';

  @override
  String get homeHourly => 'Time for time';

  @override
  String get noThanks => 'Nei takk';

  @override
  String get dailyAskText =>
      'Et kort varsel med været for formiddagen, ettermiddagen og kvelden, kl. 06, 12 og 18 (tidene endrer du under Varsler).\n\nFor varslene trenger appen tillatelsen Alarmer og påminnelser, slik at de kommer i tide.';

  @override
  String get dailyAskYes => 'Ja, gi tillatelse';

  @override
  String get warningTapForMore => 'Trykk for å lese mer.';

  @override
  String get readMore => 'Les mer';

  @override
  String warningSource(String source) {
    return 'Kilde: $source';
  }

  @override
  String newsTitle(String app) {
    return 'Nytt i $app';
  }

  @override
  String get newsMore => 'Les mer';

  @override
  String newsInAbout(String app) {
    return 'Mer om hver endring under Om $app → Nytt i appen.';
  }

  @override
  String newsTitleVersion(String app, String version) {
    return 'Nytt i $app $version';
  }

  @override
  String get updateTitle => 'Ny versjon tilgjengelig';

  @override
  String updateText(String app, String version) {
    return '$app $version kan lastes ned. Last ned filen og åpne den for å oppdatere. Steder og innstillinger blir værende.';
  }

  @override
  String get testerThanksTitle => 'Takk for at du har testet!';

  @override
  String testerThanksText(String app) {
    return 'Tusen takk for at du har vært med og testet $app! Nå er appen lansert for alle på GitHub og himlaweather.com, og snart finnes den også på IzzyOnDroid og F-Droid.\n\nEn versjon for Google Play er på vei. For å bli godkjent der må appen først testes en stund i Googles egen test, og vi blir glade hvis du vil være med. Mer informasjon kommer når det er tid.\n\nDu trenger ikke gjøre noe nå. Appen din oppdateres som vanlig.';
  }

  @override
  String get playTestTitle => 'Bli med i Google Play-testen';

  @override
  String playTestText(String app) {
    return '$app skal ut på Google Play. Før Google godkjenner appen, må minst 12 personer teste den der i 14 dager, og vi blir veldig glade om du vil være en av dem.\n\n1. Bli med i testgruppen med den Google-kontoen som Play Butikk på telefonen bruker.\n2. Åpne testsiden og trykk Bli tester.\n3. I Play Butikk står det Åpne, fordi du allerede har appen. Da er du ferdig. Står det Installer, trykker du på det: den erstatter appen du har nå, og stedene og innstillingene dine beholdes.\n\nBehold appen i minst 14 dager. Oppdateringene kommer deretter via Play.\n\nNår du blir med i gruppen, ser vi e-postadressen din, men ingen andre i gruppen gjør det.';
  }

  @override
  String get playTestGroup => '1. Bli med i testgruppen';

  @override
  String get playTestJoin => '2. Bli tester';

  @override
  String get menuPlayTest => 'Google Play-testen';

  @override
  String get menuPlayTestHint => 'Hjelp appen å bli godkjent på Play';

  @override
  String get later => 'Senere';

  @override
  String get download => 'Last ned';

  @override
  String get rainNoneTwoHours => 'Ikke noe regn de neste to timene';

  @override
  String get rainRadar => 'Regnradar';

  @override
  String get rainForecastTitle => 'Regn de nærmeste timene';

  @override
  String rainRadarSource(String time) {
    return 'Radar fra MET Norway, $time';
  }

  @override
  String rainForecastSource(String time) {
    return 'Prognose fra Open-Meteo i kvarterssteg, $time';
  }

  @override
  String rainObservedSource(String radar, String time) {
    return 'Radaren nå fra EUMETNET, $radar. Prognose fra Open-Meteo, $time';
  }

  @override
  String get rainLight => 'lett';

  @override
  String get rainHeavy => 'kraftig';

  @override
  String homeError(String error) {
    return 'Kunne ikke hente været. Dra ned for å prøve igjen.\n\n$error';
  }

  @override
  String homeNoPosition(String place) {
    return 'Ingen posisjon, viser $place';
  }

  @override
  String homeLocationOff(String place) {
    return 'Posisjon er slått av på telefonen, viser $place';
  }

  @override
  String get homeLocationTurnOn => 'Trykk her for å slå på posisjon';

  @override
  String get homeLocationSettings => 'Åpne posisjonsinnstillingene';

  @override
  String get homeUpdating => 'Oppdaterer…';

  @override
  String get homeFindingPlace => 'Finner posisjonen din…';

  @override
  String homeUpdateFailed(String time) {
    return 'Kunne ikke oppdatere, viser $time';
  }

  @override
  String homeUpdated(String time) {
    return 'Oppdatert $time';
  }

  @override
  String homeClockThere(String time) {
    return 'Klokken er $time der';
  }

  @override
  String get homeYourPlace => 'Ditt sted';

  @override
  String get feedbackFailed =>
      'Kunne ikke sende. Sjekk nettforbindelsen og prøv igjen.';

  @override
  String get feedbackThanks => 'Takk for tilbakemeldingen!';

  @override
  String get feedbackPrivacy => 'Appens versjon sendes med, ikke noe annet.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get today => 'I dag';

  @override
  String get tomorrow => 'I morgen';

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
    return '$day: $weather, høyest $high, lavest $low, sjanse for regn $rain prosent';
  }

  @override
  String partSpoken(String part, String weather, String temp, int rain) {
    return '$part: $weather, $temp, sjanse for regn $rain prosent';
  }

  @override
  String get warningYellow => 'Gult farevarsel';

  @override
  String get warningOrange => 'Oransje farevarsel';

  @override
  String get warningRed => 'Rødt farevarsel';

  @override
  String get roadsSevere => 'Svært vanskelig føre';

  @override
  String get roadsSlippery => 'Fare for glatte veier';

  @override
  String roadsSlipperySurface(String surface) {
    return 'Fare for glatte veier: veibanen $surface';
  }

  @override
  String roadsSurface(String surface, String station) {
    return 'Veibanen $surface ($station)';
  }

  @override
  String roadsSurfaceAir(String surface, String air, String station) {
    return 'Veibanen $surface, luften $air ($station)';
  }

  @override
  String get pollenAlder => 'Or';

  @override
  String get pollenBirch => 'Bjørk';

  @override
  String get pollenGrass => 'Gress';

  @override
  String get pollenMugwort => 'Burot';

  @override
  String get tipDismiss => 'Ikke vis dette tipset igjen';

  @override
  String roadsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count strekninger til',
      one: '+ 1 strekning til',
    );
    return '$_temp0';
  }

  @override
  String get roadsSource => 'Kilde: Trafikverket';

  @override
  String get roadsSourceFintraffic =>
      'Kilde: Fintraffic / digitraffic.fi, lisens CC BY 4.0';

  @override
  String get roadsSourceVejdirektoratet =>
      'Kilde: Vejdirektoratet (vd.dk), lisens CC BY 4.0';

  @override
  String get roadsSourceVegvesen => 'Kilde: Statens vegvesen, lisens NLOD';

  @override
  String roadsObserved(String state, String station) {
    return '$state på veien ($station)';
  }

  @override
  String get roadsRiskLine => 'Fare for vanskelig føre';

  @override
  String get roadsVeryDifficultLine => 'Svært vanskelig føre';

  @override
  String roadsSince(String when, String time, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'today': 'siden $time',
      'yesterday': 'siden i går $time',
      'other': 'siden $day $time',
    });
    return '$_temp0';
  }

  @override
  String get kmhSpoken => 'kilometer i timen';

  @override
  String get msSpoken => 'meter per sekund';

  @override
  String hourSpoken(int hour, String temp, int rain, String wind) {
    return 'Klokken $hour, $temp, sjanse for regn $rain prosent, vind $wind';
  }

  @override
  String hourSpokenRain(
    int hour,
    String temp,
    String mm,
    int rain,
    String wind,
  ) {
    return 'Klokken $hour, $temp, $mm millimeter, sjanse for regn $rain prosent, vind $wind';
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
  String get compassEast => 'Ø';

  @override
  String get compassSouth => 'S';

  @override
  String get compassWest => 'V';

  @override
  String get appName => 'Himla Vær';

  @override
  String get whenSoon => 'om kort tid';

  @override
  String get whenNow => 'nå';

  @override
  String get whenMidnight => 'rundt midnatt';

  @override
  String whenNight(String time) {
    return 'i natt rundt kl. $time';
  }

  @override
  String whenToday(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'om morgenen',
      'morning': 'i formiddag',
      'afternoon': 'i ettermiddag',
      'other': 'i kveld',
    });
    return '$_temp0 rundt kl. $time';
  }

  @override
  String whenTomorrow(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'tidlig',
      'morning': 'formiddag',
      'afternoon': 'ettermiddag',
      'other': 'kveld',
    });
    return 'i morgen $_temp0 rundt kl. $time';
  }

  @override
  String whenInDays(int days) {
    return 'om $days dager';
  }

  @override
  String get radarSoon => 'straks';

  @override
  String radarInMinutes(int minutes) {
    return 'om ca. $minutes min';
  }

  @override
  String radarAt(String time) {
    return 'rundt kl. $time';
  }

  @override
  String sumRestOfDay(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snø',
      'other': 'Regn',
    });
    return '$_temp0 resten av døgnet.';
  }

  @override
  String sumNowUntil(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Det snør',
      'other': 'Det regner',
    });
    return '$_temp0 nå, men det blir opphold $when.';
  }

  @override
  String sumNowHours(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Det snør',
      'other': 'Det regner',
    });
    return '$_temp0 nå og et par timer fremover.';
  }

  @override
  String sumComes(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snøen',
      'other': 'Regnet',
    });
    return '$_temp0 kommer $when.';
  }

  @override
  String sumComesAmount(String kind, String when, int mm) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snøen',
      'other': 'Regnet',
    });
    return '$_temp0 kommer $when, rundt $mm mm.';
  }

  @override
  String sumDryThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snøen',
      'other': 'regnet',
    });
    return 'Opphold de nærmeste timene, men $_temp0 kommer $when.';
  }

  @override
  String sumDryDayThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snøen',
      'other': 'regnet',
    });
    return 'Opphold hele dagen, men $_temp0 kommer $when.';
  }

  @override
  String sumMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snø',
      'other': 'regn',
    });
    return 'Litt $_temp0 kan komme $when.';
  }

  @override
  String sumDryMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snø',
      'other': 'regn',
    });
    return 'Opphold de nærmeste timene, men litt $_temp0 kan komme $when.';
  }

  @override
  String sumDryDayMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snø',
      'other': 'regn',
    });
    return 'Opphold hele dagen, men litt $_temp0 kan komme $when.';
  }

  @override
  String sumMoreMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snø',
      'other': 'regn',
    });
    return 'Litt mer $_temp0 kan komme $when.';
  }

  @override
  String sumMore(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snø',
      'other': 'regn',
    });
    return 'Mer $_temp0 $when.';
  }

  @override
  String get sumDryStarry => 'Tørt og stjerneklart.';

  @override
  String get sumDrySunny => 'Sol og opphold.';

  @override
  String get sumDryPartly => 'Skiftende skydekke og opphold.';

  @override
  String sumJustWet(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snøen',
      'other': 'regnet',
    });
    String _temp1 = intl.Intl.selectLogic(kind, {
      'snow': 'noen fnugg',
      'other': 'noen dråper',
    });
    return 'Opphold etter $_temp0, men $_temp1 kan komme.';
  }

  @override
  String sumFallingNear(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lett snøfall i nærheten, noen fnugg kan komme hit også',
      'sleet': 'Lett sludd i nærheten, litt kan komme hit også',
      'other': 'Lett regn i nærheten, noen dråper kan komme hit også',
    });
    return '$_temp0.';
  }

  @override
  String get sumDryGrey => 'Grått, men tørt.';

  @override
  String sumDryClearing(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'stjerneklart',
      'other': 'solrikt',
    });
    return 'Overskyet nå, men tørt og $_temp0 $when.';
  }

  @override
  String sumDryClouding(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'Stjerneklart',
      'other': 'Sol',
    });
    return '$_temp0 nå, men det blir overskyet $when.';
  }

  @override
  String get repeatWeather => 'regn;snø;byge;duskregn;sludd';

  @override
  String get repeatTimes => 'kveld;natt;morgen;i dag';

  @override
  String get repeatAllDay => 'resten av døgnet';

  @override
  String get repeatPause => 'opphold';

  @override
  String get tipCozy1 => 'Perfekt kveld for en skikkelig god film.';

  @override
  String get tipCozy2 => 'En god bok i sofaen passer fint i kveld.';

  @override
  String get tipCozy3 => 'Innevær i kveld, kanskje tid for et hyggelig spill?';

  @override
  String get tipCozy4 => 'Fin kveld for å lage noe godt som får småkoke lenge.';

  @override
  String get tipCozy5 => 'Sofaen og en film med litt popkorn, kanskje?';

  @override
  String get tipGardenEvening =>
      'Hagen får vann i kveld, så du kan ta det med ro.';

  @override
  String get tipSnowEvening1 => 'Perfekt kveld for en kopp varm sjokolade.';

  @override
  String get tipSnowEvening2 =>
      'Tenn et lys i kveld og nyt utsikten gjennom vinduet.';

  @override
  String get tipSnowEvening3 => 'En fin kveld for et pledd og en god serie.';

  @override
  String get tipSnowEvening4 => 'Koselig inne og vakkert ute i kveld.';

  @override
  String get tipSnowEvening5 => 'På tide med en snømann i morgen?';

  @override
  String get tipAdventEvening =>
      'Kanskje tid for gløgg og pepperkaker i kveld?';

  @override
  String get tipRainAgain1 => 'Regn i kveld igjen.';

  @override
  String get tipRainAgain2 => 'Regnet fortsetter i kveld.';

  @override
  String get tipSnowAgain1 => 'Snø i kveld igjen.';

  @override
  String get tipSnowAgain2 => 'Mer snø i kveld.';

  @override
  String get tipMittens => 'Vottevær på vei.';

  @override
  String get tipBeanie => 'Snø på vei, lua er god å ha.';

  @override
  String get tipMittens2 => 'Snø på vei, finn fram vottene.';

  @override
  String get tipMittens3 => 'Snøen er på vei, skjerf og votter passer fint.';

  @override
  String get tipMittens4 => 'Tid for votter, det blir snø.';

  @override
  String get tipBoots => 'Mye snø på vei, finn fram vinterstøvlene.';

  @override
  String get tipMittensNow1 => 'Vottevær i dag.';

  @override
  String get tipMittensNow2 => 'Finn fram vottene i dag.';

  @override
  String get tipMittensNow3 => 'Skjerf og votter passer fint i dag.';

  @override
  String get tipMittensNow4 => 'Tid for votter.';

  @override
  String get tipBeanieNow => 'Lua er god å ha i dag.';

  @override
  String tipCold1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Kaldt $_temp0, ikke glem lua!';
  }

  @override
  String tipCold2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Brrr, skjerfvær $_temp0.';
  }

  @override
  String tipColdAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Kaldt $_temp0 igjen.';
  }

  @override
  String tipColdAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Fortsatt kaldt $_temp0.';
  }

  @override
  String tipHot1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Skikkelig varmt $_temp0, ikke glem vannflasken!';
  }

  @override
  String tipHot2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Sommervarme $_temp0, perfekt for en dukkert?';
  }

  @override
  String tipHotAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Varmt $_temp0 igjen.';
  }

  @override
  String tipHotAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Fortsatt sommervarme $_temp0.';
  }

  @override
  String tipSunnyAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Sol og varmt $_temp0 igjen.';
  }

  @override
  String tipSunnyAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Fortsatt deilig vær $_temp0.';
  }

  @override
  String tipHeat(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Svært varmt $_temp0, opptil $temp°. Drikk godt og søk skygge når solen er sterkest.';
  }

  @override
  String tipHeatAgain(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Fortsatt svært varmt $_temp0, opptil $temp°.';
  }

  @override
  String get tipFrostMorning => 'Frost om morgenen, så isskrapen kan trenges.';

  @override
  String get tipFrostTonight =>
      'Frost i natt, så isskrapen kan trenges i morgen tidlig.';

  @override
  String tipWindy(String when, String gusts) {
    return 'Mye vind $when, med vindkast opptil $gusts, hold på lua.';
  }

  @override
  String tipWindyNight(String when, String gusts) {
    return 'Mye vind $when, med vindkast opptil $gusts, hold på lua hvis du er ute da.';
  }

  @override
  String tipWindyAgain(String gusts) {
    return 'Mye vind igjen, vindkast opptil $gusts.';
  }

  @override
  String get tipUmbrellaToday => 'Paraplyen er en god følgesvenn i dag.';

  @override
  String get tipUmbrellaTomorrow => 'Legg frem paraplyen til i morgen.';

  @override
  String get tipUmbrellaMorning => 'Paraplyen kan trenges om morgenen.';

  @override
  String get tipUmbrellaTomorrowMorning =>
      'Legg frem paraplyen til i morgen tidlig.';

  @override
  String get tipWhileYouSleep => 'Det meste faller mens du sover.';

  @override
  String tipLovely(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Deilig vær i morgen, benytt anledningen til å være ute!',
      'other': 'Deilig vær, benytt anledningen til å være ute!',
    });
    return '$_temp0';
  }

  @override
  String tipFreshAir(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Klar og frisk luft i morgen, fint turvær.',
      'other': 'Klar og frisk luft, fint turvær.',
    });
    return '$_temp0';
  }

  @override
  String get ncLightRain => 'Lett regn';

  @override
  String get ncRain => 'Regn';

  @override
  String get ncHeavyRain => 'Kraftig regn';

  @override
  String get ncLightSleet => 'Lett sludd';

  @override
  String get ncSleet => 'Sludd';

  @override
  String get ncLightSnow => 'Lett snøfall';

  @override
  String get ncSnow => 'Snøfall';

  @override
  String get ncHeavySnow => 'Kraftig snøfall';

  @override
  String ncNowLasting(String word) {
    return '$word nå, ser ut til å vare';
  }

  @override
  String ncStopsSoon(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snøfallet',
      'sleet': 'Sluddet',
      'other': 'Regnet',
    });
    return '$_temp0 stopper straks';
  }

  @override
  String ncNowStops(String word, String at) {
    return '$word nå, opphold $at';
  }

  @override
  String ncMore(String text, String kind, String at) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snøfall',
      'other': 'regn',
    });
    return '$text, men nytt $_temp0 $at';
  }

  @override
  String ncLasting(String word, String when) {
    return '$word $when, ser ut til å bli langvarig';
  }

  @override
  String ncShower(String kind, String when, int minutes) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Kort snøbyge',
      'sleet': 'Kort sluddbyge',
      'other': 'Kort regnbyge',
    });
    return '$_temp0 $when, varer ca. $minutes min';
  }

  @override
  String ncLasts(String word, String when, int minutes) {
    return '$word $when, varer ca. $minutes min';
  }

  @override
  String ncLastsUntil(String word, String when, String time) {
    return '$word $when, varer til rundt $time';
  }

  @override
  String get ncSoon => 'straks';

  @override
  String ncInMinutes(int minutes) {
    return 'om $minutes min';
  }

  @override
  String ncAround(String time) {
    return 'rundt $time';
  }

  @override
  String clockHour(int hour) {
    return '$hour';
  }

  @override
  String get dayToday => 'i dag';

  @override
  String get dayTomorrow => 'i morgen';

  @override
  String weekdayInSentence(String day) {
    return '$day';
  }

  @override
  String get warnUntilFurther => 'Gjelder inntil videre';

  @override
  String warnNowUntil(String time) {
    return 'Gjelder nå til $time';
  }

  @override
  String warnFrom(String from) {
    return 'Fra $from';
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
    return 'Igjen $time';
  }

  @override
  String warnRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String tipWhen(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'tonight': 'i natt',
      'thisEvening': 'i kveld',
      'today': 'i dag',
      'tomorrowMorning': 'i morgen tidlig',
      'tomorrowEvening': 'i morgen kveld',
      'tomorrow': 'i morgen',
      'morning': '$day morgen',
      'evening': '$day kveld',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String tipWinterTyres(String what, String when) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'snow': 'Snø',
      'risk': 'Fare for minusgrader',
      'other': 'Minusgrader',
    });
    return '$_temp0 $when, på tide å bytte til vinterdekk?';
  }

  @override
  String get tipSummerTyres =>
      'Ingen frostnetter i sikte, på tide med sommerdekkene?';

  @override
  String tipTyreRulesWinter(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Piggdekk er tillatt fra 1. oktober, og vinterdekk er påbudt 1. desember–31. mars ved vinterføre.',
      'no': 'Fra 1. november er piggdekk tillatt, og dekkene skal ha minst 3 mm mønsterdybde.',
      'noNorth': 'Fra 16. oktober er piggdekk tillatt, og dekkene skal ha minst 3 mm mønsterdybde.',
      'dk': 'Fra 1. november er piggdekk tillatt. Vinterdekk er ikke påbudt, men dekkene må ikke være åpenbart uegnet for føret.',
      'fi': 'Fra 1. november er vinterdekk påbudt når været eller føret krever det, og piggdekk er tillatt.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tipTyreRulesSummer(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se':
          'Fra 16. april skal piggdekkene være av, om det ikke er vinterføre.',
      'no': 'Fra mandagen etter 2. påskedag skal piggdekkene være av, om ikke føret krever dem.',
      'noNorth':
          'Fra 1. mai skal piggdekkene være av, om ikke føret krever dem.',
      'dk': 'Fra 16. april skal piggdekkene være av.',
      'fi': 'Fra 1. april skal piggdekkene være av, om ikke været eller føret krever dem.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tipPruneSpring =>
      'Fin dag for å beskjære epletrærne: tørt og ingen kraftig frost. Senvinteren passer for unge trær som skal formes.';

  @override
  String get tipPruneSummer =>
      'Fin dag for sommerbeskjæring av epletrærne: tørt vær. Juli–september demper veksten hos eldre trær.';

  @override
  String tipFrostPlants(String temp) {
    return 'Fare for frost i natt, ned mot $temp: dekk til eller ta inn ømfintlige planter.';
  }

  @override
  String tipAurora(int kp) {
    return 'Sjanse for nordlys i natt: klarvær og høy nordlysaktivitet (Kp $kp). Se mot nord, bort fra gatelysene.';
  }

  @override
  String tipMushrooms(int mm) {
    return 'Godt soppvær: $mm mm regn de siste dagene og mildt fremover. Soppen pleier å komme noen dager etter regnet.';
  }

  @override
  String get calChristmasEve => 'God jul!';

  @override
  String get calChristmasDay => 'God jul! Første juledag i dag';

  @override
  String get calNewYearsEve => 'Nyttårsaften, godt nytt år!';

  @override
  String get calNewYear => 'Godt nytt år!';

  @override
  String get calLucia => 'Luciadagen';

  @override
  String calAdvent(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Første',
      '2': 'Andre',
      '3': 'Tredje',
      'other': 'Fjerde',
    });
    return '$_temp0 søndag i advent';
  }

  @override
  String get calEaster => 'God påske!';

  @override
  String calShroveTuesday(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Fetetirsdag, tid for semla!',
      'other': 'Fetetirsdag i Sverige og Finland, tid for semla!',
    });
    return '$_temp0';
  }

  @override
  String calMidsummer(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'God midtsommer!',
      'other': 'Midtsommeraften i Sverige og Finland',
    });
    return '$_temp0';
  }

  @override
  String calNationalDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Sveriges nasjonaldag',
      'other': 'Sveriges nasjonaldag',
    });
    return '$_temp0';
  }

  @override
  String calWalpurgis(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Valborgsmesseaften, vårbålene tennes i kveld',
      'other': 'Valborgsmesse i Sverige, vårbålene tennes i kveld',
    });
    return '$_temp0';
  }

  @override
  String get calValentine => 'Valentinsdagen';

  @override
  String calWaffle(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Vaffeldagen',
      'other': 'Vaffeldagen i Sverige og Norge',
    });
    return '$_temp0';
  }

  @override
  String calCinnamonBun(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Kanelbollens dag',
      'other': 'Kanelbollens dag i Sverige og Finland',
    });
    return '$_temp0';
  }

  @override
  String calMothersDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Morsdag',
      'other': 'Morsdag i Sverige',
    });
    return '$_temp0';
  }

  @override
  String calFathersDay(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Farsdag',
      'other': 'Farsdag i Sverige, Norge og Finland',
    });
    return '$_temp0';
  }

  @override
  String calAllSaints(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Allehelgensdag',
      'other': 'Allehelgensdag i Sverige og Finland',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Gratulerer med dagen!',
      'other': 'Norges nasjonaldag, gratulerer med dagen!',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Grunnlovsdag og farsdag',
      'other': 'Grunnlovsdag og farsdag i Danmark',
    });
    return '$_temp0';
  }

  @override
  String calIndependenceDayFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Finlands uavhengighetsdag',
      'other': 'Finlands uavhengighetsdag',
    });
    return '$_temp0';
  }

  @override
  String calFastelavn(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Fastelavnssøndag, tid for fastelavnsboller!',
      'other': 'Fastelavnssøndag i Norge og Danmark',
    });
    return '$_temp0';
  }

  @override
  String calStHans(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Sankthansaften, bålene tennes i kveld',
      'other': 'Sankthansaften i Norge og Danmark',
    });
    return '$_temp0';
  }

  @override
  String calVappuEve(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Vappuaften, god vappu!',
      'other': 'Vappuaften i Finland',
    });
    return '$_temp0';
  }

  @override
  String calVappu(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'God vappu!',
      'other': 'Vappu i Finland',
    });
    return '$_temp0';
  }

  @override
  String calRuneberg(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Runebergdagen, tid for runebergkake!',
      'other': 'Runebergdagen i Finland, tid for runebergkake!',
    });
    return '$_temp0';
  }

  @override
  String calMortensaften(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mortensaften, tid for andestek!',
      'other': 'Mortensaften i Danmark, tid for andestek!',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Morsdag',
      'other': 'Morsdag i Norge',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayDkFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Morsdag',
      'other': 'Morsdag i Danmark og Finland',
    });
    return '$_temp0';
  }

  @override
  String calAllSaintsNoDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Allehelgensdag',
      'other': 'Allehelgensdag i Norge og Danmark',
    });
    return '$_temp0';
  }

  @override
  String get calSummerTime => 'Sommertid i natt, klokken stilles en time frem';

  @override
  String get calWinterTime =>
      'Vintertid i natt, klokken stilles en time tilbake';

  @override
  String skyLunarEclipse(String kind, String when, String time) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'total': 'Total måneformørkelse',
      'other': 'Delvis måneformørkelse',
    });
    String _temp1 = intl.Intl.selectLogic(when, {
      'evening': 'i kveld',
      'day': 'i dag',
      'other': 'i natt',
    });
    return '$_temp0 $_temp1, størst $time';
  }

  @override
  String skySolarEclipse(int percent, String time) {
    return 'Solformørkelse i dag: $percent % av solen dekkes, størst $time';
  }

  @override
  String skyMeteors(String name, String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': ', og det blir klarvær',
      'some': ', med litt skyer',
      'cloudy': ', men det ser skyet ut',
      'other': '',
    });
    return '$name i natt: stjerneskudd$_temp0';
  }

  @override
  String get meteorQuadrantids => 'Kvadrantidene';

  @override
  String get meteorLyrids => 'Lyridene';

  @override
  String get meteorPerseids => 'Perseidene';

  @override
  String get meteorOrionids => 'Orionidene';

  @override
  String get meteorLeonids => 'Leonidene';

  @override
  String get meteorGeminids => 'Geminidene';

  @override
  String get skySpringEquinox => 'Vårjevndøgn, dag og natt er like lange';

  @override
  String get skyAutumnEquinox => 'Høstjevndøgn, dag og natt er like lange';

  @override
  String get skyWinterSolstice => 'Vintersolverv, nå blir dagene lengre';

  @override
  String get skySummerSolstice => 'Sommersolverv, årets lengste dag';

  @override
  String get moonFullToday => 'Fullmåne i dag';

  @override
  String get moonNewToday => 'Nymåne i dag';

  @override
  String get moonSuperToday => 'Supermåne i dag, fullmånen er ekstra nær';

  @override
  String recFirstHotDay(String temp) {
    return 'Årets første tropedag, opp mot $temp';
  }

  @override
  String recFirstSummerDay(String temp) {
    return 'Årets første høysommerdag, opp mot $temp';
  }

  @override
  String recWarmestDay(String temp) {
    return 'Årets varmeste dag så langt, opp mot $temp';
  }

  @override
  String get recTropicalNight => 'Tropenatt i natt, over 20° hele natten';

  @override
  String get recFirstFrost => 'Høstens første frostnatt i natt';

  @override
  String recFirstMinus10(String temp) {
    return 'Sesongens første natt med −10°, ned mot $temp';
  }

  @override
  String recColdestNight(String temp) {
    return 'Vinterens kaldeste natt så langt, ned mot $temp';
  }

  @override
  String get recFirstIceDay =>
      'Vinterens første dag med minusgrader hele døgnet';

  @override
  String get recFirstSnow => 'Sesongens første snø!';

  @override
  String errForecastStatus(int code) {
    return 'Open-Meteo svarte $code';
  }

  @override
  String get errForecastBad => 'Uventet svar fra Open-Meteo';

  @override
  String get settingsClock => 'Klokke';

  @override
  String get settingsClockHint => '24 eller 12 timer';

  @override
  String get settingsClock24 => '24 t';

  @override
  String get settingsClock12 => '12 t';

  @override
  String get roadNormal => 'Normalt';

  @override
  String get roadDifficultRisk => 'Vanskelig (fare for)';

  @override
  String get roadDifficult => 'Vanskelig';

  @override
  String get roadVeryDifficult => 'Svært vanskelig';

  @override
  String get roadIceSnow => 'Is- og snødekt veibane';

  @override
  String get roadSlipperyRisk => 'Fare for glatte veier';

  @override
  String get roadSlippery => 'Glatt';

  @override
  String get roadFallingTemp => 'Fallende temperatur';

  @override
  String get roadFrost => 'Frost';

  @override
  String get roadHoarFrost => 'Rimfrost';

  @override
  String get roadSnowfall => 'Snøfall';

  @override
  String get roadFreezingRain => 'Underkjølt regn';

  @override
  String get roadDriftingSnow => 'Snøfokk';

  @override
  String get roadSlush => 'Sørpe';

  @override
  String get roadIce => 'Is';

  @override
  String get roadSnow => 'Snø';

  @override
  String get roadRain => 'Regn';

  @override
  String get mphSpoken => 'engelske mil i timen';

  @override
  String get roadSlipperySurface => 'Glatt veibane';

  @override
  String get roadFog => 'Tåke';

  @override
  String get roadMeltwater => 'Smeltevann';

  @override
  String get roadStrongWinds => 'Sterk vind';

  @override
  String get roadSnowSmoke => 'Snørøyk';

  @override
  String get roadPartlyIcy => 'Stedvis is';

  @override
  String get pollenAbout =>
      'Døgnets høyeste nivå per sort, ifølge Europas pollenvarsel (CAMS)';

  @override
  String get pollenHint => 'viser døgnene fremover';

  @override
  String welcomeTitle(String app) {
    return 'Velkommen til $app';
  }

  @override
  String get welcomeText =>
      'Prognosen veier sammen 13 værmodeller i stedet for å stole på én enkelt, vektet etter hvor godt de treffer i Sverige. Dette er en testversjon: si gjerne hva du synes under Tilbakemelding i menyen.';

  @override
  String get welcomeUseTitle => 'Dra og trykk';

  @override
  String get welcomeUseText =>
      'Dra ned på startsiden for å hente det siste. Trykk på infoboksene for mer: time for time, dagene fremover, regnet og pollen. Under Steder i menyen bytter du sted eller lagrer flere.';

  @override
  String get welcomeAskTitle => 'Posisjon og varsler';

  @override
  String get welcomeAskText =>
      'Snart spør telefonen om posisjonen din og om varsler. Velg gjerne nøyaktig posisjon, så henger appen med når du for eksempel kjører bil. Den nøyaktige posisjonen blir på telefonen. Av hensyn til personvernet ditt rundes den av til omtrent én kilometer før noe sendes, så serverne får bare en omtrentlig og anonym posisjon og lagrer ingenting om deg.\n\nVarslene sier fra når regn er på vei, ved farevarsler og når det er på tide å bytte dekk, og gir dagens vær morgen, middag og kveld. Alt kan endres under Varsler i menyen.';

  @override
  String get welcomeSkip => 'Hopp over';

  @override
  String get welcomeNext => 'Neste';

  @override
  String get welcomeStart => 'Kom i gang';

  @override
  String get welcomeClose => 'Lukk';

  @override
  String get aboutWelcome => 'Introduksjon';

  @override
  String get aboutWelcomeHint => 'sidene som ble vist første gang';

  @override
  String get welcomeTextPublic =>
      'Prognosen veier sammen 13 værmodeller i stedet for å stole på én enkelt, vektet etter hvor godt de treffer i Sverige.';

  @override
  String get settingsLanguageTrialPublic =>
      'Oversettelsen er på prøve: si gjerne fra via Hjelp og brukerstøtte i menyen hvis noe høres feil ut.';

  @override
  String get menuHelp => 'Hjelp og brukerstøtte';

  @override
  String get menuHelpHint => 'Vanlige spørsmål og hvordan du når oss';

  @override
  String get aboutLinksHeading => 'Lenker';

  @override
  String get aboutRate => 'Vurder appen';

  @override
  String get aboutRateHint => 'Skriv gjerne en anmeldelse på Google Play';

  @override
  String get menuShare => 'Del appen';

  @override
  String get menuShareHint => 'Send en lenke til en venn';

  @override
  String shareText(Object app, Object url) {
    return '$app, en gratis værapp uten reklame, med regnradar, farevarsler og moduler: $url';
  }

  @override
  String get aboutWebsite => 'Nettsiden';

  @override
  String get aboutPrivacyLink => 'Personvernerklæring';

  @override
  String get aboutPrivacyLinkHint => 'Hele erklæringen på nettsiden';

  @override
  String get aboutSourceCode => 'Kildekoden';

  @override
  String get aboutSourceCodeHint => 'Åpen kildekode på GitHub (LGPL-3.0)';

  @override
  String get aboutCoffee => 'Spander en kaffe';

  @override
  String get aboutCoffeeHint => 'Støtt appen via Buy Me a Coffee';

  @override
  String get aboutPrivacyPublic =>
      'Posisjonen rundes av til omtrent én kilometer på telefonen før den sendes, også når du har gitt appen nøyaktig posisjon. Ingen konto og ingen sporing. Slår du på Følg med i bakgrunnen (av som standard), leses posisjonen også når appen er lukket, omtrent hvert 15. minutt og når en annen app likevel har hentet den, avrundet på samme måte. Regnradaren, farevarslene utenfor Sverige, føret, skydekket akkurat nå og stedsnavn hentes anonymt via appens egen server (api.himlaweather.com). Utenfor Norden henter telefonen regnradaren direkte fra EUMETNET, som bare ser hvilken del av Europa det gjelder (en rute på omtrent 1000 km), ikke hvor du er.';

  @override
  String placeNorth(String city) {
    return '$city nord';
  }

  @override
  String placeSouth(String city) {
    return '$city sør';
  }

  @override
  String placeEast(String city) {
    return '$city øst';
  }

  @override
  String placeWest(String city) {
    return '$city vest';
  }

  @override
  String placeNorthEast(String city) {
    return '$city nordøst';
  }

  @override
  String placeNorthWest(String city) {
    return '$city nordvest';
  }

  @override
  String placeSouthEast(String city) {
    return '$city sørøst';
  }

  @override
  String placeSouthWest(String city) {
    return '$city sørvest';
  }

  @override
  String placeCentre(String city) {
    return '$city sentrum';
  }

  @override
  String get setHomeTiles => 'Forsiden';

  @override
  String get setHomeTilesHint => 'Rekkefølgen på rutene og hvilke som vises';

  @override
  String get homeTilesIntro =>
      'Dra i håndtaket for å flytte en rute, og trykk på øyet for å vise eller skjule den. Rutene ordner seg selv to og to. Farevarsler, regnradaren og føret vises øverst når det trengs. Et langt trykk på en rute på forsiden tar deg hit.';

  @override
  String get homeTilesReset => 'Tilbakestill';

  @override
  String homeTilesShow(String tile) {
    return 'Vis $tile';
  }

  @override
  String homeTilesHide(String tile) {
    return 'Skjul $tile';
  }

  @override
  String get homeTilesHidden => 'Skjult';

  @override
  String get homeTilesPollenNote => 'Vises der det finnes pollenmålinger';

  @override
  String get sunCalHint => 'viser soloppgang og solnedgang dag for dag';

  @override
  String get sunCalAbout =>
      'Soloppgang og solnedgang dag for dag, med dagens lengde og månens faser. Dobbelttrykk for å komme tilbake til i dag.';

  @override
  String sunCalLength(int hours, int minutes) {
    return '$hours t $minutes min';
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
  String get sunCalSpringEquinox => 'Vårjevndøgn';

  @override
  String get sunCalSummerSolstice => 'Sommersolverv';

  @override
  String get sunCalAutumnEquinox => 'Høstjevndøgn';

  @override
  String get sunCalWinterSolstice => 'Vintersolverv';

  @override
  String get favTitle => 'Favorittvær';

  @override
  String get favRow => 'Vær du liker';

  @override
  String get favRowNone =>
      'Velg ett eller flere for en egen linje på startsiden av og til';

  @override
  String get favIntro =>
      'Trykk på hjertet for vær du liker, ett eller flere. Når det virkelig blir slikt vær, får du av og til en egen linje på startsiden.';

  @override
  String get favExample => 'Slik kan det se ut';

  @override
  String get favPrivacy =>
      'Valgene dine blir på telefonen og sendes aldri noe sted.';

  @override
  String favNames(String weather) {
    String _temp0 = intl.Intl.selectLogic(weather, {
      'sun': 'Sol',
      'warmth': 'Varme',
      'cold': 'Kulde',
      'snow': 'Snøfall',
      'rain': 'Regn',
      'wind': 'Vind',
      'other': 'Torden',
    });
    return '$_temp0';
  }

  @override
  String get favSun1 => 'Favorittværet ditt i dag, ut og nyt sola!';

  @override
  String get favSun2 => 'Din type dag: sola skinner fra morgen til kveld.';

  @override
  String get favSun3 => 'I dag får du akkurat det du liker, sol hele dagen!';

  @override
  String get favSun4 => 'Sola skinner hele dagen i dag, benytt deg av lyset!';

  @override
  String favWarmth1(int degrees) {
    return 'Deilig varme i dag, opp mot $degrees°!';
  }

  @override
  String get favWarmth2 => 'Skikkelig sommervarme i dag. En is passer perfekt!';

  @override
  String get favWarmth3 => 'Varmt og deilig hele dagen, perfekt for et bad!';

  @override
  String get favCold1 =>
      'Frisk luft og skikkelig kulde i dag, akkurat slik du liker det!';

  @override
  String favCold2(int degrees) {
    return 'Skikkelig kaldt i dag, ned mot $degrees minusgrader. Ut og nyt den friske lufta!';
  }

  @override
  String get favCold3 => 'Endelig ordentlig kaldt! Fram med lua og ta en tur.';

  @override
  String get favCold4 =>
      'Ekte vinterkulde i dag. Etterpå smaker en kopp te ekstra godt!';

  @override
  String get favSunCold1 => 'Kaldt og sol i dag, en herlig vinterdag!';

  @override
  String get favSunCold2 =>
      'Sol og frisk kulde hele dagen, to favoritter på en gang!';

  @override
  String favSunCold3(int degrees) {
    return 'Sola skinner og det er ned mot $degrees minusgrader. Kle deg godt og nyt dagen!';
  }

  @override
  String get favSunWarmth1 => 'Herlig, sol og varme hele dagen i dag!';

  @override
  String get favSunWarmth2 => 'Varmt og sol i dag, en herlig sommerdag!';

  @override
  String favSunWarmth3(int degrees) {
    return 'Sol fra morgen til kveld og opp mot $degrees°, to favoritter på en gang!';
  }

  @override
  String get favSnow1 => 'Endelig masse snø, perfekt for snøengler og aking!';

  @override
  String favSnow2(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'I kveld snør det, så i morgen våkner du til et herlig vinterparadis!',
      'night':
          'I natt snør det, så i morgen våkner du til et herlig vinterparadis!',
      'both': 'I kveld og i natt snør det, så i morgen våkner du til et herlig vinterparadis!',
      'other': 'I morgen våkner du til et herlig vinterparadis!',
    });
    return '$_temp0';
  }

  @override
  String get favSnow3 => 'På med vottene, i dag blir det skikkelig med snø.';

  @override
  String get favRain1 => 'Favorittværet ditt i dag, regn hele dagen!';

  @override
  String get favRain2 => 'Herlig, skikkelig regn i dag!';

  @override
  String get favRain3 =>
      'Regn mot ruta hele dagen, akkurat slik du vil ha det.';

  @override
  String get favRain4 =>
      'Fram med støvlene, i dag blir det herlige pytter å hoppe i!';

  @override
  String get favWind1 => 'Endelig blåser det for fullt i dag!';

  @override
  String get favWind2 =>
      'Nå blåser det skikkelig opp, akkurat slik du vil ha det!';

  @override
  String get favWind3 =>
      'Hold på lua, i dag uler vinden endelig rundt hjørnene!';

  @override
  String get favWind4 => 'For en vind i dag! Den er finest innenfra.';

  @override
  String favThunder1(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'i kveld',
      'other': 'i dag',
    });
    return 'Buldring og lyn, et herlig skuespill $_temp0!';
  }

  @override
  String get favThunder2 =>
      'Torden i kveld! Sett deg ved vinduet og nyt lysshowet.';

  @override
  String get favThunder3 =>
      'Det trekker opp til torden, akkurat slik du liker det.';

  @override
  String get favThunder4 =>
      'Lyn og torden i dag. Den beste plassen er inne ved vinduet.';
}
