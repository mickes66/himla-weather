# worker/data

`vejvejr-stations.js`: Denmark's road weather stations (VejVejr) with id, name and position, built by `scripts/vejvejr_stations.py` from Vejdirektoratet's datasets "Placements, Road Weather Information Stations (VejVejr)" and "Measurement, …" on Dataudveksleren. Source: Vejdirektoratet (vd.dk), CC BY 4.0.

`vegvesen-stations.js`: Norway's road weather stations with id, name and position, built by `scripts/vegvesen_stations.py` from Statens vegvesen's DATEX publications GetMeasurementWeatherSiteTable and GetMeasuredWeatherData. Contains data under the Norwegian Licence for Open Government Data (NLOD) made available by Statens vegvesen.

`europe-areas.js`: the areas of the weather warnings in the rest of Europe, built by `scripts/meteoalarm_areas.py` from MeteoAlarm's `geocodes.json` (as below, MIT) and from Eurostat GISCO: NUTS 2013 and 2024 at 1:1 million and the countries at 1:1 million (2020). © EuroGeographics for the administrative boundaries. Simplified to about 500 m.

`meteoalarm-dk.json`: the areas (EMMA_ID DK001–DK008 and DK801–DK820) of Denmark's weather warnings on MeteoAlarm. Made from MeteoAlarm's `geocodes.json` as published in [NiklasJordan/meteoalarm](https://github.com/NiklasJordan/meteoalarm) (the file from 2025-02-04), under the MIT License:

Copyright (c) 2025 Niklas Jordan

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
