# Sources and their terms

Where Himla Weather's data comes from, under which license, and the limits the app keeps to. The app shows the sources under **About the app**.

## Forecasts

- **Open-Meteo** (CC BY 4.0), with models from ECMWF, DWD, NOAA, Météo-France, UK Met Office, MET Norway, DMI, KNMI, ECCC, JMA and CMA. Free for non-commercial use (no ads or subscriptions); 10,000 calls a day, counted per IP address, so per phone. Commercial use needs a paid plan. The phones ask Open-Meteo directly: through the server, all users would share one limit.
- **Pollen and UV index:** CAMS (Copernicus Atmosphere Monitoring Service) via Open-Meteo.
- **History** (Open-Meteo's archived forecasts) is fetched once a day per place.

## Right now

- **SMHI** open data (CC BY 4.0), no key and no stated limit: measurements in Sweden, cached for 20 minutes. The correction costs one extra Open-Meteo call (the models at the stations), cached for an hour.
- **MET Norway (Frost), FMI and DMI** (CC BY 4.0): cloud cover right now in Norway, Finland and Denmark, fetched by the server per country (without a position) and cached for 10 minutes.
- **EUMETSAT** (CC BY 4.0, "Contains modified EUMETSAT Meteosat data"): the hourly MTG FCI infrared image (10.5 µm) through EUMETView's WMS, read at a point by the server for a ~10 km square and cached until the next hourly image. Cold cloud tops stop a nearby station's gaps from lowering the cloud cover (the station's ceilometer misses thick high cloud). Only the hourly images: under EUMETSAT's data policy those are Core data, free and open; the 10-minute images are not.

## Rain radar

- **MET Norway** nowcast (CC BY 4.0) in the Nordics. At most 20 calls per second for the whole app (all phones together), a User-Agent with contact details, and answers kept until they expire (`Expires`), then asked again with `If-Modified-Since`. The server caches the answers per area of about 1 km.
- Elsewhere in Europe: Open-Meteo's 15-minute forecast.
- **EUMETNET OPERA** (CC BY 4.0): the RATE composite (rain at the ground, every 15 minutes, 2 km), read by the phone itself from EUMETNET's files with HTTP Range: the GeoTIFF header (64 kB) and the one 512×512 tile the place is in (a square of about 1,000 km); no position is sent. Only in the countries where it beat the 15-minute forecast against 528 airports' METAR in November 2026 (`operaCountries` in `app/lib/data/opera.dart`): RATE ≥ 0.1 mm/h around the place means rain now, no echo at all and warmer than +2 °C means dry, otherwise the forecast decides. The DBZH reflectivity was tried first and was no better than the models (it also sees precipitation aloft).

## Weather warnings

- **SMHI** (CC BY 4.0): all of Sweden's warnings at once (about 19 kB compressed), without a position, asked with ETag.
- **MET Norway (MetAlerts) and FMI** (CC BY 4.0): fetched by the server at most every 15 minutes with ETag and shared with all phones.
- **DMI via MeteoAlarm** (EUMETNET, CC BY 4.0 with MeteoAlarm's extra terms): the warning keeps DMI's own title and text unchanged next to any translation, names DMI, says when it was issued, links to www.meteoalarm.org and shows MeteoAlarm's disclaimer. The server asks every 4 minutes. The areas (`worker/data/meteoalarm-dk.json`) come from MeteoAlarm's geocodes via [NiklasJordan/meteoalarm](https://github.com/NiklasJordan/meteoalarm) (MIT, see `worker/data/NOTICE.md`).
- **The rest of Europe via MeteoAlarm** (same terms as DMI's): the server asks a country's feed every 4 minutes, but only while someone asks from that country, and parses it only when it has changed (the feeds have no ETag; the server compares a SHA-1 of the answer). The warning keeps the weather service's own title (as "About this warning", with the service's name, when it was issued, www.meteoalarm.org and the disclaimer); the text is the service's English text, the type translated. Weather warnings for shipping (sea areas) are left out, warnings for the coast (waves, water levels) are kept. Switzerland comes from MeteoAlarm's Atom feed, with the text from each warning's CAP, fetched only for the warnings that apply where you are. Czechia is not covered yet (the feed only has ORP numbers).
- **Germany: DWD** (Deutscher Wetterdienst, GeoNutzV): the warnings for the municipality of the rounded position, from DWD's WFS, cached for 5 minutes per area of about 1 km. The WFS is German only, so when the point has a warning the server also fetches DWD's English CAP archive (all of Germany's warnings, ~300 kB zip, at most every 5 minutes, asked with If-Modified-Since, no position) and takes the English text of the same warning (same warn cell, event code and onset); only the files with the warning's time stamp are unpacked. Without a match the German text stays. The type is translated; the source is named under the warning.
- **Areas of Europe's warnings** (`worker/data/europe-areas.js`, built by `scripts/meteoalarm_areas.py`): MeteoAlarm's geocodes (as above) and Eurostat GISCO's NUTS regions and country borders, © EuroGeographics for the administrative boundaries.
- **Country outlines** for the warnings in the app: Natural Earth (public domain).

## Road weather

- **Trafikverket** (Swedish Transport Administration), open data. No quota; the key is on the server, not in the app. Asked only near Swedish roads (within about 30 km), not for the rest of Denmark.
- **Fintraffic / digitraffic.fi** (CC BY 4.0), in Finland: the road condition right now on Fintraffic's 277 forecast sections of the main roads (normal, poor or extremely poor, and the surface: snow, ice, patches of ice, slush, frost) and the road weather stations (air, dew point, road surface, precipitation). The server fetches the sections (daily), their conditions (every 10 minutes, with ETag) and the station list (daily) for the whole of Finland, and the measurements of the nearest three stations by their id, shared for 5 minutes; Fintraffic never gets the position. Asked with the header `Digitraffic-User: HimlaVader`, as Fintraffic asks. The source is named under the road weather, as the licence requires.
- **Vejdirektoratet** (Danish Road Directorate, Dataudveksleren, CC BY 4.0), in Denmark: the road weather stations (VejVejr, measured by DMI) with air, dew point, road surface temperature, precipitation and the road surface state the station sees itself (ice, snow, slush, hoar frost). The measurements of all stations are one file (2.5 MB XML, dataset 1104), which the server fetches with its service account at most every 5 minutes, without a position; for each place it takes out only the nearest three stations within 25 km, shared for 5 minutes. The station list (`worker/data/vejvejr-stations.js`, from dataset 1105) is built by `scripts/vejvejr_stations.py`. The source is named under the road weather with a link to vd.dk, as Vejdirektoratet's terms ask.
- **Statens vegvesen** (Norwegian Public Roads Administration, DATEX II, Norwegian Licence for Open Government Data, NLOD), in Norway: the road weather stations with air, dew point, road surface temperature, precipitation and, for about one station in six, the road surface state the station sees itself (snow, ice, slush). The measurements of all stations are one file (2.2 MB XML, GetMeasuredWeatherData), which the server fetches with its DATEX account at most every 5 minutes (If-Modified-Since), without a position; for each place it takes out only the nearest three stations within 25 km, shared for 5 minutes. The station list (`worker/data/vegvesen-stations.js`, from the measurement site table) is built by `scripts/vegvesen_stations.py`. Statens vegvesen is named as the source under the road weather, as NLOD and the DATEX terms ask.

## Place names

- **OpenStreetMap Nominatim** (data © OpenStreetMap contributors, ODbL), through the server, which caches the answers for 30 days per ~1 km square (Nominatim allows at most one call per second for the whole app); the phone keeps each name too. The town or village, and in Gothenburg, Stockholm and Malmö the city area (Hisingen, Södermalm, Norra Malmö): Google's smallest place is often a small district, and with an approximate location it was often the neighbouring one.
- Only when the server doesn't answer: the phone's own geocoder (Android's `Geocoder`).

## Sky and calendar

- **Northern lights:** NOAA Space Weather Prediction Center.
- **Eclipses:** USNO (US Naval Observatory), free and without a key: the year's solar eclipses once a year, the local circumstances only on the day. Also NASA's eclipse tables.

## In the app itself

- **Font:** Nunito (SIL Open Font License 1.1).
- **Flutter and its packages:** their own licenses, listed under About the app → Licences.
