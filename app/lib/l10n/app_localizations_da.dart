// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get menuPlaces => 'Steder';

  @override
  String get menuPlacesHint =>
      'Søg efter et sted, eller gem hjem, arbejde og sommerhus';

  @override
  String get menuSettings => 'Indstillinger';

  @override
  String get menuSettingsHint => 'Position, tema, tips og enheder';

  @override
  String get menuNotificationsHint => 'Regn, varsler og dagens vejr';

  @override
  String get notifyFollowOff =>
      'Notifikationerne gælder stedet, hvor du sidst åbnede appen. Skal de følge med dig, så slå Følg med i baggrunden til under Indstillinger.';

  @override
  String get notifyFollowOn =>
      'Notifikationerne følger med dig (Følg med i baggrunden under Indstillinger).';

  @override
  String get menuWidgets => 'Widgets';

  @override
  String get menuWidgetsHint => 'Vejret på hjemmeskærmen';

  @override
  String get menuFeedback => 'Feedback';

  @override
  String get menuFeedbackHint => 'Sig din mening, fejl eller idéer';

  @override
  String get settingsLanguage => 'Sprog';

  @override
  String get settingsLanguageHint => 'Appens sprog';

  @override
  String get settingsLanguageSystem => 'Som telefonen';

  @override
  String get settingsLanguageTrial =>
      'Oversættelsen er på prøve: sig gerne til under Feedback, hvis noget lyder forkert.';

  @override
  String get cancel => 'Annuller';

  @override
  String get notNow => 'Ikke nu';

  @override
  String get openSettings => 'Åbn indstillinger';

  @override
  String get setIconDialogTitle => 'Skift appikon?';

  @override
  String get setIconDialogText =>
      'På nogle telefoner forsvinder ikonet fra hjemmeskærmen, når det skiftes. Det findes stadig blandt apps og kan lægges derhen igen. Appen kan også lukke én gang. Widgets påvirkes ikke.';

  @override
  String get setIconDialogChange => 'Skift';

  @override
  String get setExactDialogTitle => 'Notifikationen på minuttet?';

  @override
  String get setExactDialogText =>
      'Til Dagens vejr skal appen have tilladelsen Alarmer og påmindelser (i telefonens indstillinger), så notifikationerne kommer til tiden. Uden den kommer de inden for en time efter tidspunktet.';

  @override
  String get setNotificationsHeading => 'Notifikationer';

  @override
  String get setNotificationsAndroidOnly =>
      'Notifikationer findes indtil videre kun på Android.';

  @override
  String get setNotificationsOff => 'Notifikationer er slået fra for appen';

  @override
  String get setNotificationsOffHint =>
      'Tryk for at slå dem til i telefonens indstillinger';

  @override
  String get setWarnings => 'Vejrvarsler';

  @override
  String get setWarningsHint =>
      'Når vejrtjenesten varsler, hvor du er (Sverige, Norge, Finland, Danmark): gult, orange eller rødt varsel';

  @override
  String get setRain => 'Regnvarsel';

  @override
  String get setRainHint => 'Når radaren ser regn på vej';

  @override
  String get setStop => 'Snart tørvejr';

  @override
  String get setStopHint => 'Når regnen er ved at stoppe';

  @override
  String get setLead => 'Hvor længe før';

  @override
  String get setLeadHint => 'Omtrent så længe før regnen kommer eller stopper';

  @override
  String get setLeadHour => '1 time';

  @override
  String get setSensitivity => 'Følsomhed';

  @override
  String get setSensitivityLight => 'Varsler også for let regn og støvregn';

  @override
  String get setSensitivityRain => 'Varsler kun, når det bliver rigtig regn';

  @override
  String get setSensitivityLightOption => 'Også støvregn';

  @override
  String get setSensitivityRainOption => 'Kun regn';

  @override
  String get setDaily => 'Dagens vejr';

  @override
  String get setDailyHint =>
      'En kort notifikation med temperatur, vejr og et vejrbillede. Under Lydløs om natten kommer den uden lyd.';

  @override
  String get setDailyMorning => 'Formiddag';

  @override
  String get setDailyMorningHint => 'Formiddagen, og regn senere på dagen';

  @override
  String get setDailyMidday => 'Eftermiddag';

  @override
  String get setDailyMiddayHint => 'Eftermiddagen, og regn i aften';

  @override
  String get setDailyEvening => 'Aften';

  @override
  String get setDailyEveningHint => 'Aftenen, natten og i morgen, månen';

  @override
  String get setDailyEveningHintAurora =>
      'Aftenen, natten og i morgen, månen og nordlys';

  @override
  String get setNotExact => 'Kommer inden for en time efter tidspunktet';

  @override
  String get setNotExactHint =>
      'Tryk for at lade appen sætte alarmer på minuttet';

  @override
  String get setBattery => 'Notifikationerne kan komme for sent';

  @override
  String get setBatteryHint =>
      'Telefonen sparer batteri på appen. Tryk, og sæt appens batteriforbrug til Ubegrænset';

  @override
  String get setTyres => 'Dækskifte';

  @override
  String setTyresHint(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'En uge før: 9. april (pigdækkene af) og 24. november (krav om vinterdæk)',
      'no': 'En uge før: 25. oktober (pigdæk tilladt) og 2. påskedag (pigdækkene af en uge senere)',
      'noNorth': 'En uge før: 9. oktober (pigdæk tilladt) og 24. april (pigdækkene af)',
      'dk': 'En uge før: 25. oktober (pigdæk tilladt) og 9. april (pigdækkene af)',
      'fi': 'En uge før: 25. oktober (krav om vinterdæk) og 25. marts (pigdækkene af)',
      'other': 'Kun i Sverige, Norge, Danmark og Finland',
    });
    return '$_temp0';
  }

  @override
  String get setStatusTemp => 'Temperaturen i statuslinjen';

  @override
  String get setStatusTempHint =>
      'Temperaturen ved siden af uret som en lydløs notifikation, der bliver liggende';

  @override
  String get setHolidaysHeading => 'Højtider';

  @override
  String get setHolidaysHere => 'Landet, du er i';

  @override
  String setHolidaysHereHint(String country, String abroad, String name) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Sverige',
      'no': 'Norge',
      'dk': 'Danmark',
      'fi': 'Finland',
      'newYear': '$name (nytår)',
      'other': '$name (jul, påske og nytår)',
    });
    String _temp1 = intl.Intl.selectLogic(abroad, {
      'yes': ' (telefonens region, du er i udlandet)',
      'other': '',
    });
    return 'Højtiderne skifter til landet, du er i. Lige nu: $_temp0$_temp1';
  }

  @override
  String get setHolidaysOtherCountry => 'et andet land';

  @override
  String get setHolidaysAlso => 'Også';

  @override
  String get setHolidaysAlsoHint =>
      'Flere landes højtider, for eksempel hjemlandets, når du bor et andet sted';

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
  String get setThemeDays => 'Temadage';

  @override
  String setThemeDaysHint(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'nordic': 'Valentinsdag, vaffeldag og kanelsneglens dag',
      'other': 'Valentinsdag',
    });
    return '$_temp0';
  }

  @override
  String get setQuiet => 'Lydløs om natten';

  @override
  String setQuietOn(String from, String to) {
    return 'Ingen notifikationer $from–$to';
  }

  @override
  String get setQuietOff => 'Notifikationer døgnet rundt';

  @override
  String get setQuietFrom => 'Fra';

  @override
  String get setQuietTo => 'Til';

  @override
  String get setDemo => 'Vis en eksempelnotifikation';

  @override
  String get setNotificationsAbout =>
      'Telefonen tjekker regnradaren omtrent hvert 15. minut, og hvert 10., når det regner.\n\nUden for Norden når radaren ikke frem. I store dele af Vest- og Centraleuropa (omtrent fra Irland, England og Madrid til Polen og Rom) bruges en prognose i stedet: kun rigtig regn, og regnvarslet kommer en halv time tidligere, fordi prognosen kan ramme forkert på tidspunktet. Længere væk kommer der ingen regnnotifikationer.';

  @override
  String get setLocationHeading => 'Sted';

  @override
  String get setFollow => 'Følg med i baggrunden';

  @override
  String get setFollowOff =>
      'Widgets og notifikationer gælder der, hvor du sidst åbnede appen';

  @override
  String get setFollowOn => 'Widgets og notifikationer gælder der, hvor du er';

  @override
  String get setFollowInfo => 'Mere om Følg med i baggrunden';

  @override
  String get setFollowText =>
      'Når den er slået til, læser appen telefonens position, også når appen er lukket, omtrent hvert 15. minut og når en anden app alligevel har hentet den. Så gælder widgets, regnvarslet, vejrvarslerne og dagens vejr der, hvor du er, ikke der, hvor du sidst åbnede appen.\n\nPositionen afrundes til omkring en kilometer, før den forlader telefonen, og appen skifter først sted, når du har flyttet dig et par kilometer. Prognosen hentes direkte fra Open-Meteo, som får den afrundede position. Regnradaren, varslerne og stednavnene hentes anonymt via appens egen server. Appen gemmer ingen positionshistorik og starter aldrig selv GPS\'en til dette.\n\nAndroid spørger, om appen må bruge positionen hele tiden. Du kan slå det fra her eller i telefonens indstillinger, når du vil.';

  @override
  String get setFollowTurnOn => 'Slå til';

  @override
  String get setFollowNeedsAlways =>
      'Følg med i baggrunden kræver, at appen må bruge positionen hele tiden: Tilladelser → Placering i telefonens indstillinger for appen.';

  @override
  String get widgetFollowOff =>
      'Widgets viser vejret der, hvor du sidst åbnede appen. Skal de følge med dig, så slå Følg med i baggrunden til under Indstillinger.';

  @override
  String get widgetFollowOn =>
      'Widgets følger med dig (Følg med i baggrunden under Indstillinger).';

  @override
  String get setRoadsHeading => 'Veje';

  @override
  String get setRoads => 'Vejvejr';

  @override
  String get setRoadsHint =>
      'Varsler om glatte veje og vanskeligt føre i nærheden';

  @override
  String get setTipsHeading => 'Hverdagstips';

  @override
  String get setTipCar => 'Bilen';

  @override
  String get setTipCarHint =>
      'Når det er tid til at skifte til vinter- eller sommerdæk';

  @override
  String get setTipGarden => 'Haven';

  @override
  String get setTipGardenHint =>
      'Beskæring af æbletræer og frost, der kan tage planterne';

  @override
  String get setTipAurora => 'Nordlys';

  @override
  String get setTipAuroraHint =>
      'Når det er klart vejr og chance for nordlys om natten';

  @override
  String get setTipMushroom => 'Svampevejr';

  @override
  String get setTipMushroomHint =>
      'Efter regn og mildt vejr i sensommeren og efteråret';

  @override
  String get setLookHeading => 'Udseende';

  @override
  String get setTheme => 'Tema';

  @override
  String get setThemeSkyHint => 'Lyst om dagen, mørkt om natten';

  @override
  String get setThemeLightHint => 'Altid lyst';

  @override
  String get setThemeDarkHint => 'Altid mørkt';

  @override
  String get setThemeSky => 'Følger døgnet';

  @override
  String get setThemeLight => 'Lyst';

  @override
  String get setThemeDark => 'Mørkt';

  @override
  String get setMotion => 'Levende himmel';

  @override
  String get setMotionOn => 'Skyer, regn og stjerner bevæger sig';

  @override
  String get setMotionOff => 'Himlen står stille (sparer lidt batteri)';

  @override
  String get setFigures => 'Årstidsfigurer';

  @override
  String get setFiguresHint =>
      'Efterårsblade, forårsfugle, sommereng og snemand på snedriverne';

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
  String get setUnitsHeading => 'Enheder';

  @override
  String get setWind => 'Vind';

  @override
  String get setWindHint => 'Vindstyrke og vindstød';

  @override
  String aboutRights(String copyright) {
    return '$copyright. Alle rettigheder forbeholdes.';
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
    return '$app vejer op til 13 vejrmodeller sammen i stedet for at stole på en enkelt, og viser regnradaren de næste to timer. Hvordan modellerne vejes sammen, bygger på en egen test mod SMHI\'s målinger i Eskilstuna, Göteborg og Stockholm.';
  }

  @override
  String get aboutFeaturesHeading => 'Det kan appen';

  @override
  String get aboutRadar => 'Regnradar.';

  @override
  String get aboutRadarText =>
      'Regnen de næste to timer: »Let regn om 15 min«. Uden for Norden en prognose i kvarterstrin i stedet, og i de fleste lande viser EUMETNETs radarbillede, hvordan det er lige nu.';

  @override
  String get aboutWarnings => 'Vejrvarsler';

  @override
  String get aboutWarningsText =>
      'fra SMHI, MET Norway, FMI og DMI i Norden og fra vejrtjenesterne i resten af Europa (via MeteoAlarm, i Tyskland fra DWD), hvor du er: gult, orange og rødt, med hele teksten ét tryk væk.';

  @override
  String get aboutNotifications => 'Notifikationer';

  @override
  String get aboutNotificationsText =>
      'ved vejrvarsler, når regnen er på vej eller snart stopper, og når det er tid til at skifte dæk. Lydløs om natten.';

  @override
  String get aboutDaily => 'Dagens vejr';

  @override
  String get aboutDailyText =>
      'som notifikation for formiddagen, eftermiddagen og aftenen, med vejrbillede: temperatur og vejr, frost og glatte veje, og chance for nordlys om aftenen.';

  @override
  String get aboutRoads => 'Vejvejr';

  @override
  String get aboutRoadsText =>
      'fra svenske Trafikverkets, finske Fintraffics, Vejdirektoratets og norske Statens vegvesens stationer: glatte veje og vanskeligt føre i nærheden.';

  @override
  String get aboutTips => 'Hverdagstips';

  @override
  String get aboutTipsText =>
      'der dukker op, når de passer: vinterdæk og sommerdæk, beskære æbletræerne, dække planterne til, nordlys og svampevejr.';

  @override
  String get aboutFavourites => 'Yndlingsvejr:';

  @override
  String get aboutFavouritesText =>
      'sæt hjerte ved vejr, du kan lide, så får du en gang imellem en personlig linje på startsiden, når det kommer.';

  @override
  String get aboutExtra => 'Dagens ekstra';

  @override
  String get aboutExtraText =>
      'på selve dagen: højtider, fuldmåne, meteorsværme, formørkelser og årets første frost eller sommerdag.';

  @override
  String get aboutTemperature => 'Temperaturen lige nu';

  @override
  String get aboutTemperatureText =>
      'justeret med SMHI\'s stationer i nærheden, plus pollen, luftfugtighed, føles som, og sol og måne med en kalender dag for dag.';

  @override
  String get aboutWidgets => 'Widgets';

  @override
  String get aboutWidgetsText =>
      'på hjemmeskærmen i fem varianter, med vejret nu, næste regn, timerne og døgnene. Og hvis du vil, temperaturen ved siden af uret i statuslinjen.';

  @override
  String get aboutPlaces => 'Steder:';

  @override
  String get aboutPlacesText =>
      'din position, gemte steder og søgning efter et sted.';

  @override
  String get aboutFeedback => 'Feedback:';

  @override
  String get aboutFeedbackText => 'skriv, hvad du synes, direkte fra menuen.';

  @override
  String get aboutSettings => 'Indstillinger:';

  @override
  String get aboutSettingsText =>
      'alt ovenfor kan slås fra eller ændres, ligesom tema, levende himmel og rækkefølgen af felterne på startsiden.';

  @override
  String get aboutPrivacyHeading => 'Privatliv';

  @override
  String get aboutPrivacy =>
      'Positionen rundes af til omkring en kilometer på telefonen, før den sendes, også når du har givet appen præcis position. Ingen konto og ingen sporing. Slår du Følg med i baggrunden til (fra som standard), læses positionen også, når appen er lukket, omtrent hvert 15. minut og når en anden app alligevel har hentet den, afrundet på samme måde. Regnradaren, vejrvarslerne uden for Sverige, føret, skydækket lige nu og stednavne hentes anonymt via appens egen server (api.himlaweather.com). Uden for Norden henter telefonen regnradaren direkte fra EUMETNET, som kun ser, hvilken del af Europa det gælder (et felt på omkring 1000 km), ikke hvor du er. Feedback, du sender, går derfra som e-mail til den, der laver appen.';

  @override
  String get aboutSourcesHeading => 'Kilder';

  @override
  String get aboutSources =>
      'Prognoser: Open-Meteo (CC BY 4.0), med modeller fra ECMWF, DWD, NOAA, Météo-France, UK Met Office, MET Norway, DMI, KNMI, ECCC, JMA og CMA. Målinger: SMHI (CC BY 4.0). Vejrvarsler: SMHI, MET Norway og FMI (CC BY 4.0), DMI og resten af Europa via MeteoAlarm (EUMETNET, CC BY 4.0), Tyskland DWD; varselområderne Eurostat GISCO, © EuroGeographics for de administrative grænser. Skyerne lige nu i nabolandene: DMI, FMI og MET Norway (CC BY 4.0). Satellitbilledet for skyerne: indeholder modificerede EUMETSAT Meteosat-data 2026 (CC BY 4.0). Regnradar: MET Norway (CC BY 4.0), uden for Norden EUMETNET OPERA (CC BY 4.0) for nedbøren lige nu og Open-Meteos kvartersprognose fremover. Pollen: CAMS via Open-Meteo. Vejvejr: Trafikverket, i Finland Fintraffic / digitraffic.fi (CC BY 4.0), i Danmark Vejdirektoratet (vd.dk, CC BY 4.0), i Norge Statens vegvesen (NLOD). Nordlys: NOAA Space Weather Prediction Center. Formørkelser: USNO og NASA. Stednavne: telefonens egen tjeneste, ellers OpenStreetMap.';

  @override
  String get aboutNews => 'Nyt i appen';

  @override
  String get aboutNewsHint => 'Hvad der er ændret i hver version';

  @override
  String get aboutLicenses => 'Licenser';

  @override
  String get aboutLicensesHint =>
      'Skrifttypen og de åbne pakker, appen bygger på';

  @override
  String footerText(String app) {
    return '$app vejer op til 13 vejrmodeller sammen efter en egen formel for temperatur, vind og nedbør.';
  }

  @override
  String footerMore(String app) {
    return 'Læs mere om $app';
  }

  @override
  String get moonNew => 'Nymåne';

  @override
  String get moonWaxingCrescent => 'Tiltagende månesegl';

  @override
  String get moonFirstQuarter => 'Første kvarter';

  @override
  String get moonWaxingGibbous => 'Tiltagende måne';

  @override
  String get moonFull => 'Fuldmåne';

  @override
  String get moonWaningGibbous => 'Aftagende måne';

  @override
  String get moonLastQuarter => 'Sidste kvarter';

  @override
  String get moonWaningCrescent => 'Aftagende månesegl';

  @override
  String get detPrecipitation => 'Nedbør';

  @override
  String get detDry => 'Tørt';

  @override
  String detPrecipitationChance(int percent) {
    return 'næste døgn, risiko op til $percent%';
  }

  @override
  String get detNoRain => 'ingen regn det næste døgn';

  @override
  String get detModels => 'Modellerne';

  @override
  String get detModelsAgree => 'Enige';

  @override
  String get detModelsMostlyAgree => 'Nogenlunde enige';

  @override
  String get detModelsDisagree => 'Uenige';

  @override
  String detModelsSay(int count, String temperature) {
    return '$count modeller siger $temperature lige nu';
  }

  @override
  String get detHumidity => 'Luftfugtighed';

  @override
  String get detPullToRefresh => 'træk ned for at hente';

  @override
  String get detMuggy => 'trykkende';

  @override
  String get detSlightlyMuggy => 'lidt trykkende';

  @override
  String get detVeryHumid => 'meget fugtig luft';

  @override
  String get detHumid => 'fugtig luft';

  @override
  String get detPleasant => 'behagelig luft';

  @override
  String get detDryAir => 'tør luft';

  @override
  String detDewPoint(String feel, int dew) {
    return '$feel, dugpunkt $dew°';
  }

  @override
  String get detFeelsLike => 'Føles som';

  @override
  String detFeelsColder(int degrees) {
    return 'blæsten gør, at det føles $degrees° koldere';
  }

  @override
  String detFeelsWarmer(int degrees) {
    return 'fugten gør, at det føles $degrees° varmere';
  }

  @override
  String get detFeelsSame => 'præcis som termometeret viser';

  @override
  String get uvLow => 'Lav';

  @override
  String get uvModerate => 'Moderat';

  @override
  String get uvHigh => 'Høj';

  @override
  String get uvVeryHigh => 'Meget høj';

  @override
  String get uvExtreme => 'Ekstrem';

  @override
  String get uvIndex => 'UV-indeks';

  @override
  String get detCouldNotFetch => 'kunne ikke hente';

  @override
  String get uvNoSun => 'ingen sol at tale om';

  @override
  String uvPeakNoProtection(String time, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'højest omkring kl. $time $_temp0, ingen solbeskyttelse nødvendig';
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
    return 'vindstød op til $speed';
  }

  @override
  String get detSunMoon => 'Sol og måne';

  @override
  String get detPolarNight => 'Polarnat';

  @override
  String get detMidnightSun => 'Midnatssol';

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
  String get moonNotToday => 'Ses ikke i dag';

  @override
  String moonRises(String time) {
    return 'Op $time';
  }

  @override
  String moonFullest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dage',
      one: 'i morgen',
      zero: 'i nat',
    );
    return 'helt fuld $_temp0';
  }

  @override
  String moonDarkest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dage',
      one: 'i morgen',
      zero: 'i nat',
    );
    return 'mørkest $_temp0';
  }

  @override
  String moonNextFull(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dage',
      one: 'i morgen',
      zero: 'i nat',
    );
    return 'fuldmåne $_temp0';
  }

  @override
  String moonNextNew(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dage',
      one: 'i morgen',
      zero: 'i nat',
    );
    return 'nymåne $_temp0';
  }

  @override
  String get pollen => 'Pollen';

  @override
  String get pollenLow => 'Lave niveauer';

  @override
  String get pollenModerate => 'Moderate niveauer';

  @override
  String get pollenHigh => 'Høje niveauer';

  @override
  String get pollenVeryHigh => 'Meget høje niveauer';

  @override
  String get pollenMissing => 'Mangler';

  @override
  String get pollenCouldNotFetch => 'kunne ikke hente pollenprognosen';

  @override
  String get pollenNone => 'Ingen pollen';

  @override
  String get pollenNoneHint => 'ingen niveauer at tale om i dag';

  @override
  String get widgetSmall => 'Lille';

  @override
  String get widgetSmallText =>
      'Vejret nu, dagens højeste og laveste og næste regn.';

  @override
  String get widgetStrip => 'Smal række';

  @override
  String get widgetStripText =>
      'Det samme på én linje, med vinden. Fylder mindst.';

  @override
  String get widgetMedium => 'Mellem';

  @override
  String get widgetMediumText => 'Vejret nu og de fem næste timer.';

  @override
  String get widgetDays => 'Mellem med døgn';

  @override
  String get widgetDaysText =>
      'Som Stor, men tættere: nu, timerne og to døgn frem.';

  @override
  String get widgetLarge => 'Stor';

  @override
  String get widgetLargeText => 'Nu, timerne og tre døgn frem.';

  @override
  String get widgetCannotAdd =>
      'Hjemmeskærmen kan ikke modtage widgets fra appen. Tilføj den fra hjemmeskærmen i stedet.';

  @override
  String get widgetIntro =>
      'Læg vejret på hjemmeskærmen. Alle fem kan trækkes større eller mindre og viser så mere eller mindre. De opdaterer sig selv.';

  @override
  String get widgetLook => 'Udseende';

  @override
  String get widgetBackground => 'Baggrund';

  @override
  String get widgetSolidHint => 'Dækker helt';

  @override
  String get widgetGlassHint => 'Baggrundsbilledet anes svagt';

  @override
  String get widgetClearHint => 'Baggrundsbilledet ses igennem';

  @override
  String get widgetSolid => 'Tæt';

  @override
  String get widgetGlass => 'Halvtæt';

  @override
  String get widgetClear => 'Gennemsigtig';

  @override
  String get widgetNone => 'Ingen';

  @override
  String get widgetNoneHint => 'Kun tekst og ikoner. Vælg Lyst for mørk tekst';

  @override
  String widgetExample(String name) {
    return 'Eksempel på widgetten $name';
  }

  @override
  String get widgetAdd => 'Tilføj';

  @override
  String get widgetFromHome => 'Fra hjemmeskærmen';

  @override
  String widgetFromHomeText(String app) {
    return 'Hold fingeren på et tomt sted på hjemmeskærmen, vælg Widgets, og find $app.';
  }

  @override
  String get save => 'Gem';

  @override
  String get undo => 'Fortryd';

  @override
  String get placesNameHint => 'For eksempel Hjem';

  @override
  String get placesNoPosition => 'Kan ikke finde nogen position lige nu';

  @override
  String get placesSaveHere => 'Gem min position';

  @override
  String get placesSaveHereHint => 'For eksempel som Hjem eller Arbejde';

  @override
  String get placesSearch => 'Søg efter et sted';

  @override
  String get placesClear => 'Ryd';

  @override
  String get placesNotFound => 'Kan ikke finde et sted, der hedder sådan.';

  @override
  String get placesSearchFailed =>
      'Kunne ikke søge lige nu. Tjek forbindelsen, og prøv igen.';

  @override
  String get placesSearchRetry => 'Prøv igen';

  @override
  String get placesMyPosition => 'Min position';

  @override
  String get placesMyPositionHint => 'Der, hvor du er lige nu';

  @override
  String get placesSaved => 'Gemte steder';

  @override
  String placesRemove(String name) {
    return 'Fjern $name';
  }

  @override
  String placesRemoved(String name) {
    return '$name fjernet';
  }

  @override
  String get placesRename => 'Omdøb';

  @override
  String get placesAbout =>
      'Tryk på et sted for at se vejret der, hold inde for at omdøbe det. Notifikationerne gælder altid der, hvor du er, også når du ser på et gemt sted.';

  @override
  String get now => 'Nu';

  @override
  String get hourlyHint => 'viser timerne fremover';

  @override
  String get hourlyPullToRefresh => 'Træk ned på startsiden for at hente.';

  @override
  String get hourlyRainAbout =>
      'Næste døgn. Søjlen viser risikoen for regn, tallet hvor meget.';

  @override
  String get hourlyUvAbout =>
      'Timerne med sol næste døgn. Fra UV 3 anbefales solbeskyttelse.';

  @override
  String get hourlyAbout => 'Næste døgn, time for time';

  @override
  String hourlyGusts(String speed) {
    return 'stød $speed';
  }

  @override
  String hourlyDewPoint(int dew) {
    return 'dp $dew°';
  }

  @override
  String hourlyFeelsColder(String span) {
    return 'Blæsten gør, at det føles $span koldere, end termometeret viser.';
  }

  @override
  String hourlyFeelsWarmer(String span) {
    return 'Fugten gør, at det føles $span varmere.';
  }

  @override
  String get hourlyFeelsSame =>
      'Det næste døgn føles det, som termometeret viser.';

  @override
  String get hourlyLegendFeels => 'føles som';

  @override
  String get hourlyLegendThermometer => 'termometeret';

  @override
  String get lookThunderShowers => 'Tordenbyger';

  @override
  String get lookThunder => 'Torden';

  @override
  String get lookFog => 'Tåge';

  @override
  String get lookStarry => 'Stjerneklart';

  @override
  String get lookSun => 'Sol';

  @override
  String get lookPartly => 'Halvskyet';

  @override
  String get lookMostlyCloudy => 'Skyet';

  @override
  String get lookOvercast => 'Overskyet';

  @override
  String get lookLightShowers => 'Lette regnbyger';

  @override
  String get lookDrizzle => 'Støvregn';

  @override
  String get lookRainShowers => 'Regnbyger';

  @override
  String get lookRain => 'Regn';

  @override
  String get lookSleet => 'Slud';

  @override
  String get lookSnowShowers => 'Snebyger';

  @override
  String get lookSnow => 'Sne';

  @override
  String get windCalm => 'Stille';

  @override
  String get windLight => 'Svag vind';

  @override
  String get windModerate => 'Jævn vind';

  @override
  String get windFresh => 'Frisk vind';

  @override
  String get windStrong => 'Hård vind';

  @override
  String get windStorm => 'Storm';

  @override
  String get windHurricane => 'Orkan';

  @override
  String get menu => 'Menu';

  @override
  String get menuAboutHint => 'Version, kilder, privatliv og licenser';

  @override
  String homeChangePlace(String place) {
    return '$place, skift sted';
  }

  @override
  String homeMaxMin(int high, int low) {
    return 'Maks $high°, min $low°';
  }

  @override
  String homeDayNight(int high, int low) {
    return 'Dag $high°   Nat $low°';
  }

  @override
  String get homeComingDays => 'De kommende dage';

  @override
  String get homeRightNow => 'Lige nu';

  @override
  String get homeSummary => 'Opsummering';

  @override
  String get homeHourly => 'Time for time';

  @override
  String get noThanks => 'Nej tak';

  @override
  String get dailyAskText =>
      'En kort notifikation med vejret for formiddagen, eftermiddagen og aftenen, kl. 06, 12 og 18 (tidspunkterne ændrer du under Notifikationer).\n\nTil notifikationerne skal appen have tilladelsen Alarmer og påmindelser, så de kommer til tiden.';

  @override
  String get dailyAskYes => 'Ja, giv tilladelse';

  @override
  String get warningTapForMore => 'Tryk for at læse mere.';

  @override
  String get readMore => 'Læs mere';

  @override
  String warningSource(String source) {
    return 'Kilde: $source';
  }

  @override
  String newsTitle(String app) {
    return 'Nyt i $app';
  }

  @override
  String get newsMore => 'Læs mere';

  @override
  String newsInAbout(String app) {
    return 'Mere om hver ændring under Om $app → Nyt i appen.';
  }

  @override
  String newsTitleVersion(String app, String version) {
    return 'Nyt i $app $version';
  }

  @override
  String get updateTitle => 'Ny version tilgængelig';

  @override
  String updateText(String app, String version) {
    return '$app $version kan hentes. Hent filen, og åbn den for at opdatere. Steder og indstillinger bliver bevaret.';
  }

  @override
  String get testerThanksTitle => 'Tak, fordi du har testet!';

  @override
  String testerThanksText(String app) {
    return 'Tusind tak, fordi du har været med til at teste $app! Nu er appen udgivet for alle på GitHub og himlaweather.com, og snart findes den også på IzzyOnDroid og F-Droid.\n\nEn version til Google Play er på vej. For at blive godkendt der skal appen først testes et stykke tid i Googles egen test, og vi bliver glade, hvis du vil være med. Mere information følger, når det bliver tid.\n\nDu behøver ikke gøre noget nu. Din app bliver opdateret som normalt.';
  }

  @override
  String get playTestTitle => 'Vær med i Google Play-testen';

  @override
  String playTestText(String app) {
    return '$app kommer på Google Play. Før Google godkender appen, skal mindst 12 personer teste den der i 14 dage, og vi bliver rigtig glade, hvis du vil være en af dem.\n\n1. Meld dig ind i testgruppen med den Google-konto, som Play Butik på telefonen bruger.\n2. Åbn testsiden, og tryk på Bliv tester.\n3. I Play Butik står der Åbn, fordi du allerede har appen. Så er du færdig. Står der Installer, trykker du på den: den erstatter den app, du har nu, og dine steder og indstillinger bevares.\n\nBehold appen i mindst 14 dage. Opdateringerne kommer derefter via Play.\n\nNår du melder dig ind i gruppen, ser vi din e-mailadresse, men det gør ingen andre i gruppen.';
  }

  @override
  String get playTestGroup => '1. Meld dig ind i testgruppen';

  @override
  String get playTestJoin => '2. Bliv tester';

  @override
  String get menuPlayTest => 'Google Play-testen';

  @override
  String get menuPlayTestHint => 'Hjælp appen med at blive godkendt på Play';

  @override
  String get later => 'Senere';

  @override
  String get download => 'Hent';

  @override
  String get rainNoneTwoHours => 'Ingen regn de næste to timer';

  @override
  String get rainRadar => 'Regnradar';

  @override
  String get rainForecastTitle => 'Regn de næste timer';

  @override
  String rainRadarSource(String time) {
    return 'Radar fra MET Norway, $time';
  }

  @override
  String rainForecastSource(String time) {
    return 'Prognose fra Open-Meteo i kvarterstrin, $time';
  }

  @override
  String rainObservedSource(String radar, String time) {
    return 'Radaren nu fra EUMETNET, $radar. Prognose fra Open-Meteo, $time';
  }

  @override
  String get rainLight => 'let';

  @override
  String get rainHeavy => 'kraftig';

  @override
  String homeError(String error) {
    return 'Kunne ikke hente vejret. Træk ned for at prøve igen.\n\n$error';
  }

  @override
  String homeNoPosition(String place) {
    return 'Ingen position, viser $place';
  }

  @override
  String homeLocationOff(String place) {
    return 'Placering er slået fra på telefonen, viser $place';
  }

  @override
  String get homeLocationTurnOn => 'Tryk her for at slå placering til';

  @override
  String get homeLocationSettings => 'Åbn placeringsindstillingerne';

  @override
  String get homeUpdating => 'Opdaterer…';

  @override
  String get homeFindingPlace => 'Finder din position…';

  @override
  String homeUpdateFailed(String time) {
    return 'Kunne ikke opdatere, viser $time';
  }

  @override
  String homeUpdated(String time) {
    return 'Opdateret $time';
  }

  @override
  String homeClockThere(String time) {
    return 'Klokken er $time der';
  }

  @override
  String get homeYourPlace => 'Dit sted';

  @override
  String get feedbackFailed =>
      'Det kunne ikke sendes. Tjek forbindelsen, og prøv igen.';

  @override
  String get feedbackThanks => 'Tak for din feedback!';

  @override
  String get feedbackPrivacy => 'Appens version sendes med, intet andet.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get today => 'I dag';

  @override
  String get tomorrow => 'I morgen';

  @override
  String get night => 'Nat';

  @override
  String daySpoken(
    String day,
    String weather,
    String high,
    String low,
    int rain,
  ) {
    return '$day: $weather, højest $high, lavest $low, regnrisiko $rain procent';
  }

  @override
  String partSpoken(String part, String weather, String temp, int rain) {
    return '$part: $weather, $temp, regnrisiko $rain procent';
  }

  @override
  String get warningYellow => 'Gult varsel';

  @override
  String get warningOrange => 'Orange varsel';

  @override
  String get warningRed => 'Rødt varsel';

  @override
  String get roadsSevere => 'Meget vanskeligt føre';

  @override
  String get roadsSlippery => 'Risiko for glatte veje';

  @override
  String roadsSlipperySurface(String surface) {
    return 'Risiko for glatte veje: vejbanen $surface';
  }

  @override
  String roadsSurface(String surface, String station) {
    return 'Vejbanen $surface ($station)';
  }

  @override
  String roadsSurfaceAir(String surface, String air, String station) {
    return 'Vejbanen $surface, luften $air ($station)';
  }

  @override
  String get pollenAlder => 'El';

  @override
  String get pollenBirch => 'Birk';

  @override
  String get pollenGrass => 'Græs';

  @override
  String get pollenMugwort => 'Bynke';

  @override
  String get tipDismiss => 'Vis ikke dette tip igen';

  @override
  String roadsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count strækninger til',
      one: '+ 1 strækning til',
    );
    return '$_temp0';
  }

  @override
  String get roadsSource => 'Kilde: Trafikverket';

  @override
  String get roadsSourceFintraffic =>
      'Kilde: Fintraffic / digitraffic.fi, licens CC BY 4.0';

  @override
  String get roadsSourceVejdirektoratet =>
      'Kilde: Vejdirektoratet (vd.dk), licens CC BY 4.0';

  @override
  String get roadsSourceVegvesen => 'Kilde: Statens vegvesen, licens NLOD';

  @override
  String roadsObserved(String state, String station) {
    return '$state på vejen ($station)';
  }

  @override
  String get roadsRiskLine => 'Risiko for vanskeligt føre';

  @override
  String get roadsVeryDifficultLine => 'Meget vanskeligt føre';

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
  String get msSpoken => 'meter i sekundet';

  @override
  String hourSpoken(int hour, String temp, int rain, String wind) {
    return 'Klokken $hour, $temp, regnrisiko $rain procent, vind $wind';
  }

  @override
  String hourSpokenRain(
    int hour,
    String temp,
    String mm,
    int rain,
    String wind,
  ) {
    return 'Klokken $hour, $temp, $mm millimeter, regnrisiko $rain procent, vind $wind';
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
  String get appName => 'Himla Vejr';

  @override
  String get whenSoon => 'om lidt';

  @override
  String get whenNow => 'nu';

  @override
  String get whenMidnight => 'omkring midnat';

  @override
  String whenNight(String time) {
    return 'i nat omkring kl. $time';
  }

  @override
  String whenToday(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'om morgenen',
      'morning': 'i formiddag',
      'afternoon': 'i eftermiddag',
      'other': 'i aften',
    });
    return '$_temp0 omkring kl. $time';
  }

  @override
  String whenTomorrow(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'tidlig',
      'morning': 'formiddag',
      'afternoon': 'eftermiddag',
      'other': 'aften',
    });
    return 'i morgen $_temp0 omkring kl. $time';
  }

  @override
  String whenInDays(int days) {
    return 'om $days dage';
  }

  @override
  String get radarSoon => 'snart';

  @override
  String radarInMinutes(int minutes) {
    return 'om ca. $minutes min';
  }

  @override
  String radarAt(String time) {
    return 'omkring kl. $time';
  }

  @override
  String sumRestOfDay(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Sne',
      'other': 'Regn',
    });
    return '$_temp0 resten af døgnet.';
  }

  @override
  String sumNowUntil(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Det sner',
      'other': 'Det regner',
    });
    return '$_temp0 nu, men det bliver tørvejr $when.';
  }

  @override
  String sumNowHours(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Det sner',
      'other': 'Det regner',
    });
    return '$_temp0 nu og et par timer frem.';
  }

  @override
  String sumComes(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Sneen',
      'other': 'Regnen',
    });
    return '$_temp0 kommer $when.';
  }

  @override
  String sumComesAmount(String kind, String when, int mm) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Sneen',
      'other': 'Regnen',
    });
    return '$_temp0 kommer $when, omkring $mm mm.';
  }

  @override
  String sumDryThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'sneen',
      'other': 'regnen',
    });
    return 'Tørvejr de næste timer, men $_temp0 kommer $when.';
  }

  @override
  String sumDryDayThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'sneen',
      'other': 'regnen',
    });
    return 'Tørvejr hele dagen, men $_temp0 kommer $when.';
  }

  @override
  String sumMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'sne',
      'other': 'regn',
    });
    return 'Lidt $_temp0 kan komme $when.';
  }

  @override
  String sumDryMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'sne',
      'other': 'regn',
    });
    return 'Tørvejr de næste timer, men lidt $_temp0 kan komme $when.';
  }

  @override
  String sumDryDayMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'sne',
      'other': 'regn',
    });
    return 'Tørvejr hele dagen, men lidt $_temp0 kan komme $when.';
  }

  @override
  String sumMoreMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'sne',
      'other': 'regn',
    });
    return 'Lidt mere $_temp0 kan komme $when.';
  }

  @override
  String sumMore(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'sne',
      'other': 'regn',
    });
    return 'Mere $_temp0 $when.';
  }

  @override
  String get sumDryStarry => 'Tørt og stjerneklart.';

  @override
  String get sumDrySunny => 'Sol og tørvejr.';

  @override
  String get sumDryPartly => 'Skiftende skydække og tørvejr.';

  @override
  String sumJustWet(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'sneen',
      'other': 'regnen',
    });
    String _temp1 = intl.Intl.selectLogic(kind, {
      'snow': 'et par fnug',
      'other': 'et par dråber',
    });
    return 'Ophold efter $_temp0, men $_temp1 kan komme.';
  }

  @override
  String sumFallingNear(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Let sne i nærheden, et par fnug kan også komme her',
      'sleet': 'Let slud i nærheden, lidt kan også komme her',
      'other': 'Let regn i nærheden, et par dråber kan også komme her',
    });
    return '$_temp0.';
  }

  @override
  String get sumDryGrey => 'Gråt, men tørt.';

  @override
  String sumDryClearing(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'stjerneklart',
      'other': 'solrigt',
    });
    return 'Overskyet nu, men tørt og $_temp0 $when.';
  }

  @override
  String sumDryClouding(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'Stjerneklart',
      'other': 'Sol',
    });
    return '$_temp0 nu, men det bliver overskyet $when.';
  }

  @override
  String get repeatWeather => 'regn;sne;byge;støvregn;slud';

  @override
  String get repeatTimes => 'aften;nat;morgen;i dag';

  @override
  String get repeatAllDay => 'resten af døgnet';

  @override
  String get repeatPause => 'tørvejr';

  @override
  String get tipCozy1 => 'Perfekt aften til en rigtig god film.';

  @override
  String get tipCozy2 => 'En god bog i sofaen passer fint i aften.';

  @override
  String get tipCozy3 =>
      'En aften til at blive inde, måske tid til et hyggeligt spil?';

  @override
  String get tipCozy4 =>
      'God aften til at lave noget lækkert, der skal simre længe.';

  @override
  String get tipCozy5 => 'Sofaen og en film med lidt popcorn, måske?';

  @override
  String get tipGardenEvening =>
      'Haven får vand i aften, så du kan tage det roligt.';

  @override
  String get tipSnowEvening1 => 'Perfekt aften til en kop varm kakao.';

  @override
  String get tipSnowEvening2 =>
      'Tænd et lys i aften, og nyd udsigten gennem vinduet.';

  @override
  String get tipSnowEvening3 => 'En fin aften til et tæppe og en god serie.';

  @override
  String get tipSnowEvening4 => 'Hyggeligt inde og smukt ude i aften.';

  @override
  String get tipSnowEvening5 => 'Tid til en snemand i morgen?';

  @override
  String get tipAdventEvening => 'Måske tid til gløgg og pebernødder i aften?';

  @override
  String get tipRainAgain1 => 'Regn i aften igen.';

  @override
  String get tipRainAgain2 => 'Regnen fortsætter i aften.';

  @override
  String get tipSnowAgain1 => 'Sne i aften igen.';

  @override
  String get tipSnowAgain2 => 'Mere sne i aften.';

  @override
  String get tipMittens => 'Vantevejr på vej.';

  @override
  String get tipBeanie => 'Sne på vej, huen er god at have.';

  @override
  String get tipMittens2 => 'Sne på vej, find vanterne frem.';

  @override
  String get tipMittens3 =>
      'Sneen er på vej, halstørklæde og vanter er gode at have.';

  @override
  String get tipMittens4 => 'Tid til vanter, der kommer sne.';

  @override
  String get tipBoots => 'Meget sne på vej, find vinterstøvlerne frem.';

  @override
  String get tipMittensNow1 => 'Vantevejr i dag.';

  @override
  String get tipMittensNow2 => 'Find vanterne frem i dag.';

  @override
  String get tipMittensNow3 => 'Halstørklæde og vanter er gode at have i dag.';

  @override
  String get tipMittensNow4 => 'Tid til vanter.';

  @override
  String get tipBeanieNow => 'Huen er god at have i dag.';

  @override
  String tipCold1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Koldt $_temp0, glem ikke huen!';
  }

  @override
  String tipCold2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Brrr, halstørklædevejr $_temp0.';
  }

  @override
  String tipColdAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Koldt $_temp0 igen.';
  }

  @override
  String tipColdAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Fortsat koldt $_temp0.';
  }

  @override
  String tipHot1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Rigtig varmt $_temp0, glem ikke vandflasken!';
  }

  @override
  String tipHot2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Sommervarme $_temp0, perfekt til en dukkert?';
  }

  @override
  String tipHotAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Varmt $_temp0 igen.';
  }

  @override
  String tipHotAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Fortsat sommervarme $_temp0.';
  }

  @override
  String tipSunnyAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Sol og varmt $_temp0 igen.';
  }

  @override
  String tipSunnyAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Fortsat dejligt vejr $_temp0.';
  }

  @override
  String tipHeat(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Meget varmt $_temp0, op til $temp°. Drik rigeligt, og søg skygge, når solen er stærkest.';
  }

  @override
  String tipHeatAgain(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'i morgen',
      'other': 'i dag',
    });
    return 'Fortsat meget varmt $_temp0, op til $temp°.';
  }

  @override
  String get tipFrostMorning =>
      'Frost om morgenen, så isskraberen kan blive nødvendig.';

  @override
  String get tipFrostTonight =>
      'Frost i nat, så isskraberen kan blive nødvendig i morgen tidlig.';

  @override
  String tipWindy(String when, String gusts) {
    return 'Blæsende $when med vindstød op til $gusts, hold fast i huen.';
  }

  @override
  String tipWindyNight(String when, String gusts) {
    return 'Blæsende $when med vindstød op til $gusts, hold fast i huen, hvis du er ude da.';
  }

  @override
  String tipWindyAgain(String gusts) {
    return 'Blæsende igen, vindstød op til $gusts.';
  }

  @override
  String get tipUmbrellaToday => 'Paraplyen er en god følgesvend i dag.';

  @override
  String get tipUmbrellaTomorrow => 'Læg paraplyen frem til i morgen.';

  @override
  String get tipUmbrellaMorning => 'Paraplyen kan blive nødvendig om morgenen.';

  @override
  String get tipUmbrellaTomorrowMorning =>
      'Læg paraplyen frem til i morgen tidlig.';

  @override
  String get tipWhileYouSleep => 'Det meste falder, mens du sover.';

  @override
  String tipLovely(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Dejligt vejr i morgen, benyt lejligheden til at være ude!',
      'other': 'Dejligt vejr, benyt lejligheden til at være ude!',
    });
    return '$_temp0';
  }

  @override
  String tipFreshAir(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Klar og frisk luft i morgen, fint vejr til en gåtur.',
      'other': 'Klar og frisk luft, fint vejr til en gåtur.',
    });
    return '$_temp0';
  }

  @override
  String get ncLightRain => 'Let regn';

  @override
  String get ncRain => 'Regn';

  @override
  String get ncHeavyRain => 'Kraftig regn';

  @override
  String get ncLightSleet => 'Let slud';

  @override
  String get ncSleet => 'Slud';

  @override
  String get ncLightSnow => 'Let snefald';

  @override
  String get ncSnow => 'Snefald';

  @override
  String get ncHeavySnow => 'Kraftigt snefald';

  @override
  String ncNowLasting(String word) {
    return '$word nu, ser ud til at fortsætte';
  }

  @override
  String ncStopsSoon(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snefaldet',
      'sleet': 'Sluden',
      'other': 'Regnen',
    });
    return '$_temp0 stopper snart';
  }

  @override
  String ncNowStops(String word, String at) {
    return '$word nu, tørvejr $at';
  }

  @override
  String ncMore(String text, String kind, String at) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'nyt snefald',
      'other': 'ny regn',
    });
    return '$text, men $_temp0 $at';
  }

  @override
  String ncLasting(String word, String when) {
    return '$word $when, ser ud til at vare ved';
  }

  @override
  String ncShower(String kind, String when, int minutes) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Kort snebyge',
      'sleet': 'Kort sludbyge',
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
    return '$word $when, varer til omkring $time';
  }

  @override
  String get ncSoon => 'snart';

  @override
  String ncInMinutes(int minutes) {
    return 'om $minutes min';
  }

  @override
  String ncAround(String time) {
    return 'omkring $time';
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
  String get warnUntilFurther => 'Gælder indtil videre';

  @override
  String warnNowUntil(String time) {
    return 'Gælder nu til $time';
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
    return 'Igen $time';
  }

  @override
  String warnRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String tipWhen(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'tonight': 'i nat',
      'thisEvening': 'i aften',
      'today': 'i dag',
      'tomorrowMorning': 'i morgen tidlig',
      'tomorrowEvening': 'i morgen aften',
      'tomorrow': 'i morgen',
      'morning': '$day morgen',
      'evening': '$day aften',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String tipWinterTyres(String what, String when) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'snow': 'Sne',
      'risk': 'Risiko for frostgrader',
      'other': 'Frostgrader',
    });
    return '$_temp0 $when, tid til at skifte til vinterdæk?';
  }

  @override
  String get tipSummerTyres =>
      'Ingen frostnætter i sigte, tid til sommerdækkene?';

  @override
  String tipTyreRulesWinter(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Pigdæk er tilladt fra 1. oktober, og vinterdæk er påkrævet 1. december–31. marts ved vinterføre.',
      'no': 'Fra 1. november er pigdæk tilladt, og dækkene skal have mindst 3 mm mønsterdybde.',
      'noNorth': 'Fra 16. oktober er pigdæk tilladt, og dækkene skal have mindst 3 mm mønsterdybde.',
      'dk': 'Fra 1. november er pigdæk tilladt. Der er ikke krav om vinterdæk, men dækkene må ikke være åbenbart uegnede til føret.',
      'fi': 'Fra 1. november er vinterdæk påkrævet, når vejret eller føret kræver det, og pigdæk er tilladt.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tipTyreRulesSummer(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se':
          'Fra 16. april skal pigdækkene være af, medmindre der er vinterføre.',
      'no': 'Fra mandagen efter 2. påskedag skal pigdækkene være af, medmindre føret kræver dem.',
      'noNorth':
          'Fra 1. maj skal pigdækkene være af, medmindre føret kræver dem.',
      'dk': 'Fra 16. april skal pigdækkene være af.',
      'fi': 'Fra 1. april skal pigdækkene være af, medmindre vejret eller føret kræver dem.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tipPruneSpring =>
      'God dag til at beskære æbletræerne: tørt og ingen hård frost. Senvinteren passer til unge træer, der skal formes.';

  @override
  String get tipPruneSummer =>
      'God dag til sommerbeskæring af æbletræerne: tørt vejr. Juli–september dæmper væksten hos ældre træer.';

  @override
  String tipFrostPlants(String temp) {
    return 'Risiko for frost i nat, ned mod $temp: dæk følsomme planter til, eller tag dem ind.';
  }

  @override
  String tipAurora(int kp) {
    return 'Chance for nordlys i nat: klart vejr og høj nordlysaktivitet (Kp $kp). Kig mod nord, væk fra gadelygterne.';
  }

  @override
  String tipMushrooms(int mm) {
    return 'Godt svampevejr: $mm mm regn de seneste dage og mildt fremover. Svampene plejer at komme nogle dage efter regnen.';
  }

  @override
  String get calChristmasEve => 'Glædelig jul!';

  @override
  String get calChristmasDay => 'Glædelig jul! Juledag i dag';

  @override
  String get calNewYearsEve => 'Nytårsaften, godt nytår!';

  @override
  String get calNewYear => 'Godt nytår!';

  @override
  String get calLucia => 'Luciadag';

  @override
  String calAdvent(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Første',
      '2': 'Anden',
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
      'yes': 'Fastelavnstirsdag, tid til semla!',
      'other': 'Fastelavnstirsdag i Sverige og Finland, tid til semla!',
    });
    return '$_temp0';
  }

  @override
  String calMidsummer(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Glædelig midsommer!',
      'other': 'Midsommeraften i Sverige og Finland',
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
      'yes': 'Valborgsaften, forårsbålene tændes i aften',
      'other': 'Valborgsaften i Sverige, forårsbålene tændes i aften',
    });
    return '$_temp0';
  }

  @override
  String get calValentine => 'Valentinsdag';

  @override
  String calWaffle(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Vaffeldag',
      'other': 'Vaffeldag i Sverige og Norge',
    });
    return '$_temp0';
  }

  @override
  String calCinnamonBun(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Kanelsneglens dag',
      'other': 'Kanelsneglens dag i Sverige og Finland',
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
      'other': 'Fars dag i Sverige, Norge og Finland',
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
      'yes': 'Norges nationaldag, tillykke Norge!',
      'other': 'Norges nationaldag',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Glædelig grundlovsdag og fars dag!',
      'other': 'Grundlovsdag og fars dag i Danmark',
    });
    return '$_temp0';
  }

  @override
  String calIndependenceDayFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Finlands uafhængighedsdag',
      'other': 'Finlands uafhængighedsdag',
    });
    return '$_temp0';
  }

  @override
  String calFastelavn(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Glædelig fastelavn, tid til fastelavnsboller!',
      'other': 'Fastelavn i Norge og Danmark',
    });
    return '$_temp0';
  }

  @override
  String calStHans(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Sankthansaften, bålene tændes i aften',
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
      'yes': 'Runebergs dag, tid til runebergkage!',
      'other': 'Runebergs dag i Finland, tid til runebergkage!',
    });
    return '$_temp0';
  }

  @override
  String calMortensaften(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mortensaften, tid til andesteg!',
      'other': 'Mortensaften i Danmark, tid til andesteg!',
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
      'other': 'Mors dag i Danmark og Finland',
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
  String get calSummerTime => 'Sommertid i nat, uret stilles en time frem';

  @override
  String get calWinterTime => 'Vintertid i nat, uret stilles en time tilbage';

  @override
  String skyLunarEclipse(String kind, String when, String time) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'total': 'Total måneformørkelse',
      'other': 'Delvis måneformørkelse',
    });
    String _temp1 = intl.Intl.selectLogic(when, {
      'evening': 'i aften',
      'day': 'i dag',
      'other': 'i nat',
    });
    return '$_temp0 $_temp1, størst $time';
  }

  @override
  String skySolarEclipse(int percent, String time) {
    return 'Solformørkelse i dag: $percent % af solen dækkes, størst $time';
  }

  @override
  String skyMeteors(String name, String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': ', og det bliver klart',
      'some': ', med lidt skyer',
      'cloudy': ', men det ser skyet ud',
      'other': '',
    });
    return '$name i nat: stjerneskud$_temp0';
  }

  @override
  String get meteorQuadrantids => 'Kvadrantiderne';

  @override
  String get meteorLyrids => 'Lyriderne';

  @override
  String get meteorPerseids => 'Perseiderne';

  @override
  String get meteorOrionids => 'Orioniderne';

  @override
  String get meteorLeonids => 'Leoniderne';

  @override
  String get meteorGeminids => 'Geminiderne';

  @override
  String get skySpringEquinox => 'Forårsjævndøgn, dag og nat er lige lange';

  @override
  String get skyAutumnEquinox => 'Efterårsjævndøgn, dag og nat er lige lange';

  @override
  String get skyWinterSolstice => 'Vintersolhverv, nu bliver dagene længere';

  @override
  String get skySummerSolstice => 'Sommersolhverv, årets længste dag';

  @override
  String get moonFullToday => 'Fuldmåne i dag';

  @override
  String get moonNewToday => 'Nymåne i dag';

  @override
  String get moonSuperToday => 'Supermåne i dag, fuldmånen er ekstra tæt på';

  @override
  String recFirstHotDay(String temp) {
    return 'Årets første dag med over 30 grader, op mod $temp';
  }

  @override
  String recFirstSummerDay(String temp) {
    return 'Årets første sommerdag, op mod $temp';
  }

  @override
  String recWarmestDay(String temp) {
    return 'Årets varmeste dag indtil nu, op mod $temp';
  }

  @override
  String get recTropicalNight => 'Tropenat i nat, over 20° hele natten';

  @override
  String get recFirstFrost => 'Efterårets første frostnat i nat';

  @override
  String recFirstMinus10(String temp) {
    return 'Sæsonens første nat med −10°, ned mod $temp';
  }

  @override
  String recColdestNight(String temp) {
    return 'Vinterens koldeste nat indtil nu, ned mod $temp';
  }

  @override
  String get recFirstIceDay => 'Vinterens første isdøgn, frost hele dagen';

  @override
  String get recFirstSnow => 'Sæsonens første sne!';

  @override
  String errForecastStatus(int code) {
    return 'Open-Meteo svarede $code';
  }

  @override
  String get errForecastBad => 'Uventet svar fra Open-Meteo';

  @override
  String get settingsClock => 'Ur';

  @override
  String get settingsClockHint => '24 eller 12 timer';

  @override
  String get settingsClock24 => '24 t';

  @override
  String get settingsClock12 => '12 t';

  @override
  String get roadNormal => 'Normalt';

  @override
  String get roadDifficultRisk => 'Vanskeligt (risiko for)';

  @override
  String get roadDifficult => 'Vanskeligt';

  @override
  String get roadVeryDifficult => 'Meget vanskeligt';

  @override
  String get roadIceSnow => 'Is- og snedækket vejbane';

  @override
  String get roadSlipperyRisk => 'Risiko for glatte veje';

  @override
  String get roadSlippery => 'Glat';

  @override
  String get roadFallingTemp => 'Faldende temperatur';

  @override
  String get roadFrost => 'Frost';

  @override
  String get roadHoarFrost => 'Rimfrost';

  @override
  String get roadSnowfall => 'Snefald';

  @override
  String get roadFreezingRain => 'Isslag';

  @override
  String get roadDriftingSnow => 'Snefygning';

  @override
  String get roadSlush => 'Sjap';

  @override
  String get roadIce => 'Is';

  @override
  String get roadSnow => 'Sne';

  @override
  String get roadRain => 'Regn';

  @override
  String get mphSpoken => 'engelske mil i timen';

  @override
  String get roadSlipperySurface => 'Glat vejbane';

  @override
  String get roadFog => 'Tåge';

  @override
  String get roadMeltwater => 'Smeltevand';

  @override
  String get roadStrongWinds => 'Kraftig vind';

  @override
  String get roadSnowSmoke => 'Hvirvlende sne';

  @override
  String get roadPartlyIcy => 'Pletvis is';

  @override
  String get pollenAbout =>
      'Døgnets højeste niveau pr. type ifølge Europas pollenprognose (CAMS)';

  @override
  String get pollenHint => 'viser døgnene fremover';

  @override
  String welcomeTitle(String app) {
    return 'Velkommen til $app';
  }

  @override
  String get welcomeText =>
      'Prognosen vejer 13 vejrmodeller sammen i stedet for at stole på en enkelt, vægtet efter hvor godt de rammer i Sverige. Dette er en testversion: sig gerne, hvad du synes, under Feedback i menuen.';

  @override
  String get welcomeUseTitle => 'Træk og tryk';

  @override
  String get welcomeUseText =>
      'Træk ned på startsiden for at hente det nyeste. Tryk på infoboksene for mere: time for time, dagene fremover, regnen og pollen. Under Steder i menuen skifter du sted eller gemmer flere.';

  @override
  String get welcomeAskTitle => 'Position og notifikationer';

  @override
  String get welcomeAskText =>
      'Om lidt spørger telefonen om din position og om notifikationer. Vælg gerne præcis position, så følger appen med, når du for eksempel kører bil. Den præcise position bliver på telefonen. Af hensyn til dit privatliv rundes den af til omkring en kilometer, før noget sendes, så serverne kun får en omtrentlig og anonym position og intet gemmer om dig.\n\nNotifikationerne siger til, når der er regn på vej, ved vejrvarsler og når det er tid til at skifte dæk, og giver dagens vejr morgen, middag og aften. Alt kan ændres under Notifikationer i menuen.';

  @override
  String get welcomeSkip => 'Spring over';

  @override
  String get welcomeNext => 'Næste';

  @override
  String get welcomeStart => 'Kom i gang';

  @override
  String get welcomeClose => 'Luk';

  @override
  String get aboutWelcome => 'Introduktion';

  @override
  String get aboutWelcomeHint => 'siderne, der blev vist første gang';

  @override
  String get welcomeTextPublic =>
      'Prognosen vejer 13 vejrmodeller sammen i stedet for at stole på en enkelt, vægtet efter hvor godt de rammer i Sverige.';

  @override
  String get settingsLanguageTrialPublic =>
      'Oversættelsen er på prøve: sig gerne til via Hjælp og support i menuen, hvis noget lyder forkert.';

  @override
  String get menuHelp => 'Hjælp og support';

  @override
  String get menuHelpHint => 'Almindelige spørgsmål og hvordan du kontakter os';

  @override
  String get aboutLinksHeading => 'Links';

  @override
  String get aboutRate => 'Bedøm appen';

  @override
  String get aboutRateHint => 'Skriv gerne en anmeldelse på Google Play';

  @override
  String get menuShare => 'Del appen';

  @override
  String get menuShareHint => 'Send et link til en ven';

  @override
  String shareText(Object app, Object url) {
    return '$app, en gratis vejrapp uden reklamer, med regnradar, vejrvarsler og widgets: $url';
  }

  @override
  String get aboutWebsite => 'Hjemmesiden';

  @override
  String get aboutPrivacyLink => 'Privatlivspolitik';

  @override
  String get aboutPrivacyLinkHint => 'Hele politikken på hjemmesiden';

  @override
  String get aboutSourceCode => 'Kildekoden';

  @override
  String get aboutSourceCodeHint => 'Åben kildekode på GitHub (LGPL-3.0)';

  @override
  String get aboutCoffee => 'Giv en kop kaffe';

  @override
  String get aboutCoffeeHint => 'Støt appen via Buy Me a Coffee';

  @override
  String get aboutPrivacyPublic =>
      'Positionen rundes af til omkring en kilometer på telefonen, før den sendes, også når du har givet appen præcis position. Ingen konto og ingen sporing. Slår du Følg med i baggrunden til (fra som standard), læses positionen også, når appen er lukket, omtrent hvert 15. minut og når en anden app alligevel har hentet den, afrundet på samme måde. Regnradaren, vejrvarslerne uden for Sverige, føret, skydækket lige nu og stednavne hentes anonymt via appens egen server (api.himlaweather.com). Uden for Norden henter telefonen regnradaren direkte fra EUMETNET, som kun ser, hvilken del af Europa det gælder (et felt på omkring 1000 km), ikke hvor du er.';

  @override
  String placeNorth(String city) {
    return '$city nord';
  }

  @override
  String placeSouth(String city) {
    return '$city syd';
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
    return '$city sydøst';
  }

  @override
  String placeSouthWest(String city) {
    return '$city sydvest';
  }

  @override
  String placeCentre(String city) {
    return '$city centrum';
  }

  @override
  String get setHomeTiles => 'Forsiden';

  @override
  String get setHomeTilesHint => 'Rækkefølgen på felterne, og hvilke der vises';

  @override
  String get homeTilesIntro =>
      'Træk i håndtaget for at flytte et felt, og tryk på øjet for at vise eller skjule det. Felterne ordner sig selv to og to. Vejrvarsler, regnradaren og føret vises øverst, når der er brug for dem. Et langt tryk på et felt på forsiden bringer dig hertil.';

  @override
  String get homeTilesReset => 'Nulstil';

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
  String get homeTilesPollenNote => 'Vises, hvor der er pollenmålinger';

  @override
  String get sunCalHint => 'viser solopgang og solnedgang dag for dag';

  @override
  String get sunCalAbout =>
      'Solopgang og solnedgang dag for dag, med dagens længde og månens faser. Dobbelttryk for at komme tilbage til i dag.';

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
  String get sunCalSpringEquinox => 'Forårsjævndøgn';

  @override
  String get sunCalSummerSolstice => 'Sommersolhverv';

  @override
  String get sunCalAutumnEquinox => 'Efterårsjævndøgn';

  @override
  String get sunCalWinterSolstice => 'Vintersolhverv';

  @override
  String get favTitle => 'Yndlingsvejr';

  @override
  String get favRow => 'Vejr, du kan lide';

  @override
  String get favRowNone =>
      'Vælg et eller flere for en personlig linje på startsiden en gang imellem';

  @override
  String get favIntro =>
      'Tryk på hjertet ved vejr, du kan lide, et eller flere. Når det virkelig bliver sådan et vejr, får du en gang imellem en personlig linje på startsiden.';

  @override
  String get favExample => 'Sådan kan det se ud';

  @override
  String get favPrivacy =>
      'Dine valg bliver på telefonen og sendes aldrig nogen steder.';

  @override
  String favNames(String weather) {
    String _temp0 = intl.Intl.selectLogic(weather, {
      'sun': 'Sol',
      'warmth': 'Varme',
      'cold': 'Kulde',
      'snow': 'Sne',
      'rain': 'Regn',
      'wind': 'Blæst',
      'other': 'Torden',
    });
    return '$_temp0';
  }

  @override
  String get favSun1 => 'Dit yndlingsvejr i dag, ud og nyd solen!';

  @override
  String get favSun2 => 'Din slags dag: solen skinner fra morgen til aften.';

  @override
  String get favSun3 => 'I dag får du lige det, du kan lide, sol hele dagen!';

  @override
  String get favSun4 => 'Solen skinner hele dagen i dag, nyd lyset!';

  @override
  String favWarmth1(int degrees) {
    return 'Dejlig varme i dag, op mod $degrees°!';
  }

  @override
  String get favWarmth2 => 'Rigtig sommervarme i dag. En is passer perfekt!';

  @override
  String get favWarmth3 =>
      'Varmt og dejligt hele dagen, perfekt til en dukkert!';

  @override
  String get favCold1 =>
      'Frisk luft og rigtig kulde i dag, lige som du kan lide det!';

  @override
  String favCold2(int degrees) {
    return 'Rigtig koldt i dag, ned mod $degrees minusgrader. Ud og nyd den friske luft!';
  }

  @override
  String get favCold3 => 'Endelig rigtig koldt! Frem med huen og gå en tur.';

  @override
  String get favCold4 =>
      'Ægte vinterkulde i dag. Bagefter smager en kop te ekstra godt!';

  @override
  String get favSunCold1 => 'Koldt og solrigt i dag, en herlig vinterdag!';

  @override
  String get favSunCold2 =>
      'Sol og frisk kulde hele dagen, to favoritter på én gang!';

  @override
  String favSunCold3(int degrees) {
    return 'Solen skinner, og det er ned mod $degrees minusgrader. Tag varmt tøj på og nyd dagen!';
  }

  @override
  String get favSunWarmth1 => 'Vidunderligt, sol og varme hele dagen i dag!';

  @override
  String get favSunWarmth2 => 'Varmt og solrigt i dag, en herlig sommerdag!';

  @override
  String favSunWarmth3(int degrees) {
    return 'Sol fra morgen til aften og op mod $degrees°, to favoritter på én gang!';
  }

  @override
  String get favSnow1 =>
      'Endelig masser af sne, perfekt til sneengle og kælketure!';

  @override
  String favSnow2(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'I aften sner det, så i morgen vågner du op til et herligt vinterparadis!',
      'night': 'I nat sner det, så i morgen vågner du op til et herligt vinterparadis!',
      'both': 'I aften og i nat sner det, så i morgen vågner du op til et herligt vinterparadis!',
      'other': 'I morgen vågner du op til et herligt vinterparadis!',
    });
    return '$_temp0';
  }

  @override
  String get favSnow3 => 'Vanterne på, i dag kommer der rigtig meget sne.';

  @override
  String get favRain1 => 'Dit yndlingsvejr i dag, regn hele dagen!';

  @override
  String get favRain2 => 'Dejligt, rigtig regnvejr i dag!';

  @override
  String get favRain3 => 'Regn mod ruden hele dagen, lige som du vil have det.';

  @override
  String get favRain4 =>
      'Frem med gummistøvlerne, i dag bliver der herlige vandpytter at hoppe i!';

  @override
  String get favWind1 => 'Endelig blæser det for fuld kraft i dag!';

  @override
  String get favWind2 => 'Nu blæser det rigtig op, lige som du vil have det!';

  @override
  String get favWind3 =>
      'Hold på huen, i dag hyler vinden endelig om hjørnerne!';

  @override
  String get favWind4 => 'Sikke en blæst i dag! Den er bedst indefra.';

  @override
  String favThunder1(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'i aften',
      'other': 'i dag',
    });
    return 'Bulder og lyn, et vidunderligt skuespil $_temp0!';
  }

  @override
  String get favThunder2 =>
      'Torden i aften! Sæt dig ved vinduet og nyd lysshowet.';

  @override
  String get favThunder3 =>
      'Det trækker op til torden, lige som du kan lide det.';

  @override
  String get favThunder4 =>
      'Lyn og torden i dag. Den bedste plads er inde ved vinduet.';
}
