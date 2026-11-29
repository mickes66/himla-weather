import 'package:flutter/material.dart';

/// En text som bryts mellan orden men aldrig mitt i ett ord: får det längsta
/// ordet inte plats på raden krymper texten precis så mycket att det gör
/// det. Med stor text i telefonen (200 %) på en smal skärm blev det annars
/// "Vädervarning-ar" (AI-testaren gunnar 2026-11-29).
class WholeWords extends StatelessWidget {
  const WholeWords(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      // Som Text: ovanpå omgivningens stil (ListTile lägger till
      // teckenavstånd).
      final full = DefaultTextStyle.of(context).style.merge(style);
      final word = (TextPainter(
        text: TextSpan(text: text, style: full),
        textScaler: scaler,
        textDirection: Directionality.of(context),
      )..layout()).minIntrinsicWidth;
      if (!box.hasBoundedWidth || word <= box.maxWidth) {
        return Text(text, style: style);
      }
      final size = full.fontSize ?? 14;
      return Text(
        text,
        style: style,
        textScaler: TextScaler.linear(
          scaler.scale(size) / size * box.maxWidth / word * 0.99,
        ),
      );
    },
  );
}
