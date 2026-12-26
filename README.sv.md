<div align="center">

<img src="docs/assets/icon-round.png" alt="Himla Väders ikon" width="160">

# Himla Väder

**Den mysiga väderappen för Norden och Europa.** Gratis, öppen källkod, ingen reklam, inget konto, ingen spårning.

[English](README.md) · **Svenska**

[![Senaste versionen](https://img.shields.io/github/v/release/mickes66/himla-weather?include_prereleases&display_name=tag&label=version)](https://github.com/mickes66/himla-weather/releases/latest)
[![Licens: LGPL-3.0](https://img.shields.io/badge/licens-LGPL--3.0-blue)](LICENSE)
[![Android 7+](https://img.shields.io/badge/Android-7%2B-3DDC84?logo=android&logoColor=white)](#tekniskt)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![webbplats: himlaweather.com](https://img.shields.io/badge/webbplats-himlaweather.com-4A90D9)](https://himlaweather.com/sv/)

<img src="docs/assets/screenshots/01-home-light.png" alt="Startskärmen en solig dag" width="300">
<img src="docs/assets/screenshots/02-home-dark.png" alt="En regnig natt, mörkt" width="300">
<img src="docs/assets/screenshots/03-rain-radar.png" alt="Halvklart i gryningen, med regnradarn: kort skur om 15 min" width="300">
<img src="docs/assets/screenshots/07-road-weather.png" alt="Snö, varning för snöfall och halka i närheten" width="300">

</div>

Himla Väder väger ihop upp till 13 vädermodeller i stället för att lita på en enda, och stämmer av vädret just nu mot väderstationer i närheten. Hur modellerna vägs ihop bygger på vårt eget test mot ett år av mätningar. Appen talar svenska, engelska, norska, danska, finska och spanska, och den tecknade himlen följer vädret, tiden på dygnet och årstiderna. På engelska heter den **Himla Weather**.

## Innehåll

- [Ladda ner](#ladda-ner)
- [Funktioner](#funktioner)
- [Integritet](#integritet)
- [Språk och översättningar](#språk-och-översättningar)
- [Stöd appen](#stöd-appen)
- [Hjälp](#hjälp)
- [Bidra](#bidra)
- [Tekniskt](#tekniskt)
- [Licens](#licens)

## Ladda ner

<a href="https://play.google.com/store/apps/details?id=com.himlaweather.app"><img src="https://play.google.com/intl/en_us/badges/static/images/badges/sv_badge_web_generic.png" alt="Ladda ned på Google Play" height="80"></a>
<a href="https://github.com/mickes66/himla-weather/releases/latest"><img src="https://user-images.githubusercontent.com/69304392/148696068-0cfea65d-b18f-4685-82b5-329a330b1c0d.png" alt="Hämta på GitHub" height="80"></a>
<a href="https://github.com/ImranR98/Obtainium"><img src="https://raw.githubusercontent.com/ImranR98/Obtainium/main/assets/graphics/badge_obtainium.png" alt="Hämta med Obtainium" height="54"></a>

Versionerna signeras med vår egen nyckel. **Signeringscertifikatets SHA-256:**
`c4cb8d1e989414321a1e5fa017ae5a0657bc2d63b29d4c2e8711333c73f2de7d`

Vad som är nytt står i [ändringsloggen](CHANGELOG.md).

## Funktioner

- 🌦️ **Prognos från upp till 13 vädermodeller**, vägda efter vårt eget test mot mätningar
- 🕐 **48 timmar och 10 dygn**, med risk för regn, vind och hur säker prognosen är
- 🌧️ **Regnradar två timmar framåt** i Norden (MET Norway): "Lätt regn om 15 min". I resten av Europa Open-Meteos prognos per kvart
- ⚠️ **Vädervarningar** från SMHI, MET Norway, FMI och DMI, och i resten av Europa från ländernas vädertjänster (via MeteoAlarm; DWD i Tyskland): gula, orange och röda varningar där du är, i appen och som notis
- 🌡️ **Just nu, rättat:** temperatur och molnighet avstämda mot väderstationer i närheten
- 📱 **Fem widgetar för hemskärmen**, alla går att ändra storlek på. Om du vill följer de och notiserna med dig i bakgrunden, och temperaturen kan stå bredvid klockan i statusfältet
- 🔔 **Notiser:** varningar, regn på väg, regnet slutar snart, dagens väder på morgonen, mitt på dagen och på kvällen, med tysta nätter
- 🚗 **Väglag** i Sverige, Finland, Danmark och Norge (Trafikverket, Fintraffic, Vejdirektoratet, Statens vegvesen): halka i närheten
- 💡 **Vardagstips:** när det är dags att byta däck, frost, norrsken, svampväder
- ❤️ **Favoritväder:** sätt hjärta på väder du tycker om och få ibland en egen rad när det kommer
- 🎄 **Dagens extra:** högtider, fullmåne, meteorskurar, förmörkelser, första frosten
- 🌸 **Pollen, UV-index**, känns som, luftfuktighet och en kalender med soluppgång, solnedgång och månens faser dag för dag
- ☕ **En vänlig sammanfattning** med tips som passar vädret
- 📍 **Platser:** där du är, sparade platser och sök, var och en i sin egen tidszon
- ⚙️ **Inställningar:** språk, tema, rörlig himmel, vind i m/s, km/h eller mph, 12- eller 24-timmarsklocka, och rutorna på startsidan i den ordning du vill
- 🎨 **En tecknad himmel** som rör sig med vädret, tiden på dygnet och årstiderna
- 🌍 **Sex språk:** svenska, engelska, norska, danska, finska och spanska

<div align="center">
<img src="docs/assets/screenshots/04-details.png" alt="Vind, UV-index, sol och måne, nederbörd, luftfuktighet, känns som och pollen" width="300">
<img src="docs/assets/screenshots/09-widgets.png" alt="Widgetar på hemskärmen" width="300">
<img src="docs/assets/screenshots/05-notifications.png" alt="Notiser: regn på väg, dagens väder på morgonen, vinterdäck" width="300">
<img src="docs/assets/screenshots/06-warning.png" alt="En orange varning för vind" width="300">
<img src="docs/assets/screenshots/10-road-sheet.png" alt="Alla vägsträckor i närheten med halka, från Trafikverket" width="300">
<img src="docs/assets/screenshots/08-notification-settings.png" alt="Inställningar för notiser" width="300">
</div>

## Integritet

- **Bara ungefärlig plats**, via Androids egen platstjänst (inte Google Play-tjänster). Den avrundas till ungefär 1 km innan den lämnar telefonen.
- **Inget konto, ingen reklam, ingen analys, ingen spårning.** Inställningar och sparade platser stannar i telefonen.
- **Platsen i bakgrunden är frivillig och av från början.** Med *Följ med i bakgrunden* på (Inställningar → Plats) läses platsen ungefär var 15:e minut även när appen är stängd, och när en annan app ändå tagit fram den, avrundad på samma sätt, så att widgetarna och notiserna gäller där du är. Appen sparar ingen platshistorik.
- Prognoserna kommer direkt från Open-Meteo, och SMHI:s mätningar och varningar direkt från SMHI (för hela Sverige på en gång, utan din plats). Radarn, varningarna, väglaget och ortnamnen går via appens egen server, som inte sparar några loggar över vem som frågar.

Hela integritetspolicyn finns på [himlaweather.com/sv/integritet](https://himlaweather.com/sv/integritet/).

## Språk och översättningar

Svenska, engelska, norska, danska, finska och spanska. Första gången följer appen telefonens språk; sedan väljer du under **Inställningar → Språk**.

Talar du något av dem och ser något konstigt? [Skapa ett ärende](https://github.com/mickes66/himla-weather/issues) och berätta. Finskan och spanskan är fortfarande på prov och tar gärna emot en genomläsning av någon som har dem som modersmål.

## Stöd appen

Himla Väder är gratis och förblir gratis. Gillar du den kan du [bjuda appen på en kaffe](https://buymeacoffee.com/himlaweather). Det hjälper till att betala servern och appens andra kostnader.

## Hjälp

Notiser som inte kommer, fel plats, en regnradar som visar en prognos i stället, eller en widget som inte uppdateras? Svaren finns på **[supportsidan](https://himlaweather.com/sv/support/)**. Hittat ett fel? [Skapa ett ärende](https://github.com/mickes66/himla-weather/issues).

## Bidra

Felrapporter och idéer är välkomna som [ärenden](https://github.com/mickes66/himla-weather/issues). Vid större ändringar, skapa gärna ett ärende först så att vi kan prata om det. Mer i [CONTRIBUTING.md](CONTRIBUTING.md).

Kommentarerna i koden är på **svenska**; allt annat (README, ärenden, commit-meddelanden) på engelska. Hur man bygger, testar och hittar i koden står i [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md). Använder du en kodagent? Peka den på [AGENTS.md](AGENTS.md).

## Tekniskt

- **Android 7.0 (API 24) eller nyare.** Skriven i Flutter, med Kotlin för widgetar och notiser.
- **Inga stängda beroenden:** inga Google Play-tjänster, ingen Firebase, inga kraschrapporterare.
- **Väderkällor:** Open-Meteo, MET Norway, SMHI, FMI, DMI, Trafikverket, Fintraffic, Vejdirektoratet, Statens vegvesen och OpenStreetMap. Deras villkor står i [docs/SOURCES.md](docs/SOURCES.md).
- **Servern** ([`worker/`](worker/)) är en liten Cloudflare Worker som har API-nycklarna och sparar svaren per område.

## Licens

- Koden är licensierad under [GNU Lesser General Public License v3.0](LICENSE) (som bygger på [GPL v3.0](COPYING)).
- **Grafiken är det inte:** appikonen, väderikonerna, de tecknade himlarna och deras figurer är © Mikael Sjösten, alla rättigheter förbehållna. Vilka filer det gäller och vad du får göra med dem står i [LICENSE-ARTWORK](LICENSE-ARTWORK).
- Licensen ger inga rättigheter till namnet "Himla Väder"/"Himla Weather" eller dess logotyper. Ändrade versioner ska på rimligt sätt märkas som andra än originalet.

**Gör du en egen app av koden?** Kör [`scripts/free-art.sh`](scripts/free-art.sh) på din kopia: den byter till fria, enkla ersättningar för grafiken ([`app/lib/art/free/`](app/lib/art/free/)) och tar bort vår. Byt sedan appens namn, ikon och `applicationId`, så att den inte kan förväxlas med Himla Väder.

**Servern är bara till för Himla Väder.** api.himlaweather.com körs på en begränsad plan som delas av alla som använder appen, så använd den inte från andra appar, skript eller integrationer. Anropen är begränsade per IP-adress. Sätt upp en egen server i stället: koden finns i [`worker/`](worker/), med instruktioner i dess README.
