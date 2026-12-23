// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get menuPlaces => 'Places';

  @override
  String get menuPlacesHint =>
      'Search for a place, or save home, work and cabin';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuSettingsHint => 'Location, theme, tips and units';

  @override
  String get menuNotificationsHint => 'Rain, warnings and today\'s weather';

  @override
  String get notifyFollowOff =>
      'The notifications are for the place where you last opened the app. To have them follow you, turn on Follow along in the background in Settings.';

  @override
  String get notifyFollowOn =>
      'The notifications follow you (Follow along in the background in Settings).';

  @override
  String get menuWidgets => 'Widgets';

  @override
  String get menuWidgetsHint => 'The weather on your home screen';

  @override
  String get menuFeedback => 'Feedback';

  @override
  String get menuFeedbackHint => 'Tell us what you think, bugs or ideas';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageHint => 'The app\'s language';

  @override
  String get settingsLanguageSystem => 'Same as phone';

  @override
  String get settingsLanguageTrial =>
      'This translation is on trial: please tell us under Feedback if something sounds wrong.';

  @override
  String get cancel => 'Cancel';

  @override
  String get notNow => 'Not now';

  @override
  String get openSettings => 'Open settings';

  @override
  String get setIconDialogTitle => 'Change app icon?';

  @override
  String get setIconDialogText =>
      'On some phones the icon disappears from the home screen when it changes. It is still in the app list and can be added back. The app may also close once. Widgets are not affected.';

  @override
  String get setIconDialogChange => 'Change';

  @override
  String get setExactDialogTitle => 'Notification on time?';

  @override
  String get setExactDialogText =>
      'For Today\'s weather the app needs the Alarms & reminders permission (in the phone\'s settings) so the notifications arrive on time. Without it they arrive within an hour after the set time.';

  @override
  String get setNotificationsHeading => 'Notifications';

  @override
  String get setNotificationsAndroidOnly =>
      'Notifications are only available on Android so far.';

  @override
  String get setNotificationsOff => 'Notifications are turned off for the app';

  @override
  String get setNotificationsOffHint =>
      'Tap to turn them on in the phone\'s settings';

  @override
  String get setWarnings => 'Weather warnings';

  @override
  String get setWarningsHint =>
      'When the weather service issues a warning where you are (Sweden, Norway, Finland, Denmark): yellow, orange or red';

  @override
  String get setRain => 'Rain alert';

  @override
  String get setRainHint => 'When the radar sees rain coming';

  @override
  String get setStop => 'Rain stopping soon';

  @override
  String get setStopHint => 'When the rain is about to stop';

  @override
  String get setLead => 'How far ahead';

  @override
  String get setLeadHint => 'Roughly this long before the rain starts or stops';

  @override
  String get setLeadHour => '1 hour';

  @override
  String get setSensitivity => 'Sensitivity';

  @override
  String get setSensitivityLight => 'Also alerts for light rain and drizzle';

  @override
  String get setSensitivityRain => 'Only alerts for proper rain';

  @override
  String get setSensitivityLightOption => 'Drizzle too';

  @override
  String get setSensitivityRainOption => 'Rain only';

  @override
  String get setDaily => 'Today\'s weather';

  @override
  String get setDailyHint =>
      'A short notification with the temperature, the weather and a weather picture. During Quiet at night it comes without sound.';

  @override
  String get setDailyMorning => 'Morning';

  @override
  String get setDailyMorningHint => 'The morning, and rain later in the day';

  @override
  String get setDailyMidday => 'Afternoon';

  @override
  String get setDailyMiddayHint => 'The afternoon, and rain this evening';

  @override
  String get setDailyEvening => 'Evening';

  @override
  String get setDailyEveningHint =>
      'The evening, the night and tomorrow, the moon';

  @override
  String get setDailyEveningHintAurora =>
      'The evening, the night and tomorrow, the moon and northern lights';

  @override
  String get setNotExact => 'Arrives within an hour after the time';

  @override
  String get setNotExactHint => 'Tap to let the app set alarms on time';

  @override
  String get setBattery => 'Notifications may be late';

  @override
  String get setBatteryHint =>
      'The phone saves battery on the app. Tap and set the app\'s battery usage to Unrestricted';

  @override
  String get setTyres => 'Tyre change';

  @override
  String setTyresHint(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'A week before: 9 April (studded tyres off) and 24 November (winter tyres required)',
      'no': 'A week before: 25 October (studded tyres allowed) and Easter Monday (studded tyres off a week later)',
      'noNorth': 'A week before: 9 October (studded tyres allowed) and 24 April (studded tyres off)',
      'dk': 'A week before: 25 October (studded tyres allowed) and 9 April (studded tyres off)',
      'fi': 'A week before: 25 October (winter tyres required) and 25 March (studded tyres off)',
      'other': 'Only in Sweden, Norway, Denmark and Finland',
    });
    return '$_temp0';
  }

  @override
  String get setStatusTemp => 'Temperature in the status bar';

  @override
  String get setStatusTempHint =>
      'The temperature next to the clock, as a silent notification that stays';

  @override
  String get setHolidaysHeading => 'Holidays';

  @override
  String get setHolidaysHere => 'The country you\'re in';

  @override
  String setHolidaysHereHint(String country, String abroad, String name) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Sweden',
      'no': 'Norway',
      'dk': 'Denmark',
      'fi': 'Finland',
      'newYear': '$name (New Year)',
      'other': '$name (Christmas, Easter and New Year)',
    });
    String _temp1 = intl.Intl.selectLogic(abroad, {
      'yes': ' (your phone\'s region, you\'re abroad)',
      'other': '',
    });
    return 'The holidays switch to the country you\'re in. Right now: $_temp0$_temp1';
  }

  @override
  String get setHolidaysOtherCountry => 'another country';

  @override
  String get setHolidaysAlso => 'Also';

  @override
  String get setHolidaysAlsoHint =>
      'More countries\' holidays, for example your home country\'s when you live somewhere else';

  @override
  String countryName(String country) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Sweden',
      'no': 'Norway',
      'dk': 'Denmark',
      'fi': 'Finland',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get setThemeDays => 'Theme days';

  @override
  String setThemeDaysHint(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'nordic': 'Valentine\'s Day, Waffle Day and Cinnamon Bun Day',
      'other': 'Valentine\'s Day',
    });
    return '$_temp0';
  }

  @override
  String get setQuiet => 'Quiet at night';

  @override
  String setQuietOn(String from, String to) {
    return 'No notifications $from–$to';
  }

  @override
  String get setQuietOff => 'Notifications around the clock';

  @override
  String get setQuietFrom => 'From';

  @override
  String get setQuietTo => 'To';

  @override
  String get setDemo => 'Show an example notification';

  @override
  String get setNotificationsAbout =>
      'The phone checks the rain radar about every 15 minutes, and every 10 when it is raining.\n\nThe radar does not reach outside the Nordics. In large parts of Western and Central Europe (roughly from Ireland, England and Madrid to Poland and Rome) a forecast is used instead: proper rain only, and the rain alert comes half an hour earlier because the forecast can be off on timing. Further away there are no rain notifications.';

  @override
  String get setLocationHeading => 'Location';

  @override
  String get setFollow => 'Follow along in the background';

  @override
  String get setFollowOff =>
      'Widgets and notifications are for where you last opened the app';

  @override
  String get setFollowOn => 'Widgets and notifications are for where you are';

  @override
  String get setFollowInfo => 'More about Follow along in the background';

  @override
  String get setFollowText =>
      'With this on, the app reads the phone\'s location even when the app is closed, about every 15 minutes and whenever another app has already got it. The widgets, rain alerts, weather warnings and daily weather are then for where you are, not where you last opened the app.\n\nThe location is rounded to about a kilometre before it leaves the phone, and the app only changes place once you have moved a couple of kilometres. The forecast comes directly from Open-Meteo, which gets the rounded location. The rain radar, warnings and place names are fetched anonymously through the app\'s own server. The app keeps no location history and never starts the GPS itself for this.\n\nAndroid asks whether the app may use your location all the time. You can turn this off here or in the phone\'s settings whenever you like.';

  @override
  String get setFollowTurnOn => 'Turn on';

  @override
  String get setFollowNeedsAlways =>
      'Follow along in the background needs the app to be allowed your location all the time: Permissions → Location in the phone\'s settings for the app.';

  @override
  String get widgetFollowOff =>
      'The widgets show the weather where you last opened the app. To have them follow you, turn on Follow along in the background in Settings.';

  @override
  String get widgetFollowOn =>
      'The widgets follow you (Follow along in the background in Settings).';

  @override
  String get setRoadsHeading => 'Roads';

  @override
  String get setRoads => 'Road weather';

  @override
  String get setRoadsHint =>
      'Warns of slippery and difficult road conditions nearby';

  @override
  String get setTipsHeading => 'Everyday tips';

  @override
  String get setTipCar => 'The car';

  @override
  String get setTipCarHint =>
      'When it is time to switch to winter or summer tyres';

  @override
  String get setTipGarden => 'The garden';

  @override
  String get setTipGardenHint =>
      'Pruning apple trees and frost that can harm the plants';

  @override
  String get setTipAurora => 'Northern lights';

  @override
  String get setTipAuroraHint =>
      'When the sky is clear and there is a chance of northern lights at night';

  @override
  String get setTipMushroom => 'Mushroom weather';

  @override
  String get setTipMushroomHint =>
      'After rain and mild weather in late summer and autumn';

  @override
  String get setLookHeading => 'Appearance';

  @override
  String get setTheme => 'Theme';

  @override
  String get setThemeSkyHint => 'Light by day, dark at night';

  @override
  String get setThemeLightHint => 'Always light';

  @override
  String get setThemeDarkHint => 'Always dark';

  @override
  String get setThemeSky => 'Follows the day';

  @override
  String get setThemeLight => 'Light';

  @override
  String get setThemeDark => 'Dark';

  @override
  String get setMotion => 'Moving sky';

  @override
  String get setMotionOn => 'Clouds, rain and stars move';

  @override
  String get setMotionOff => 'The sky stands still (saves a little battery)';

  @override
  String get setFigures => 'Seasonal figures';

  @override
  String get setFiguresHint =>
      'Autumn leaves, spring birds, summer meadow and a snowman in the snowdrifts';

  @override
  String get setIcon => 'App icon';

  @override
  String get setIconDarkHint => 'Dark sky, suits dark themes';

  @override
  String get setIconLightHint => 'Light sky';

  @override
  String get setIconLight => 'Light';

  @override
  String get setIconDark => 'Dark';

  @override
  String get setUnitsHeading => 'Units';

  @override
  String get setWind => 'Wind';

  @override
  String get setWindHint => 'Wind speed and gusts';

  @override
  String aboutRights(String copyright) {
    return '$copyright. All rights reserved.';
  }

  @override
  String aboutTitle(String app) {
    return 'About $app';
  }

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutHeading => 'About the app';

  @override
  String aboutText(String app) {
    return '$app combines up to 13 weather models instead of relying on a single one, and shows the rain radar for the next two hours. How the models are combined is based on our own test against SMHI\'s measurements in Eskilstuna, Gothenburg and Stockholm.';
  }

  @override
  String get aboutFeaturesHeading => 'What the app can do';

  @override
  String get aboutRadar => 'Rain radar.';

  @override
  String get aboutRadarText =>
      'The rain for the next two hours: \"Light rain in 15 min\". Outside the Nordics a forecast in 15-minute steps instead, and in most countries EUMETNET\'s radar image tells how it is right now.';

  @override
  String get aboutWarnings => 'Weather warnings';

  @override
  String get aboutWarningsText =>
      'from SMHI, MET Norway, FMI and DMI in the Nordics and from the weather services in the rest of Europe (via MeteoAlarm, in Germany from DWD) where you are: yellow, orange and red, with the full text one tap away.';

  @override
  String get aboutNotifications => 'Notifications';

  @override
  String get aboutNotificationsText =>
      'for weather warnings, when rain is on its way or about to stop, and when it is time to change tyres. Quiet at night.';

  @override
  String get aboutDaily => 'Today\'s weather';

  @override
  String get aboutDailyText =>
      'as a notification for the morning, afternoon and evening, with a weather picture: temperature and weather, frost and slippery roads, and the chance of northern lights in the evening.';

  @override
  String get aboutRoads => 'Road weather';

  @override
  String get aboutRoadsText =>
      'from the stations of the Swedish Transport Administration, Fintraffic in Finland, the Danish Road Directorate and the Norwegian Public Roads Administration: slippery and difficult roads nearby.';

  @override
  String get aboutTips => 'Everyday tips';

  @override
  String get aboutTipsText =>
      'that show up when they fit: winter and summer tyres, pruning the apple trees, covering the plants, northern lights and mushroom weather.';

  @override
  String get aboutFavourites => 'Favourite weather:';

  @override
  String get aboutFavouritesText =>
      'give a heart to weather you enjoy, and sometimes get a line of your own on the main screen when it comes.';

  @override
  String get aboutExtra => 'Today\'s extra';

  @override
  String get aboutExtraText =>
      'on the day itself: holidays, full moon, meteor showers, eclipses and the year\'s first frost or summer day.';

  @override
  String get aboutTemperature => 'The temperature right now';

  @override
  String get aboutTemperatureText =>
      'corrected with nearby SMHI stations, plus pollen, humidity, feels like, and sun and moon with a calendar day by day.';

  @override
  String get aboutWidgets => 'Widgets';

  @override
  String get aboutWidgetsText =>
      'on the home screen in five variants, with the weather now, the next rain, the hours and the days. And if you like, the temperature next to the clock in the status bar.';

  @override
  String get aboutPlaces => 'Places:';

  @override
  String get aboutPlacesText => 'your position, saved places and place search.';

  @override
  String get aboutFeedback => 'Feedback:';

  @override
  String get aboutFeedbackText =>
      'tell us what you think straight from the menu.';

  @override
  String get aboutSettings => 'Settings:';

  @override
  String get aboutSettingsText =>
      'everything above can be turned off or changed, as can the theme, the moving sky and the order of the tiles on the main screen.';

  @override
  String get aboutPrivacyHeading => 'Privacy';

  @override
  String get aboutPrivacy =>
      'Your location is rounded to about a kilometre on your phone before it is sent, even when you have given the app precise location. No account and no tracking. If you turn on Follow along in the background (off by default), the location is also read while the app is closed, about every 15 minutes and whenever another app has already got it, rounded the same way. The rain radar, weather warnings outside Sweden, road conditions, cloud cover right now and place names are fetched anonymously through the app\'s own server (api.himlaweather.com). Outside the Nordics the phone fetches the rain radar directly from EUMETNET, which only sees which part of Europe it is for (a square of about 1,000 km), not where you are. Feedback you send is emailed from there to the app\'s maker.';

  @override
  String get aboutSourcesHeading => 'Sources';

  @override
  String get aboutSources =>
      'Forecasts: Open-Meteo (CC BY 4.0), with models from ECMWF, DWD, NOAA, Météo-France, UK Met Office, MET Norway, DMI, KNMI, ECCC, JMA and CMA. Measurements: SMHI (CC BY 4.0). Weather warnings: SMHI, MET Norway and FMI (CC BY 4.0), DMI and the rest of Europe via MeteoAlarm (EUMETNET, CC BY 4.0), Germany DWD; warning areas Eurostat GISCO, © EuroGeographics for the administrative boundaries. Clouds right now in the neighbouring countries: DMI, FMI and MET Norway (CC BY 4.0). Satellite image for the clouds: contains modified EUMETSAT Meteosat data 2026 (CC BY 4.0). Rain radar: MET Norway (CC BY 4.0), outside the Nordics EUMETNET OPERA (CC BY 4.0) for the rain right now and Open-Meteo\'s 15-minute forecast ahead. Pollen: CAMS via Open-Meteo. Road weather: Trafikverket (Swedish Transport Administration), in Finland Fintraffic / digitraffic.fi (CC BY 4.0), in Denmark the Danish Road Directorate, Vejdirektoratet (vd.dk, CC BY 4.0), in Norway the Norwegian Public Roads Administration, Statens vegvesen (NLOD). Northern lights: NOAA Space Weather Prediction Center. Eclipses: USNO and NASA. Place names: the phone\'s own service, otherwise OpenStreetMap.';

  @override
  String get aboutNews => 'What\'s new';

  @override
  String get aboutNewsHint => 'What changed in each version';

  @override
  String get aboutLicenses => 'Licences';

  @override
  String get aboutLicensesHint =>
      'The font and the open packages the app is built on';

  @override
  String footerText(String app) {
    return '$app combines up to 13 weather models using its own formula for temperature, wind and precipitation.';
  }

  @override
  String footerMore(String app) {
    return 'Read more about $app';
  }

  @override
  String get moonNew => 'New moon';

  @override
  String get moonWaxingCrescent => 'Waxing crescent';

  @override
  String get moonFirstQuarter => 'First quarter';

  @override
  String get moonWaxingGibbous => 'Waxing gibbous';

  @override
  String get moonFull => 'Full moon';

  @override
  String get moonWaningGibbous => 'Waning gibbous';

  @override
  String get moonLastQuarter => 'Last quarter';

  @override
  String get moonWaningCrescent => 'Waning crescent';

  @override
  String get detPrecipitation => 'Precipitation';

  @override
  String get detDry => 'Dry';

  @override
  String detPrecipitationChance(int percent) {
    return 'next 24 hours, chance up to $percent%';
  }

  @override
  String get detNoRain => 'no rain in the next 24 hours';

  @override
  String get detModels => 'The models';

  @override
  String get detModelsAgree => 'Agree';

  @override
  String get detModelsMostlyAgree => 'Mostly agree';

  @override
  String get detModelsDisagree => 'Disagree';

  @override
  String detModelsSay(int count, String temperature) {
    return '$count models say $temperature right now';
  }

  @override
  String get detHumidity => 'Humidity';

  @override
  String get detPullToRefresh => 'pull down to refresh';

  @override
  String get detMuggy => 'muggy';

  @override
  String get detSlightlyMuggy => 'a little muggy';

  @override
  String get detVeryHumid => 'very humid air';

  @override
  String get detHumid => 'humid air';

  @override
  String get detPleasant => 'pleasant air';

  @override
  String get detDryAir => 'dry air';

  @override
  String detDewPoint(String feel, int dew) {
    return '$feel, dew point $dew°';
  }

  @override
  String get detFeelsLike => 'Feels like';

  @override
  String detFeelsColder(int degrees) {
    return 'the wind makes it feel $degrees° colder';
  }

  @override
  String detFeelsWarmer(int degrees) {
    return 'the humidity makes it feel $degrees° warmer';
  }

  @override
  String get detFeelsSame => 'just like the thermometer shows';

  @override
  String get uvLow => 'Low';

  @override
  String get uvModerate => 'Moderate';

  @override
  String get uvHigh => 'High';

  @override
  String get uvVeryHigh => 'Very high';

  @override
  String get uvExtreme => 'Extreme';

  @override
  String get uvIndex => 'UV index';

  @override
  String get detCouldNotFetch => 'could not fetch';

  @override
  String get uvNoSun => 'no sun to speak of';

  @override
  String uvPeakNoProtection(String time, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'peaks around $time $_temp0, no sun protection needed';
  }

  @override
  String uvProtection(String from, String to, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'sun protection recommended $from–$to $_temp0';
  }

  @override
  String get detWind => 'Wind';

  @override
  String detGusts(String speed) {
    return 'gusts up to $speed';
  }

  @override
  String get detSunMoon => 'Sun and moon';

  @override
  String get detPolarNight => 'Polar night';

  @override
  String get detMidnightSun => 'Midnight sun';

  @override
  String detDayLength(int hours, int minutes) {
    return 'the day is $hours h $minutes min';
  }

  @override
  String get moonUpAllDay => 'Up all day';

  @override
  String moonSets(String time) {
    return 'Sets $time';
  }

  @override
  String get moonNotToday => 'Not visible today';

  @override
  String moonRises(String time) {
    return 'Rises $time';
  }

  @override
  String moonFullest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'tonight',
    );
    return 'at its fullest $_temp0';
  }

  @override
  String moonDarkest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'tonight',
    );
    return 'at its darkest $_temp0';
  }

  @override
  String moonNextFull(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'tonight',
    );
    return 'full moon $_temp0';
  }

  @override
  String moonNextNew(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'tonight',
    );
    return 'new moon $_temp0';
  }

  @override
  String get pollen => 'Pollen';

  @override
  String get pollenLow => 'Low levels';

  @override
  String get pollenModerate => 'Moderate levels';

  @override
  String get pollenHigh => 'High levels';

  @override
  String get pollenVeryHigh => 'Very high levels';

  @override
  String get pollenMissing => 'Missing';

  @override
  String get pollenCouldNotFetch => 'could not fetch the pollen forecast';

  @override
  String get pollenNone => 'No pollen';

  @override
  String get pollenNoneHint => 'no levels to speak of today';

  @override
  String get widgetSmall => 'Small';

  @override
  String get widgetSmallText =>
      'The weather now, today\'s high and low and the next rain.';

  @override
  String get widgetStrip => 'Slim row';

  @override
  String get widgetStripText =>
      'The same on one line, with the wind. Takes the least space.';

  @override
  String get widgetMedium => 'Medium';

  @override
  String get widgetMediumText => 'The weather now and the next five hours.';

  @override
  String get widgetDays => 'Medium with days';

  @override
  String get widgetDaysText =>
      'Like Large but more compact: now, the hours and two days ahead.';

  @override
  String get widgetLarge => 'Large';

  @override
  String get widgetLargeText => 'Now, the hours and three days ahead.';

  @override
  String get widgetCannotAdd =>
      'The home screen cannot accept widgets from the app. Add it from the home screen instead.';

  @override
  String get widgetIntro =>
      'Put the weather on your home screen. All five can be resized and then show more or less. They update by themselves.';

  @override
  String get widgetLook => 'Appearance';

  @override
  String get widgetBackground => 'Background';

  @override
  String get widgetSolidHint => 'Fully covers';

  @override
  String get widgetGlassHint => 'The wallpaper shows faintly';

  @override
  String get widgetClearHint => 'The wallpaper shows through';

  @override
  String get widgetSolid => 'Solid';

  @override
  String get widgetGlass => 'Mostly solid';

  @override
  String get widgetClear => 'See-through';

  @override
  String get widgetNone => 'None';

  @override
  String get widgetNoneHint => 'Only text and icons. Pick Light for dark text';

  @override
  String widgetExample(String name) {
    return 'Example of the $name widget';
  }

  @override
  String get widgetAdd => 'Add';

  @override
  String get widgetFromHome => 'From the home screen';

  @override
  String widgetFromHomeText(String app) {
    return 'Touch and hold an empty spot on the home screen, choose Widgets and look for $app.';
  }

  @override
  String get save => 'Save';

  @override
  String get undo => 'Undo';

  @override
  String get placesNameHint => 'For example Home';

  @override
  String get placesNoPosition => 'Can\'t find a position right now';

  @override
  String get placesSaveHere => 'Save my position';

  @override
  String get placesSaveHereHint => 'For example as Home or Work';

  @override
  String get placesSearch => 'Search for a place';

  @override
  String get placesClear => 'Clear';

  @override
  String get placesNotFound => 'No place found with that name.';

  @override
  String get placesSearchFailed =>
      'Could not search right now. Check your connection and try again.';

  @override
  String get placesSearchRetry => 'Try again';

  @override
  String get placesMyPosition => 'My position';

  @override
  String get placesMyPositionHint => 'Where you are right now';

  @override
  String get placesSaved => 'Saved places';

  @override
  String placesRemove(String name) {
    return 'Remove $name';
  }

  @override
  String placesRemoved(String name) {
    return '$name removed';
  }

  @override
  String get placesRename => 'Rename';

  @override
  String get placesAbout =>
      'Tap a place to see the weather there, touch and hold to rename it. Notifications always follow where you are, even when you are looking at a saved place.';

  @override
  String get now => 'Now';

  @override
  String get hourlyHint => 'shows the hours ahead';

  @override
  String get hourlyPullToRefresh => 'Pull down on the home screen to refresh.';

  @override
  String get hourlyRainAbout =>
      'The next 24 hours. The bar shows the chance of rain, the number how much.';

  @override
  String get hourlyUvAbout =>
      'The sunny hours of the next 24. From UV 3 sun protection is recommended.';

  @override
  String get hourlyAbout => 'The next 24 hours, hour by hour';

  @override
  String hourlyGusts(String speed) {
    return 'gusts $speed';
  }

  @override
  String hourlyDewPoint(int dew) {
    return 'dp $dew°';
  }

  @override
  String hourlyFeelsColder(String span) {
    return 'The wind makes it feel $span colder than the thermometer shows.';
  }

  @override
  String hourlyFeelsWarmer(String span) {
    return 'The humidity makes it feel $span warmer.';
  }

  @override
  String get hourlyFeelsSame =>
      'It feels like the thermometer shows for the next 24 hours.';

  @override
  String get hourlyLegendFeels => 'feels like';

  @override
  String get hourlyLegendThermometer => 'thermometer';

  @override
  String get lookThunderShowers => 'Thundershowers';

  @override
  String get lookThunder => 'Thunder';

  @override
  String get lookFog => 'Fog';

  @override
  String get lookStarry => 'Clear';

  @override
  String get lookSun => 'Sunny';

  @override
  String get lookPartly => 'Partly cloudy';

  @override
  String get lookMostlyCloudy => 'Mostly cloudy';

  @override
  String get lookOvercast => 'Overcast';

  @override
  String get lookLightShowers => 'Light showers';

  @override
  String get lookDrizzle => 'Drizzle';

  @override
  String get lookRainShowers => 'Rain showers';

  @override
  String get lookRain => 'Rain';

  @override
  String get lookSleet => 'Sleet';

  @override
  String get lookSnowShowers => 'Snow showers';

  @override
  String get lookSnow => 'Snow';

  @override
  String get windCalm => 'Calm';

  @override
  String get windLight => 'Light wind';

  @override
  String get windModerate => 'Moderate wind';

  @override
  String get windFresh => 'Fresh wind';

  @override
  String get windStrong => 'Strong wind';

  @override
  String get windStorm => 'Storm';

  @override
  String get windHurricane => 'Hurricane';

  @override
  String get menu => 'Menu';

  @override
  String get menuAboutHint => 'Version, sources, privacy and licences';

  @override
  String homeChangePlace(String place) {
    return '$place, change place';
  }

  @override
  String homeMaxMin(int high, int low) {
    return 'High $high°, low $low°';
  }

  @override
  String homeDayNight(int high, int low) {
    return 'Day $high°   Night $low°';
  }

  @override
  String get homeComingDays => 'Coming days';

  @override
  String get homeRightNow => 'Right now';

  @override
  String get homeSummary => 'Summary';

  @override
  String get homeHourly => 'Hour by hour';

  @override
  String get noThanks => 'No thanks';

  @override
  String get dailyAskText =>
      'A short notification with the weather for the morning, afternoon and evening, at 06, 12 and 18 (you can change the times under Notifications).\n\nFor the notifications the app needs the Alarms & reminders permission, so they arrive on time.';

  @override
  String get dailyAskYes => 'Yes, allow';

  @override
  String get warningTapForMore => 'Tap to read more.';

  @override
  String get readMore => 'Read more';

  @override
  String warningSource(String source) {
    return 'Source: $source';
  }

  @override
  String newsTitle(String app) {
    return 'New in $app';
  }

  @override
  String get newsMore => 'Read more';

  @override
  String newsInAbout(String app) {
    return 'More about each change under About $app → What\'s new.';
  }

  @override
  String newsTitleVersion(String app, String version) {
    return 'New in $app $version';
  }

  @override
  String get updateTitle => 'New version available';

  @override
  String updateText(String app, String version) {
    return '$app $version is available. Download the file and open it to update. Places and settings are kept.';
  }

  @override
  String get testerThanksTitle => 'Thank you for testing!';

  @override
  String testerThanksText(String app) {
    return 'A big thank you for helping test $app! The app is now released for everyone on GitHub and himlaweather.com, and it will soon be on IzzyOnDroid and F-Droid too.\n\nA version for Google Play is on the way. To be approved there, the app first has to be tested for a while in Google\'s own test, and we would be glad if you want to take part. More information will follow when it is time.\n\nYou don\'t need to do anything now. Your app keeps updating as usual.';
  }

  @override
  String get playTestTitle => 'Join the Google Play test';

  @override
  String playTestText(String app) {
    return '$app is coming to Google Play. Before Google approves the app, at least 12 people have to test it there for 14 days, and we would be really glad if you want to be one of them.\n\n1. Join the test group with the Google account that the Play Store on your phone uses.\n2. Open the test page and tap Become a tester.\n3. The Play Store shows Open, because you already have the app. Then you\'re done. If it shows Install, tap it: it replaces the app you have now, and your places and settings are kept.\n\nKeep the app for at least 14 days. Updates then come through Play.\n\nWhen you join the group we see your email address, but no one else in the group does.';
  }

  @override
  String get playTestGroup => '1. Join the test group';

  @override
  String get playTestJoin => '2. Become a tester';

  @override
  String get menuPlayTest => 'The Google Play test';

  @override
  String get menuPlayTestHint => 'Help get the app approved on Play';

  @override
  String get later => 'Later';

  @override
  String get download => 'Download';

  @override
  String get rainNoneTwoHours => 'No rain in the next two hours';

  @override
  String get rainRadar => 'Rain radar';

  @override
  String get rainForecastTitle => 'Rain in the next few hours';

  @override
  String rainRadarSource(String time) {
    return 'Radar from MET Norway, $time';
  }

  @override
  String rainForecastSource(String time) {
    return 'Open-Meteo forecast in 15-minute steps, $time';
  }

  @override
  String rainObservedSource(String radar, String time) {
    return 'Radar now from EUMETNET, $radar. Forecast from Open-Meteo, $time';
  }

  @override
  String get rainLight => 'light';

  @override
  String get rainHeavy => 'heavy';

  @override
  String homeError(String error) {
    return 'Could not fetch the weather. Pull down to try again.\n\n$error';
  }

  @override
  String homeNoPosition(String place) {
    return 'No position, showing $place';
  }

  @override
  String homeLocationOff(String place) {
    return 'Location is off on your phone, showing $place';
  }

  @override
  String get homeLocationTurnOn => 'Tap here to turn location on';

  @override
  String get homeLocationSettings => 'Open location settings';

  @override
  String get homeUpdating => 'Updating…';

  @override
  String get homeFindingPlace => 'Finding your location…';

  @override
  String homeUpdateFailed(String time) {
    return 'Could not update, showing $time';
  }

  @override
  String homeUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String homeClockThere(String time) {
    return 'The time there is $time';
  }

  @override
  String get homeYourPlace => 'Your location';

  @override
  String get feedbackFailed =>
      'Could not send. Check your connection and try again.';

  @override
  String get feedbackThanks => 'Thanks for your feedback!';

  @override
  String get feedbackPrivacy => 'The app version is sent along, nothing else.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get night => 'Night';

  @override
  String daySpoken(
    String day,
    String weather,
    String high,
    String low,
    int rain,
  ) {
    return '$day: $weather, high $high, low $low, chance of rain $rain percent';
  }

  @override
  String partSpoken(String part, String weather, String temp, int rain) {
    return '$part: $weather, $temp, chance of rain $rain percent';
  }

  @override
  String get warningYellow => 'Yellow warning';

  @override
  String get warningOrange => 'Orange warning';

  @override
  String get warningRed => 'Red warning';

  @override
  String get roadsSevere => 'Very difficult road conditions';

  @override
  String get roadsSlippery => 'Risk of slippery roads';

  @override
  String roadsSlipperySurface(String surface) {
    return 'Risk of slippery roads: road surface $surface';
  }

  @override
  String roadsSurface(String surface, String station) {
    return 'Road surface $surface ($station)';
  }

  @override
  String roadsSurfaceAir(String surface, String air, String station) {
    return 'Road surface $surface, air $air ($station)';
  }

  @override
  String get pollenAlder => 'Alder';

  @override
  String get pollenBirch => 'Birch';

  @override
  String get pollenGrass => 'Grass';

  @override
  String get pollenMugwort => 'Mugwort';

  @override
  String get tipDismiss => 'Don\'t show this tip again';

  @override
  String roadsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count more stretches',
      one: '+ 1 more stretch',
    );
    return '$_temp0';
  }

  @override
  String get roadsSource =>
      'Source: Trafikverket (Swedish Transport Administration)';

  @override
  String get roadsSourceFintraffic =>
      'Source: Fintraffic / digitraffic.fi, licence CC BY 4.0';

  @override
  String get roadsSourceVejdirektoratet =>
      'Source: Danish Road Directorate (vd.dk), licence CC BY 4.0';

  @override
  String get roadsSourceVegvesen =>
      'Source: Norwegian Public Roads Administration (Statens vegvesen), licence NLOD';

  @override
  String roadsObserved(String state, String station) {
    return '$state on the road ($station)';
  }

  @override
  String get roadsRiskLine => 'Risk of difficult road conditions';

  @override
  String get roadsVeryDifficultLine => 'Very difficult road conditions';

  @override
  String roadsSince(String when, String time, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'today': 'since $time',
      'yesterday': 'since yesterday $time',
      'other': 'since $day $time',
    });
    return '$_temp0';
  }

  @override
  String get kmhSpoken => 'kilometres per hour';

  @override
  String get msSpoken => 'metres per second';

  @override
  String hourSpoken(int hour, String temp, int rain, String wind) {
    return '$hour o\'clock, $temp, chance of rain $rain percent, wind $wind';
  }

  @override
  String hourSpokenRain(
    int hour,
    String temp,
    String mm,
    int rain,
    String wind,
  ) {
    return '$hour o\'clock, $temp, $mm millimetres, chance of rain $rain percent, wind $wind';
  }

  @override
  String degreesSpoken(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value degrees',
      one: '$value degree',
    );
    return '$_temp0';
  }

  @override
  String get compassNorth => 'N';

  @override
  String get compassEast => 'E';

  @override
  String get compassSouth => 'S';

  @override
  String get compassWest => 'W';

  @override
  String get appName => 'Himla Weather';

  @override
  String get whenSoon => 'soon';

  @override
  String get whenNow => 'now';

  @override
  String get whenMidnight => 'around midnight';

  @override
  String whenNight(String time) {
    return 'overnight around $time';
  }

  @override
  String whenToday(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'this morning',
      'morning': 'this morning',
      'afternoon': 'this afternoon',
      'other': 'this evening',
    });
    return '$_temp0 around $time';
  }

  @override
  String whenTomorrow(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'morning',
      'morning': 'morning',
      'afternoon': 'afternoon',
      'other': 'evening',
    });
    return 'tomorrow $_temp0 around $time';
  }

  @override
  String whenInDays(int days) {
    return 'in $days days';
  }

  @override
  String get radarSoon => 'shortly';

  @override
  String radarInMinutes(int minutes) {
    return 'in about $minutes min';
  }

  @override
  String radarAt(String time) {
    return 'around $time';
  }

  @override
  String sumRestOfDay(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snowy',
      'other': 'Rainy',
    });
    return '$_temp0 for the rest of the day.';
  }

  @override
  String sumNowUntil(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'It\'s snowing',
      'other': 'It\'s raining',
    });
    return '$_temp0 now, but it stops $when.';
  }

  @override
  String sumNowHours(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'It\'s snowing',
      'other': 'It\'s raining',
    });
    return '$_temp0 now and for the next couple of hours.';
  }

  @override
  String sumComes(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snow',
      'other': 'Rain',
    });
    return '$_temp0 arrives $when.';
  }

  @override
  String sumComesAmount(String kind, String when, int mm) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Snow',
      'other': 'Rain',
    });
    return '$_temp0 arrives $when, about $mm mm.';
  }

  @override
  String sumDryThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    return 'Dry for the next few hours, but $_temp0 arrives $when.';
  }

  @override
  String sumDryDayThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    return 'Dry all day, but $_temp0 arrives $when.';
  }

  @override
  String sumMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    return 'A little $_temp0 may arrive $when.';
  }

  @override
  String sumDryMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    return 'Dry for the next few hours, but a little $_temp0 may arrive $when.';
  }

  @override
  String sumDryDayMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    return 'Dry all day, but a little $_temp0 may arrive $when.';
  }

  @override
  String sumMoreMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    return 'A little more $_temp0 may arrive $when.';
  }

  @override
  String sumMore(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    return 'More $_temp0 $when.';
  }

  @override
  String get sumDryStarry => 'Dry and starry.';

  @override
  String get sumDrySunny => 'Sunny and dry.';

  @override
  String get sumDryPartly => 'Partly cloudy and dry.';

  @override
  String sumJustWet(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    String _temp1 = intl.Intl.selectLogic(kind, {
      'snow': 'a few flakes',
      'other': 'a few drops',
    });
    return 'A break after the $_temp0, but $_temp1 may still fall.';
  }

  @override
  String sumFallingNear(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Light snow nearby, a few flakes may fall here too',
      'sleet': 'Light sleet nearby, a little may fall here too',
      'other': 'Light rain nearby, a few drops may fall here too',
    });
    return '$_temp0.';
  }

  @override
  String get sumDryGrey => 'Grey but dry.';

  @override
  String sumDryClearing(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'starry',
      'other': 'sunny',
    });
    return 'Cloudy now, but dry and $_temp0 $when.';
  }

  @override
  String sumDryClouding(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'Clear',
      'other': 'Sunny',
    });
    return '$_temp0 now, but clouding over $when.';
  }

  @override
  String get repeatWeather => 'rain;snow;shower;drizzle;sleet';

  @override
  String get repeatTimes => 'evening|tonight;overnight;morning;today';

  @override
  String get repeatAllDay => 'rest of the day';

  @override
  String get repeatPause => 'stops|dry';

  @override
  String get tipCozy1 => 'A perfect evening for a really good film.';

  @override
  String get tipCozy2 => 'Just the evening for a good book on the sofa.';

  @override
  String get tipCozy3 =>
      'Stay-in weather tonight, time for a board game perhaps?';

  @override
  String get tipCozy4 =>
      'A good evening to cook something tasty that can simmer for a while.';

  @override
  String get tipCozy5 => 'The sofa and a film with some popcorn, perhaps?';

  @override
  String get tipGardenEvening =>
      'The garden gets its water tonight, so you can take it easy.';

  @override
  String get tipSnowEvening1 => 'A perfect evening for a cup of hot chocolate.';

  @override
  String get tipSnowEvening2 =>
      'Light a candle tonight and enjoy the view from the window.';

  @override
  String get tipSnowEvening3 =>
      'A lovely evening for a blanket and a good series.';

  @override
  String get tipSnowEvening4 => 'Cosy inside and beautiful outside tonight.';

  @override
  String get tipSnowEvening5 => 'Time for a snowman tomorrow?';

  @override
  String get tipAdventEvening =>
      'Time for mulled wine and gingerbread tonight, perhaps?';

  @override
  String get tipRainAgain1 => 'Rain again tonight.';

  @override
  String get tipRainAgain2 => 'The rain continues tonight.';

  @override
  String get tipSnowAgain1 => 'Snow again tonight.';

  @override
  String get tipSnowAgain2 => 'More snow tonight.';

  @override
  String get tipMittens => 'Mitten weather on the way.';

  @override
  String get tipBeanie => 'Snow on the way, a beanie is good to have.';

  @override
  String get tipMittens2 => 'Snow on the way, get the mittens out.';

  @override
  String get tipMittens3 =>
      'Snow is on its way, a scarf and mittens will come in handy.';

  @override
  String get tipMittens4 => 'Time for mittens, snow is coming.';

  @override
  String get tipBoots => 'Lots of snow on the way, time to get the boots out.';

  @override
  String get tipMittensNow1 => 'Mitten weather today.';

  @override
  String get tipMittensNow2 => 'Get the mittens out today.';

  @override
  String get tipMittensNow3 => 'A scarf and mittens will come in handy today.';

  @override
  String get tipMittensNow4 => 'Time for mittens.';

  @override
  String get tipBeanieNow => 'A beanie is good to have today.';

  @override
  String tipCold1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Cold $_temp0, don\'t forget your hat!';
  }

  @override
  String tipCold2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Brrr, scarf weather $_temp0.';
  }

  @override
  String tipColdAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Cold again $_temp0.';
  }

  @override
  String tipColdAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Still cold $_temp0.';
  }

  @override
  String tipHot1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Really warm $_temp0, don\'t forget your water bottle!';
  }

  @override
  String tipHot2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Summer heat $_temp0, perfect for a swim?';
  }

  @override
  String tipHotAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Warm again $_temp0.';
  }

  @override
  String tipHotAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'More summer heat $_temp0.';
  }

  @override
  String tipSunnyAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Sunny and warm again $_temp0.';
  }

  @override
  String tipSunnyAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'More lovely weather $_temp0.';
  }

  @override
  String tipHeat(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Very hot $_temp0, up to $temp°. Drink plenty and find shade when the sun is at its strongest.';
  }

  @override
  String tipHeatAgain(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'tomorrow',
      'other': 'today',
    });
    return 'Still very hot $_temp0, up to $temp°.';
  }

  @override
  String get tipFrostMorning =>
      'Frost in the morning, so you may need the ice scraper.';

  @override
  String get tipFrostTonight =>
      'Frost tonight, so you may need the ice scraper early tomorrow.';

  @override
  String tipWindy(String when, String gusts) {
    return 'Windy $when with gusts up to $gusts, hold on to your hat.';
  }

  @override
  String tipWindyNight(String when, String gusts) {
    return 'Windy $when with gusts up to $gusts, hold on to your hat if you\'re out then.';
  }

  @override
  String tipWindyAgain(String gusts) {
    return 'Windy again, gusts up to $gusts.';
  }

  @override
  String get tipUmbrellaToday => 'An umbrella will be good company today.';

  @override
  String get tipUmbrellaTomorrow => 'Put the umbrella out for tomorrow.';

  @override
  String get tipUmbrellaMorning => 'You may need an umbrella in the morning.';

  @override
  String get tipUmbrellaTomorrowMorning =>
      'Put the umbrella out for tomorrow morning.';

  @override
  String get tipWhileYouSleep => 'Most of it falls while you sleep.';

  @override
  String tipLovely(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Lovely weather tomorrow, make the most of it outside!',
      'other': 'Lovely weather, make the most of it outside!',
    });
    return '$_temp0';
  }

  @override
  String tipFreshAir(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Clear, fresh air tomorrow, lovely weather for a walk.',
      'other': 'Clear, fresh air, lovely weather for a walk.',
    });
    return '$_temp0';
  }

  @override
  String get ncLightRain => 'Light rain';

  @override
  String get ncRain => 'Rain';

  @override
  String get ncHeavyRain => 'Heavy rain';

  @override
  String get ncLightSleet => 'Light sleet';

  @override
  String get ncSleet => 'Sleet';

  @override
  String get ncLightSnow => 'Light snow';

  @override
  String get ncSnow => 'Snow';

  @override
  String get ncHeavySnow => 'Heavy snow';

  @override
  String ncNowLasting(String word) {
    return '$word now, looks set to continue';
  }

  @override
  String ncStopsSoon(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'The snow',
      'sleet': 'The sleet',
      'other': 'The rain',
    });
    return '$_temp0 stops shortly';
  }

  @override
  String ncNowStops(String word, String at) {
    return '$word now, stops $at';
  }

  @override
  String ncMore(String text, String kind, String at) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'snow',
      'other': 'rain',
    });
    return '$text, but more $_temp0 $at';
  }

  @override
  String ncLasting(String word, String when) {
    return '$word $when, looks set to last';
  }

  @override
  String ncShower(String kind, String when, int minutes) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Short snow shower',
      'sleet': 'Short sleet shower',
      'other': 'Short shower',
    });
    return '$_temp0 $when, lasts about $minutes min';
  }

  @override
  String ncLasts(String word, String when, int minutes) {
    return '$word $when, lasts about $minutes min';
  }

  @override
  String ncLastsUntil(String word, String when, String time) {
    return '$word $when, lasts until around $time';
  }

  @override
  String get ncSoon => 'shortly';

  @override
  String ncInMinutes(int minutes) {
    return 'in $minutes min';
  }

  @override
  String ncAround(String time) {
    return 'around $time';
  }

  @override
  String clockHour(int hour) {
    return '$hour:00';
  }

  @override
  String get dayToday => 'today';

  @override
  String get dayTomorrow => 'tomorrow';

  @override
  String weekdayInSentence(String day) {
    return '$day';
  }

  @override
  String get warnUntilFurther => 'In effect until further notice';

  @override
  String warnNowUntil(String time) {
    return 'In effect now until $time';
  }

  @override
  String warnFrom(String from) {
    return 'From $from';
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
    return 'Again $time';
  }

  @override
  String warnRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String tipWhen(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'tonight': 'tonight',
      'thisEvening': 'this evening',
      'today': 'today',
      'tomorrowMorning': 'tomorrow morning',
      'tomorrowEvening': 'tomorrow evening',
      'tomorrow': 'tomorrow',
      'morning': '$day morning',
      'evening': '$day evening',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String tipWinterTyres(String what, String when) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'snow': 'Snow',
      'risk': 'Possible sub-zero temperatures',
      'other': 'Sub-zero temperatures',
    });
    return '$_temp0 $when, time to switch to winter tyres?';
  }

  @override
  String get tipSummerTyres =>
      'No frosty nights in sight, time for summer tyres?';

  @override
  String tipTyreRulesWinter(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Studded tyres are allowed from 1 October, and winter tyres are required 1 December–31 March in winter road conditions.',
      'no': 'From 1 November studded tyres are allowed, and tyres must have at least 3 mm of tread.',
      'noNorth': 'From 16 October studded tyres are allowed, and tyres must have at least 3 mm of tread.',
      'dk': 'From 1 November studded tyres are allowed. Winter tyres are not required, but tyres must not be clearly unsuitable for the road conditions.',
      'fi': 'From 1 November winter tyres are required when the weather or road conditions call for them, and studded tyres are allowed.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tipTyreRulesSummer(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'From 16 April studded tyres must come off, unless there are winter road conditions.',
      'no': 'From the Monday after Easter Monday studded tyres must come off, unless the road conditions call for them.',
      'noNorth': 'From 1 May studded tyres must come off, unless the road conditions call for them.',
      'dk': 'From 16 April studded tyres must come off.',
      'fi': 'From 1 April studded tyres must come off, unless the weather or road conditions call for them.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tipPruneSpring =>
      'A good day to prune the apple trees: dry and no hard frost. Late winter suits young trees that need shaping.';

  @override
  String get tipPruneSummer =>
      'A good day for summer pruning of the apple trees: dry weather. July–September slows the growth of older trees.';

  @override
  String tipFrostPlants(String temp) {
    return 'Risk of frost tonight, down to $temp: cover or bring in tender plants.';
  }

  @override
  String tipAurora(int kp) {
    return 'Chance of northern lights tonight: clear skies and high auroral activity (Kp $kp). Look north, away from the street lights.';
  }

  @override
  String tipMushrooms(int mm) {
    return 'Good mushroom weather: $mm mm of rain in the last few days and mild ahead. Mushrooms usually appear a few days after the rain.';
  }

  @override
  String get calChristmasEve => 'Merry Christmas!';

  @override
  String get calChristmasDay => 'Merry Christmas! Christmas Day today';

  @override
  String get calNewYearsEve => 'New Year\'s Eve, Happy New Year!';

  @override
  String get calNewYear => 'Happy New Year!';

  @override
  String get calLucia => 'Happy Lucia Day!';

  @override
  String calAdvent(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'First',
      '2': 'Second',
      '3': 'Third',
      'other': 'Fourth',
    });
    return '$_temp0 Sunday of Advent';
  }

  @override
  String get calEaster => 'Happy Easter!';

  @override
  String calShroveTuesday(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Shrove Tuesday, time for a semla!',
      'other': 'Shrove Tuesday in Sweden and Finland, time for a semla!',
    });
    return '$_temp0';
  }

  @override
  String calMidsummer(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Happy Midsummer!',
      'other': 'Midsummer\'s Eve in Sweden and Finland',
    });
    return '$_temp0';
  }

  @override
  String calNationalDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Sweden\'s National Day',
      'other': 'Sweden\'s National Day',
    });
    return '$_temp0';
  }

  @override
  String calWalpurgis(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Walpurgis Night, the spring bonfires are lit tonight',
      'other': 'Walpurgis Night in Sweden, the spring bonfires are lit tonight',
    });
    return '$_temp0';
  }

  @override
  String get calValentine => 'Valentine\'s Day';

  @override
  String calWaffle(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Waffle Day',
      'other': 'Waffle Day in Sweden and Norway',
    });
    return '$_temp0';
  }

  @override
  String calCinnamonBun(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Cinnamon Bun Day',
      'other': 'Cinnamon Bun Day in Sweden and Finland',
    });
    return '$_temp0';
  }

  @override
  String calMothersDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mother\'s Day',
      'other': 'Mother\'s Day in Sweden',
    });
    return '$_temp0';
  }

  @override
  String calFathersDay(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Father\'s Day',
      'other': 'Father\'s Day in Sweden, Norway and Finland',
    });
    return '$_temp0';
  }

  @override
  String calAllSaints(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'All Saints\' Day',
      'other': 'All Saints\' Day in Sweden and Finland',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Norway\'s Constitution Day, happy 17 May!',
      'other': 'Norway\'s Constitution Day',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Constitution Day and Father\'s Day',
      'other': 'Constitution Day and Father\'s Day in Denmark',
    });
    return '$_temp0';
  }

  @override
  String calIndependenceDayFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Finland\'s Independence Day',
      'other': 'Finland\'s Independence Day',
    });
    return '$_temp0';
  }

  @override
  String calFastelavn(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Shrove Sunday, time for a cream bun!',
      'other': 'Shrove Sunday in Norway and Denmark',
    });
    return '$_temp0';
  }

  @override
  String calStHans(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'St John\'s Eve, the bonfires are lit tonight',
      'other': 'St John\'s Eve in Norway and Denmark',
    });
    return '$_temp0';
  }

  @override
  String calVappuEve(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Vappu Eve, happy Vappu!',
      'other': 'Vappu Eve in Finland',
    });
    return '$_temp0';
  }

  @override
  String calVappu(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Happy Vappu!',
      'other': 'Vappu in Finland',
    });
    return '$_temp0';
  }

  @override
  String calRuneberg(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Runeberg Day, time for a Runeberg tart!',
      'other': 'Runeberg Day in Finland, time for a Runeberg tart!',
    });
    return '$_temp0';
  }

  @override
  String calMortensaften(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'St Martin\'s Eve, time for roast duck!',
      'other': 'St Martin\'s Eve in Denmark, time for roast duck!',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mother\'s Day',
      'other': 'Mother\'s Day in Norway',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayDkFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Mother\'s Day',
      'other': 'Mother\'s Day in Denmark and Finland',
    });
    return '$_temp0';
  }

  @override
  String calAllSaintsNoDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'All Saints\' Day',
      'other': 'All Saints\' Day in Norway and Denmark',
    });
    return '$_temp0';
  }

  @override
  String get calSummerTime =>
      'Summer time tonight, the clocks go forward an hour';

  @override
  String get calWinterTime => 'Winter time tonight, the clocks go back an hour';

  @override
  String skyLunarEclipse(String kind, String when, String time) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'total': 'Total lunar eclipse',
      'other': 'Partial lunar eclipse',
    });
    String _temp1 = intl.Intl.selectLogic(when, {
      'evening': 'this evening',
      'day': 'today',
      'other': 'overnight',
    });
    return '$_temp0 $_temp1, at its peak $time';
  }

  @override
  String skySolarEclipse(int percent, String time) {
    return 'Solar eclipse today: $percent% of the sun is covered, at its peak $time';
  }

  @override
  String skyMeteors(String name, String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': ', and the sky will be clear',
      'some': ', with a few clouds',
      'cloudy': ', but it looks cloudy',
      'other': '',
    });
    return '$name tonight: shooting stars$_temp0';
  }

  @override
  String get meteorQuadrantids => 'The Quadrantids';

  @override
  String get meteorLyrids => 'The Lyrids';

  @override
  String get meteorPerseids => 'The Perseids';

  @override
  String get meteorOrionids => 'The Orionids';

  @override
  String get meteorLeonids => 'The Leonids';

  @override
  String get meteorGeminids => 'The Geminids';

  @override
  String get skySpringEquinox =>
      'Spring equinox, day and night are equally long';

  @override
  String get skyAutumnEquinox =>
      'Autumn equinox, day and night are equally long';

  @override
  String get skyWinterSolstice =>
      'Winter solstice, from now on the days get longer';

  @override
  String get skySummerSolstice =>
      'Summer solstice, the longest day of the year';

  @override
  String get moonFullToday => 'Full moon today';

  @override
  String get moonNewToday => 'New moon today';

  @override
  String get moonSuperToday => 'Supermoon today, the full moon is extra close';

  @override
  String recFirstHotDay(String temp) {
    return 'The year\'s first hot day (30°), up to $temp';
  }

  @override
  String recFirstSummerDay(String temp) {
    return 'The year\'s first summer day (25°), up to $temp';
  }

  @override
  String recWarmestDay(String temp) {
    return 'The warmest day of the year so far, up to $temp';
  }

  @override
  String get recTropicalNight =>
      'A tropical night tonight, above 20° all night';

  @override
  String get recFirstFrost => 'The first frosty night of the autumn tonight';

  @override
  String recFirstMinus10(String temp) {
    return 'The season\'s first night of −10°, down to $temp';
  }

  @override
  String recColdestNight(String temp) {
    return 'The coldest night of the winter so far, down to $temp';
  }

  @override
  String get recFirstIceDay =>
      'The winter\'s first ice day, below zero all day';

  @override
  String get recFirstSnow => 'The first snow of the season!';

  @override
  String errForecastStatus(int code) {
    return 'Open-Meteo answered $code';
  }

  @override
  String get errForecastBad => 'Unexpected answer from Open-Meteo';

  @override
  String get settingsClock => 'Clock';

  @override
  String get settingsClockHint => '24-hour or 12-hour';

  @override
  String get settingsClock24 => '24 h';

  @override
  String get settingsClock12 => '12 h';

  @override
  String get roadNormal => 'Normal';

  @override
  String get roadDifficultRisk => 'Difficult (risk)';

  @override
  String get roadDifficult => 'Difficult';

  @override
  String get roadVeryDifficult => 'Very difficult';

  @override
  String get roadIceSnow => 'Ice and snow on the road';

  @override
  String get roadSlipperyRisk => 'Risk of slippery roads';

  @override
  String get roadSlippery => 'Slippery roads';

  @override
  String get roadFallingTemp => 'Falling temperature';

  @override
  String get roadFrost => 'Frost';

  @override
  String get roadHoarFrost => 'Hoar frost';

  @override
  String get roadSnowfall => 'Snowfall';

  @override
  String get roadFreezingRain => 'Freezing rain';

  @override
  String get roadDriftingSnow => 'Drifting snow';

  @override
  String get roadSlush => 'Slush';

  @override
  String get roadIce => 'Ice';

  @override
  String get roadSnow => 'Snow';

  @override
  String get roadRain => 'Rain';

  @override
  String get mphSpoken => 'miles per hour';

  @override
  String get roadSlipperySurface => 'Slippery road surface';

  @override
  String get roadFog => 'Fog';

  @override
  String get roadMeltwater => 'Meltwater';

  @override
  String get roadStrongWinds => 'Strong winds';

  @override
  String get roadSnowSmoke => 'Blowing snow';

  @override
  String get roadPartlyIcy => 'Patches of ice';

  @override
  String get pollenAbout =>
      'Each day\'s highest level per type, from Europe\'s pollen forecast (CAMS)';

  @override
  String get pollenHint => 'shows the days ahead';

  @override
  String welcomeTitle(String app) {
    return 'Welcome to $app';
  }

  @override
  String get welcomeText =>
      'The forecast combines 13 weather models instead of trusting just one, weighted by how well they do in Sweden. This is a test version: please tell us what you think under Feedback in the menu.';

  @override
  String get welcomeUseTitle => 'Pull and tap';

  @override
  String get welcomeUseText =>
      'Pull down on the main screen to get the latest. Tap the info tiles for more: hour by hour, the days ahead, rain and pollen. Under Places in the menu you change place or save more.';

  @override
  String get welcomeAskTitle => 'Location and notifications';

  @override
  String get welcomeAskText =>
      'In a moment your phone asks about your location and notifications. Choose precise location so the app keeps up when you are driving, for example. The precise location stays on your phone. For your privacy it is rounded to about a kilometre before anything is sent, so the servers only get an approximate, anonymous location and store nothing about you.\n\nThe notifications tell you when rain is on its way, about weather warnings and when it\'s time to change tyres, and give today\'s weather morning, midday and evening. You can change it all under Notifications in the menu.';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeNext => 'Next';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomeClose => 'Close';

  @override
  String get aboutWelcome => 'Welcome';

  @override
  String get aboutWelcomeHint => 'the pages shown the first time';

  @override
  String get welcomeTextPublic =>
      'The forecast combines 13 weather models instead of trusting just one, weighted by how well they do in Sweden.';

  @override
  String get settingsLanguageTrialPublic =>
      'This translation is on trial: please tell us through Help and support in the menu if something sounds wrong.';

  @override
  String get menuHelp => 'Help and support';

  @override
  String get menuHelpHint => 'Common questions and how to reach us';

  @override
  String get aboutLinksHeading => 'Links';

  @override
  String get aboutRate => 'Rate the app';

  @override
  String get aboutRateHint => 'Feel free to write a review on Google Play';

  @override
  String get menuShare => 'Share the app';

  @override
  String get menuShareHint => 'Send a link to a friend';

  @override
  String shareText(Object app, Object url) {
    return '$app, a free weather app without ads, with rain radar, weather warnings and widgets: $url';
  }

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutPrivacyLink => 'Privacy policy';

  @override
  String get aboutPrivacyLinkHint => 'The full policy on the website';

  @override
  String get aboutSourceCode => 'Source code';

  @override
  String get aboutSourceCodeHint => 'Open source on GitHub (LGPL-3.0)';

  @override
  String get aboutCoffee => 'Buy a coffee';

  @override
  String get aboutCoffeeHint => 'Support the app through Buy Me a Coffee';

  @override
  String get aboutPrivacyPublic =>
      'Your location is rounded to about a kilometre on your phone before it is sent, even when you have given the app precise location. No account and no tracking. If you turn on Follow along in the background (off by default), the location is also read while the app is closed, about every 15 minutes and whenever another app has already got it, rounded the same way. The rain radar, weather warnings outside Sweden, road conditions, cloud cover right now and place names are fetched anonymously through the app\'s own server (api.himlaweather.com). Outside the Nordics the phone fetches the rain radar directly from EUMETNET, which only sees which part of Europe it is for (a square of about 1,000 km), not where you are.';

  @override
  String placeNorth(String city) {
    return 'North $city';
  }

  @override
  String placeSouth(String city) {
    return 'South $city';
  }

  @override
  String placeEast(String city) {
    return 'East $city';
  }

  @override
  String placeWest(String city) {
    return 'West $city';
  }

  @override
  String placeNorthEast(String city) {
    return 'Northeast $city';
  }

  @override
  String placeNorthWest(String city) {
    return 'Northwest $city';
  }

  @override
  String placeSouthEast(String city) {
    return 'Southeast $city';
  }

  @override
  String placeSouthWest(String city) {
    return 'Southwest $city';
  }

  @override
  String placeCentre(String city) {
    return 'Central $city';
  }

  @override
  String get setHomeTiles => 'Main screen';

  @override
  String get setHomeTilesHint =>
      'The order of the tiles and which ones are shown';

  @override
  String get homeTilesIntro =>
      'Drag the handle to move a tile, and tap the eye to show or hide it. The tiles arrange themselves two by two. Weather warnings, rain radar and road conditions appear at the top when needed. A long press on a tile on the main screen brings you here.';

  @override
  String get homeTilesReset => 'Reset';

  @override
  String homeTilesShow(String tile) {
    return 'Show $tile';
  }

  @override
  String homeTilesHide(String tile) {
    return 'Hide $tile';
  }

  @override
  String get homeTilesHidden => 'Hidden';

  @override
  String get homeTilesPollenNote => 'Shown where there are pollen measurements';

  @override
  String get sunCalHint => 'shows sunrise and sunset day by day';

  @override
  String get sunCalAbout =>
      'Sunrise and sunset day by day, with the length of the day and the phases of the moon. Double-tap to get back to today.';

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
  String get sunCalSpringEquinox => 'Spring equinox';

  @override
  String get sunCalSummerSolstice => 'Summer solstice';

  @override
  String get sunCalAutumnEquinox => 'Autumn equinox';

  @override
  String get sunCalWinterSolstice => 'Winter solstice';

  @override
  String get favTitle => 'Favourite weather';

  @override
  String get favRow => 'Weather you enjoy';

  @override
  String get favRowNone =>
      'Choose one or more for a line of your own on the main screen now and then';

  @override
  String get favIntro =>
      'Tap the heart for weather you enjoy, one or more. When that weather really comes, you\'ll sometimes get a line of your own on the main screen.';

  @override
  String get favExample => 'What it can look like';

  @override
  String get favPrivacy =>
      'Your choices stay on the phone and are never sent anywhere.';

  @override
  String favNames(String weather) {
    String _temp0 = intl.Intl.selectLogic(weather, {
      'sun': 'Sunshine',
      'warmth': 'Warmth',
      'cold': 'Cold',
      'snow': 'Snowfall',
      'rain': 'Rain',
      'wind': 'Wind',
      'other': 'Thunder',
    });
    return '$_temp0';
  }

  @override
  String get favSun1 =>
      'Your favourite weather today, get out and enjoy the sun!';

  @override
  String get favSun2 => 'Your kind of day: sunshine from morning to evening.';

  @override
  String get favSun3 => 'Just what you like today, sunshine all day!';

  @override
  String get favSun4 => 'Sunshine all day today, make the most of the light!';

  @override
  String favWarmth1(int degrees) {
    return 'Lovely and warm today, up towards $degrees°!';
  }

  @override
  String get favWarmth2 =>
      'Real summer warmth today. Perfect for an ice cream!';

  @override
  String get favWarmth3 => 'Warm and lovely all day, perfect for a swim!';

  @override
  String get favCold1 =>
      'Fresh air and a proper chill today, just the way you like it!';

  @override
  String favCold2(int degrees) {
    return 'Crisp and cold today, down towards minus $degrees. Get out and enjoy the fresh air!';
  }

  @override
  String get favCold3 =>
      'Properly cold at last! Put on your hat and go for a walk.';

  @override
  String get favCold4 =>
      'Real winter cold today. Afterwards, a cup of tea tastes extra good!';

  @override
  String get favSunCold1 => 'Cold and sunny today, a wonderful winter\'s day!';

  @override
  String get favSunCold2 =>
      'Sunshine and crisp cold all day, two favourites at once!';

  @override
  String favSunCold3(int degrees) {
    return 'The sun is shining and it\'s down towards minus $degrees. Wrap up warm and enjoy!';
  }

  @override
  String get favSunWarmth1 => 'Wonderful, sunshine and warmth all day today!';

  @override
  String get favSunWarmth2 => 'Warm and sunny today, a lovely summer\'s day!';

  @override
  String favSunWarmth3(int degrees) {
    return 'Sunshine from morning to evening and up towards $degrees°, two favourites at once!';
  }

  @override
  String get favSnow1 =>
      'Lots of snow at last, perfect for snow angels and sledging!';

  @override
  String favSnow2(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'It\'s snowing this evening, so tomorrow you\'ll wake up to a beautiful winter wonderland!',
      'night': 'It\'s snowing overnight, so tomorrow you\'ll wake up to a beautiful winter wonderland!',
      'both': 'It\'s snowing this evening and overnight, so tomorrow you\'ll wake up to a beautiful winter wonderland!',
      'other': 'Tomorrow you\'ll wake up to a beautiful winter wonderland!',
    });
    return '$_temp0';
  }

  @override
  String get favSnow3 => 'Mittens on, there\'s plenty of snow coming today.';

  @override
  String get favRain1 => 'Your favourite weather today, rain all day!';

  @override
  String get favRain2 => 'Lovely, proper rain today!';

  @override
  String get favRain3 =>
      'Rain against the window all day, just the way you like it.';

  @override
  String get favRain4 =>
      'Get your rain boots out, there\'ll be wonderful puddles to jump in today!';

  @override
  String get favWind1 => 'At last, the wind is blowing at full force today!';

  @override
  String get favWind2 =>
      'The wind is really picking up now, just the way you like it!';

  @override
  String get favWind3 =>
      'Hold on to your hat, today the wind is finally howling round the corners!';

  @override
  String get favWind4 => 'What a wind today! It\'s best enjoyed from indoors.';

  @override
  String favThunder1(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'this evening',
      'other': 'today',
    });
    return 'Rumbles and flashes, a wonderful show $_temp0!';
  }

  @override
  String get favThunder2 =>
      'Thunder this evening! Take a seat by the window and enjoy the light show.';

  @override
  String get favThunder3 =>
      'A thunderstorm is brewing, just the way you like it.';

  @override
  String get favThunder4 =>
      'Thunder and lightning today. The best seat is indoors by the window.';
}
