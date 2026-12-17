import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vader/app_name.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/links.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/about.dart';
import 'package:vader/ui/layouts.dart';
import 'package:vader/ui/look.dart';

/// Dela appen i menyn och Betygsätt appen på Om appen. Betyget syns bara i Play-bygget
/// efter det stängda testet; kör testet så också:
///
///   flutter test --dart-define=PLAY=true --dart-define=CLOSED_TEST=false \
///     test/share_test.dart
void main() {
  final calls = <MethodCall>[];

  Future<void> openMenu(WidgetTester tester) async {
    calls.clear();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('vader/app'),
      (call) async {
        calls.add(call);
        return null;
      },
    );
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('sv'),
        supportedLocales: [Locale('sv')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: MenuButton(
            palette: Palette(
              skyTop: Color(0xFF1B2A4E),
              skyBottom: Color(0xFF2E3F6B),
              dark: true,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
  }

  testWidgets('Dela appen skickar texten med länken till hemsidan', (
    tester,
  ) async {
    await openMenu(tester);
    final share = find.text(tr.menuShare);
    await tester.ensureVisible(share);
    await tester.pumpAndSettle();
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(calls.single.method, 'share');
    expect(calls.single.arguments['text'], endsWith(': $websiteUrl'));
  });

  testWidgets('Betygsätt appen bara på Play efter det stängda testet', (
    tester,
  ) async {
    // Om appen bygger bara det som syns: hela sidan på en gång.
    tester.view.physicalSize = const Size(1200, 12000);
    addTearDown(tester.view.reset);
    await openMenu(tester);
    expect(
      find.text(tr.menuFeedback),
      showFeedback ? findsOneWidget : findsNothing,
    );
    final about = find.text(tr.aboutTitle(appName));
    await tester.ensureVisible(about);
    await tester.pumpAndSettle();
    await tester.tap(about);
    await tester.pumpAndSettle();
    expect(find.byType(AboutPage), findsOneWidget);
    expect(find.text(tr.aboutWebsite), findsOneWidget);
    final rate = find.text(tr.aboutRate);
    expect(rate, showRating ? findsOneWidget : findsNothing);
    if (!showRating) return;
    calls.clear();
    await tester.tap(rate);
    await tester.pumpAndSettle();
    expect(calls.single.method, 'open');
    expect(calls.single.arguments['url'], playStoreUrl);
  });
}
