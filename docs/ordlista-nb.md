# Ordlista: norska (bokmål)

Appens väderord som Yr och MET Norway skriver dem, så att appen låter som
vädertjänsten norrmän är vana vid. Källa för vädersymbolerna: MET:s egen
lista (github.com/metno/weathericons, `weather/legend.csv`, kolumnen
Bokmål). Bokmål för alla norska varianter (`nb`, `no`, `nn` → `nb`).

## Stil

- **Ett ord för en sak**, som i svenskan: samma ord i appen, notiserna och
  widgetarna (`lib/l10n/app_nb.arb` och `res/values-nb/strings.xml`).
- **"i dag", "i morgen", "i kveld", "i natt"** i två ord (bokmålsnormen;
  "idag" finns men är inte Yr:s stil). "I morgen tidlig" för "imorgon
  bitti".
- **Klockslag:** "kl. 15", "rundt kl. 15", alltid 24 h.
- **Decimaler** med komma ("2,5 mm"), som svenskan.
- **Datum:** "1. oktober" (punkt efter dagen), "13.11." i dygnslistan
  (Språkrådets norm; danskan behåller "13/11", användarens val 2026-11-08).
- **Svenska regler** (däck, svenska högtider) säger att de gäller Sverige
  ("i Sverige"), tills de följer landet (TODO.md, Högtider och däcktips
  efter land).

## Vädret

| Svenska | Bokmål | Kommentar |
|---|---|---|
| Sol (dag) | Sol | Yr: "Klarvær"; "Sol" är kort och lika vanligt i tal |
| Stjärnklart (natt) | Stjerneklart | |
| Klart | klarvær | i Dagens väder |
| Halvklart | Delvis skyet | Yr |
| Mest moln | Skyet | Yr: "Skyet" |
| Mulet | Overskyet | |
| Dimma | Tåke | Yr |
| Åska | Torden | Yr |
| Åskskurar | Tordenbyger | Yr: "Regnbyger og torden" |
| Lätta skurar | Lette regnbyger | Yr |
| Regnskurar | Regnbyger | Yr |
| skur | byge | "Kort regnbyge" |
| Duggregn, dugg | Duskregn, duskregn | "yr" betyder samma sak men är också namnet på Yr |
| Regn / Lätt regn / Kraftigt regn | Regn / Lett regn / Kraftig regn | Yr |
| Snöblandat (regn) | Sludd | Yr |
| Snöbyar / snöby | Snøbyger / snøbyge | Yr |
| Snö, snöfall | Snø, snøfall | Yr |
| Uppehåll | opphold, oppholdsvær | "Snart opphold" |
| Nederbörd | Nedbør | |
| Torrt | Tørt | |
| Frost / frostnatt | frost / frostnatt | |
| Rimfrost | rimfrost | |
| Underkylt regn | underkjølt regn | |
| Snödrev | snøfokk | |
| Snömodd | sørpe | |
| Halka, halt | glatt, glatte veier | "Fare for glatte veier" |
| Väglag | føre | |
| Vägbanan | veibanen | |
| Smältvatten | smeltevann | |

## Vind (SMHI:s skala, MET:s ord)

| Svenska (m/s) | Bokmål |
|---|---|
| Lugnt (<1) | Stille |
| Svag vind (1–3) | Svak vind |
| Måttlig vind (4–7) | Lett bris |
| Frisk vind (8–13) | Frisk bris |
| Hård vind (14–19) | Kuling |
| Storm (20–32) | Storm |
| Orkan (≥33) | Orkan |
| byar | vindkast ("vindkast opptil 15 m/s") |
| Blåsigt | Mye vind ("Mye vind i kveld") |

## Tider

| Svenska | Bokmål |
|---|---|
| idag, imorgon | i dag, i morgen |
| ikväll, inatt | i kveld, i natt |
| imorgon bitti | i morgen tidlig |
| förmiddag, eftermiddag, kväll | formiddag, ettermiddag, kveld |
| dygn | døgn |
| om ca 20 min | om ca. 20 min |
| runt kl. 15 | rundt kl. 15 |

## Appen

| Svenska | Bokmål | Kommentar |
|---|---|---|
| Himla Väder | Himla Vær | appens namn |
| Platser | Steder | |
| Inställningar | Innstillinger | |
| Widgetar | Moduler | Androids norska ord |
| Feedback | Tilbakemelding | |
| Notiser | Varsler | Androids norska ord |
| Vädervarning | Farevarsel | MET |
| Gul / orange / röd varning | Gult / oransje / rødt farevarsel | MET |
| Regnvarning (notisen) | Regnvarsel | |
| Vägväder | Veivær | |
| Sammanfattning | Sammendrag | |
| Timme för timme | Time for time | |
| Känns som | Føles som | |
| Luftfuktighet, daggpunkt | Luftfuktighet, duggpunkt | |
| Stuga | hytte | |
| Däck: dubbdäck, vinterdäck, sommardäck | piggdekk, vinterdekk, sommerdekk | |
| Norrsken | nordlys | |
| Svamp | sopp | |
| Pollen: al, björk, gräs, gråbo | or, bjørk, gress, burot | |
| Månen: tilltagande/avtagande | voksende/minkende | "Første kvarter", "Siste kvarter", "månesigd" |
| UV: låg … extrem | lav, moderat, høy, svært høy, ekstrem | |
