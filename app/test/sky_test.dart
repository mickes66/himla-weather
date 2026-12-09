import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/moon.dart' show Season;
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

  // Snögubben på vinterns driva ritas i ljust och mörkt läge, på smal och
  // bred skärm, utan att något går fel (den skalas kring fötterna).
  for (final dark in [false, true]) {
    for (final width in [320.0, 900.0]) {
      testWidgets('vinterns driva med snögubbe, mörkt $dark, bredd $width', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            home: SkyBackground(
              palette: Palette(
                skyTop: const Color(0xFF5DB2EE),
                skyBottom: const Color(0xFFFDE5C9),
                dark: dark,
              ),
              look: const Look(Cover.clear, Fall.none),
              animate: false,
              season: Season.winter,
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
