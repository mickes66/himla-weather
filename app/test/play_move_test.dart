import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/data/links.dart';
import 'package:vader/ui/play_move.dart';

/// Tacket och flytten till Google Play: bara i testarnas bygge, en gång om
/// dagen tills de öppnat Google Play, och stängs inte av misstag.
void main() {
  final title = find.text('Tack för hela resan! 🎉');
  final day = DateTime(2026, 12, 28, 9);

  Future<void> start(
    WidgetTester tester,
    DateTime now, {
    bool testerBuild = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                thankAndMove(context, tester: testerBuild, now: now),
            child: const Text('starta'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('starta'));
    await tester.pumpAndSettle();
  }

  testWidgets('bakåt och ett tryck bredvid stänger inte, Senare gör det', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await start(tester, day);
    expect(title, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(title, findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(title, findsOneWidget);
    await tester.tap(find.text('Senare'));
    await tester.pumpAndSettle();
    expect(title, findsNothing);

    // Samma dag: inte igen. Nästa dag: en påminnelse.
    await start(tester, day.add(const Duration(hours: 5)));
    expect(title, findsNothing);
    await start(tester, day.add(const Duration(days: 1)));
    expect(title, findsOneWidget);
  });

  testWidgets('knappen öppnar Play Butik, sedan kommer rutan inte mer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final opened = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('vader/app'),
      (call) async {
        if (call.method == 'open') opened.add(call.arguments['url'] as String);
        return null;
      },
    );
    await start(tester, day);
    await tester.ensureVisible(find.text('Öppna Google Play'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Öppna Google Play'));
    await tester.pumpAndSettle();
    expect(opened, [playStoreUrl]);
    expect(title, findsNothing);
    await start(tester, day.add(const Duration(days: 1)));
    expect(title, findsNothing);
  });

  testWidgets('aldrig i de offentliga byggena', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await start(tester, day, testerBuild: false);
    expect(title, findsNothing);
  });
}
