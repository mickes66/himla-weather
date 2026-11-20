import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vader/ui/look.dart';
import 'package:vader/ui/sky_scene.dart';

const palette = Palette(
  skyTop: Color(0xFF5DB2EE),
  skyBottom: Color(0xFFFDE5C9),
  dark: false,
);

Widget sky({required bool animate}) => MaterialApp(
  home: SkyBackground(
    palette: palette,
    look: const Look(Cover.partly, Fall.none),
    animate: animate,
  ),
);

void main() {
  // Inställningen Rörlig himmel ändras medan himlen visas: klockan ska
  // stanna och starta igen (förut lästes den bara när himlen skapades).
  testWidgets('rörelsen följer inställningen medan himlen visas', (
    tester,
  ) async {
    await tester.pumpWidget(sky(animate: true));
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pumpWidget(sky(animate: false));
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(sky(animate: true));
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
