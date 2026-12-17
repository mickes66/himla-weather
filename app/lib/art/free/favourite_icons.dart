import 'package:flutter/material.dart';

import '../../data/favourites.dart';
import 'shapes.dart';

/// Favoritvädrens bilder i den fria grafiken: vädrets egen symbol i stället
/// för figurerna (solglasögonen, stövlarna, tekoppen …).
void paintFavouriteIcon(Canvas canvas, Size size, FavouriteIcon icon) {
  canvas.save();
  canvas.scale(size.width / 100);
  switch (icon) {
    case FavouriteIcon.coolSun || FavouriteIcon.iceCream:
      drawSun(canvas, const Offset(50, 50), 25);
    case FavouriteIcon.flake || FavouriteIcon.snowman:
      drawSnowStar(canvas, const Offset(50, 50), 34);
    case FavouriteIcon.boots:
      drawRainStreak(canvas, const Offset(32, 50), 34);
      drawRainStreak(canvas, const Offset(52, 58), 34);
      drawRainStreak(canvas, const Offset(72, 50), 34);
    case FavouriteIcon.bolts:
      canvas.drawPath(boltPath(), fillOf(boltYellow));
    case FavouriteIcon.candle || FavouriteIcon.teaCup:
      canvas.drawCircle(const Offset(50, 50), 18, fillOf(sunColor));
    case FavouriteIcon.warmth:
      drawFlatThermometer(canvas, color: const Color(0xFFE53935));
    case FavouriteIcon.cold:
      drawFlatThermometer(canvas, top: 58, color: rainBlue);
  }
  canvas.restore();
}
