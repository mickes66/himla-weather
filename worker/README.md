# himla-api

Himla Weather's server on Cloudflare Workers (api.himlaweather.com). It:

- holds Trafikverket's key and the MET Norway Frost ID, so they're not in the app,
- caches MET Norway's nowcast, Trafikverket's road conditions and Nominatim's place names per area (about 1 km), so the limits that apply to the whole app last for many users,
- in Finland gives the road conditions and road weather stations from Fintraffic's Digitraffic in Trafikverket's shape (`src/roads_fi.js`, when the app asks with `fi=1`): the sections, their conditions and the station list are fetched for the whole country, the nearest stations by id, so Fintraffic never gets a position,
- in Denmark gives Vejdirektoratet's road weather stations the same way (`src/roads_dk.js`): one file with all stations' measurements, fetched with a service account (OAuth client credentials, the password is the secret `VD_PASSWORD`) at most every 5 minutes and never parsed whole, only the nearest stations taken out of it; the station list is `data/vejvejr-stations.js` (`scripts/vejvejr_stations.py`),
- in Norway gives Statens vegvesen's road weather stations the same way (`src/roads_no.js`): one DATEX file with all stations' measurements, fetched with the DATEX account (Basic auth, secrets `NPRA_USER` and `NPRA_PASSWORD`) at most every 5 minutes with If-Modified-Since, never parsed whole; the station list is `data/vegvesen-stations.js` (`scripts/vegvesen_stations.py`),
- fetches the cloud cover right now in Denmark, Finland and Norway (DMI, FMI, Frost) per country, without a position, cached for 10 minutes,
- reads EUMETSAT's hourly infrared satellite image (EUMETView WMS) at a ~10 km square for the clouds right now, cached until the next hourly image,
- fetches the weather warnings for Norway and Finland (MET Norway's MetAlerts and FMI's CAP feed) every 15 minutes with ETag, and parses them only when something has changed; Denmark's (DMI via MeteoAlarm, with the areas in `data/meteoalarm-dk.json`) every 4 minutes, as MeteoAlarm's terms require. The rest of Europe (`src/europe.js`): MeteoAlarm's feed per country, every 4 minutes while someone asks from there, parsed only when the answer has changed; Germany from DWD per point, with the English text from DWD's CAP archive; Switzerland from MeteoAlarm's Atom feed. The areas are in `data/europe-areas.js` (built by `scripts/meteoalarm_areas.py`, see `data/NOTICE.md`). The app asks with its position and gets only the warnings that apply there, in its language (`src/warnings.js`),
- sends the feedback from the testers' app as e-mail to the developer (Email Routing; the address is the secret `FEEDBACK_ADDRESS`).

It keeps no logs of who asks. The routes and how long each answer is cached are in `src/handler.js`.

```sh
npm install
npm test        # fake sources, no calls to the outside
npm run dev     # locally on localhost:8787 against the real sources
```

`npm run dev` reads the secrets from `.dev.vars` (never in git):

```
TRAFIKVERKET_KEY=...
FROST_CLIENT_ID=...
VD_PASSWORD=...
NPRA_USER=...
NPRA_PASSWORD=...
FEEDBACK_ADDRESS=...
```

The Frost ID (free, frost.met.no/auth/requestCredentials.html) is the user name in Basic auth, without a password.

## First time on Cloudflare

1. `npx wrangler login` (opens the browser; the account is made on dash.cloudflare.com).
2. `npx wrangler secret put TRAFIKVERKET_KEY` and `npx wrangler secret put FROST_CLIENT_ID` (the value is asked for, or read from standard input).
3. Email Routing on the domain, with the feedback recipient confirmed (`npx wrangler email routing addresses create <address>`), and the same address as a secret: `npx wrangler secret put FEEDBACK_ADDRESS`.
4. `npm run deploy` (on api.himlaweather.com; the cache doesn't work on workers.dev).
