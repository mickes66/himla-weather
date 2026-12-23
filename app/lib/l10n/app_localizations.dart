import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_da.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_sv.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('da'),
    Locale('en'),
    Locale('es'),
    Locale('fi'),
    Locale('nb'),
    Locale('sv'),
  ];

  /// Menyn och sidrubriken: sparade platser och sök.
  ///
  /// In sv, this message translates to:
  /// **'Platser'**
  String get menuPlaces;

  /// Raden under Platser i menyn.
  ///
  /// In sv, this message translates to:
  /// **'Sök ort, eller spara hem, jobb och stuga'**
  String get menuPlacesHint;

  /// Menyn och sidrubriken.
  ///
  /// In sv, this message translates to:
  /// **'Inställningar'**
  String get menuSettings;

  /// Raden under Inställningar i menyn.
  ///
  /// In sv, this message translates to:
  /// **'Plats, tema, tips och enheter'**
  String get menuSettingsHint;

  /// Raden under Notiser i menyn.
  ///
  /// In sv, this message translates to:
  /// **'Regn, varningar och dagens väder'**
  String get menuNotificationsHint;

  /// Notiser: längst ner när Följ med i bakgrunden är av; tryck öppnar Inställningar.
  ///
  /// In sv, this message translates to:
  /// **'Notiserna gäller platsen där du senast öppnade appen. Ska de följa med dig, slå på Följ med i bakgrunden under Inställningar.'**
  String get notifyFollowOff;

  /// Notiser: längst ner när Följ med i bakgrunden är på.
  ///
  /// In sv, this message translates to:
  /// **'Notiserna följer med dig (Följ med i bakgrunden under Inställningar).'**
  String get notifyFollowOn;

  /// Menyn och sidrubriken: hemskärmens widgetar.
  ///
  /// In sv, this message translates to:
  /// **'Widgetar'**
  String get menuWidgets;

  /// Raden under Widgetar i menyn.
  ///
  /// In sv, this message translates to:
  /// **'Vädret på hemskärmen'**
  String get menuWidgetsHint;

  /// Menyn och sidrubriken.
  ///
  /// In sv, this message translates to:
  /// **'Feedback'**
  String get menuFeedback;

  /// Raden under Feedback i menyn.
  ///
  /// In sv, this message translates to:
  /// **'Tyck till om appen, fel eller idéer'**
  String get menuFeedbackHint;

  /// Inställningar: rubriken och valet.
  ///
  /// In sv, this message translates to:
  /// **'Språk'**
  String get settingsLanguage;

  /// Raden under Språk.
  ///
  /// In sv, this message translates to:
  /// **'Appens språk'**
  String get settingsLanguageHint;

  /// Valet som följer telefonens språk.
  ///
  /// In sv, this message translates to:
  /// **'Som telefonen'**
  String get settingsLanguageSystem;

  /// Raden under Språk när språket är på prov (Language.trial, i dag finskan): ingen med språket som modersmål har granskat det.
  ///
  /// In sv, this message translates to:
  /// **'Översättningen är på prov: säg gärna till under Feedback om något låter fel.'**
  String get settingsLanguageTrial;

  /// Knapp i dialoger.
  ///
  /// In sv, this message translates to:
  /// **'Avbryt'**
  String get cancel;

  /// Knapp i dialoger.
  ///
  /// In sv, this message translates to:
  /// **'Inte nu'**
  String get notNow;

  /// Knapp: telefonens inställningar.
  ///
  /// In sv, this message translates to:
  /// **'Öppna inställningar'**
  String get openSettings;

  /// Dialog innan appikonen byts.
  ///
  /// In sv, this message translates to:
  /// **'Byta appikon?'**
  String get setIconDialogTitle;

  /// Dialogens text.
  ///
  /// In sv, this message translates to:
  /// **'På en del telefoner försvinner ikonen från hemskärmen när den byts. Den finns kvar bland apparna och kan läggas dit igen. Appen kan också stängas en gång. Widgetarna påverkas inte.'**
  String get setIconDialogText;

  /// Knapp: byt appikon.
  ///
  /// In sv, this message translates to:
  /// **'Byt'**
  String get setIconDialogChange;

  /// Dialog: tillstånd för exakta larm.
  ///
  /// In sv, this message translates to:
  /// **'Notisen på minuten?'**
  String get setExactDialogTitle;

  /// Dialogens text. Namnet på tillståndet som i telefonens inställningar.
  ///
  /// In sv, this message translates to:
  /// **'För Dagens väder behöver appen tillståndet Alarm och påminnelser (i telefonens inställningar), så att notiserna kommer på tiden. Utan det kommer de inom en timme efter tiden.'**
  String get setExactDialogText;

  /// Rubrik (visas med versaler).
  ///
  /// In sv, this message translates to:
  /// **'Notiser'**
  String get setNotificationsHeading;

  /// iPhone saknar notiser än.
  ///
  /// In sv, this message translates to:
  /// **'Notiser finns än så länge bara på Android.'**
  String get setNotificationsAndroidOnly;

  /// När telefonen inte tillåter notiser.
  ///
  /// In sv, this message translates to:
  /// **'Notiser är avstängda för appen'**
  String get setNotificationsOff;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Tryck för att slå på dem i telefonens inställningar'**
  String get setNotificationsOffHint;

  /// Notis: SMHI:s varningar.
  ///
  /// In sv, this message translates to:
  /// **'Vädervarningar'**
  String get setWarnings;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'När vädertjänsten varnar där du är (Sverige, Norge, Finland, Danmark): gul, orange eller röd varning'**
  String get setWarningsHint;

  /// Notis: regn på väg.
  ///
  /// In sv, this message translates to:
  /// **'Regnvarning'**
  String get setRain;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'När radarn ser regn på väg'**
  String get setRainHint;

  /// Notis: regnet slutar.
  ///
  /// In sv, this message translates to:
  /// **'Snart uppehåll'**
  String get setStop;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'När regnet håller på att sluta'**
  String get setStopHint;

  /// Val: minuter innan regnet.
  ///
  /// In sv, this message translates to:
  /// **'Hur långt innan'**
  String get setLead;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Ungefär så långt innan regnet kommer eller slutar'**
  String get setLeadHint;

  /// Valet 60 minuter.
  ///
  /// In sv, this message translates to:
  /// **'1 timme'**
  String get setLeadHour;

  /// Val: vilket regn som räknas.
  ///
  /// In sv, this message translates to:
  /// **'Känslighet'**
  String get setSensitivity;

  /// Förklaring när Även dugg är valt.
  ///
  /// In sv, this message translates to:
  /// **'Varnar även för lätt regn och dugg'**
  String get setSensitivityLight;

  /// Förklaring när Bara regn är valt.
  ///
  /// In sv, this message translates to:
  /// **'Varnar bara när det blir riktigt regn'**
  String get setSensitivityRain;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Även dugg'**
  String get setSensitivityLightOption;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Bara regn'**
  String get setSensitivityRainOption;

  /// Notisen morgon, middag och kväll.
  ///
  /// In sv, this message translates to:
  /// **'Dagens väder'**
  String get setDaily;

  /// Raden under. "Tyst på natten" = setQuiet.
  ///
  /// In sv, this message translates to:
  /// **'En kort notis med temperatur, väder och en väderbild. Under Tyst på natten kommer den utan ljud.'**
  String get setDailyHint;

  /// Dagens väder: morgonens notis.
  ///
  /// In sv, this message translates to:
  /// **'Förmiddag'**
  String get setDailyMorning;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Förmiddagen, och regn senare på dagen'**
  String get setDailyMorningHint;

  /// Dagens väder: middagens notis.
  ///
  /// In sv, this message translates to:
  /// **'Eftermiddag'**
  String get setDailyMidday;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Eftermiddagen, och regn ikväll'**
  String get setDailyMiddayHint;

  /// Dagens väder: kvällens notis.
  ///
  /// In sv, this message translates to:
  /// **'Kväll'**
  String get setDailyEvening;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Kvällen, natten och imorgon, månen'**
  String get setDailyEveningHint;

  /// Raden under, när tipset Norrsken är på.
  ///
  /// In sv, this message translates to:
  /// **'Kvällen, natten och imorgon, månen och norrsken'**
  String get setDailyEveningHintAurora;

  /// När exakta larm inte är tillåtna.
  ///
  /// In sv, this message translates to:
  /// **'Kommer inom en timme efter tiden'**
  String get setNotExact;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Tryck för att låta appen ställa larm på minuten'**
  String get setNotExactHint;

  /// Notiser: syns när telefonen batterioptimerar appen, så att bakgrundsjobben kan hållas tillbaka.
  ///
  /// In sv, this message translates to:
  /// **'Notiserna kan bli sena'**
  String get setBattery;

  /// Raden under; öppnar appinformationen. Obegränsad = Androids ord för läget.
  ///
  /// In sv, this message translates to:
  /// **'Telefonen sparar batteri på appen. Tryck och sätt appens batteriförbrukning till Obegränsad'**
  String get setBatteryHint;

  /// Notis: påminnelse om däckbyte.
  ///
  /// In sv, this message translates to:
  /// **'Däckbyte'**
  String get setTyres;

  /// Däckpåminnelsen efter landet där man är; region = se, no (södra Norge), noNorth (Nordland, Troms och Finnmark), dk, fi eller other.
  ///
  /// In sv, this message translates to:
  /// **'{region, select, se{En vecka innan: 9 april (dubbdäcken av) och 24 november (vinterdäck krävs)} no{En vecka innan: 25 oktober (dubbdäck tillåtna) och annandag påsk (dubbdäcken av en vecka senare)} noNorth{En vecka innan: 9 oktober (dubbdäck tillåtna) och 24 april (dubbdäcken av)} dk{En vecka innan: 25 oktober (dubbdäck tillåtna) och 9 april (dubbdäcken av)} fi{En vecka innan: 25 oktober (vinterdäck krävs) och 25 mars (dubbdäcken av)} other{Bara i Sverige, Norge, Danmark och Finland}}'**
  String setTyresHint(String region);

  /// Reglaget under Notiser för temperaturen i statusfältet (StatusTemp.kt); Androids ord för statusfältet.
  ///
  /// In sv, this message translates to:
  /// **'Temperaturen i statusfältet'**
  String get setStatusTemp;

  /// Förklaringen under reglaget setStatusTemp.
  ///
  /// In sv, this message translates to:
  /// **'Temperaturen bredvid klockan, som en tyst notis som ligger kvar'**
  String get setStatusTempHint;

  /// Rubrik i Inställningar.
  ///
  /// In sv, this message translates to:
  /// **'Högtider'**
  String get setHolidaysHeading;

  /// Högtiderna i landet där telefonen är.
  ///
  /// In sv, this message translates to:
  /// **'Landet där du är'**
  String get setHolidaysHere;

  /// country = se, no, dk, fi, newYear (ett annat land där bara nyåret visas) eller other (ett annat land: jul, påsk och nyår); name = det landets namn ("Nederländerna", eller setHolidaysOtherCountry); abroad = yes när positionen är utanför Norden men telefonens region nordisk (landet är då regionens).
  ///
  /// In sv, this message translates to:
  /// **'Högtiderna byter till landet där du är. Just nu: {country, select, se{Sverige} no{Norge} dk{Danmark} fi{Finland} newYear{{name} (nyår)} other{{name} (jul, påsk och nyår)}}{abroad, select, yes{ (telefonens region, du är utomlands)} other{}}'**
  String setHolidaysHereHint(String country, String abroad, String name);

  /// I setHolidaysHereHint när Android inte gav landets namn.
  ///
  /// In sv, this message translates to:
  /// **'ett annat land'**
  String get setHolidaysOtherCountry;

  /// Rubrik för de ikryssade länderna.
  ///
  /// In sv, this message translates to:
  /// **'Även'**
  String get setHolidaysAlso;

  /// No description provided for @setHolidaysAlsoHint.
  ///
  /// In sv, this message translates to:
  /// **'Fler länders högtider, till exempel hemlandets när du bor någon annanstans'**
  String get setHolidaysAlsoHint;

  /// Landets namn; country = se, no, dk eller fi.
  ///
  /// In sv, this message translates to:
  /// **'{country, select, se{Sverige} no{Norge} dk{Danmark} fi{Finland} other{?}}'**
  String countryName(String country);

  /// No description provided for @setThemeDays.
  ///
  /// In sv, this message translates to:
  /// **'Temadagar'**
  String get setThemeDays;

  /// where = nordic (ett nordiskt land visas) eller other (bara utanför Norden: alla hjärtans dag).
  ///
  /// In sv, this message translates to:
  /// **'{where, select, nordic{Alla hjärtans dag, våffeldagen och kanelbullens dag} other{Alla hjärtans dag}}'**
  String setThemeDaysHint(String where);

  /// Inga notiser under natten.
  ///
  /// In sv, this message translates to:
  /// **'Tyst på natten'**
  String get setQuiet;

  /// Klockslagen.
  ///
  /// In sv, this message translates to:
  /// **'Inga notiser {from}–{to}'**
  String setQuietOn(String from, String to);

  /// När Tyst på natten är av.
  ///
  /// In sv, this message translates to:
  /// **'Notiser dygnet runt'**
  String get setQuietOff;

  /// Tyst från klockslaget.
  ///
  /// In sv, this message translates to:
  /// **'Från'**
  String get setQuietFrom;

  /// Tyst till klockslaget.
  ///
  /// In sv, this message translates to:
  /// **'Till'**
  String get setQuietTo;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Visa en exempelnotis'**
  String get setDemo;

  /// Förklaring under notiserna.
  ///
  /// In sv, this message translates to:
  /// **'Telefonen kollar regnradarn ungefär var 15:e minut, och var 10:e när det regnar.\n\nUtanför Norden når inte radarn. I stora delar av Väst- och Centraleuropa (ungefär från Irland, England och Madrid till Polen och Rom) används en prognos i stället: bara riktigt regn, och regnvarningen kommer en halvtimme tidigare eftersom prognosen kan slå fel på tiden. Längre bort kommer inga regnnotiser.'**
  String get setNotificationsAbout;

  /// Rubrik (versaler): Följ med i bakgrunden.
  ///
  /// In sv, this message translates to:
  /// **'Plats'**
  String get setLocationHeading;

  /// Inställningen (Follow.kt): platsen läses även när appen är stängd.
  ///
  /// In sv, this message translates to:
  /// **'Följ med i bakgrunden'**
  String get setFollow;

  /// Raden under Följ med i bakgrunden när den är av.
  ///
  /// In sv, this message translates to:
  /// **'Widgetarna och notiserna gäller där du senast öppnade appen'**
  String get setFollowOff;

  /// Raden under Följ med i bakgrunden när den är på.
  ///
  /// In sv, this message translates to:
  /// **'Widgetarna och notiserna gäller där du är'**
  String get setFollowOn;

  /// Skärmläsarens namn på (i)-knappen bredvid Följ med i bakgrunden.
  ///
  /// In sv, this message translates to:
  /// **'Mer om Följ med i bakgrunden'**
  String get setFollowInfo;

  /// Rutan från (i)-knappen och innan Android frågar: vad inställningen gör och vad som lämnar telefonen. Måste stämma med Follow.kt.
  ///
  /// In sv, this message translates to:
  /// **'Med den här på läser appen telefonens plats även när appen är stängd, ungefär var 15:e minut och när en annan app ändå tagit fram platsen. Då gäller widgetarna, regnnotisen, vädervarningarna och dagens väder där du är, inte där du senast öppnade appen.\n\nPlatsen avrundas till ungefär en kilometer innan den lämnar telefonen, och appen byter plats först när du flyttat dig ett par kilometer. Prognosen hämtas direkt från Open-Meteo, som får den avrundade platsen. Regnradarn, varningarna och ortnamnen hämtas anonymt via appens egen server. Appen sparar ingen platshistorik och startar aldrig GPS:en själv för det här.\n\nAndroid frågar om appen får använda platsen hela tiden. Det går att stänga av här eller i telefonens inställningar när du vill.'**
  String get setFollowText;

  /// Knapp i rutan: slår på Följ med i bakgrunden (Android frågar sedan).
  ///
  /// In sv, this message translates to:
  /// **'Slå på'**
  String get setFollowTurnOn;

  /// Rad längst ner när Android inte gav platsen hela tiden.
  ///
  /// In sv, this message translates to:
  /// **'Följ med i bakgrunden behöver att appen får använda platsen hela tiden: Behörigheter → Plats i telefonens inställningar för appen.'**
  String get setFollowNeedsAlways;

  /// Widgetar-sidan: var widgetarna gäller, när Följ med i bakgrunden är av.
  ///
  /// In sv, this message translates to:
  /// **'Widgetarna visar vädret där du senast öppnade appen. Ska de följa med dig, slå på Följ med i bakgrunden under Inställningar.'**
  String get widgetFollowOff;

  /// Widgetar-sidan, när Följ med i bakgrunden är på.
  ///
  /// In sv, this message translates to:
  /// **'Widgetarna följer med dig (Följ med i bakgrunden under Inställningar).'**
  String get widgetFollowOn;

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Vägar'**
  String get setRoadsHeading;

  /// Trafikverkets vägväder.
  ///
  /// In sv, this message translates to:
  /// **'Vägväder'**
  String get setRoads;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Varnar för halka och besvärligt väglag i närheten'**
  String get setRoadsHint;

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Vardagstips'**
  String get setTipsHeading;

  /// Tips om bilen.
  ///
  /// In sv, this message translates to:
  /// **'Bilen'**
  String get setTipCar;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'När det är dags att byta till vinter- eller sommardäck'**
  String get setTipCarHint;

  /// Tips om trädgården.
  ///
  /// In sv, this message translates to:
  /// **'Trädgården'**
  String get setTipGarden;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Beskärning av äppelträd och frost som kan ta plantorna'**
  String get setTipGardenHint;

  /// Tips om norrsken.
  ///
  /// In sv, this message translates to:
  /// **'Norrsken'**
  String get setTipAurora;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'När det är klart och chans till norrsken på natten'**
  String get setTipAuroraHint;

  /// Tips om svamp.
  ///
  /// In sv, this message translates to:
  /// **'Svampväder'**
  String get setTipMushroom;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Efter regn och milt väder på sensommaren och hösten'**
  String get setTipMushroomHint;

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Utseende'**
  String get setLookHeading;

  /// Val: ljust eller mörkt.
  ///
  /// In sv, this message translates to:
  /// **'Tema'**
  String get setTheme;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Ljust på dagen, mörkt på natten'**
  String get setThemeSkyHint;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Alltid ljust'**
  String get setThemeLightHint;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Alltid mörkt'**
  String get setThemeDarkHint;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Följer dygnet'**
  String get setThemeSky;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Ljust'**
  String get setThemeLight;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Mörkt'**
  String get setThemeDark;

  /// Himlen animeras.
  ///
  /// In sv, this message translates to:
  /// **'Rörlig himmel'**
  String get setMotion;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Moln, regn och stjärnor rör sig'**
  String get setMotionOn;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Himlen står still (sparar lite batteri)'**
  String get setMotionOff;

  /// Figurerna på himlen.
  ///
  /// In sv, this message translates to:
  /// **'Årstidsfigurer'**
  String get setFigures;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Höstlöv, vårfåglar, sommaräng och snögubbe på drivan'**
  String get setFiguresHint;

  /// Val: ljus eller mörk ikon.
  ///
  /// In sv, this message translates to:
  /// **'Appikon'**
  String get setIcon;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Mörk himmel, passar mörka teman'**
  String get setIconDarkHint;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Ljus himmel'**
  String get setIconLightHint;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Ljus'**
  String get setIconLight;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Mörk'**
  String get setIconDark;

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Enheter'**
  String get setUnitsHeading;

  /// Val: vindenhet.
  ///
  /// In sv, this message translates to:
  /// **'Vind'**
  String get setWind;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Vindstyrka och byar'**
  String get setWindHint;

  /// Licenssidan.
  ///
  /// In sv, this message translates to:
  /// **'{copyright}. Alla rättigheter förbehållna.'**
  String aboutRights(String copyright);

  /// Sidrubrik.
  ///
  /// In sv, this message translates to:
  /// **'Om {app}'**
  String aboutTitle(String app);

  /// Under appnamnet.
  ///
  /// In sv, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Om appen'**
  String get aboutHeading;

  /// Om appen.
  ///
  /// In sv, this message translates to:
  /// **'{app} väger ihop upp till 13 vädermodeller i stället för att lita på en enda, och visar regnradarn de närmaste två timmarna. Hur modellerna vägs ihop bygger på ett eget test mot SMHI:s mätningar i Eskilstuna, Göteborg och Stockholm.'**
  String aboutText(String app);

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Det här kan appen'**
  String get aboutFeaturesHeading;

  /// Funktion: fet början, texten fortsätter i aboutRadarText.
  ///
  /// In sv, this message translates to:
  /// **'Regnradar.'**
  String get aboutRadar;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'Regnet de närmaste två timmarna: \"Lätt regn om 15 min\". Utanför Norden en prognos i kvartssteg i stället, och i de flesta länder säger EUMETNET:s radarbild hur det är just nu.'**
  String get aboutRadarText;

  /// Funktion: fet början av meningen.
  ///
  /// In sv, this message translates to:
  /// **'Vädervarningar'**
  String get aboutWarnings;

  /// Fortsättning av meningen.
  ///
  /// In sv, this message translates to:
  /// **'från SMHI, MET Norway, FMI och DMI i Norden och från vädertjänsterna i resten av Europa (via MeteoAlarm, i Tyskland från DWD) där du är: gul, orange och röd, med hela texten ett tryck bort.'**
  String get aboutWarningsText;

  /// Funktion: fet början av meningen.
  ///
  /// In sv, this message translates to:
  /// **'Notiser'**
  String get aboutNotifications;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'vid vädervarningar, när regnet är på väg eller snart slutar och när det är dags att byta däck. Tyst på natten.'**
  String get aboutNotificationsText;

  /// Funktion: fet början av meningen.
  ///
  /// In sv, this message translates to:
  /// **'Dagens väder'**
  String get aboutDaily;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'som notis för förmiddagen, eftermiddagen och kvällen, med väderbild: temperatur och väder, frost och halka, och chans till norrsken på kvällen.'**
  String get aboutDailyText;

  /// Funktion: fet början av meningen.
  ///
  /// In sv, this message translates to:
  /// **'Vägväder'**
  String get aboutRoads;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'från Trafikverkets stationer i Sverige, Fintraffics i Finland, Vejdirektoratets i Danmark och Statens vegvesens i Norge: halka och besvärligt väglag i närheten.'**
  String get aboutRoadsText;

  /// Funktion: fet början av meningen.
  ///
  /// In sv, this message translates to:
  /// **'Vardagstips'**
  String get aboutTips;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'som dyker upp när de passar: vinterdäck och sommardäck, beskära äppelträden, täcka plantorna, norrsken och svampväder.'**
  String get aboutTipsText;

  /// Om appen, rubrik i listan över vad appen kan. Samma namn som i Inställningar (favTitle), med kolon.
  ///
  /// In sv, this message translates to:
  /// **'Favoritväder:'**
  String get aboutFavourites;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'sätt hjärta på väder du tycker om, så får du ibland en egen rad på startsidan när det kommer.'**
  String get aboutFavouritesText;

  /// Funktion: fet början av meningen.
  ///
  /// In sv, this message translates to:
  /// **'Dagens extra'**
  String get aboutExtra;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'på själva dagen: högtider, fullmåne, meteorregn, förmörkelser och årets första frost eller sommardag.'**
  String get aboutExtraText;

  /// Funktion: fet början av meningen.
  ///
  /// In sv, this message translates to:
  /// **'Temperaturen just nu'**
  String get aboutTemperature;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'rättad med SMHI:s stationer i närheten, plus pollen, luftfuktighet, känns som, och sol och måne med en kalender dag för dag.'**
  String get aboutTemperatureText;

  /// Funktion: fet början av meningen.
  ///
  /// In sv, this message translates to:
  /// **'Widgetar'**
  String get aboutWidgets;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'på hemskärmen i fem varianter, med vädret nu, nästa regn, timmarna och dygnen. Och om du vill, temperaturen bredvid klockan i statusfältet.'**
  String get aboutWidgetsText;

  /// Funktion: fet början.
  ///
  /// In sv, this message translates to:
  /// **'Platser:'**
  String get aboutPlaces;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'din position, sparade platser och sök efter ort.'**
  String get aboutPlacesText;

  /// Funktion: fet början.
  ///
  /// In sv, this message translates to:
  /// **'Feedback:'**
  String get aboutFeedback;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'skriv vad du tycker direkt från menyn.'**
  String get aboutFeedbackText;

  /// Funktion: fet början.
  ///
  /// In sv, this message translates to:
  /// **'Inställningar:'**
  String get aboutSettings;

  /// Fortsättning.
  ///
  /// In sv, this message translates to:
  /// **'allt ovan går att slå av eller ändra, liksom tema, rörlig himmel och rutornas ordning på startsidan.'**
  String get aboutSettingsText;

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Integritet'**
  String get aboutPrivacyHeading;

  /// Integritet.
  ///
  /// In sv, this message translates to:
  /// **'Platsen avrundas till ungefär en kilometer i telefonen innan den skickas, även när du gett appen exakt plats. Inget konto och ingen spårning. Slår du på Följ med i bakgrunden (av från början) läses platsen även när appen är stängd, ungefär var 15:e minut och när en annan app ändå tagit fram platsen, avrundad på samma sätt. Regnradarn, vädervarningarna utanför Sverige, väglaget, molnen just nu och ortnamn hämtas anonymt via appens egen server (api.himlaweather.com). Utanför Norden hämtar telefonen regnradarn direkt från EUMETNET, som bara ser vilken del av Europa det gäller (en ruta på ungefär 100 mil), inte var du är. Feedback du skickar mejlas därifrån till den som gör appen.'**
  String get aboutPrivacy;

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Källor'**
  String get aboutSourcesHeading;

  /// Källor och licenser; namnen oförändrade.
  ///
  /// In sv, this message translates to:
  /// **'Prognoser: Open-Meteo (CC BY 4.0), med modeller från ECMWF, DWD, NOAA, Météo-France, UK Met Office, MET Norway, DMI, KNMI, ECCC, JMA och CMA. Mätningar: SMHI (CC BY 4.0). Vädervarningar: SMHI, MET Norway och FMI (CC BY 4.0), DMI och resten av Europa via MeteoAlarm (EUMETNET, CC BY 4.0), Tyskland DWD; varningsområdena Eurostat GISCO, © EuroGeographics för de administrativa gränserna. Molnen just nu i grannländerna: DMI, FMI och MET Norway (CC BY 4.0). Satellitbilden för molnen: innehåller modifierad EUMETSAT Meteosat-data 2026 (CC BY 4.0). Regnradar: MET Norway (CC BY 4.0), utanför Norden EUMETNET OPERA (CC BY 4.0) för regnet just nu och Open-Meteos kvartsprognos framåt. Pollen: CAMS via Open-Meteo. Vägväder: Trafikverket, i Finland Fintraffic / digitraffic.fi (CC BY 4.0), i Danmark Vejdirektoratet (vd.dk, CC BY 4.0), i Norge Statens vegvesen (NLOD). Norrsken: NOAA Space Weather Prediction Center. Förmörkelser: USNO och NASA. Ortnamn: telefonens egen tjänst, annars OpenStreetMap.'**
  String get aboutSources;

  /// Ändringsloggen.
  ///
  /// In sv, this message translates to:
  /// **'Nytt i appen'**
  String get aboutNews;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Vad som ändrats i varje version'**
  String get aboutNewsHint;

  /// Licenssidan.
  ///
  /// In sv, this message translates to:
  /// **'Licenser'**
  String get aboutLicenses;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Typsnittet och de öppna paket appen bygger på'**
  String get aboutLicensesHint;

  /// Längst ner på startsidan.
  ///
  /// In sv, this message translates to:
  /// **'{app} väger ihop upp till 13 vädermodeller efter en egen formel för temperatur, vind och nederbörd.'**
  String footerText(String app);

  /// Knapp längst ner.
  ///
  /// In sv, this message translates to:
  /// **'Läs mer om {app}'**
  String footerMore(String app);

  /// Månens fas.
  ///
  /// In sv, this message translates to:
  /// **'Nymåne'**
  String get moonNew;

  /// Månens fas.
  ///
  /// In sv, this message translates to:
  /// **'Tilltagande skära'**
  String get moonWaxingCrescent;

  /// Månens fas.
  ///
  /// In sv, this message translates to:
  /// **'Första kvarteret'**
  String get moonFirstQuarter;

  /// Månens fas.
  ///
  /// In sv, this message translates to:
  /// **'Tilltagande måne'**
  String get moonWaxingGibbous;

  /// Månens fas.
  ///
  /// In sv, this message translates to:
  /// **'Fullmåne'**
  String get moonFull;

  /// Månens fas.
  ///
  /// In sv, this message translates to:
  /// **'Avtagande måne'**
  String get moonWaningGibbous;

  /// Månens fas.
  ///
  /// In sv, this message translates to:
  /// **'Sista kvarteret'**
  String get moonLastQuarter;

  /// Månens fas.
  ///
  /// In sv, this message translates to:
  /// **'Avtagande skära'**
  String get moonWaningCrescent;

  /// Rutans rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Nederbörd'**
  String get detPrecipitation;

  /// Inget regn.
  ///
  /// In sv, this message translates to:
  /// **'Torrt'**
  String get detDry;

  /// Under mängden.
  ///
  /// In sv, this message translates to:
  /// **'närmaste dygnet, risk upp till {percent}%'**
  String detPrecipitationChance(int percent);

  /// Under Torrt.
  ///
  /// In sv, this message translates to:
  /// **'inget regn närmaste dygnet'**
  String get detNoRain;

  /// Rutans rubrik: hur överens modellerna är.
  ///
  /// In sv, this message translates to:
  /// **'Modellerna'**
  String get detModels;

  /// Värdet.
  ///
  /// In sv, this message translates to:
  /// **'Överens'**
  String get detModelsAgree;

  /// Värdet.
  ///
  /// In sv, this message translates to:
  /// **'Ganska överens'**
  String get detModelsMostlyAgree;

  /// Värdet.
  ///
  /// In sv, this message translates to:
  /// **'Oense'**
  String get detModelsDisagree;

  /// Temperaturen är t.ex. "7°" eller "6–8°".
  ///
  /// In sv, this message translates to:
  /// **'{count} modeller säger {temperature} just nu'**
  String detModelsSay(int count, String temperature);

  /// Rutans rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Luftfuktighet'**
  String get detHumidity;

  /// När värdet saknas.
  ///
  /// In sv, this message translates to:
  /// **'dra nedåt för att hämta'**
  String get detPullToRefresh;

  /// Hur luften känns.
  ///
  /// In sv, this message translates to:
  /// **'kvavt'**
  String get detMuggy;

  /// Hur luften känns.
  ///
  /// In sv, this message translates to:
  /// **'lite kvavt'**
  String get detSlightlyMuggy;

  /// Hur luften känns.
  ///
  /// In sv, this message translates to:
  /// **'mycket fuktig luft'**
  String get detVeryHumid;

  /// Hur luften känns.
  ///
  /// In sv, this message translates to:
  /// **'fuktig luft'**
  String get detHumid;

  /// Hur luften känns.
  ///
  /// In sv, this message translates to:
  /// **'behaglig luft'**
  String get detPleasant;

  /// Hur luften känns.
  ///
  /// In sv, this message translates to:
  /// **'torr luft'**
  String get detDryAir;

  /// feel = ett av orden ovan.
  ///
  /// In sv, this message translates to:
  /// **'{feel}, daggpunkt {dew}°'**
  String detDewPoint(String feel, int dew);

  /// Rutans rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Känns som'**
  String get detFeelsLike;

  /// Under värdet.
  ///
  /// In sv, this message translates to:
  /// **'blåsten gör att det känns {degrees}° kallare'**
  String detFeelsColder(int degrees);

  /// Under värdet.
  ///
  /// In sv, this message translates to:
  /// **'fukten gör att det känns {degrees}° varmare'**
  String detFeelsWarmer(int degrees);

  /// Under värdet.
  ///
  /// In sv, this message translates to:
  /// **'precis som termometern visar'**
  String get detFeelsSame;

  /// UV-nivå (WHO).
  ///
  /// In sv, this message translates to:
  /// **'Låg'**
  String get uvLow;

  /// UV-nivå.
  ///
  /// In sv, this message translates to:
  /// **'Måttlig'**
  String get uvModerate;

  /// UV-nivå.
  ///
  /// In sv, this message translates to:
  /// **'Hög'**
  String get uvHigh;

  /// UV-nivå.
  ///
  /// In sv, this message translates to:
  /// **'Mycket hög'**
  String get uvVeryHigh;

  /// UV-nivå.
  ///
  /// In sv, this message translates to:
  /// **'Extrem'**
  String get uvExtreme;

  /// Rutans rubrik.
  ///
  /// In sv, this message translates to:
  /// **'UV-index'**
  String get uvIndex;

  /// När data saknas.
  ///
  /// In sv, this message translates to:
  /// **'kunde inte hämta'**
  String get detCouldNotFetch;

  /// UV utan sol.
  ///
  /// In sv, this message translates to:
  /// **'ingen sol att tala om'**
  String get uvNoSun;

  /// day = today eller tomorrow.
  ///
  /// In sv, this message translates to:
  /// **'högst runt kl. {time} {day, select, tomorrow{imorgon} other{idag}}, inget solskydd behövs'**
  String uvPeakNoProtection(String time, String day);

  /// Timmar (clockHour); day = today eller tomorrow.
  ///
  /// In sv, this message translates to:
  /// **'solskydd rekommenderas kl. {from}–{to} {day, select, tomorrow{imorgon} other{idag}}'**
  String uvProtection(String from, String to, String day);

  /// Rutans rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Vind'**
  String get detWind;

  /// speed med enhet, "12 m/s".
  ///
  /// In sv, this message translates to:
  /// **'byar upp till {speed}'**
  String detGusts(String speed);

  /// Rutans rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Sol och måne'**
  String get detSunMoon;

  /// Ingen soluppgång.
  ///
  /// In sv, this message translates to:
  /// **'Polarnatt'**
  String get detPolarNight;

  /// Ingen solnedgång.
  ///
  /// In sv, this message translates to:
  /// **'Midnattssol'**
  String get detMidnightSun;

  /// Dagens längd.
  ///
  /// In sv, this message translates to:
  /// **'dagen är {hours} h {minutes} min'**
  String detDayLength(int hours, int minutes);

  /// Månen.
  ///
  /// In sv, this message translates to:
  /// **'Uppe hela dygnet'**
  String get moonUpAllDay;

  /// Månen går ner.
  ///
  /// In sv, this message translates to:
  /// **'Ner {time}'**
  String moonSets(String time);

  /// Månen.
  ///
  /// In sv, this message translates to:
  /// **'Syns inte idag'**
  String get moonNotToday;

  /// Månen går upp.
  ///
  /// In sv, this message translates to:
  /// **'Upp {time}'**
  String moonRises(String time);

  /// Efter fasnamnet: "Fullmåne, som fullast inatt".
  ///
  /// In sv, this message translates to:
  /// **'som fullast {days, plural, =0{inatt} =1{imorgon} other{om {days} dagar}}'**
  String moonFullest(int days);

  /// Efter fasnamnet.
  ///
  /// In sv, this message translates to:
  /// **'som mörkast {days, plural, =0{inatt} =1{imorgon} other{om {days} dagar}}'**
  String moonDarkest(int days);

  /// Efter fasnamnet: "Tilltagande måne, fullmåne om 3 dagar".
  ///
  /// In sv, this message translates to:
  /// **'fullmåne {days, plural, =0{inatt} =1{imorgon} other{om {days} dagar}}'**
  String moonNextFull(int days);

  /// Efter fasnamnet.
  ///
  /// In sv, this message translates to:
  /// **'nymåne {days, plural, =0{inatt} =1{imorgon} other{om {days} dagar}}'**
  String moonNextNew(int days);

  /// Rutans rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Pollen'**
  String get pollen;

  /// Pollennivå.
  ///
  /// In sv, this message translates to:
  /// **'Låga halter'**
  String get pollenLow;

  /// Pollennivå.
  ///
  /// In sv, this message translates to:
  /// **'Måttliga halter'**
  String get pollenModerate;

  /// Pollennivå.
  ///
  /// In sv, this message translates to:
  /// **'Höga halter'**
  String get pollenHigh;

  /// Pollennivå.
  ///
  /// In sv, this message translates to:
  /// **'Mycket höga halter'**
  String get pollenVeryHigh;

  /// Pollen kunde inte hämtas.
  ///
  /// In sv, this message translates to:
  /// **'Saknas'**
  String get pollenMissing;

  /// Under.
  ///
  /// In sv, this message translates to:
  /// **'kunde inte hämta pollenprognosen'**
  String get pollenCouldNotFetch;

  /// Inga halter.
  ///
  /// In sv, this message translates to:
  /// **'Ingen pollen'**
  String get pollenNone;

  /// Under.
  ///
  /// In sv, this message translates to:
  /// **'inga halter att tala om idag'**
  String get pollenNoneHint;

  /// Widgetens namn (samma som i Android).
  ///
  /// In sv, this message translates to:
  /// **'Liten'**
  String get widgetSmall;

  /// Beskrivning.
  ///
  /// In sv, this message translates to:
  /// **'Vädret nu, dagens högsta och lägsta och nästa regn.'**
  String get widgetSmallText;

  /// Widgetens namn.
  ///
  /// In sv, this message translates to:
  /// **'Smal rad'**
  String get widgetStrip;

  /// Beskrivning.
  ///
  /// In sv, this message translates to:
  /// **'Samma på en rad, med vinden. Tar minst plats.'**
  String get widgetStripText;

  /// Widgetens namn.
  ///
  /// In sv, this message translates to:
  /// **'Mellan'**
  String get widgetMedium;

  /// Beskrivning.
  ///
  /// In sv, this message translates to:
  /// **'Vädret nu och de fem närmaste timmarna.'**
  String get widgetMediumText;

  /// Widgetens namn.
  ///
  /// In sv, this message translates to:
  /// **'Mellan med dygn'**
  String get widgetDays;

  /// Beskrivning; "Stor" = widgetLarge.
  ///
  /// In sv, this message translates to:
  /// **'Som Stor fast tätare: nu, timmarna och två dygn framåt.'**
  String get widgetDaysText;

  /// Widgetens namn.
  ///
  /// In sv, this message translates to:
  /// **'Stor'**
  String get widgetLarge;

  /// Beskrivning.
  ///
  /// In sv, this message translates to:
  /// **'Nu, timmarna och tre dygn framåt.'**
  String get widgetLargeText;

  /// När launchern inte stöder att appen lägger till widgetar.
  ///
  /// In sv, this message translates to:
  /// **'Hemskärmen kan inte ta emot widgetar från appen. Lägg till den från hemskärmen i stället.'**
  String get widgetCannotAdd;

  /// Sidans inledning.
  ///
  /// In sv, this message translates to:
  /// **'Lägg vädret på hemskärmen. Alla fem går att dra större eller mindre, och visar då mer eller mindre. De uppdateras av sig själva.'**
  String get widgetIntro;

  /// Val för widgetarna.
  ///
  /// In sv, this message translates to:
  /// **'Utseende'**
  String get widgetLook;

  /// Val för widgetarna.
  ///
  /// In sv, this message translates to:
  /// **'Bakgrund'**
  String get widgetBackground;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Täcker helt'**
  String get widgetSolidHint;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Bakgrundsbilden anas svagt'**
  String get widgetGlassHint;

  /// Förklaring.
  ///
  /// In sv, this message translates to:
  /// **'Bakgrundsbilden syns igenom'**
  String get widgetClearHint;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Tät'**
  String get widgetSolid;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Halvtät'**
  String get widgetGlass;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Genomskinlig'**
  String get widgetClear;

  /// Knapp: ingen bakgrund alls.
  ///
  /// In sv, this message translates to:
  /// **'Ingen'**
  String get widgetNone;

  /// Förklaring. Ljust = temat Ljust ovanför (setThemeLight).
  ///
  /// In sv, this message translates to:
  /// **'Bara text och ikoner. Välj Ljust för mörk text'**
  String get widgetNoneHint;

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'Exempel på widgeten {name}'**
  String widgetExample(String name);

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Lägg till'**
  String get widgetAdd;

  /// Rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Från hemskärmen'**
  String get widgetFromHome;

  /// Androids menyval heter Widgetar/Widgets.
  ///
  /// In sv, this message translates to:
  /// **'Håll fingret på en tom yta på hemskärmen, välj Widgetar och leta upp {app}.'**
  String widgetFromHomeText(String app);

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Spara'**
  String get save;

  /// Knapp i snackbar.
  ///
  /// In sv, this message translates to:
  /// **'Ångra'**
  String get undo;

  /// Namnfältet.
  ///
  /// In sv, this message translates to:
  /// **'Till exempel Hem'**
  String get placesNameHint;

  /// Snackbar.
  ///
  /// In sv, this message translates to:
  /// **'Hittar ingen position just nu'**
  String get placesNoPosition;

  /// Knapp och dialogrubrik.
  ///
  /// In sv, this message translates to:
  /// **'Spara min position'**
  String get placesSaveHere;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Till exempel som Hem eller Jobb'**
  String get placesSaveHereHint;

  /// Sökfältet.
  ///
  /// In sv, this message translates to:
  /// **'Sök ort'**
  String get placesSearch;

  /// Rensa sökningen.
  ///
  /// In sv, this message translates to:
  /// **'Rensa'**
  String get placesClear;

  /// Tomt sökresultat.
  ///
  /// In sv, this message translates to:
  /// **'Hittar ingen ort som heter så.'**
  String get placesNotFound;

  /// Sökningen gick inte att göra (inget nät, eller tjänsten svarade inte), inte samma sak som att orten saknas.
  ///
  /// In sv, this message translates to:
  /// **'Kunde inte söka just nu. Kolla nätet och försök igen.'**
  String get placesSearchFailed;

  /// Knapp: sök igen efter ett misslyckat försök.
  ///
  /// In sv, this message translates to:
  /// **'Försök igen'**
  String get placesSearchRetry;

  /// Där telefonen är.
  ///
  /// In sv, this message translates to:
  /// **'Min position'**
  String get placesMyPosition;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'Där du är just nu'**
  String get placesMyPositionHint;

  /// Rubrik (versaler).
  ///
  /// In sv, this message translates to:
  /// **'Sparade platser'**
  String get placesSaved;

  /// Knappens beskrivning.
  ///
  /// In sv, this message translates to:
  /// **'Ta bort {name}'**
  String placesRemove(String name);

  /// Snackbar.
  ///
  /// In sv, this message translates to:
  /// **'{name} borttagen'**
  String placesRemoved(String name);

  /// Dialogrubrik.
  ///
  /// In sv, this message translates to:
  /// **'Döp om'**
  String get placesRename;

  /// Förklaring längst ner.
  ///
  /// In sv, this message translates to:
  /// **'Tryck på en plats för att se vädret där, håll inne för att döpa om den. Notiserna gäller alltid där du är, även när du tittar på en sparad plats.'**
  String get placesAbout;

  /// Första timmen i listor.
  ///
  /// In sv, this message translates to:
  /// **'Nu'**
  String get now;

  /// Skärmläsarens tips på rutorna.
  ///
  /// In sv, this message translates to:
  /// **'visar timmarna framåt'**
  String get hourlyHint;

  /// När data saknas.
  ///
  /// In sv, this message translates to:
  /// **'Dra nedåt på startsidan för att hämta.'**
  String get hourlyPullToRefresh;

  /// Timvyn för nederbörd.
  ///
  /// In sv, this message translates to:
  /// **'Närmaste dygnet. Stapeln visar risken för regn, siffran hur mycket.'**
  String get hourlyRainAbout;

  /// Timvyn för UV.
  ///
  /// In sv, this message translates to:
  /// **'Timmarna med sol närmaste dygnet. Från UV 3 rekommenderas solskydd.'**
  String get hourlyUvAbout;

  /// Timvyn.
  ///
  /// In sv, this message translates to:
  /// **'Närmaste dygnet, timme för timme'**
  String get hourlyAbout;

  /// Kort, i en smal kolumn.
  ///
  /// In sv, this message translates to:
  /// **'byar {speed}'**
  String hourlyGusts(String speed);

  /// Daggpunkt, förkortad (smal kolumn).
  ///
  /// In sv, this message translates to:
  /// **'dp {dew}°'**
  String hourlyDewPoint(int dew);

  /// span = "2°" eller "1–3°".
  ///
  /// In sv, this message translates to:
  /// **'Blåsten gör att det känns {span} kallare än termometern visar.'**
  String hourlyFeelsColder(String span);

  /// span = "2°" eller "1–3°".
  ///
  /// In sv, this message translates to:
  /// **'Fukten gör att det känns {span} varmare.'**
  String hourlyFeelsWarmer(String span);

  /// Ingen skillnad.
  ///
  /// In sv, this message translates to:
  /// **'Det känns som termometern visar närmaste dygnet.'**
  String get hourlyFeelsSame;

  /// Diagrammets förklaring.
  ///
  /// In sv, this message translates to:
  /// **'känns som'**
  String get hourlyLegendFeels;

  /// Diagrammets förklaring.
  ///
  /// In sv, this message translates to:
  /// **'termometern'**
  String get hourlyLegendThermometer;

  /// Vädret i ett ord eller två.
  ///
  /// In sv, this message translates to:
  /// **'Åskskurar'**
  String get lookThunderShowers;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Åska'**
  String get lookThunder;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Dimma'**
  String get lookFog;

  /// Klart på natten.
  ///
  /// In sv, this message translates to:
  /// **'Stjärnklart'**
  String get lookStarry;

  /// Klart på dagen.
  ///
  /// In sv, this message translates to:
  /// **'Sol'**
  String get lookSun;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Halvklart'**
  String get lookPartly;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Mest moln'**
  String get lookMostlyCloudy;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Mulet'**
  String get lookOvercast;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Lätta skurar'**
  String get lookLightShowers;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Duggregn'**
  String get lookDrizzle;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Regnskurar'**
  String get lookRainShowers;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Regn'**
  String get lookRain;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Snöblandat'**
  String get lookSleet;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Snöbyar'**
  String get lookSnowShowers;

  /// Vädret.
  ///
  /// In sv, this message translates to:
  /// **'Snö'**
  String get lookSnow;

  /// Vindstyrka (SMHI:s skala).
  ///
  /// In sv, this message translates to:
  /// **'Lugnt'**
  String get windCalm;

  /// Vindstyrka.
  ///
  /// In sv, this message translates to:
  /// **'Svag vind'**
  String get windLight;

  /// Vindstyrka.
  ///
  /// In sv, this message translates to:
  /// **'Måttlig vind'**
  String get windModerate;

  /// Vindstyrka.
  ///
  /// In sv, this message translates to:
  /// **'Frisk vind'**
  String get windFresh;

  /// Vindstyrka.
  ///
  /// In sv, this message translates to:
  /// **'Hård vind'**
  String get windStrong;

  /// Vindstyrka.
  ///
  /// In sv, this message translates to:
  /// **'Storm'**
  String get windStorm;

  /// Vindstyrka.
  ///
  /// In sv, this message translates to:
  /// **'Orkan'**
  String get windHurricane;

  /// Menyknappen (skärmläsaren).
  ///
  /// In sv, this message translates to:
  /// **'Meny'**
  String get menu;

  /// Raden under Om i menyn.
  ///
  /// In sv, this message translates to:
  /// **'Version, källor, integritet och licenser'**
  String get menuAboutHint;

  /// Skärmläsaren på ortnamnet.
  ///
  /// In sv, this message translates to:
  /// **'{place}, byt plats'**
  String homeChangePlace(String place);

  /// Dagens högsta och lägsta.
  ///
  /// In sv, this message translates to:
  /// **'Max {high}°, min {low}°'**
  String homeMaxMin(int high, int low);

  /// Layout D.
  ///
  /// In sv, this message translates to:
  /// **'Dag {high}°   Natt {low}°'**
  String homeDayNight(int high, int low);

  /// Rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Kommande dagar'**
  String get homeComingDays;

  /// Rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Just nu'**
  String get homeRightNow;

  /// Rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Sammanfattning'**
  String get homeSummary;

  /// Rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Timme för timme'**
  String get homeHourly;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Nej tack'**
  String get noThanks;

  /// Frågan efter Nytt-rutan.
  ///
  /// In sv, this message translates to:
  /// **'En kort notis med vädret för förmiddagen, eftermiddagen och kvällen, kl. 06, 12 och 18 (tiderna ändrar du under Notiser).\n\nFör notiserna behöver appen tillståndet Alarm och påminnelser, så att de kommer på tiden.'**
  String get dailyAskText;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Ja, ge tillstånd'**
  String get dailyAskYes;

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'Tryck för att läsa mer.'**
  String get warningTapForMore;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Läs mer'**
  String get readMore;

  /// Under varningen: vädertjänsten som varnar (SMHI, MET Norway, FMI).
  ///
  /// In sv, this message translates to:
  /// **'Källa: {source}'**
  String warningSource(String source);

  /// Ändringsloggen.
  ///
  /// In sv, this message translates to:
  /// **'Nytt i {app}'**
  String newsTitle(String app);

  /// Knappen i rutan Nytt efter en uppdatering: visar hela texten om varje ändring.
  ///
  /// In sv, this message translates to:
  /// **'Läs mer'**
  String get newsMore;

  /// Sista raden i den korta rutan Nytt: var hela ändringsloggen finns (Om-sidan och raden Nytt i appen).
  ///
  /// In sv, this message translates to:
  /// **'Mer om varje ändring under Om {app} → Nytt i appen.'**
  String newsInAbout(String app);

  /// Efter en uppdatering.
  ///
  /// In sv, this message translates to:
  /// **'Nytt i {app} {version}'**
  String newsTitleVersion(String app, String version);

  /// Dialog.
  ///
  /// In sv, this message translates to:
  /// **'Ny version finns'**
  String get updateTitle;

  /// Dialog.
  ///
  /// In sv, this message translates to:
  /// **'{app} {version} finns att hämta. Ladda ner filen och öppna den för att uppdatera. Platser och inställningar finns kvar.'**
  String updateText(String app, String version);

  /// Dialog efter Nytt i 2.0.0, bara i testarnas bygge: tack för testet.
  ///
  /// In sv, this message translates to:
  /// **'Tack för att du har testat!'**
  String get testerThanksTitle;

  /// Dialog, se testerThanksTitle.
  ///
  /// In sv, this message translates to:
  /// **'Stort tack för att du har varit med och testat {app}! Nu är appen släppt för alla på GitHub och himlaweather.com, och snart finns den också i IzzyOnDroid och F-Droid.\n\nEn version för Google Play är på gång. För att bli godkänd där måste appen först testas en tid i Googles eget test, och vi blir glada om du vill vara med. Mer information kommer när det är dags.\n\nDu behöver inte göra något nu. Din app uppdateras som vanligt.'**
  String testerThanksText(String app);

  /// Ruta i testarnas bygge (en gång, och från menyn): bjuder in till Googles slutna test inför Play.
  ///
  /// In sv, this message translates to:
  /// **'Var med i Google Play-testet'**
  String get playTestTitle;

  /// Dialog, se playTestTitle. {app} = appens namn. 'Bli testare' är knappen på Googles testsida, 'Öppna' och 'Installera' knapparna i Play Butik (testarna har redan samma version, så där står Öppna); Play Butik som i telefonen.
  ///
  /// In sv, this message translates to:
  /// **'{app} ska ut på Google Play. Innan Google godkänner appen måste minst 12 personer testa den där i 14 dagar, och vi blir jätteglada om du vill vara en av dem.\n\n1. Gå med i testgruppen med det Google-konto som Play Butik på telefonen använder.\n2. Öppna testsidan och tryck Bli testare.\n3. I Play Butik står det Öppna, eftersom du redan har appen. Då är du klar. Står det Installera, tryck på det: den ersätter appen du har nu, och dina platser och inställningar finns kvar.\n\nBehåll appen i minst 14 dagar. Uppdateringarna kommer sedan via Play.\n\nNär du går med i gruppen ser vi din e-postadress, men ingen annan i gruppen gör det.'**
  String playTestText(String app);

  /// Knapp i playTestTitle-rutan: öppnar Google-gruppen.
  ///
  /// In sv, this message translates to:
  /// **'1. Gå med i testgruppen'**
  String get playTestGroup;

  /// Knapp i playTestTitle-rutan: öppnar Googles testsida.
  ///
  /// In sv, this message translates to:
  /// **'2. Bli testare'**
  String get playTestJoin;

  /// Menyrad i testarnas bygge, öppnar playTestTitle-rutan.
  ///
  /// In sv, this message translates to:
  /// **'Google Play-testet'**
  String get menuPlayTest;

  /// Undertext till menuPlayTest.
  ///
  /// In sv, this message translates to:
  /// **'Hjälp appen att bli godkänd på Play'**
  String get menuPlayTestHint;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Senare'**
  String get later;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Hämta'**
  String get download;

  /// Regnradarns ruta.
  ///
  /// In sv, this message translates to:
  /// **'Inget regn de närmaste två timmarna'**
  String get rainNoneTwoHours;

  /// Rutans rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Regnradar'**
  String get rainRadar;

  /// Rubrik utanför Norden (prognos).
  ///
  /// In sv, this message translates to:
  /// **'Regn närmaste timmarna'**
  String get rainForecastTitle;

  /// Källa och tid.
  ///
  /// In sv, this message translates to:
  /// **'Radar från MET Norway, {time}'**
  String rainRadarSource(String time);

  /// Källa och tid.
  ///
  /// In sv, this message translates to:
  /// **'Prognos från Open-Meteo i kvartssteg, {time}'**
  String rainForecastSource(String time);

  /// Utanför Norden när OPERA-radarn har satt regnet just nu: radarbildens tid och prognosens.
  ///
  /// In sv, this message translates to:
  /// **'Radarn nu från EUMETNET, {radar}. Prognos från Open-Meteo, {time}'**
  String rainObservedSource(String radar, String time);

  /// Linje i diagrammet.
  ///
  /// In sv, this message translates to:
  /// **'lätt'**
  String get rainLight;

  /// Linje i diagrammet.
  ///
  /// In sv, this message translates to:
  /// **'kraftigt'**
  String get rainHeavy;

  /// Felet på startsidan.
  ///
  /// In sv, this message translates to:
  /// **'Kunde inte hämta vädret. Dra nedåt för att försöka igen.\n\n{error}'**
  String homeError(String error);

  /// Under ortnamnet.
  ///
  /// In sv, this message translates to:
  /// **'Ingen position, visar {place}'**
  String homeNoPosition(String place);

  /// Under ortnamnet när telefonens platstjänst är avstängd. Ett tryck öppnar platsinställningarna.
  ///
  /// In sv, this message translates to:
  /// **'Platsen är avstängd i telefonen, visar {place}'**
  String homeLocationOff(String place);

  /// Raden under statusraden när platsen är avstängd i telefonen; ett tryck öppnar telefonens platsinställningar.
  ///
  /// In sv, this message translates to:
  /// **'Tryck här för att slå på platsen'**
  String get homeLocationTurnOn;

  /// Skärmläsarens etikett på raden homeLocationOff.
  ///
  /// In sv, this message translates to:
  /// **'Öppna platsinställningarna'**
  String get homeLocationSettings;

  /// Under ortnamnet.
  ///
  /// In sv, this message translates to:
  /// **'Uppdaterar…'**
  String get homeUpdating;

  /// Första start utan sparat väder: appen letar efter telefonens position (i stället för att visa Eskilstuna).
  ///
  /// In sv, this message translates to:
  /// **'Hittar din plats…'**
  String get homeFindingPlace;

  /// Under ortnamnet.
  ///
  /// In sv, this message translates to:
  /// **'Kunde inte uppdatera, visar {time}'**
  String homeUpdateFailed(String time);

  /// Under ortnamnet.
  ///
  /// In sv, this message translates to:
  /// **'Uppdaterad {time}'**
  String homeUpdated(String time);

  /// När platsen har en annan tidszon.
  ///
  /// In sv, this message translates to:
  /// **'Klockan är {time} där'**
  String homeClockThere(String time);

  /// Innan ortnamnet hittats.
  ///
  /// In sv, this message translates to:
  /// **'Din plats'**
  String get homeYourPlace;

  /// Snackbar.
  ///
  /// In sv, this message translates to:
  /// **'Det gick inte att skicka. Kolla nätet och försök igen.'**
  String get feedbackFailed;

  /// Efter Sänd.
  ///
  /// In sv, this message translates to:
  /// **'Tack för din feedback!'**
  String get feedbackThanks;

  /// Under textrutan.
  ///
  /// In sv, this message translates to:
  /// **'Appens version skickas med, inget annat.'**
  String get feedbackPrivacy;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'Sänd'**
  String get feedbackSend;

  /// Dagslistan.
  ///
  /// In sv, this message translates to:
  /// **'Idag'**
  String get today;

  /// Dagslistan.
  ///
  /// In sv, this message translates to:
  /// **'Imorgon'**
  String get tomorrow;

  /// Del av dygnet.
  ///
  /// In sv, this message translates to:
  /// **'Natt'**
  String get night;

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'{day}: {weather}, högst {high}, lägst {low}, regnrisk {rain} procent'**
  String daySpoken(
    String day,
    String weather,
    String high,
    String low,
    int rain,
  );

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'{part}: {weather}, {temp}, regnrisk {rain} procent'**
  String partSpoken(String part, String weather, String temp, int rain);

  /// SMHI:s nivå.
  ///
  /// In sv, this message translates to:
  /// **'Gul varning'**
  String get warningYellow;

  /// SMHI:s nivå.
  ///
  /// In sv, this message translates to:
  /// **'Orange varning'**
  String get warningOrange;

  /// SMHI:s nivå.
  ///
  /// In sv, this message translates to:
  /// **'Röd varning'**
  String get warningRed;

  /// Vägvädrets rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Mycket besvärligt på vägarna'**
  String get roadsSevere;

  /// Vägvädrets rubrik.
  ///
  /// In sv, this message translates to:
  /// **'Risk för halka på vägarna'**
  String get roadsSlippery;

  /// surface = "−1°".
  ///
  /// In sv, this message translates to:
  /// **'Risk för halka: vägbanan {surface}'**
  String roadsSlipperySurface(String surface);

  /// Närmaste station.
  ///
  /// In sv, this message translates to:
  /// **'Vägbanan {surface} ({station})'**
  String roadsSurface(String surface, String station);

  /// Närmaste station.
  ///
  /// In sv, this message translates to:
  /// **'Vägbanan {surface}, luften {air} ({station})'**
  String roadsSurfaceAir(String surface, String air, String station);

  /// Pollensort.
  ///
  /// In sv, this message translates to:
  /// **'Al'**
  String get pollenAlder;

  /// Pollensort.
  ///
  /// In sv, this message translates to:
  /// **'Björk'**
  String get pollenBirch;

  /// Pollensort.
  ///
  /// In sv, this message translates to:
  /// **'Gräs'**
  String get pollenGrass;

  /// Pollensort.
  ///
  /// In sv, this message translates to:
  /// **'Gråbo'**
  String get pollenMugwort;

  /// Knapp på tipset.
  ///
  /// In sv, this message translates to:
  /// **'Visa inte det här tipset igen'**
  String get tipDismiss;

  /// Fler vägsträckor.
  ///
  /// In sv, this message translates to:
  /// **'{count, plural, =1{+ 1 sträcka till} other{+ {count} sträckor till}}'**
  String roadsMore(int count);

  /// Under vägsträckorna i bladet.
  ///
  /// In sv, this message translates to:
  /// **'Källa: Trafikverket'**
  String get roadsSource;

  /// Källan under väglaget i Finland (Fintraffics Digitraffic); licensen CC BY 4.0 kräver den.
  ///
  /// In sv, this message translates to:
  /// **'Källa: Fintraffic / digitraffic.fi, licens CC BY 4.0'**
  String get roadsSourceFintraffic;

  /// Källan under vägvädret i Danmark (Vejdirektoratets stationer); licensen CC BY 4.0 och villkoren kräver den, och raden länkar till vd.dk.
  ///
  /// In sv, this message translates to:
  /// **'Källa: Vejdirektoratet (vd.dk), licens CC BY 4.0'**
  String get roadsSourceVejdirektoratet;

  /// Källan under vägvädret i Norge (Statens vegvesens stationer); Norsk lisens for offentlige data (NLOD) kräver att Statens vegvesen anges.
  ///
  /// In sv, this message translates to:
  /// **'Källa: Statens vegvesen, licens NLOD'**
  String get roadsSourceVegvesen;

  /// Rubriken när en station själv ser halka på vägbanan (Vejdirektoratets stationer i Danmark). state = vägbanans tillstånd med stor bokstav (roadIce, roadPartlyIcy, roadSnow, roadSlush eller roadHoarFrost: "Is", "Snömodd" …), station = stationens namn ("Hundested").
  ///
  /// In sv, this message translates to:
  /// **'{state} på vägbanan ({station})'**
  String roadsObserved(String state, String station);

  /// Raden för en vägsträcka när Trafikverket säger "Besvärligt (risk för)" men inte varför.
  ///
  /// In sv, this message translates to:
  /// **'Risk för besvärligt väglag'**
  String get roadsRiskLine;

  /// Raden för en vägsträcka med Trafikverkets "Mycket besvärligt".
  ///
  /// In sv, this message translates to:
  /// **'Mycket besvärligt väglag'**
  String get roadsVeryDifficultLine;

  /// När Trafikverket satte väglaget, sist på raden. when = today, yesterday eller other; time = klockslaget, day = veckodagen.
  ///
  /// In sv, this message translates to:
  /// **'{when, select, today{sedan {time}} yesterday{sedan igår {time}} other{sedan {day} {time}}}'**
  String roadsSince(String when, String time, String day);

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'kilometer i timmen'**
  String get kmhSpoken;

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'meter per sekund'**
  String get msSpoken;

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'Klockan {hour}, {temp}, regnrisk {rain} procent, vind {wind}'**
  String hourSpoken(int hour, String temp, int rain, String wind);

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'Klockan {hour}, {temp}, {mm} millimeter, regnrisk {rain} procent, vind {wind}'**
  String hourSpokenRain(
    int hour,
    String temp,
    String mm,
    int rain,
    String wind,
  );

  /// Skärmläsaren: en temperatur med rätt böjning (1 grad, 2 grader). count är beloppet utan tecken, value talet som det läses.
  ///
  /// In sv, this message translates to:
  /// **'{count, plural, =1{{value} grad} other{{value} grader}}'**
  String degreesSpoken(int count, String value);

  /// Väderstreck, en bokstav.
  ///
  /// In sv, this message translates to:
  /// **'N'**
  String get compassNorth;

  /// Väderstreck, en bokstav.
  ///
  /// In sv, this message translates to:
  /// **'Ö'**
  String get compassEast;

  /// Väderstreck, en bokstav.
  ///
  /// In sv, this message translates to:
  /// **'S'**
  String get compassSouth;

  /// Väderstreck, en bokstav.
  ///
  /// In sv, this message translates to:
  /// **'V'**
  String get compassWest;

  /// Appens namn: "Himla" är varumärket och är samma på alla språk, bara ordet för väder översätts (beslutat 2026-11-01). Samma namn som app_name i Androids res/values-<språk>/strings.xml.
  ///
  /// In sv, this message translates to:
  /// **'Himla Väder'**
  String get appName;

  /// Inom en dryg timme.
  ///
  /// In sv, this message translates to:
  /// **'inom kort'**
  String get whenSoon;

  /// Blåsigt nu.
  ///
  /// In sv, this message translates to:
  /// **'nu'**
  String get whenNow;

  /// Klockan 0.
  ///
  /// In sv, this message translates to:
  /// **'runt midnatt'**
  String get whenMidnight;

  /// Klockan 1–5 natten som kommer. time = clockHour.
  ///
  /// In sv, this message translates to:
  /// **'inatt runt kl. {time}'**
  String whenNight(String time);

  /// Senare idag; part = early (kl. 6–8), morning, afternoon eller evening. time = clockHour.
  ///
  /// In sv, this message translates to:
  /// **'{part, select, early{på morgonen} morning{i förmiddag} afternoon{i eftermiddag} other{ikväll}} runt kl. {time}'**
  String whenToday(String part, String time);

  /// Imorgon; part = early (kl. 6–8, "bitti"), morning, afternoon eller evening. time = clockHour.
  ///
  /// In sv, this message translates to:
  /// **'imorgon {part, select, early{bitti} morning{förmiddag} afternoon{eftermiddag} other{kväll}} runt kl. {time}'**
  String whenTomorrow(String part, String time);

  /// Längre fram.
  ///
  /// In sv, this message translates to:
  /// **'om {days} dagar'**
  String whenInDays(int days);

  /// Regnradarn: inom fem minuter.
  ///
  /// In sv, this message translates to:
  /// **'strax'**
  String get radarSoon;

  /// Regnradarn.
  ///
  /// In sv, this message translates to:
  /// **'om ca {minutes} min'**
  String radarInMinutes(int minutes);

  /// Regnradarn, klockslag 15:20.
  ///
  /// In sv, this message translates to:
  /// **'runt kl. {time}'**
  String radarAt(String time);

  /// kind = snow eller rain.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Snöigt} other{Regnigt}} resten av dygnet.'**
  String sumRestOfDay(String kind);

  /// when = en tid (whenToday …).
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Det snöar} other{Det regnar}} nu, men det blir uppehåll {when}.'**
  String sumNowUntil(String kind, String when);

  /// Radarn ser nederbörd hela fönstret.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Det snöar} other{Det regnar}} nu och ett par timmar framåt.'**
  String sumNowHours(String kind);

  /// when = en tid.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Snön} other{Regnet}} kommer {when}.'**
  String sumComes(String kind, String when);

  /// Med mängden.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Snön} other{Regnet}} kommer {when}, runt {mm} mm.'**
  String sumComesAmount(String kind, String when, int mm);

  /// Radarn torr, modellerna senare.
  ///
  /// In sv, this message translates to:
  /// **'Uppehåll de närmaste timmarna, men {kind, select, snow{snön} other{regnet}} kommer {when}.'**
  String sumDryThen(String kind, String when);

  /// På dagen (före 15) när det inte regnar förrän på kvällen eller natten: hela dagen är torr, inte bara de närmaste timmarna.
  ///
  /// In sv, this message translates to:
  /// **'Uppehåll hela dagen, men {kind, select, snow{snön} other{regnet}} kommer {when}.'**
  String sumDryDayThen(String kind, String when);

  /// Som sumComes, men osäkert (under 40 %) och under 1 mm.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Lite snö} other{Lite regn}} kan komma {when}.'**
  String sumMaybe(String kind, String when);

  /// Som sumDryThen, men osäkert (under 40 %) och under 1 mm.
  ///
  /// In sv, this message translates to:
  /// **'Uppehåll de närmaste timmarna, men {kind, select, snow{lite snö} other{lite regn}} kan komma {when}.'**
  String sumDryMaybe(String kind, String when);

  /// Som sumDryDayThen, men osäkert (under 40 %) och under 1 mm.
  ///
  /// In sv, this message translates to:
  /// **'Uppehåll hela dagen, men {kind, select, snow{lite snö} other{lite regn}} kan komma {when}.'**
  String sumDryDayMaybe(String kind, String when);

  /// Som sumMore, men osäkert (under 40 %) och under 1 mm.
  ///
  /// In sv, this message translates to:
  /// **'Lite mer {kind, select, snow{snö} other{regn}} kan komma {when}.'**
  String sumMoreMaybe(String kind, String when);

  /// Efter radarns mening.
  ///
  /// In sv, this message translates to:
  /// **'Mer {kind, select, snow{snö} other{regn}} {when}.'**
  String sumMore(String kind, String when);

  /// Uppehåll, klart, kväll/natt.
  ///
  /// In sv, this message translates to:
  /// **'Torrt och stjärnklart.'**
  String get sumDryStarry;

  /// Uppehåll, klart, dag.
  ///
  /// In sv, this message translates to:
  /// **'Sol och uppehåll.'**
  String get sumDrySunny;

  /// Uppehåll, halvklart.
  ///
  /// In sv, this message translates to:
  /// **'Växlande moln och uppehåll.'**
  String get sumDryPartly;

  /// Radarn torr men närmaste station mätte nederbörd senaste timmen (lätt snö syns dåligt på radarn), inget mer väntas: inte "torrt".
  ///
  /// In sv, this message translates to:
  /// **'Uppehåll efter {kind, select, snow{snön, några flingor kan dröja sig kvar} other{regnet, några droppar kan komma}}.'**
  String sumJustWet(String kind);

  /// Radarn torr men närmaste stationens väderkod säger att det faller lätt nederbörd nu (radarn ser den inte), inget mer väntas.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Lätt snöfall i närheten, några flingor kan komma hit också} sleet{Lätt snöblandat regn i närheten, lite kan komma hit också} other{Lätt regn i närheten, några droppar kan komma hit också}}.'**
  String sumFallingNear(String kind);

  /// Uppehåll, mulet.
  ///
  /// In sv, this message translates to:
  /// **'Grått men torrt.'**
  String get sumDryGrey;

  /// Uppehåll, mulet nu men klart om några timmar (sky: night/day för den klara timmen).
  ///
  /// In sv, this message translates to:
  /// **'Mulet nu, men torrt och {sky, select, night{stjärnklart} other{soligt}} {when}.'**
  String sumDryClearing(String sky, String when);

  /// Uppehåll, klart nu men mulet om några timmar (sky: night/day just nu).
  ///
  /// In sv, this message translates to:
  /// **'{sky, select, night{Stjärnklart} other{Sol}} nu, men det mulnar på {when}.'**
  String sumDryClouding(String sky, String when);

  /// Inte en text som visas: ordstammar för väder i sammanfattningen, grupper skilda med ; och alternativ i samma grupp med |. Tipset hoppas över när det nämner samma väder vid samma tid som första meningen.
  ///
  /// In sv, this message translates to:
  /// **'regn;snö;skur;dugg'**
  String get repeatWeather;

  /// Inte en text som visas: tider, grupper med ; och alternativ med | ("evening|tonight" är samma kväll).
  ///
  /// In sv, this message translates to:
  /// **'kväll;natt;morgon;idag'**
  String get repeatTimes;

  /// Inte en text som visas: frasen i sumRestOfDay, räknas som alla tider.
  ///
  /// In sv, this message translates to:
  /// **'resten av dygnet'**
  String get repeatAllDay;

  /// Inte en text som visas: ord för uppehåll; satsen från ordet till nästa komma eller punkt säger när det slutar och räknas inte.
  ///
  /// In sv, this message translates to:
  /// **'uppehåll'**
  String get repeatPause;

  /// Regnkväll; nämner inte regnet (första meningen har sagt det).
  ///
  /// In sv, this message translates to:
  /// **'Perfekt kväll för en riktigt bra film.'**
  String get tipCozy1;

  /// Regnkväll.
  ///
  /// In sv, this message translates to:
  /// **'En god bok i soffan passar fint ikväll.'**
  String get tipCozy2;

  /// Regnkväll.
  ///
  /// In sv, this message translates to:
  /// **'Inneväder ikväll, kanske dags för ett trevligt spel?'**
  String get tipCozy3;

  /// Regnkväll.
  ///
  /// In sv, this message translates to:
  /// **'Bra kväll att laga något gott som får puttra länge.'**
  String get tipCozy4;

  /// Regnkväll.
  ///
  /// In sv, this message translates to:
  /// **'Soffan och en film med lite popcorn kanske?'**
  String get tipCozy5;

  /// Regnkväll april–september.
  ///
  /// In sv, this message translates to:
  /// **'Trädgården får vatten ikväll, så du kan ta det lugnt.'**
  String get tipGardenEvening;

  /// Snökväll; nämner inte snön.
  ///
  /// In sv, this message translates to:
  /// **'Perfekt kväll för en kopp varm choklad.'**
  String get tipSnowEvening1;

  /// Snökväll.
  ///
  /// In sv, this message translates to:
  /// **'Tänd ett ljus ikväll och njut av utsikten genom fönstret.'**
  String get tipSnowEvening2;

  /// Snökväll.
  ///
  /// In sv, this message translates to:
  /// **'En fin kväll för en filt och en bra serie.'**
  String get tipSnowEvening3;

  /// Snökväll.
  ///
  /// In sv, this message translates to:
  /// **'Mysigt inne och vackert ute ikväll.'**
  String get tipSnowEvening4;

  /// Snökväll.
  ///
  /// In sv, this message translates to:
  /// **'Dags för en snögubbe imorgon?'**
  String get tipSnowEvening5;

  /// Snökväll från första advent till nyår.
  ///
  /// In sv, this message translates to:
  /// **'Kanske dags för glögg och pepparkakor ikväll?'**
  String get tipAdventEvening;

  /// Kort form dagarna efter.
  ///
  /// In sv, this message translates to:
  /// **'Regn ikväll igen.'**
  String get tipRainAgain1;

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Regnet fortsätter ikväll.'**
  String get tipRainAgain2;

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Snö ikväll igen.'**
  String get tipSnowAgain1;

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Mer snö ikväll.'**
  String get tipSnowAgain2;

  /// Snö på dagen.
  ///
  /// In sv, this message translates to:
  /// **'Vantväder på gång.'**
  String get tipMittens;

  /// Mild snö på dagen (över -1°), paraplyet passar inte.
  ///
  /// In sv, this message translates to:
  /// **'Snö på gång, mössan är bra att ha.'**
  String get tipBeanie;

  /// Snö på dagen, varierar med tipMittens (en per dag).
  ///
  /// In sv, this message translates to:
  /// **'Snö på gång, plocka fram vantarna.'**
  String get tipMittens2;

  /// Bara när snön är säker och håller på flera timmar (användarens önskan 2026-12-12).
  ///
  /// In sv, this message translates to:
  /// **'Snön är på väg, halsduk och vantar passar bra.'**
  String get tipMittens3;

  /// Snö på dagen, varierar med tipMittens.
  ///
  /// In sv, this message translates to:
  /// **'Dags för vantarna, det blir snö.'**
  String get tipMittens4;

  /// Runt en decimeter snö eller mer, kallt nog (runt -2 eller kallare) för att inte bli slask.
  ///
  /// In sv, this message translates to:
  /// **'Mycket snö på gång, ta fram kängorna.'**
  String get tipBoots;

  /// Snöar redan (timmen som pågår): tipMittens utan "på gång".
  ///
  /// In sv, this message translates to:
  /// **'Vantväder idag.'**
  String get tipMittensNow1;

  /// Snöar redan: tipMittens2 utan "på gång".
  ///
  /// In sv, this message translates to:
  /// **'Plocka fram vantarna idag.'**
  String get tipMittensNow2;

  /// Snöar redan, och snön är säker i flera timmar: tipMittens3.
  ///
  /// In sv, this message translates to:
  /// **'Halsduk och vantar passar bra idag.'**
  String get tipMittensNow3;

  /// Snöar redan: tipMittens4 utan "det blir snö".
  ///
  /// In sv, this message translates to:
  /// **'Dags för vantarna.'**
  String get tipMittensNow4;

  /// Snöar redan, mild snö (över -1°): tipBeanie utan "på gång".
  ///
  /// In sv, this message translates to:
  /// **'Mössan är bra att ha idag.'**
  String get tipBeanieNow;

  /// Minst 5 minus; day = today eller tomorrow.
  ///
  /// In sv, this message translates to:
  /// **'Kallt {day, select, tomorrow{imorgon} other{idag}}, glöm inte mössan!'**
  String tipCold1(String day);

  /// Minst 5 minus.
  ///
  /// In sv, this message translates to:
  /// **'Brrr, halsduksväder {day, select, tomorrow{imorgon} other{idag}}.'**
  String tipCold2(String day);

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Kallt {day, select, tomorrow{imorgon} other{idag}} igen.'**
  String tipColdAgain1(String day);

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Fortsatt kallt {day, select, tomorrow{imorgon} other{idag}}.'**
  String tipColdAgain2(String day);

  /// Minst 25°.
  ///
  /// In sv, this message translates to:
  /// **'Riktigt varmt {day, select, tomorrow{imorgon} other{idag}}, glöm inte vattenflaskan!'**
  String tipHot1(String day);

  /// Minst 25°.
  ///
  /// In sv, this message translates to:
  /// **'Sommarvärme {day, select, tomorrow{imorgon} other{idag}}, perfekt för ett dopp?'**
  String tipHot2(String day);

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Varmt {day, select, tomorrow{imorgon} other{idag}} igen.'**
  String tipHotAgain1(String day);

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Fortsatt sommarvärme {day, select, tomorrow{imorgon} other{idag}}.'**
  String tipHotAgain2(String day);

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Soligt och varmt {day, select, tomorrow{imorgon} other{idag}} igen.'**
  String tipSunnyAgain1(String day);

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Fortsatt härligt väder {day, select, tomorrow{imorgon} other{idag}}.'**
  String tipSunnyAgain2(String day);

  /// Minst 30°.
  ///
  /// In sv, this message translates to:
  /// **'Mycket varmt {day, select, tomorrow{imorgon} other{idag}}, upp till {temp}°. Drick ordentligt och sök skugga när solen är som starkast.'**
  String tipHeat(String day, int temp);

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Fortsatt mycket varmt {day, select, tomorrow{imorgon} other{idag}}, upp till {temp}°.'**
  String tipHeatAgain(String day, int temp);

  /// Efter midnatt.
  ///
  /// In sv, this message translates to:
  /// **'Frost på morgonen, så skrapan kan behövas.'**
  String get tipFrostMorning;

  /// Före midnatt.
  ///
  /// In sv, this message translates to:
  /// **'Frost inatt, så skrapan kan behövas imorgon bitti.'**
  String get tipFrostTonight;

  /// gusts = "15 m/s"; when = whenNow eller en tid.
  ///
  /// In sv, this message translates to:
  /// **'Blåsigt {when} med byar upp till {gusts}, håll i mössan.'**
  String tipWindy(String when, String gusts);

  /// Byarna bara på natten (00–05): de flesta sover. when = en tid ("inatt runt kl. 3").
  ///
  /// In sv, this message translates to:
  /// **'Blåsigt {when} med byar upp till {gusts}, håll i mössan om du är ute då.'**
  String tipWindyNight(String when, String gusts);

  /// Kort form.
  ///
  /// In sv, this message translates to:
  /// **'Blåsigt igen, byar upp till {gusts}.'**
  String tipWindyAgain(String gusts);

  /// Regn på dagen.
  ///
  /// In sv, this message translates to:
  /// **'Paraplyet är en bra följeslagare idag.'**
  String get tipUmbrellaToday;

  /// Regn imorgon på dagen.
  ///
  /// In sv, this message translates to:
  /// **'Lägg fram paraplyet till imorgon.'**
  String get tipUmbrellaTomorrow;

  /// Regn kl. 6–8 idag.
  ///
  /// In sv, this message translates to:
  /// **'Paraplyet kan behövas på morgonen.'**
  String get tipUmbrellaMorning;

  /// Regn kl. 6–8 imorgon.
  ///
  /// In sv, this message translates to:
  /// **'Lägg fram paraplyet till imorgon bitti.'**
  String get tipUmbrellaTomorrowMorning;

  /// Regn på natten.
  ///
  /// In sv, this message translates to:
  /// **'Det mesta faller medan du sover.'**
  String get tipWhileYouSleep;

  /// Sol och minst 18°.
  ///
  /// In sv, this message translates to:
  /// **'{day, select, tomorrow{Härligt väder imorgon, passa på att vara ute!} other{Härligt väder, passa på att vara ute!}}'**
  String tipLovely(String day);

  /// Sol.
  ///
  /// In sv, this message translates to:
  /// **'{day, select, tomorrow{Klar och frisk luft imorgon, fint promenadväder.} other{Klar och frisk luft, fint promenadväder.}}'**
  String tipFreshAir(String day);

  /// Regnradarn; samma som nc_light_rain i Android.
  ///
  /// In sv, this message translates to:
  /// **'Lätt regn'**
  String get ncLightRain;

  /// Regnradarn.
  ///
  /// In sv, this message translates to:
  /// **'Regn'**
  String get ncRain;

  /// Regnradarn.
  ///
  /// In sv, this message translates to:
  /// **'Kraftigt regn'**
  String get ncHeavyRain;

  /// Regnradarn.
  ///
  /// In sv, this message translates to:
  /// **'Lätt snöblandat regn'**
  String get ncLightSleet;

  /// Regnradarn.
  ///
  /// In sv, this message translates to:
  /// **'Snöblandat regn'**
  String get ncSleet;

  /// Regnradarn.
  ///
  /// In sv, this message translates to:
  /// **'Lätt snöfall'**
  String get ncLightSnow;

  /// Regnradarn.
  ///
  /// In sv, this message translates to:
  /// **'Snöfall'**
  String get ncSnow;

  /// Regnradarn.
  ///
  /// In sv, this message translates to:
  /// **'Kraftigt snöfall'**
  String get ncHeavySnow;

  /// word = ncRain …
  ///
  /// In sv, this message translates to:
  /// **'{word} nu, ser ut att hålla i sig'**
  String ncNowLasting(String word);

  /// kind = snow, sleet eller rain.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Snöfallet} sleet{Det snöblandade regnet} other{Regnet}} slutar strax'**
  String ncStopsSoon(String kind);

  /// at = ncInMinutes eller ncAround.
  ///
  /// In sv, this message translates to:
  /// **'{word} nu, uppehåll {at}'**
  String ncNowStops(String word, String at);

  /// Radarrutan när nederbörden kommer tillbaka efter uppehållet inom radarns fönster, samma ord som notisens nc_but_more_rain/snow; snöblandat räknas som regn där också: text = meningen om det första ("Lätt snöfall nu, uppehåll om 20 min"), at = ncInMinutes eller ncAround.
  ///
  /// In sv, this message translates to:
  /// **'{text}, men nytt {kind, select, snow{snöfall} other{regn}} {at}'**
  String ncMore(String text, String kind, String at);

  /// when = ncSoon, ncInMinutes eller ncAround.
  ///
  /// In sv, this message translates to:
  /// **'{word} {when}, verkar ihållande'**
  String ncLasting(String word, String when);

  /// Högst 30 min.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, snow{Kortare snöby} sleet{Kort snöblandad skur} other{Kortare skur}} {when}, varar ca {minutes} min'**
  String ncShower(String kind, String when, int minutes);

  /// Under en timme.
  ///
  /// In sv, this message translates to:
  /// **'{word} {when}, varar ca {minutes} min'**
  String ncLasts(String word, String when, int minutes);

  /// En timme eller mer.
  ///
  /// In sv, this message translates to:
  /// **'{word} {when}, varar till runt {time}'**
  String ncLastsUntil(String word, String when, String time);

  /// Inom fem minuter.
  ///
  /// In sv, this message translates to:
  /// **'strax'**
  String get ncSoon;

  /// Inom en timme.
  ///
  /// In sv, this message translates to:
  /// **'om {minutes} min'**
  String ncInMinutes(int minutes);

  /// Klockslag.
  ///
  /// In sv, this message translates to:
  /// **'runt {time}'**
  String ncAround(String time);

  /// Timmen i "kl. 15" / "15:00" (sammanfattningen); samma som clock_hour i Android. Ändras för 12/24 h.
  ///
  /// In sv, this message translates to:
  /// **'{hour}'**
  String clockHour(int hour);

  /// Inne i en mening (varningens tid).
  ///
  /// In sv, this message translates to:
  /// **'idag'**
  String get dayToday;

  /// Inne i en mening (varningens tid).
  ///
  /// In sv, this message translates to:
  /// **'imorgon'**
  String get dayTomorrow;

  /// Veckodagen inne i en mening (varningens tid, däcktipset, väglaget): day = veckodagen, "måndag". Spanskan lägger till artikeln: "el lunes".
  ///
  /// In sv, this message translates to:
  /// **'{day}'**
  String weekdayInSentence(String day);

  /// Varningens tid; samma som warn_until_further i Android.
  ///
  /// In sv, this message translates to:
  /// **'Gäller tills vidare'**
  String get warnUntilFurther;

  /// time = "18:00" eller warnDayTime.
  ///
  /// In sv, this message translates to:
  /// **'Gäller nu till {time}'**
  String warnNowUntil(String time);

  /// from = warnDayTime.
  ///
  /// In sv, this message translates to:
  /// **'Från {from}'**
  String warnFrom(String from);

  /// day = dayToday, dayTomorrow eller veckodagen.
  ///
  /// In sv, this message translates to:
  /// **'{day} {time}'**
  String warnDayTime(String day, String time);

  /// Samma dag: "Imorgon 09:00–18:00".
  ///
  /// In sv, this message translates to:
  /// **'{from}–{to}'**
  String warnRangeSameDay(String from, String to);

  /// Under tiden i varningsrutan när samma varning gäller igen efter ett uppehåll (ihopslagna dygn, FMI): "Igen tisdag 00:00 – torsdag 00:00". time är warnRange, eller bara dag och tid.
  ///
  /// In sv, this message translates to:
  /// **'Igen {time}'**
  String warnAgain(String time);

  /// Olika dagar.
  ///
  /// In sv, this message translates to:
  /// **'{from} – {to}'**
  String warnRange(String from, String to);

  /// När i däcktipset. when = tonight (inatt), thisEvening, today, tomorrowMorning, tomorrowEvening, tomorrow, morning/evening/other = veckodagen day (morgon, kväll, dagtid). Morgon = före 10, kväll = från 18.
  ///
  /// In sv, this message translates to:
  /// **'{when, select, tonight{inatt} thisEvening{ikväll} today{idag} tomorrowMorning{imorgon bitti} tomorrowEvening{imorgon kväll} tomorrow{imorgon} morning{{day} morgon} evening{{day} kväll} other{{day}}}'**
  String tipWhen(String when, String day);

  /// what = snow, risk (dagslistans lägsta visar 0°) eller frost (−1° eller kallare); when = tipWhen. Reglerna följer (tipTyreRulesWinter).
  ///
  /// In sv, this message translates to:
  /// **'{what, select, snow{Snö} risk{Risk för minusgrader} other{Minusgrader}} {when}, dags att byta till vinterdäck?'**
  String tipWinterTyres(String what, String when);

  /// Reglerna följer (tipTyreRulesSummer).
  ///
  /// In sv, this message translates to:
  /// **'Inga frostnätter i sikte, dags för sommardäcken?'**
  String get tipSummerTyres;

  /// Vinterdäckens regler där man är (efter tipWinterTyres); region som setTyresHint.
  ///
  /// In sv, this message translates to:
  /// **'{region, select, se{Dubbdäck är tillåtna från 1 oktober, och vinterdäck krävs 1 december–31 mars när det är vinterväglag.} no{Från 1 november är dubbdäck tillåtna, och däcken ska ha minst 3 mm mönster.} noNorth{Från 16 oktober är dubbdäck tillåtna, och däcken ska ha minst 3 mm mönster.} dk{Från 1 november är dubbdäck tillåtna. Vinterdäck krävs inte, men däcken får inte vara uppenbart olämpliga för väglaget.} fi{Från 1 november krävs vinterdäck när vädret eller väglaget kräver det, och dubbdäck är tillåtna.} other{}}'**
  String tipTyreRulesWinter(String region);

  /// Dubbdäckens regler på våren där man är (efter tipSummerTyres); region som setTyresHint.
  ///
  /// In sv, this message translates to:
  /// **'{region, select, se{Från 16 april ska dubbdäcken vara av, om det inte är vinterväglag.} no{Från måndagen efter annandag påsk ska dubbdäcken vara av, om inte väglaget kräver dem.} noNorth{Från 1 maj ska dubbdäcken vara av, om inte väglaget kräver dem.} dk{Från 16 april ska dubbdäcken vara av.} fi{Från 1 april ska dubbdäcken vara av, om inte vädret eller väglaget kräver dem.} other{}}'**
  String tipTyreRulesSummer(String region);

  /// Trädgård, feb–apr.
  ///
  /// In sv, this message translates to:
  /// **'Bra dag att beskära äppelträden: torrt och ingen kraftig frost. Vårvintern passar unga träd som ska få form.'**
  String get tipPruneSpring;

  /// Trädgård, jul–sep.
  ///
  /// In sv, this message translates to:
  /// **'Bra dag för sommarbeskärning av äppelträden: torrt väder. Juli–september dämpar växten hos äldre träd.'**
  String get tipPruneSummer;

  /// temp = "−1°".
  ///
  /// In sv, this message translates to:
  /// **'Frostrisk inatt, ner mot {temp}: täck över eller ta in känsliga plantor.'**
  String tipFrostPlants(String temp);

  /// Norrsken.
  ///
  /// In sv, this message translates to:
  /// **'Chans till norrsken inatt: klart väder och hög norrskensaktivitet (Kp {kp}). Titta mot norr, bort från gatlyktorna.'**
  String tipAurora(int kp);

  /// Svamp.
  ///
  /// In sv, this message translates to:
  /// **'Bra svampväder: {mm} mm regn de senaste dagarna och milt framöver. Svampen brukar komma några dagar efter regnet.'**
  String tipMushrooms(int mm);

  /// Julafton.
  ///
  /// In sv, this message translates to:
  /// **'God Jul!'**
  String get calChristmasEve;

  /// Juldagen.
  ///
  /// In sv, this message translates to:
  /// **'God Jul! Juldagen idag'**
  String get calChristmasDay;

  /// Nyårsafton.
  ///
  /// In sv, this message translates to:
  /// **'Nyårsafton, Gott Nytt År!'**
  String get calNewYearsEve;

  /// Nyårsdagen.
  ///
  /// In sv, this message translates to:
  /// **'Gott Nytt År!'**
  String get calNewYear;

  /// 13 december.
  ///
  /// In sv, this message translates to:
  /// **'Glad Lucia!'**
  String get calLucia;

  /// n = 1–4.
  ///
  /// In sv, this message translates to:
  /// **'{n, select, 1{Första} 2{Andra} 3{Tredje} other{Fjärde}} advent'**
  String calAdvent(String n);

  /// Påskafton och påskdagen.
  ///
  /// In sv, this message translates to:
  /// **'Glad Påsk!'**
  String get calEaster;

  /// Sverige och Finland (laskiaistiistai), påskdagen − 47. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Fettisdagen, dags för semla!} other{Fettisdagen i Sverige och Finland, dags för semla!}}'**
  String calShroveTuesday(String here);

  /// Sverige och Finland (juhannusaatto): fredagen 19–25 juni. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Glad Midsommar!} other{Midsommarafton i Sverige och Finland}}'**
  String calMidsummer(String here);

  /// 6 juni. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Sveriges nationaldag} other{Sveriges nationaldag}}'**
  String calNationalDaySe(String here);

  /// Sverige, 30 april. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Valborg, vårbrasorna tänds ikväll} other{Valborg i Sverige, vårbrasorna tänds ikväll}}'**
  String calWalpurgis(String here);

  /// 14 februari.
  ///
  /// In sv, this message translates to:
  /// **'Alla hjärtans dag'**
  String get calValentine;

  /// Sverige och Norge, 25 mars (temadag). here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Våffeldagen} other{Våffeldagen i Sverige och Norge}}'**
  String calWaffle(String here);

  /// Sverige och Finland, 4 oktober (temadag). here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Kanelbullens dag} other{Kanelbullens dag i Sverige och Finland}}'**
  String calCinnamonBun(String here);

  /// Sverige: sista söndagen i maj. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Mors dag} other{Mors dag i Sverige}}'**
  String calMothersDaySe(String here);

  /// Sverige, Norge och Finland: andra söndagen i november. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Fars dag} other{Fars dag i Sverige, Norge och Finland}}'**
  String calFathersDay(String here);

  /// Sverige och Finland: lördagen 31 oktober–6 november. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Alla helgons dag} other{Alla helgons dag i Sverige och Finland}}'**
  String calAllSaints(String here);

  /// 17 maj. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Norges nationaldag, grattis Norge!} other{Norges nationaldag}}'**
  String calNationalDayNo(String here);

  /// 5 juni: grundlovsdag, också fars dag i Danmark. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Grundlovsdag och fars dag} other{Grundlovsdag och fars dag i Danmark}}'**
  String calNationalDayDk(String here);

  /// 6 december. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Finlands självständighetsdag} other{Finlands självständighetsdag}}'**
  String calIndependenceDayFi(String here);

  /// Norge och Danmark, fastlagssöndagen (påskdagen − 49). here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Fastlagssöndagen, dags för fastlagsbulle!} other{Fastlagssöndagen i Norge och Danmark}}'**
  String calFastelavn(String here);

  /// Norge och Danmark: 23 juni. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Sankthansafton, brasorna tänds ikväll} other{Sankthansafton i Norge och Danmark}}'**
  String calStHans(String here);

  /// Finland, 30 april. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Vappenafton, glad vappen!} other{Vappenafton i Finland}}'**
  String calVappuEve(String here);

  /// Finland, 1 maj. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Glad vappen!} other{Vappen i Finland}}'**
  String calVappu(String here);

  /// Finland, 5 februari. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Runebergsdagen, dags för runebergstårta!} other{Runebergsdagen i Finland, dags för runebergstårta!}}'**
  String calRuneberg(String here);

  /// Danmark, 10 november. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Mårtensafton, dags för stekt anka!} other{Mårtensafton i Danmark, dags för stekt anka!}}'**
  String calMortensaften(String here);

  /// Norge: andra söndagen i februari. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Mors dag} other{Mors dag i Norge}}'**
  String calMothersDayNo(String here);

  /// Danmark och Finland: andra söndagen i maj. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Mors dag} other{Mors dag i Danmark och Finland}}'**
  String calMothersDayDkFi(String here);

  /// Norge och Danmark: första söndagen i november. here = yes när dagen hör till landet där man är, annars no (texten säger då landet).
  ///
  /// In sv, this message translates to:
  /// **'{here, select, yes{Alla helgons dag} other{Alla helgons dag i Norge och Danmark}}'**
  String calAllSaintsNoDk(String here);

  /// Natten mot sista söndagen i mars.
  ///
  /// In sv, this message translates to:
  /// **'Sommartid inatt, klockan ställs fram en timme'**
  String get calSummerTime;

  /// Natten mot sista söndagen i oktober.
  ///
  /// In sv, this message translates to:
  /// **'Vintertid inatt, klockan ställs tillbaka en timme'**
  String get calWinterTime;

  /// kind = total eller partial; when = night, evening eller day.
  ///
  /// In sv, this message translates to:
  /// **'{kind, select, total{Total månförmörkelse} other{Delvis månförmörkelse}} {when, select, evening{ikväll} day{idag} other{inatt}}, som störst {time}'**
  String skyLunarEclipse(String kind, String when, String time);

  /// Solförmörkelse.
  ///
  /// In sv, this message translates to:
  /// **'Solförmörkelse idag: {percent} % av solen täcks, som mest {time}'**
  String skySolarEclipse(int percent, String time);

  /// name = meteor*; sky = clear, some, cloudy eller unknown.
  ///
  /// In sv, this message translates to:
  /// **'{name} inatt: stjärnfall{sky, select, clear{, och det blir klart} some{, med lite moln} cloudy{, men det ser molnigt ut} other{}}'**
  String skyMeteors(String name, String sky);

  /// Meteorregn.
  ///
  /// In sv, this message translates to:
  /// **'Kvadrantiderna'**
  String get meteorQuadrantids;

  /// Meteorregn.
  ///
  /// In sv, this message translates to:
  /// **'Lyriderna'**
  String get meteorLyrids;

  /// Meteorregn.
  ///
  /// In sv, this message translates to:
  /// **'Perseiderna'**
  String get meteorPerseids;

  /// Meteorregn.
  ///
  /// In sv, this message translates to:
  /// **'Orioniderna'**
  String get meteorOrionids;

  /// Meteorregn.
  ///
  /// In sv, this message translates to:
  /// **'Leoniderna'**
  String get meteorLeonids;

  /// Meteorregn.
  ///
  /// In sv, this message translates to:
  /// **'Geminiderna'**
  String get meteorGeminids;

  /// Dagjämning.
  ///
  /// In sv, this message translates to:
  /// **'Vårdagjämning, dag och natt är lika långa'**
  String get skySpringEquinox;

  /// Dagjämning.
  ///
  /// In sv, this message translates to:
  /// **'Höstdagjämning, dag och natt är lika långa'**
  String get skyAutumnEquinox;

  /// Solstånd.
  ///
  /// In sv, this message translates to:
  /// **'Vintersolstånd, nu blir dagarna längre'**
  String get skyWinterSolstice;

  /// Solstånd.
  ///
  /// In sv, this message translates to:
  /// **'Sommarsolstånd, årets längsta dag'**
  String get skySummerSolstice;

  /// Dagens extra.
  ///
  /// In sv, this message translates to:
  /// **'Fullmåne idag'**
  String get moonFullToday;

  /// Dagens extra.
  ///
  /// In sv, this message translates to:
  /// **'Nymåne idag'**
  String get moonNewToday;

  /// Dagens extra.
  ///
  /// In sv, this message translates to:
  /// **'Supermåne idag, fullmånen är extra nära'**
  String get moonSuperToday;

  /// SMHI: högsommardag minst 30°.
  ///
  /// In sv, this message translates to:
  /// **'Årets första högsommardag, upp mot {temp}'**
  String recFirstHotDay(String temp);

  /// SMHI: sommardag minst 25°.
  ///
  /// In sv, this message translates to:
  /// **'Årets första sommardag, upp mot {temp}'**
  String recFirstSummerDay(String temp);

  /// Juli–augusti.
  ///
  /// In sv, this message translates to:
  /// **'Årets varmaste dag hittills, upp mot {temp}'**
  String recWarmestDay(String temp);

  /// Minst 20° hela natten.
  ///
  /// In sv, this message translates to:
  /// **'Tropisk natt inatt, över 20° hela natten'**
  String get recTropicalNight;

  /// Första nollgradersnatten efter sommaren.
  ///
  /// In sv, this message translates to:
  /// **'Höstens första frostnatt inatt'**
  String get recFirstFrost;

  /// Första natten med −10°.
  ///
  /// In sv, this message translates to:
  /// **'Säsongens första natt med −10°, ner mot {temp}'**
  String recFirstMinus10(String temp);

  /// Januari–februari.
  ///
  /// In sv, this message translates to:
  /// **'Vinterns kallaste natt hittills, ner mot {temp}'**
  String recColdestNight(String temp);

  /// Isdag: under noll hela dagen.
  ///
  /// In sv, this message translates to:
  /// **'Vinterns första isdag, minusgrader hela dagen'**
  String get recFirstIceDay;

  /// Första snön sedan 1 augusti.
  ///
  /// In sv, this message translates to:
  /// **'Första snön för säsongen!'**
  String get recFirstSnow;

  /// Teknisk orsak.
  ///
  /// In sv, this message translates to:
  /// **'Open-Meteo svarade {code}'**
  String errForecastStatus(int code);

  /// Teknisk orsak.
  ///
  /// In sv, this message translates to:
  /// **'Oväntat svar från Open-Meteo'**
  String get errForecastBad;

  /// Inställningar: 12 eller 24 h (visas bara på engelska).
  ///
  /// In sv, this message translates to:
  /// **'Klocka'**
  String get settingsClock;

  /// Raden under.
  ///
  /// In sv, this message translates to:
  /// **'24 eller 12 timmar'**
  String get settingsClockHint;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'24 h'**
  String get settingsClock24;

  /// Knapp.
  ///
  /// In sv, this message translates to:
  /// **'12 h'**
  String get settingsClock12;

  /// Trafikverkets väglagstext "Normalt" (deras API har bara svenska), sedd i svaren.
  ///
  /// In sv, this message translates to:
  /// **'Normalt'**
  String get roadNormal;

  /// Trafikverkets väglagstext "Besvärligt (risk för)" (deras API har bara svenska), sedd i svaren.
  ///
  /// In sv, this message translates to:
  /// **'Besvärligt (risk för)'**
  String get roadDifficultRisk;

  /// Trafikverkets väglagstext "Besvärligt" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Besvärligt'**
  String get roadDifficult;

  /// Trafikverkets väglagstext "Mycket besvärligt" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Mycket besvärligt'**
  String get roadVeryDifficult;

  /// Trafikverkets väglagstext "Is- och snövägbana" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Is- och snövägbana'**
  String get roadIceSnow;

  /// Trafikverkets väglagstext "Risk för halka" (deras API har bara svenska), sedd i svaren.
  ///
  /// In sv, this message translates to:
  /// **'Risk för halka'**
  String get roadSlipperyRisk;

  /// Trafikverkets väglagstext "Halka" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Halka'**
  String get roadSlippery;

  /// Trafikverkets väglagstext "Fallande temperatur" (deras API har bara svenska), sedd i svaren.
  ///
  /// In sv, this message translates to:
  /// **'Fallande temperatur'**
  String get roadFallingTemp;

  /// Trafikverkets väglagstext "Frost" (deras API har bara svenska), sedd i svaren.
  ///
  /// In sv, this message translates to:
  /// **'Frost'**
  String get roadFrost;

  /// Trafikverkets väglagstext "Rimfrost" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Rimfrost'**
  String get roadHoarFrost;

  /// Trafikverkets väglagstext "Snöfall" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Snöfall'**
  String get roadSnowfall;

  /// Trafikverkets väglagstext "Underkylt regn" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Underkylt regn'**
  String get roadFreezingRain;

  /// Trafikverkets väglagstext "Snödrev" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Snödrev'**
  String get roadDriftingSnow;

  /// Trafikverkets väglagstext "Snömodd" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Snömodd'**
  String get roadSlush;

  /// Trafikverkets väglagstext "Is" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Is'**
  String get roadIce;

  /// Trafikverkets väglagstext "Snö" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Snö'**
  String get roadSnow;

  /// Trafikverkets väglagstext "Regn" (deras API har bara svenska), trolig men inte sedd än.
  ///
  /// In sv, this message translates to:
  /// **'Regn'**
  String get roadRain;

  /// Skärmläsaren.
  ///
  /// In sv, this message translates to:
  /// **'engelska mil i timmen'**
  String get mphSpoken;

  /// Trafikverkets väglagstext "Hal vägbana" (deras API har bara svenska), sedd i svaren (vaglagstexter.py).
  ///
  /// In sv, this message translates to:
  /// **'Hal vägbana'**
  String get roadSlipperySurface;

  /// Trafikverkets väglagstext "Dimma" (deras API har bara svenska), sedd i svaren (vaglagstexter.py).
  ///
  /// In sv, this message translates to:
  /// **'Dimma'**
  String get roadFog;

  /// Trafikverkets väglagstext "Smältvatten" (deras API har bara svenska), sedd i svaren (vaglagstexter.py).
  ///
  /// In sv, this message translates to:
  /// **'Smältvatten'**
  String get roadMeltwater;

  /// Trafikverkets väglagstext "Hårda vindar" (deras API har bara svenska), sedd i svaren (vaglagstexter.py, Warning).
  ///
  /// In sv, this message translates to:
  /// **'Hårda vindar'**
  String get roadStrongWinds;

  /// Trafikverkets väglagstext "Snörök" (deras API har bara svenska), sedd i svaren (vaglagstexter.py, Warning).
  ///
  /// In sv, this message translates to:
  /// **'Snörök'**
  String get roadSnowSmoke;

  /// Fintraffics vägbana PARTLY_ICY (Finland), som Workern skickar som den svenska texten "Fläckvis is".
  ///
  /// In sv, this message translates to:
  /// **'Fläckvis is'**
  String get roadPartlyIcy;

  /// Under rubriken i pollenbladet.
  ///
  /// In sv, this message translates to:
  /// **'Dygnets högsta halt per sort, enligt Europas pollenprognos (CAMS)'**
  String get pollenAbout;

  /// Skärmläsaren: pollenrutan är tryckbar.
  ///
  /// In sv, this message translates to:
  /// **'visar dygnen framåt'**
  String get pollenHint;

  /// Välkomsten, sida 1.
  ///
  /// In sv, this message translates to:
  /// **'Välkommen till {app}'**
  String welcomeTitle(String app);

  /// Välkomsten, sida 1.
  ///
  /// In sv, this message translates to:
  /// **'Prognosen väger ihop 13 vädermodeller i stället för att lita på en enda, vägda efter hur bra de träffar i Sverige. Det här är en testversion: säg gärna vad du tycker under Feedback i menyn.'**
  String get welcomeText;

  /// Välkomsten, sida 2.
  ///
  /// In sv, this message translates to:
  /// **'Dra och tryck'**
  String get welcomeUseTitle;

  /// Välkomsten, sida 2.
  ///
  /// In sv, this message translates to:
  /// **'Dra nedåt på startsidan för att hämta det senaste. Tryck på inforutorna för mer: timme för timme, dagarna framåt, regnet och pollen. Under Platser i menyn byter du ort eller sparar fler.'**
  String get welcomeUseText;

  /// Välkomsten, sida 3, före telefonens frågor.
  ///
  /// In sv, this message translates to:
  /// **'Plats och notiser'**
  String get welcomeAskTitle;

  /// Välkomsten, sida 3.
  ///
  /// In sv, this message translates to:
  /// **'Strax frågar telefonen om din plats och om notiser. Välj gärna exakt plats, så hänger appen med när du till exempel kör bil. Den exakta platsen stannar i telefonen. För din integritet avrundas den till ungefär en kilometer innan något skickas, så servrarna får bara en ungefärlig och anonym plats och sparar inget om dig.\n\nNotiserna säger till när regn är på väg, vid vädervarningar och när det är dags att byta däck, och ger dagens väder morgon, middag och kväll. Allt går att ändra under Notiser i menyn.'**
  String get welcomeAskText;

  /// Knapp i välkomsten.
  ///
  /// In sv, this message translates to:
  /// **'Hoppa över'**
  String get welcomeSkip;

  /// Knapp i välkomsten.
  ///
  /// In sv, this message translates to:
  /// **'Nästa'**
  String get welcomeNext;

  /// Sista knappen i välkomsten.
  ///
  /// In sv, this message translates to:
  /// **'Kom igång'**
  String get welcomeStart;

  /// Sista knappen när välkomsten öppnats från Om.
  ///
  /// In sv, this message translates to:
  /// **'Stäng'**
  String get welcomeClose;

  /// Om-sidan: visa välkomsten igen.
  ///
  /// In sv, this message translates to:
  /// **'Introduktion'**
  String get aboutWelcome;

  /// Om-sidan.
  ///
  /// In sv, this message translates to:
  /// **'sidorna som visades första gången'**
  String get aboutWelcomeHint;

  /// Välkomsten, sida 1, i det offentliga bygget (utan testversion och Feedback).
  ///
  /// In sv, this message translates to:
  /// **'Prognosen väger ihop 13 vädermodeller i stället för att lita på en enda, vägda efter hur bra de träffar i Sverige.'**
  String get welcomeTextPublic;

  /// Språk på prov, i det offentliga bygget (utan Feedback).
  ///
  /// In sv, this message translates to:
  /// **'Översättningen är på prov: säg gärna till via Hjälp och support i menyn om något låter fel.'**
  String get settingsLanguageTrialPublic;

  /// Menyn i det offentliga bygget: öppnar supportsidan på hemsidan.
  ///
  /// In sv, this message translates to:
  /// **'Hjälp och support'**
  String get menuHelp;

  /// Under Hjälp och support i menyn.
  ///
  /// In sv, this message translates to:
  /// **'Vanliga frågor och hur du når oss'**
  String get menuHelpHint;

  /// Rubrik på Om appen: hemsidan, support, integritet, källkoden, kaffe.
  ///
  /// In sv, this message translates to:
  /// **'Länkar'**
  String get aboutLinksHeading;

  /// Om appen, under Länkar: öppnar appens sida på Google Play (bara Play-bygget, efter det stängda testet).
  ///
  /// In sv, this message translates to:
  /// **'Betygsätt appen'**
  String get aboutRate;

  /// Under Betygsätt appen.
  ///
  /// In sv, this message translates to:
  /// **'Skriv gärna en recension på Google Play'**
  String get aboutRateHint;

  /// Meny: Androids delningsruta med shareText.
  ///
  /// In sv, this message translates to:
  /// **'Dela appen'**
  String get menuShare;

  /// Under Dela appen.
  ///
  /// In sv, this message translates to:
  /// **'Skicka en länk till en vän'**
  String get menuShareHint;

  /// Texten som delas, med länken till hemsidan sist.
  ///
  /// In sv, this message translates to:
  /// **'{app}, en gratis väderapp utan reklam, med regnradar, vädervarningar och widgetar: {url}'**
  String shareText(Object app, Object url);

  /// Länk till himlaweather.com.
  ///
  /// In sv, this message translates to:
  /// **'Hemsidan'**
  String get aboutWebsite;

  /// Länk till integritetspolicyn.
  ///
  /// In sv, this message translates to:
  /// **'Integritetspolicy'**
  String get aboutPrivacyLink;

  /// Under Integritetspolicy.
  ///
  /// In sv, this message translates to:
  /// **'Hela policyn på hemsidan'**
  String get aboutPrivacyLinkHint;

  /// Länk till källkoden på GitHub.
  ///
  /// In sv, this message translates to:
  /// **'Källkoden'**
  String get aboutSourceCode;

  /// Under Källkoden.
  ///
  /// In sv, this message translates to:
  /// **'Öppen källkod på GitHub (LGPL-3.0)'**
  String get aboutSourceCodeHint;

  /// Länk till Buy Me a Coffee (inte i Play-bygget).
  ///
  /// In sv, this message translates to:
  /// **'Bjud på en kaffe'**
  String get aboutCoffee;

  /// Under Bjud på en kaffe.
  ///
  /// In sv, this message translates to:
  /// **'Stötta appen via Buy Me a Coffee'**
  String get aboutCoffeeHint;

  /// Integritet på Om appen i det offentliga bygget (ingen Feedback).
  ///
  /// In sv, this message translates to:
  /// **'Platsen avrundas till ungefär en kilometer i telefonen innan den skickas, även när du gett appen exakt plats. Inget konto och ingen spårning. Slår du på Följ med i bakgrunden (av från början) läses platsen även när appen är stängd, ungefär var 15:e minut och när en annan app ändå tagit fram platsen, avrundad på samma sätt. Regnradarn, vädervarningarna utanför Sverige, väglaget, molnen just nu och ortnamn hämtas anonymt via appens egen server (api.himlaweather.com). Utanför Norden hämtar telefonen regnradarn direkt från EUMETNET, som bara ser vilken del av Europa det gäller (en ruta på ungefär 100 mil), inte var du är.'**
  String get aboutPrivacyPublic;

  /// Ortnamnet när OpenStreetMaps stadsområde heter Norr (Malmö).
  ///
  /// In sv, this message translates to:
  /// **'Norra {city}'**
  String placeNorth(String city);

  /// Ortnamnet när stadsområdet heter Söder (Malmö).
  ///
  /// In sv, this message translates to:
  /// **'Södra {city}'**
  String placeSouth(String city);

  /// Ortnamnet när stadsområdet heter Öster (Malmö).
  ///
  /// In sv, this message translates to:
  /// **'Östra {city}'**
  String placeEast(String city);

  /// Ortnamnet när stadsområdet heter Väster (Malmö).
  ///
  /// In sv, this message translates to:
  /// **'Västra {city}'**
  String placeWest(String city);

  /// Ortnamnet när stadsområdet heter Nordost (Göteborg).
  ///
  /// In sv, this message translates to:
  /// **'Nordöstra {city}'**
  String placeNorthEast(String city);

  /// Ortnamnet när stadsområdet heter Nordväst.
  ///
  /// In sv, this message translates to:
  /// **'Nordvästra {city}'**
  String placeNorthWest(String city);

  /// Ortnamnet när stadsområdet heter Sydost.
  ///
  /// In sv, this message translates to:
  /// **'Sydöstra {city}'**
  String placeSouthEast(String city);

  /// Ortnamnet när stadsområdet heter Sydväst (Göteborg).
  ///
  /// In sv, this message translates to:
  /// **'Sydvästra {city}'**
  String placeSouthWest(String city);

  /// Ortnamnet när stadsområdet heter Centrum (Göteborg) eller Innerstaden (Malmö).
  ///
  /// In sv, this message translates to:
  /// **'{city} centrum'**
  String placeCentre(String city);

  /// Inställningar: raden och sidan där startsidans rutor ordnas och döljs (appens egen startsida, inte telefonens hemskärm).
  ///
  /// In sv, this message translates to:
  /// **'Startsidan'**
  String get setHomeTiles;

  /// Under raden Startsidan i Inställningar.
  ///
  /// In sv, this message translates to:
  /// **'Ordningen på rutorna och vilka som visas'**
  String get setHomeTilesHint;

  /// Överst på sidan Startsidan: hur man flyttar och döljer rutorna.
  ///
  /// In sv, this message translates to:
  /// **'Dra i greppet för att flytta en ruta och tryck på ögat för att visa eller dölja den. Rutorna ordnar sig själva två och två. Vädervarningar, regnradarn och väglaget visas överst när de behövs. Ett långt tryck på en ruta på startsidan tar dig hit.'**
  String get homeTilesIntro;

  /// Knappen som ger tillbaka standardordningen och visar alla rutor.
  ///
  /// In sv, this message translates to:
  /// **'Återställ'**
  String get homeTilesReset;

  /// Skärmläsaren: ögat på en dold ruta.
  ///
  /// In sv, this message translates to:
  /// **'Visa {tile}'**
  String homeTilesShow(String tile);

  /// Skärmläsaren: ögat på en ruta som visas.
  ///
  /// In sv, this message translates to:
  /// **'Dölj {tile}'**
  String homeTilesHide(String tile);

  /// Under namnet på en dold ruta.
  ///
  /// In sv, this message translates to:
  /// **'Dold'**
  String get homeTilesHidden;

  /// Under Pollen i listan: rutan finns bara där det mäts pollen.
  ///
  /// In sv, this message translates to:
  /// **'Visas där det finns pollenmätningar'**
  String get homeTilesPollenNote;

  /// Skärmläsarens tips på Sol och måne-rutan: trycket öppnar kalendern (som hourlyHint).
  ///
  /// In sv, this message translates to:
  /// **'visar soluppgång och solnedgång dag för dag'**
  String get sunCalHint;

  /// Raden under rubriken i kalenderbladet för solen och månen.
  ///
  /// In sv, this message translates to:
  /// **'Soluppgång och solnedgång dag för dag, med dagens längd och månens faser. Dubbeltryck för att komma tillbaka till idag.'**
  String get sunCalAbout;

  /// Dagens längd i kalenderbladet, kort: "6 h 12 min".
  ///
  /// In sv, this message translates to:
  /// **'{hours} h {minutes} min'**
  String sunCalLength(int hours, int minutes);

  /// Hur mycket längre eller kortare dagen är än dagen innan: change är "+2", "−3" eller "±0".
  ///
  /// In sv, this message translates to:
  /// **'{change} min'**
  String sunCalChange(String change);

  /// En månfas med klockslaget i kalenderbladet: "Fullmåne 23:41".
  ///
  /// In sv, this message translates to:
  /// **'{event} {time}'**
  String sunCalEvent(String event, String time);

  /// Dagens längd i kalenderbladet när den är under en timme: "58 min".
  ///
  /// In sv, this message translates to:
  /// **'{minutes} min'**
  String sunCalMinutes(int minutes);

  /// Kort namn i kalenderbladet för solen, med klockslaget efter (sunCalEvent). Södra halvklotet får det namn som gäller där.
  ///
  /// In sv, this message translates to:
  /// **'Vårdagjämning'**
  String get sunCalSpringEquinox;

  /// Kort namn i kalenderbladet för solen, med klockslaget efter (sunCalEvent). Södra halvklotet får det namn som gäller där.
  ///
  /// In sv, this message translates to:
  /// **'Sommarsolstånd'**
  String get sunCalSummerSolstice;

  /// Kort namn i kalenderbladet för solen, med klockslaget efter (sunCalEvent). Södra halvklotet får det namn som gäller där.
  ///
  /// In sv, this message translates to:
  /// **'Höstdagjämning'**
  String get sunCalAutumnEquinox;

  /// Kort namn i kalenderbladet för solen, med klockslaget efter (sunCalEvent). Södra halvklotet får det namn som gäller där.
  ///
  /// In sv, this message translates to:
  /// **'Vintersolstånd'**
  String get sunCalWinterSolstice;

  /// Inställningar: rubriken och sidan där man väljer favoritväder.
  ///
  /// In sv, this message translates to:
  /// **'Favoritväder'**
  String get favTitle;

  /// Inställningar: raden som öppnar sidan Favoritväder.
  ///
  /// In sv, this message translates to:
  /// **'Väder du tycker om'**
  String get favRow;

  /// Under raden när inget är valt.
  ///
  /// In sv, this message translates to:
  /// **'Välj ett eller flera för en egen rad ibland på startsidan'**
  String get favRowNone;

  /// Överst på sidan Favoritväder.
  ///
  /// In sv, this message translates to:
  /// **'Tryck på hjärtat för väder du tycker om, ett eller flera. När det verkligen blir sådant väder får du ibland en egen rad på startsidan.'**
  String get favIntro;

  /// Rubrik över ett exempel på raden.
  ///
  /// In sv, this message translates to:
  /// **'Så kan det se ut'**
  String get favExample;

  /// Under exemplet.
  ///
  /// In sv, this message translates to:
  /// **'Dina val stannar i telefonen och skickas aldrig någonstans.'**
  String get favPrivacy;

  /// Vädren på sidan Favoritväder.
  ///
  /// In sv, this message translates to:
  /// **'{weather, select, sun{Sol} warmth{Värme} cold{Kyla} snow{Snöfall} rain{Regn} wind{Blåst} other{Åska}}'**
  String favNames(String weather);

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol, minst 20 grader.
  ///
  /// In sv, this message translates to:
  /// **'Ditt favvoväder idag, ut och sola!'**
  String get favSun1;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol en lång dag.
  ///
  /// In sv, this message translates to:
  /// **'Din sorts dag: solen skiner från morgon till kväll.'**
  String get favSun2;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol hela dagen.
  ///
  /// In sv, this message translates to:
  /// **'Idag får du precis det du gillar, sol hela dagen!'**
  String get favSun3;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol en kort dag (höst och vinter).
  ///
  /// In sv, this message translates to:
  /// **'Solen skiner hela dagen idag, ta vara på ljuset!'**
  String get favSun4;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Värme, {degrees} = dagens högsta.
  ///
  /// In sv, this message translates to:
  /// **'Härlig värme idag, upp mot {degrees}°!'**
  String favWarmth1(int degrees);

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Värme.
  ///
  /// In sv, this message translates to:
  /// **'Riktig sommarvärme idag. En glass passar perfekt!'**
  String get favWarmth2;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Värme.
  ///
  /// In sv, this message translates to:
  /// **'Varmt och skönt hela dagen, perfekt för ett dopp!'**
  String get favWarmth3;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Kyla, minst 10 minus.
  ///
  /// In sv, this message translates to:
  /// **'Frisk luft och riktig kyla idag, precis som du gillar det!'**
  String get favCold1;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Kyla, {degrees} = minusgrader utan minustecken (11).
  ///
  /// In sv, this message translates to:
  /// **'Krispigt kallt idag, ner mot {degrees} minus. Ut och njut av den friska luften!'**
  String favCold2(int degrees);

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Kyla.
  ///
  /// In sv, this message translates to:
  /// **'Äntligen kallt på riktigt! Fram med mössan och ta en promenad.'**
  String get favCold3;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Kyla.
  ///
  /// In sv, this message translates to:
  /// **'Riktig vinterkyla idag. Efteråt smakar en kopp te extra gott!'**
  String get favCold4;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol och kyla, när man valt båda.
  ///
  /// In sv, this message translates to:
  /// **'Kallt och soligt idag, en härlig vinterdag!'**
  String get favSunCold1;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol och kyla, när man valt båda.
  ///
  /// In sv, this message translates to:
  /// **'Sol och frisk kyla hela dagen, två favoriter på en gång!'**
  String get favSunCold2;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol och kyla, när man valt båda. {degrees} = minusgrader utan minustecken (12).
  ///
  /// In sv, this message translates to:
  /// **'Solen skiner och det är ner mot {degrees} minus. Klä dig varmt och njut!'**
  String favSunCold3(int degrees);

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol och värme, när man valt båda.
  ///
  /// In sv, this message translates to:
  /// **'Underbart, sol och värme hela dagen idag!'**
  String get favSunWarmth1;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol och värme, när man valt båda.
  ///
  /// In sv, this message translates to:
  /// **'Varmt och soligt idag, en härlig sommardag!'**
  String get favSunWarmth2;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Sol och värme, när man valt båda. {degrees} = dagens högsta.
  ///
  /// In sv, this message translates to:
  /// **'Sol från morgon till kväll och upp mot {degrees}°, två favoriter på en gång!'**
  String favSunWarmth3(int degrees);

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Snöfall.
  ///
  /// In sv, this message translates to:
  /// **'Äntligen massa snö, perfekt för snöänglar och pulka!'**
  String get favSnow1;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Snö till imorgon. {when} = evening, night, both (kvällen och natten) eller said (första meningen har redan sagt när snön kommer).
  ///
  /// In sv, this message translates to:
  /// **'{when, select, evening{Ikväll snöar det, så imorgon vaknar du upp till ett härligt vinterparadis!} night{Inatt snöar det, så imorgon vaknar du upp till ett härligt vinterparadis!} both{Ikväll och inatt snöar det, så imorgon vaknar du upp till ett härligt vinterparadis!} other{Imorgon vaknar du upp till ett härligt vinterparadis!}}'**
  String favSnow2(String when);

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Snöfall.
  ///
  /// In sv, this message translates to:
  /// **'Vantarna på, idag blir det riktigt med snö.'**
  String get favSnow3;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Regn hela dagen.
  ///
  /// In sv, this message translates to:
  /// **'Ditt favoritväder idag, regn hela dagen!'**
  String get favRain1;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Mycket regn.
  ///
  /// In sv, this message translates to:
  /// **'Härligt, ett riktigt regn idag!'**
  String get favRain2;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Regn hela dagen.
  ///
  /// In sv, this message translates to:
  /// **'Regn mot rutan hela dagen, precis som du vill ha det.'**
  String get favRain3;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Mycket regn.
  ///
  /// In sv, this message translates to:
  /// **'Fram med stövlarna, idag blir det härliga pölar att hoppa i!'**
  String get favRain4;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Blåst.
  ///
  /// In sv, this message translates to:
  /// **'Äntligen blåser det för fullt idag!'**
  String get favWind1;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Det börjar blåsa inom några timmar.
  ///
  /// In sv, this message translates to:
  /// **'Nu blåser det upp ordentligt, precis som du vill ha det!'**
  String get favWind2;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Blåst.
  ///
  /// In sv, this message translates to:
  /// **'Håll i mössan, idag viner det äntligen runt knutarna!'**
  String get favWind3;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Blåst.
  ///
  /// In sv, this message translates to:
  /// **'Vilken blåst idag! Skönast är den inifrån.'**
  String get favWind4;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Åska. {when} = evening eller today.
  ///
  /// In sv, this message translates to:
  /// **'Muller och blixtar, ett underbart skådespel {when, select, evening{ikväll} other{idag}}!'**
  String favThunder1(String when);

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Åska på kvällen.
  ///
  /// In sv, this message translates to:
  /// **'Åska ikväll! Sätt dig vid fönstret och njut av ljusshowen.'**
  String get favThunder2;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Åska om några timmar.
  ///
  /// In sv, this message translates to:
  /// **'Det drar ihop sig till åska, precis som du gillar det.'**
  String get favThunder3;

  /// Favoritväder: glad rad i sammanfattningen när ett väder man valt verkligen är här. Åska på dagen.
  ///
  /// In sv, this message translates to:
  /// **'Blixt och dunder idag. Bästa platsen är inne vid fönstret.'**
  String get favThunder4;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'da',
    'en',
    'es',
    'fi',
    'nb',
    'sv',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'da':
      return AppLocalizationsDa();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fi':
      return AppLocalizationsFi();
    case 'nb':
      return AppLocalizationsNb();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
