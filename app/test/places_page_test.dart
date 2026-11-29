import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/places.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/places_page.dart';

const sky = Palette(
  skyTop: Color(0xFF5DB2EE),
  skyBottom: Color(0xFFFDE5C9),
  dark: false,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Places.notifier.value = const Places([], null);
  });

  // "Århus borttagen / Ångra" låg kvar på startsidan och andra sidor efter
  // att man lämnat Platser (AI-testrundan 2026-11-29).
  testWidgets('Ångra-raden följer inte med när Platser stängs', (tester) async {
    await Places.now.add(const SavedPlace('Århus', 56.16, 10.20));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sv'),
        supportedLocales: const [Locale('sv')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const PlacesPage(sky: sky),
                ),
              ),
              child: const Text('öppna'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öppna'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    // Telefonens bakåt.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('öppna'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });
}
