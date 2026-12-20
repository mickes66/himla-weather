import 'package:flutter/material.dart';

import '../../data/favourites.dart';
import '../../ui/icons.dart' show Glyph, paintGlyph;
import 'shapes.dart';

/// Favoritvädrens bilder i den fria grafiken: vädrets egen symbol i stället
/// för figurerna (solglasögonen, stövlarna, tekoppen …).
void paintFavouriteIcon(Canvas canvas, Size size, FavouriteIcon icon) {
  canvas.save();
  canvas.scale(size.width / 100);
  switch (icon) {
    case FavouriteIcon.coolSun ||
        FavouriteIcon.happySun ||
        FavouriteIcon.winterSun ||
        FavouriteIcon.beamingSun ||
        FavouriteIcon.iceCream ||
        FavouriteIcon.swim:
      drawSun(canvas, const Offset(50, 50), 25);
    case FavouriteIcon.flake ||
        FavouriteIcon.snowman ||
        FavouriteIcon.beanie ||
        FavouriteIcon.mittens ||
        FavouriteIcon.coldWalk:
      drawSnowStar(canvas, const Offset(50, 50), 34);
    case FavouriteIcon.boots ||
        FavouriteIcon.umbrella ||
        FavouriteIcon.happyDrop:
      drawRainStreak(canvas, const Offset(32, 50), 34);
      drawRainStreak(canvas, const Offset(52, 58), 34);
      drawRainStreak(canvas, const Offset(72, 50), 34);
    case FavouriteIcon.bolts ||
        FavouriteIcon.window ||
        FavouriteIcon.happyThunder ||
        FavouriteIcon.catWindow:
      canvas.drawPath(boltPath(), fillOf(boltYellow));
    case FavouriteIcon.wind ||
        FavouriteIcon.kite ||
        FavouriteIcon.windWalker ||
        FavouriteIcon.flyingBeanie:
      paintGlyph(canvas, const Size(100, 100), Glyph.wind);
    case FavouriteIcon.sleepingCat ||
        FavouriteIcon.teaCup ||
        FavouriteIcon.happyHeart:
      canvas.drawCircle(const Offset(50, 50), 18, fillOf(sunColor));
    case FavouriteIcon.warmth:
      drawFlatThermometer(canvas, color: const Color(0xFFE53935));
    case FavouriteIcon.cold:
      drawFlatThermometer(canvas, top: 58, color: rainBlue);
  }
  canvas.restore();
}
