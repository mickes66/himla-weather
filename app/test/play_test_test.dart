import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vader/ui/play_test.dart';

/// Inbjudan till Googles slutna test (2026-12-02): en gång i testarnas
/// bygge, aldrig i de offentliga; knapparna öppnar gruppen och testsidan.
void main() {
  Future<void> open(WidgetTester tester, {required bool testerBuild}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => invitePlayTestOnce(context, tester: testerBuild),
            child: const Text('starta'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('starta'));
    await tester.pumpAndSettle();
  }

  testWidgets('en gång hos testarna, knapparna öppnar länkarna', (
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
    await open(tester, testerBuild: true);
    expect(find.text('Var med i Google Play-testet'), findsOneWidget);
    expect(
      find.textContaining('dina platser och inställningar finns kvar'),
      findsOneWidget,
    );
    for (final b in ['1. Gå med i testgruppen', '2. Bli testare']) {
      await tester.ensureVisible(find.text(b));
      await tester.pumpAndSettle();
      await tester.tap(find.text(b));
    }
    expect(opened, [playGroupUrl, playTestUrl]);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Andra gången: ingen ruta.
    await tester.tap(find.text('starta'));
    await tester.pumpAndSettle();
    expect(find.text('Var med i Google Play-testet'), findsNothing);
  });

  testWidgets('aldrig i de offentliga byggena', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester, testerBuild: false);
    expect(find.text('Var med i Google Play-testet'), findsNothing);
  });
}
