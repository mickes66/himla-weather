import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/layouts.dart';
import 'package:vader/ui/look.dart';

const palette = Palette(
  skyTop: Color(0xFF1B2A4E),
  skyBottom: Color(0xFF2E3F6B),
  dark: true,
);

void main() {
  // Menyarket fick bara 9/16 av höjden: på Pixel Fold (båda lägena) och på
  // liggande telefoner klipptes Hjälp och Om bort och gick inte att nå.
  for (final (name, size) in [
    ('Fold utfälld', const Size(2208 / 2.625, 1840 / 2.625)),
    ('Fold hopfälld', const Size(1080 / 2.625, 2092 / 2.625)),
    ('liggande telefon', const Size(915, 412)),
  ]) {
    testWidgets('sista raden i menyn går att nå: $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('sv'),
          supportedLocales: [Locale('sv')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topRight,
              child: MenuButton(palette: palette),
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      // Ett ark som flödar över kastar ett fel i testet.
      expect(tester.takeException(), isNull);
      final about = find.byIcon(Icons.info_outline_rounded);
      await tester.ensureVisible(about);
      await tester.pumpAndSettle();
      expect(about.hitTestable(), findsOneWidget);
    });
  }
}
