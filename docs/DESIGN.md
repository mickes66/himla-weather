# Design

Feeling: happy, cosy, feel-good; light and playful but never childish. Inspired by Breezy Weather, Yr, SMHI, AccuWeather, The Weather Channel, Today Weather and Weawow.

## The idea

**The sky is the design.** The whole screen is a sky that follows the sun and the weather right now (dawn, day, dusk, night; clear, clouds, rain, snow), with soft clouds and stars on a clear night. The temperature for the next hours is drawn right on the sky as a horizon line, with small icons riding on it. Everything else is calm: a single sheet slides up over the sky with the days and the details. The boldness is in the sky; the rest is quiet.

## Icons

Drawn in code (`lib/art/himla/`, not free: see [LICENSE-ARTWORK](../LICENSE-ARTWORK)): a happy, soft, cartoon style with a dark blue outline (`#3D6A96`), soft gradients and a gloss arc on round things. The sun is a soft wreath with twelve rays in one warm gradient. Clouds in three tones (light, grey, dark for thunder), slanted drops, soft snowflakes, a bolt with rounded corners, fog lines, the moon with small stars. The small symbols (wind, umbrella, sunrise, thermometer …) in `lib/ui/icons.dart` use the same style and are free.

## Layout

Four layouts exist in `lib/ui/layouts.dart`; **tiles (bento)** is the default. The order: the weather now with the summary, the hours (48 h to swipe through; half an hour sticks out at the edge and a thin bar shows where you are; chance of rain for every hour above the wind), the next 10 days, then wind, sun, precipitation, the models and pollen. Pull down to refresh. A round glass menu button in the top right: Places and Settings.

## The moving sky

The clock runs freely in seconds: warm sunbeams that undulate and a golden glow in sunshine; clouds in two layers (the back one smaller, paler and slower) drifting sideways; rain falling (more streaks for rain than drizzle) and snow drifting and swaying; with thunder, a yellow-white glow and a visible bolt every twelve seconds; on a clear night the moon in the right phase (`lib/data/moon.dart`, faint earthshine on the dark part), twinkling stars (the biggest glitter in a cross) and now and then a shooting star; fog trails. Still when the phone asks for less motion, paused when the app isn't visible. Rainy skies are blue-purple.

The season lies on top of the weather (`seasonOf` in `lib/data/moon.dart`, reversed in the southern hemisphere): autumn leaves that fall and spin, snowdrifts that glitter on the ground in winter, birds (daytime, dry weather) that fly and sometimes sing a note, and pink petals in spring, a meadow with daisies, poppies, cornflowers and buttercups in summer.

## Colours

| Role | Day | Night |
|---|---|---|
| Ink (text) | `#22304A` | `#F2EEE8` |
| Warmth (temperature curve) | `#F2A03D` | `#FFC46B` |
| Rain | `#3B79D6` | `#7DB3FF` |
| The sheet (frosted glass, blur 24) | `#F7FAFD` 80 % | `#161C36` 78 % |
| Sky | worked out per weather and sun time (`lib/ui/look.dart`) | |

Secondary text = ink at 68 % opacity. Temperature bars: a semantic warmth scale blue → yellow → orange.

## Type

Nunito (round, friendly), one family: 88 (the temperature, weight 300), 22 (headings, 700), 16 (body, 600/400), 13 (small labels, 600).

## Avoid

Identical cards with the same radius and grey shadow, cream background with terracotta, capitals in labels, rows joined with a middle dot, arrows in button texts, motion everywhere. A single orchestrated motion: the curve is drawn in from the left when the forecast has loaded.
