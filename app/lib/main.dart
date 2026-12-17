import 'data/cozy_streaks.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app_name.dart';
import 'data/app_settings.dart';
import 'data/country.dart';
import 'data/favourites.dart';
import 'data/history.dart';
import 'data/language.dart';
import 'data/places.dart';
import 'data/tips.dart';
import 'data/place_zones.dart';
import 'l10n/app_localizations.dart';
import 'ui/home_page.dart';
import 'ui/welcome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Datum och veckodagar på alla appens språk (Language.all).
  await initializeDateFormatting();
  await AppSettings.load();
  await HomeCountry.load();
  await PlaceZones.load();
  await Places.load();
  await TipDismissals.load();
  await SeasonFirsts.load();
  await CozyStreaks.load();
  await FavouriteLog.load();
  // Typsnittets licens på sidan Om appen (paketens lägger Flutter till själv).
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Nunito',
    ], await rootBundle.loadString('assets/fonts/OFL-nunito.txt'));
  });
  runApp(VaderApp(welcome: await welcomeDue()));
}

class VaderApp extends StatelessWidget {
  const VaderApp({super.key, this.welcome = false});

  /// Första starten: välkomsten före allt annat (welcome.dart).
  final bool welcome;

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness b) => ThemeData(
      fontFamily: 'Nunito',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3B79D6),
        brightness: b,
      ),
    );
    // Byggs om när språket byts, så att alla texter följer med.
    return ValueListenableBuilder(
      valueListenable: AppSettings.notifier,
      builder: (context, settings, _) => MaterialApp(
        title: appName,
        theme: theme(Brightness.light),
        darkTheme: theme(Brightness.dark),
        locale: Locale(Language.current),
        supportedLocales: [for (final l in Language.ready) Locale(l)],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: welcome ? const WelcomePage() : const HomePage(),
      ),
    );
  }
}
