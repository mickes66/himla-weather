<div align="center">

<img src="docs/assets/icon-round.png" alt="Himla Weather icon" width="160">

# Himla Weather

**The cosy weather app for the Nordics & Europe.** Free, open source, no ads, no account, no tracking.

**English** · [Svenska](README.sv.md)

[![Latest release](https://img.shields.io/github/v/release/mickes66/himla-weather?include_prereleases&display_name=tag)](https://github.com/mickes66/himla-weather/releases/latest)
[![License: LGPL-3.0](https://img.shields.io/badge/license-LGPL--3.0-blue)](LICENSE)
[![Android 7+](https://img.shields.io/badge/Android-7%2B-3DDC84?logo=android&logoColor=white)](#technical-details)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![website: himlaweather.com](https://img.shields.io/badge/website-himlaweather.com-4A90D9)](https://himlaweather.com/)

<img src="docs/assets/screenshots/01-home-light.png" alt="Home screen on a sunny day" width="300">
<img src="docs/assets/screenshots/02-home-dark.png" alt="A rainy night, dark" width="300">
<img src="docs/assets/screenshots/03-rain-radar.png" alt="Partly cloudy at dawn, with the rain radar: short shower in 15 min" width="300">
<img src="docs/assets/screenshots/07-road-weather.png" alt="Snow, a snowfall warning and slippery roads nearby" width="300">

</div>

Himla Weather blends up to 13 weather models instead of trusting a single one, and checks the weather right now against nearby weather stations. How the models are weighted comes from our own test against a year of observations. It speaks Swedish, English, Norwegian, Danish, Finnish and Spanish, and its illustrated sky follows the weather, the time of day and the seasons. In Swedish it's called **Himla Väder**.

## Contents

- [Download](#download)
- [Features](#features)
- [Privacy](#privacy)
- [Languages and translations](#languages-and-translations)
- [Support the app](#support-the-app)
- [Help](#help)
- [Contributing](#contributing)
- [Technical details](#technical-details)
- [Related projects](#related-projects)
- [License](#license)

## Download

<a href="https://play.google.com/store/apps/details?id=com.himlaweather.app"><img src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" alt="Get it on Google Play" height="80"></a>
<a href="https://github.com/mickes66/himla-weather/releases/latest"><img src="https://user-images.githubusercontent.com/69304392/148696068-0cfea65d-b18f-4685-82b5-329a330b1c0d.png" alt="Get it on GitHub" height="80"></a>
<a href="https://github.com/ImranR98/Obtainium"><img src="https://raw.githubusercontent.com/ImranR98/Obtainium/main/assets/graphics/badge_obtainium.png" alt="Get it on Obtainium" height="54"></a>

Releases are signed with our own key. **SHA-256 of the signing certificate:**
`c4cb8d1e989414321a1e5fa017ae5a0657bc2d63b29d4c2e8711333c73f2de7d`

What's new is in the [changelog](CHANGELOG.en.md) ([in Swedish](CHANGELOG.md)).

## Features

- 🌦️ **Forecast from up to 13 weather models**, weighted by our own test against observations
- 🕐 **48 hours and 10 days**, with chance of rain, wind and how certain the forecast is
- 🌧️ **Rain radar two hours ahead** in the Nordics (MET Norway): "Light rain in 15 min". Elsewhere in Europe, Open-Meteo's 15-minute forecast, and in most countries EUMETNET's OPERA radar image for the rain right now
- ⚠️ **Weather warnings** from SMHI, MET Norway, FMI and DMI, and in the rest of Europe from the national weather services (via MeteoAlarm; DWD in Germany): yellow, orange and red warnings where you are, in the app and as a notification
- 🌡️ **Right now, corrected:** temperature and cloud cover checked against nearby weather stations
- 📱 **Five home-screen widgets**, all resizable. If you want, they and the notifications follow you in the background, and the temperature can sit next to the clock in the status bar
- 🔔 **Notifications:** warnings, rain on its way, rain stopping soon, the day's weather in the morning, at midday and in the evening, with quiet nights
- 🚗 **Road weather** in Sweden, Finland, Denmark and Norway (Trafikverket, Fintraffic, Vejdirektoratet, Statens vegvesen): slippery roads nearby
- 💡 **Everyday tips:** when to change tyres, frost, aurora, mushroom weather
- ❤️ **Favourite weather:** give a heart to the weather you enjoy, and now and then get a line of your own when it comes
- 🎄 **Today's extras:** holidays, full moon, meteor showers, eclipses, the first frost
- 🌸 **Pollen, UV index**, feels-like temperature, humidity, and a calendar of sunrise, sunset and the moon's phases day by day
- ☕ **A friendly summary** with tips that fit the weather
- 📍 **Places:** your location, saved places and search, each in its own time zone
- ⚙️ **Settings:** language, theme, moving sky, wind in m/s, km/h or mph, 12 or 24-hour clock, and the tiles on the main screen in your own order
- 🎨 **An illustrated sky** that moves with the weather, the time of day and the seasons
- 🌍 **Six languages:** Swedish, English, Norwegian, Danish, Finnish and Spanish

<div align="center">
<img src="docs/assets/screenshots/04-details.png" alt="Wind, UV index, sun and moon, precipitation, humidity, feels like and pollen" width="300">
<img src="docs/assets/screenshots/09-widgets.png" alt="Home-screen widgets" width="300">
<img src="docs/assets/screenshots/05-notifications.png" alt="Notifications: rain on its way, the morning weather, winter tyres" width="300">
<img src="docs/assets/screenshots/06-warning.png" alt="An orange wind warning" width="300">
<img src="docs/assets/screenshots/10-road-sheet.png" alt="All road stretches nearby with slippery roads, from Trafikverket" width="300">
<img src="docs/assets/screenshots/08-notification-settings.png" alt="Notification settings" width="300">
</div>

## Privacy

- **Your location is rounded to about 1 km before it leaves the phone.** The app asks for precise location so it keeps up when you are on the move, through Android's own location service (no Google Play services). The precise position stays on the phone. You can choose approximate location instead, but then Android updates it less often.
- **No account, no ads, no analytics, no tracking.** Settings and saved places stay on the phone.
- **Background location is optional and off by default.** With *Follow along in the background* on (Settings → Location), the location is read about every 15 minutes even when the app is closed, and whenever another app has already got it, rounded the same way, so the widgets and notifications are for where you are. The app keeps no location history.
- Forecasts come straight from Open-Meteo, and SMHI's observations and warnings straight from SMHI (for all of Sweden at once, without your location). Radar, warnings, road weather and place names go through the app's own server, which keeps no logs of who asks.

The full policy is on [himlaweather.com/privacy](https://himlaweather.com/privacy/).

## Languages and translations

Swedish, English, Norwegian, Danish, Finnish and Spanish. The first time, the app follows the phone's language; after that you choose under **Settings → Language**.

Speak one of them and see something odd? [Open an issue](https://github.com/mickes66/himla-weather/issues) and tell us. Finnish and Spanish are still on trial and welcome a native read-through.

## Support the app

Himla Weather is free and stays free. If you like it, you can [buy a coffee](https://buymeacoffee.com/himlaweather) for the app. It helps pay for the server and the app's other costs.

## Help

Notifications that don't arrive, the wrong place, a rain radar that shows a forecast instead, or a widget that doesn't update? The answers are on the **[support page](https://himlaweather.com/support/)** ([in Swedish](https://himlaweather.com/sv/support/)). Found a bug? [Open an issue](https://github.com/mickes66/himla-weather/issues).

## Contributing

Bug reports and ideas are welcome as [issues](https://github.com/mickes66/himla-weather/issues). For larger changes, please open an issue first so we can talk about it. More in [CONTRIBUTING.md](CONTRIBUTING.md).

The code comments are in **Swedish**; everything else (this README, issues, commit messages) is in English. How to build, test and find your way around the code is in [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md). Using a coding agent? Point it at [AGENTS.md](AGENTS.md).

## Technical details

- **Android 7.0 (API 24) or newer.** Written in Flutter, with Kotlin for widgets and notifications.
- **No proprietary dependencies:** no Google Play services, no Firebase, no crash reporters.
- **Weather sources:** Open-Meteo, MET Norway, SMHI, FMI, DMI, Trafikverket, Fintraffic, Vejdirektoratet, Statens vegvesen and OpenStreetMap. Their terms are in [docs/SOURCES.md](docs/SOURCES.md).
- **The server** ([`worker/`](worker/)) is a small Cloudflare Worker that holds the API keys and caches answers per area.

## Related projects

- **[Weather Model Mix](https://github.com/attefall/weather-model-mix)** by Magnus Attefall: the same model blend for Home Assistant, as a HACS integration. An independent project, ported from Himla Weather v2.0.6.

## License

- The code is licensed under the [GNU Lesser General Public License v3.0](LICENSE) (which builds on the [GPL v3.0](COPYING)).
- **The artwork is not:** the app icon, the weather icons, the illustrated skies and their figures are © Mikael Sjösten, all rights reserved. Which files that covers, and what you may do with them, is in [LICENSE-ARTWORK](LICENSE-ARTWORK).
- This license does not grant any rights in the name "Himla Weather"/"Himla Väder" or its logos. Modified versions must be marked in reasonable ways as different from the original.

**Making your own app from the code?** Run [`scripts/free-art.sh`](scripts/free-art.sh) on your copy: it switches to free, plain replacements for the artwork ([`app/lib/art/free/`](app/lib/art/free/)) and removes ours. Then change the app name, the icon and the `applicationId`, so it can't be mistaken for Himla Weather.

**The server is for Himla Weather only.** api.himlaweather.com runs on a limited plan that is shared by everyone who uses the app, so please don't use it from other apps, scripts or integrations. Calls are limited per IP address. Set up your own server instead: the code is in [`worker/`](worker/), with instructions in its README.
