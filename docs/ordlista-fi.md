# Ordlista: finska

Appens väderord som Ilmatieteen laitos (FMI, Meteorologiska institutet)
skriver dem, så att appen låter som vädertjänsten finländare är vana vid.
Källa: FMI:s egen väderapp, som är öppen källkod och finns på finska,
svenska och engelska (github.com/fmidev/weather-app, `i18n/fi.json` och
`sv.json`, MIT-licens). Där översätter FMI själva mellan svenska och
finska, så paren nedan är deras. Widgetarnas ord ur
github.com/fmidev/weather-app-android-widgets (`values-fi/strings.xml`).

**Utkast på prov (2026-11-08):** skrivet av Claude, stavningen kontrollerad
med Voikko (`test/spelling_test.dart`), men ingen med finska som modersmål
har läst det än. Appen säger att översättningen är på prov
(`Language.trial`, `settingsLanguageTrial`). Feedback från en
finsktalande testare är inlagd: datum "13.11.", aldrig
"13/11".

## Stil

- **Ett ord för en sak**, som i svenskan: samma ord i appen, notiserna och
  widgetarna (`lib/l10n/app_fi.arb` och `res/values-fi/strings.xml`).
- **Väder i partitiv**, som FMI: "Pilvistä", "Sadetta", "Poutaa",
  "Heikkoa tuulta". Då fungerar orden både ensamma och i meningar
  ("Kylmä aamupäivä, 3° ja pilvistä.").
- **Klockslag:** "klo 15", "noin klo 15", "15.20" (punkt, ingen nolla
  först: "7.36"), alltid 24 h. `hhmm()` i appen och `Words.time` i Kotlin.
- **Datum:** "13.11." i dygnslistan (`shortDate`), "9. marraskuuta"
  utskrivet (`longDate`). Aldrig snedstreck.
- **Veckodagen inne i en mening** böjs: "maanantaina klo 7.36" (på
  måndag), "tiistaina aamulla". Intl ger grundformen "maanantai", så
  `weekdayIn()` lägger till -na; Androids "EEEE" ger redan "maanantaina",
  och widgetens rubrik tar bort det igen ("Maanantai").
- **Decimaler** med komma ("2,5 mm"), mellanslag före procent ("40 %").
- **Namn som inte böjs:** appens namn står efter ett ord som bär böjningen
  ("Tietoja sovelluksesta Himla Sää", "Tervetuloa Himla Sää
  -sovellukseen"), så att "Himla Sää" aldrig behöver böjas.
- **Svenska regler** (däck, SMHI:s varningar, Trafikverket) säger att de
  gäller Sverige ("Ruotsissa", "Ruotsin liikennevirasto"). Högtider som
  firas samma dag i Finland står utan "Ruotsissa" (juhannus, isänpäivä,
  pyhäinpäivä, laskiainen); mors dag (sista söndagen i maj i Sverige,
  andra i Finland) och nationaldagen säger Ruotsi.

## Vädret

| Svenska | Finska | Kommentar |
|---|---|---|
| Sol (dag) | Aurinkoista | |
| Stjärnklart (natt) | Tähtikirkasta | Kielitoimistos ordbok; FMI säger bara "Selkeää" |
| Klart | selkeää | FMI |
| Halvklart | Puolipilvistä | FMI |
| Mest moln | Melko pilvistä | FMI ("Enimmäkseen pilvistä" i symbolerna) |
| Mulet | Pilvistä | FMI |
| Dimma | Sumua | FMI |
| Åska | Ukkosta | |
| Åskskurar | Ukkoskuuroja | FMI |
| Lätta skurar | Heikkoja kuuroja | |
| Regnskurar | Sadekuuroja | FMI |
| skur | kuuro ("Lyhyt sadekuuro") | |
| Duggregn | Tihkusadetta | FMI |
| Lätt regn / Regn / Kraftigt regn | Heikkoa sadetta / Sadetta / Voimakasta sadetta | FMI:s regnbalk och radar |
| Snöblandat | Räntää, räntäsadetta | FMI |
| Snöbyar | Lumikuuroja | FMI |
| Snö / Lätt / Kraftigt snöfall | Lumisadetta / Heikkoa / Runsasta lumisadetta | FMI |
| Uppehåll, torrt | Poutaa | FMI; "Pian poutaa" |
| Nederbörd | Sade | FMI: "Sademäärä" för mängden |
| Frost (natt) | yöpakkanen, halla | halla när plantor kan ta skada |
| Underkylt regn | Jäätävää sadetta | FMI |
| Halka | liukkaus, "Tiet voivat olla liukkaita" | |
| Väglag | ajokeli | Fintraffic |
| Vägbanan | tienpinta | |
| Smältvatten | sulamisvesi | |
| Högsommardag (30°) | yli 30 asteen päivä | |
| Sommardag (25°) | hellepäivä | i Finland är helle = över 25° |
| Tropisk natt | trooppinen yö | FMI |
| Isdag | jääpäivä | |

## Vind (SMHI:s skala, FMI:s ord)

| Svenska (m/s) | Finska |
|---|---|
| Lugnt (<1) | Tyyntä |
| Svag vind (1–3) | Heikkoa tuulta |
| Måttlig vind (4–7) | Kohtalaista tuulta |
| Frisk vind (8–13) | Navakkaa tuulta |
| Hård vind (14–19) | Kovaa tuulta |
| Storm (20–32) | Myrskyä |
| Orkan (≥33) | Hirmumyrskyä |
| byar | puuskat ("puuskissa jopa 15 m/s") |
| Väderstreck N Ö S V | P I E L |

## Tider

| Svenska | Finska |
|---|---|
| idag, imorgon | tänään, huomenna |
| ikväll, inatt | tänä iltana, tänä yönä (i meningar "illalla", "yöllä") |
| imorgon bitti | huomenna aamulla |
| förmiddag, eftermiddag, kväll | aamupäivä, iltapäivä, ilta |
| dygn | vuorokausi |
| om ca 20 min | noin 20 min päästä |
| runt kl. 15 | noin klo 15 |
| strax | kohta |

## Appen

| Svenska | Finska | Kommentar |
|---|---|---|
| Himla Väder | Himla Sää | appens namn |
| Platser | Paikat | |
| Inställningar | Asetukset | |
| Widgetar | Widgetit | Androids och FMI:s ord |
| Feedback | Palaute | |
| Notiser | Ilmoitukset | Androids ord |
| Vädervarning | Säävaroitus | FMI |
| Gul / orange / röd varning | Keltainen / oranssi / punainen varoitus | |
| Regnvarning (notisen) | Sadeilmoitus | inte "sadevaroitus", som är FMI:s officiella varning |
| Snart uppehåll | Pian poutaa | |
| Dagens väder | Päivän sää | |
| Tyst på natten | Hiljainen yö | |
| Vägväder | Tiesää | |
| Sammanfattning | Yhteenveto | |
| Timme för timme | Tunti tunnilta | |
| Känns som | Tuntuu kuin | FMI |
| Luftfuktighet, daggpunkt | Ilmankosteus, kastepiste | FMI |
| Polarnatt, midnattssol | Kaamos, keskiyön aurinko | |
| Stuga | mökki | |
| Däck: dubbdäck, vinterdäck, sommardäck | nastarenkaat, talvirenkaat, kesärenkaat | |
| Norrsken | revontulet | |
| Svamp | sienet | |
| Pollen: al, björk, gräs, gråbo | leppä, koivu, heinä, pujo | |
| Pollennivå låg … mycket hög | vähäisiä … erittäin runsaita pitoisuuksia | |
| Månen | uusikuu, kasvava sirppi, ensimmäinen neljännes, täysikuu, viimeinen neljännes, vähenevä sirppi | FMI |
| UV: låg … extrem | heikko, kohtalainen, voimakas, hyvin voimakas, äärimmäinen | STUK |

## Att fråga en finsktalande

- "Voimassa nyt 18.00 asti" (varningen gäller nu till 18): räcker det utan
  "klo"? Samma text får också "huomenna klo 5.00", därför inget "klo" i
  själva mallen.
- "Tähtikirkasta" eller FMI:s "Selkeää" på natten?
- Vardagstipsen och högtiderna: låter de naturliga?
