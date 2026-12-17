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
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, cut)),
          // Sista ordet och bilden hör ihop, så att bilden aldrig hamnar
          // ensam på en rad.
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            // WidgetSpan växer redan med telefonens textstorlek.
            child: MediaQuery.withNoTextScaling(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ett långt ord bryts hellre än sticker ut (stor text).
                  Flexible(child: Text(text.substring(cut), style: style)),
                  const SizedBox(width: 5),
                  // Bilden är högre än raden men får inte flytta isär dem.
                  SizedBox(
                    width: 30,
                    height: 20,
                    child: OverflowBox(
                      maxHeight: 30,
                      child: FavouriteIconView(icon, size: 30),
                    ),
                  ),
                ],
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
