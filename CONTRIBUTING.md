# Contributing

Thank you for wanting to help Himla Weather!

## Reporting a bug or an idea

[Open an issue](https://github.com/mickes66/himla-weather/issues). For a bug, tell us:

- the app version (under **About the app**) and your phone and Android version,
- what you did, what you expected, and what happened instead,
- roughly where you were (a town is enough), if it's about the weather itself.

Notifications that don't arrive are often the phone's battery saving: see the [support page](https://himlaweather.com/support/) first.

## Translations

The app speaks Swedish, English, Norwegian, Danish and Finnish. A wrong or odd word is a welcome issue. The texts are in `app/lib/l10n/app_<language>.arb` and, for notifications and widgets, `app/android/app/src/main/res/values-<language>/strings.xml`. The glossaries for the weather words are in `docs/ordlista-*.md`.

## Code

For anything larger than a small fix, please open an issue first, so we can agree on the idea before you spend time on it.

1. Read [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md): how to build, test and where things are.
2. Keep to the conventions: code comments in Swedish (it's fine to write them in English if you don't speak Swedish; we'll translate), no hard-coded user-visible text, all five languages for new texts, `dart format`.
3. Run `flutter analyze` and `flutter test` in `app/` (and the Kotlin tests if you changed Kotlin) before you open the pull request.
4. Describe in the pull request what changed and why, and how you tested it (a screenshot helps for anything visible).

Contributions are licensed under the project's license (LGPL-3.0). Please don't add or change the artwork in `app/lib/art/himla/` (see [LICENSE-ARTWORK](LICENSE-ARTWORK)); the free replacements in `app/lib/art/free/` are welcome.

## Privacy

Himla Weather has no tracking, no analytics and no ads, and sends the location rounded to about 1 km. Changes that send more data anywhere need a very good reason and an update of the privacy policy.
