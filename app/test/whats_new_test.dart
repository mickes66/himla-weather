import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/changelog.dart';
import 'package:vader/ui/whats_new.dart';

/// Rutan Nytt efter en uppdatering: bara rubrikerna, hela texten under Läs
/// mer (användaren 2026-12-02: de flesta vill bara se kort vad som hänt).
void main() {
  testWidgets('kort ruta med rubrikerna, Läs mer visar hela texten', (
    tester,
  ) async {
    final news = parseChangelog('''
## 2.0.1 (2026-12-02)

- **Vädret på låsskärmen:** regnvarningen syns hela på låsskärmen.
''');
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              await showWhatsNew(context, news);
              closed = true;
            },
            child: const Text('öppna'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öppna'));
    await tester.pumpAndSettle();
    expect(
      find.text('Vädret på låsskärmen', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('regnvarningen syns', findRichText: true),
      findsNothing,
    );
    expect(find.textContaining('Nytt i appen'), findsOneWidget);

    await tester.tap(find.text('Läs mer'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('regnvarningen syns', findRichText: true),
      findsOneWidget,
    );
    expect(closed, isFalse);

    // OK i den långa rutan stänger allt (och först då kommer nästa ruta).
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
  });
}
