# AGENTS.md

Notes for coding agents working on Himla Weather. People: see [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).

## What's where

- `app/`: Flutter app. Dart in `lib/` (`data/` logic, `ui/` screens, `art/` artwork, `l10n/` translations); Kotlin for widgets, notifications and background checks in `android/app/src/main/kotlin/com/himlaweather/app/`.
- `worker/`: Cloudflare Worker (api.himlaweather.com), plain JavaScript, tests with fake sources.
- `scripts/`: build scripts and tools (icons, widget pictures, translations).
- `fastlane/`: store listings in five languages.

## Commands

```sh
cd app && flutter analyze && TZ=Europe/Stockholm flutter test
cd app && flutter build apk --config-only          # once, makes android/gradlew
cd app/android && ./gradlew :app:testDebugUnitTest
cd worker && npm test
cd app && flutter build apk --release --split-per-abi    # arm64 APK is the one that matters
```

Run `dart format` on Dart files you change.

## Conventions

- **Code comments are in Swedish.** Everything else (docs, commit messages, issues) is in English. Keep the existing comment style: say why, not what.
- **No hard-coded user-visible text.** Dart texts go in `app/lib/l10n/app_<language>.arb` (Swedish `app_sv.arb` is the template, with a description for each key) and are used as `tr.key`; Android texts in `res/values*/strings.xml`. `test/l10n_test.dart` fails if the count of hard-coded strings grows.
- All six languages (sv, en, nb, da, fi, es) get every new text. Norwegian, Danish, Finnish and Spanish follow the glossaries in `docs/ordlista-*.md`. Spanish puts the article in the hour ("las 15:00", "la 1:00") and the weekday ("el lunes"), so the templates don't.
- Times and dates through the helpers (`hhmm`, `clockHour`, `shortDate`, `longDate`, `Words.time`), never `DateFormat('HH:mm')` directly.
- New behaviour gets a test next to the existing ones in `app/test/` or `app/android/app/src/test/`.

## Artwork

`app/lib/art/himla/` and the bitmaps listed in [LICENSE-ARTWORK](LICENSE-ARTWORK) are **not free**. Don't copy them elsewhere. `app/lib/art/art.dart` picks the artwork; `app/lib/art/free/` has free replacements with the same functions, and `test/art_test.dart` checks that both match. If you change an art function's signature, change both.

## Traps

- `versionCode` is 2000 + the build number for the arm64 APK (`version:` in `app/pubspec.yaml`).
- `flutter run` can't find a launcher activity (the icons are activity aliases): install with adb and start `com.himlaweather.app/.HimlaActivity`.
- The Worker has 10 ms CPU per request on the free plan; heavy parsing only when a source has changed (ETag).
- Never run `wrangler deploy` for anything but the Worker in `worker/`.
- The server address is a build flag (`--dart-define=API_HOST=…`, read in `lib/data/api.dart` and, via Gradle, `BuildConfig.API_HOST` in `Api.kt`). Without it the app has no server; that's on purpose. Release builds go through `scripts/bygg-*.sh`, which add it and check it. All server calls go through `apiUri`/`apiHeaders` (Dart) or `Api.open` (Kotlin).
- The website has no third-party scripts or fonts.

## Privacy

- Round the location to two decimals before it is sent anywhere.
- No per-request logs in the Worker, no analytics, no crash reporters, no Google Play services.
- A new service that receives the location requires an update of the privacy policy first.
