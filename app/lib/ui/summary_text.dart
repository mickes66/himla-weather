import 'dart:math';

import 'package:flutter/material.dart';

import '../art/art.dart' show paintFavouriteIcon;
import '../data/favourites.dart';

/// En av favoritvädrens bilder.
class FavouriteIconView extends StatelessWidget {
  const FavouriteIconView(this.icon, {super.key, required this.size});

  final FavouriteIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _IconPainter(icon));
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.icon);

  final FavouriteIcon icon;

  @override
  void paint(Canvas canvas, Size size) =>
      paintFavouriteIcon(canvas, size, icon);

  @override
  bool shouldRepaint(_IconPainter old) => old.icon != icon;
}

/// Bilden till höger om ordet, mitt på raden. Den är högre än raden: [above]
/// är luften ovanför ordet, så att bilden inte går upp i raden över.
class _AfterWordPainter extends CustomPainter {
  _AfterWordPainter(this.icon, this.above);

  static const size = 30.0, gap = 5.0;

  final FavouriteIcon icon;
  final double above;

  @override
  void paint(Canvas canvas, Size box) {
    canvas.save();
    canvas.translate(box.width - size, above + (box.height - above - size) / 2);
    paintFavouriteIcon(canvas, const Size.square(size), icon);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AfterWordPainter old) =>
      old.icon != icon || old.above != above;
}

/// Sammanfattningens text, med en liten bild efter sista ordet när
/// favoritvädret har sin rad.
class SummaryText extends StatelessWidget {
  const SummaryText(
    this.text, {
    super.key,
    required this.style,
    this.icon,
    this.align,
  });

  final String text;
  final FavouriteIcon? icon;
  final TextStyle style;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon == null) return Text(text, style: style, textAlign: align);
    final cut = text.lastIndexOf(' ') + 1;
    final line = (style.fontSize ?? 14) * (style.height ?? 1.36);
    final above = max(0.0, (_AfterWordPainter.size - line) / 2);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, cut)),
          // Sista ordet och bilden hör ihop, så att bilden aldrig hamnar
          // ensam på en rad.
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            // WidgetSpan växer redan med telefonens textstorlek.
            child: MediaQuery.withNoTextScaling(
              child: CustomPaint(
                painter: _AfterWordPainter(icon, above),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: above,
                    right: _AfterWordPainter.gap + _AfterWordPainter.size,
                  ),
                  child: Text(text.substring(cut), style: style),
                ),
              ),
            ),
          ),
        ],
      ),
      style: style,
      textAlign: align,
      // Skärmläsaren: hela meningen i ett stycke.
      semanticsLabel: text,
    );
  }
}
