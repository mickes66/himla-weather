import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/links.dart';
import 'package:vader/l10n/app_localizations.dart';
import 'package:vader/ui/layouts.dart';
import 'package:vader/ui/look.dart';

/// Dela appen och Betygsätt appen i menyn. Betyget syns bara i Play-bygget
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
    await openMenu(tester);
    final rate = find.text(tr.menuRate);
    expect(rate, showRating ? findsOneWidget : findsNothing);
    expect(
      find.text(tr.menuFeedback),
      showFeedback ? findsOneWidget : findsNothing,
    );
    if (!showRating) return;
    await tester.ensureVisible(rate);
    await tester.pumpAndSettle();
    await tester.tap(rate);
    await tester.pumpAndSettle();
    expect(calls.single.method, 'open');
    expect(calls.single.arguments['url'], playStoreUrl);
  });
}
