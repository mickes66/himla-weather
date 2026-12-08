# Ordlista: spanska

Appens väderord som Agencia Estatal de Meteorología (AEMET) skriver dem i
sina prognoser och varningar, så att appen låter som vädertjänsten
spanjorer är vana vid. Vindens namn följer den spanska Beaufortskalan.

**Utkast på prov (2026-12-08):** skrivet av Claude, stavningen kontrollerad
med Hunspell (es_ES från LibreOffice, `test/spelling_test.dart`), men ingen
med spanska som modersmål har läst det än. Appen säger att översättningen
är på prov (`Language.trial`, `settingsLanguageTrial`).

## Stil

- **Neutral spanska med tú**, som de flesta appar i Spanien. Inga ord som
  bara finns i ett land: "teléfono", inte "móvil" eller "celular"; inget
  vosotros eller ustedes (appen talar till en person).
- **Ett ord för en sak**, som i svenskan: samma ord i appen, notiserna och
  widgetarna (`lib/l10n/app_es.arb` och `res/values-es/strings.xml`).
- **"Mañana" betyder både förmiddag och imorgon.** Där det kan läsas fel
  står "por la mañana" (Dagens väder heter "Por la mañana / Por la tarde /
  Por la noche", notisens rubrik "Por la mañana en Eskilstuna").
- **Dygnets delar:** mañana (förmiddag), tarde (eftermiddag, också tidig
  kväll), noche (kväll och natt), madrugada (natten efter midnatt, kl. 1–5:
  "esta madrugada hacia las 3:00").
- **Klockslag med artikel:** "hacia las 15:00", "a las 15:00", men klockan
  ett i singular: "la 1:00". `clockHour` i app_es.arb (ICU plural) och
  `clock_hour` / `clock_hour_one` i strings.xml tar med artikeln; mallarna
  har den inte. Klockslag med minuter (`hhmm`, "15:20") står i mallarna
  efter "las" ("hacia las {time}"). Alltid 24 h, med nolla först ("09:00")
  som AEMET.
- **Varningens tid** i telegramstil: "Vigente hasta 18:00", "Mañana,
  09:00–18:00", "Desde el lunes, 06:00" (`warnDayTime` = "{day}, {time}").
- **Datum:** "9/11" i dygnslistan, "8 de noviembre" utskrivet (`longDate`).
  Veckodagar och månader med liten bokstav inne i meningar ("el lunes").
- **Decimaler** med komma ("2,5 mm"), mellanslag före procent ("40 %").
- **Dagens väder** (notisen) säger vädret med "con": "Mañana fría, 7° con
  sol." Med "y" skulle det bli "e" före "intervalos nubosos".
- **Appens namn** "Himla Tiempo" (Spaniens ord för väder; "clima" är
  latinamerikanskt och betyder klimat i Spanien).
- **Svenska regler** (däck, SMHI:s varningar, Trafikverket) säger att de
  gäller Sverige ("Administración de Transportes sueca").

## Vädret

| Svenska | Spanska | Kommentar |
|---|---|---|
| Sol (dag) | Soleado | |
| Stjärnklart (natt) | Despejado | AEMET säger despejado dag som natt |
| Halvklart | Intervalos nubosos | AEMET |
| Mest moln | Muy nuboso | AEMET |
| Mulet | Cubierto | AEMET |
| Dimma | Niebla | |
| Åska | Tormenta | |
| Åskskurar | Chubascos tormentosos | |
| Lätta skurar | Chubascos débiles | |
| Regnskurar | Chubascos | AEMET |
| Duggregn | Llovizna | |
| Lätt regn / Regn / Kraftigt regn | Lluvia débil / Lluvia / Lluvia fuerte | AEMET:s intensitetsord |
| Snöblandat | Aguanieve | femininum: "la aguanieve" |
| Snöbyar | Chubascos de nieve | |
| Snö / Lätt / Kraftigt snöfall | Nieve / Nieve débil / Nieve fuerte | |
| Uppehåll | sin lluvia, seco; "escampa" när regnet slutar | |
| Nederbörd | Precipitación | |
| Frost | helada | |
| Underkylt regn | lluvia engelante | AEMET |
| Halka | hielo en la calzada; "calzada resbaladiza" | |
| Väglag | estado de la carretera | |
| Vägbanan | la calzada | |
| Smältvatten | agua de deshielo | |
| Snödrev / snörök | nieve arrastrada / ventisca | |
| Högsommardag (30°) | día de más de 30° | |
| Sommardag (25°) | día de verano | |
| Tropisk natt | noche tropical | AEMET |
| Känns som | Sensación térmica | AEMET |
| Daggpunkt | punto de rocío (i timvyn "rocío") | |

## Vind (SMHI:s skala, spanska Beaufortnamn)

| Svenska (m/s) | Spanska |
|---|---|
| Lugnt (<1) | Calma |
| Svag vind (1–3) | Viento flojo |
| Måttlig vind (4–7) | Viento moderado |
| Frisk vind (8–13) | Viento fresco |
| Hård vind (14–19) | Viento fuerte |
| Storm (20–32) | Temporal |
| Orkan (≥33) | Huracán |
| byar | rachas ("rachas de hasta 15 m/s") |
| Väderstreck N Ö S V | N E S O |

## Tider

| Svenska | Spanska |
|---|---|
| idag, imorgon | hoy, mañana |
| ikväll, inatt | esta noche; efter midnatt "esta madrugada" |
| imorgon bitti | mañana a primera hora |
| förmiddag, eftermiddag, kväll | por la mañana, por la tarde, por la noche |
| dygn | 24 horas, día |
| om ca 20 min | en unos 20 min |
| runt kl. 15 | hacia las 15:00 |
| strax | enseguida, en breve |

## Appen

| Svenska | Spanska | Kommentar |
|---|---|---|
| Himla Väder | Himla Tiempo | appens namn |
| Platser | Lugares | |
| Inställningar | Ajustes | Androids ord |
| Widgetar | Widgets | |
| Feedback | Comentarios | |
| Notiser | Notificaciones | Androids ord |
| Vädervarning | Aviso meteorológico | AEMET |
| Gul / orange / röd varning | Aviso amarillo / naranja / rojo | AEMET |
| Regnvarning (notisen) | Aviso de lluvia | |
| Snart uppehåll | Pronto escampa | |
| Dagens väder | El tiempo de hoy | |
| Tyst på natten | Silencio de noche | |
| Följ med i bakgrunden | Seguirte en segundo plano | |
| Vägväder | Estado de las carreteras | |
| Sammanfattning | Resumen | |
| Timme för timme | Hora a hora | |
| Luftfuktighet | Humedad | |
| Polarnatt, midnattssol | Noche polar, sol de medianoche | |
| Stuga | casa de campo | |
| Däck: dubbdäck, vinterdäck, sommardäck | neumáticos de clavos, de invierno, de verano | "dibujo" för mönsterdjupet |
| Norrsken | auroras boreales | |
| Svamp | setas | |
| Pollen: al, björk, gräs, gråbo | aliso, abedul, gramíneas, artemisa | |
| Månen | luna nueva, luna creciente, cuarto creciente, gibosa creciente, luna llena, gibosa menguante, cuarto menguante, luna menguante | |
| UV: låg … extrem | bajo, moderado, alto, muy alto, extremo | OMS |
| Bli testare (Googles knapp) | Convertirse en tester | som på Googles spanska testsida (inte kontrollerat) |

## Att fråga en spansktalande

- Låter "Ahora llueve, pero parará hacia las 20:00" och "La lluvia llegará
  esta tarde hacia las 15:00" naturligt, eller hellre "sobre las"?
- "Vigente hasta 18:00" utan "las": för kort, eller går det i en ruta?
- "Más calor que ayer" / "Más frío que ayer" först i notisen.
- Högtiderna (semla, Vappu, Midsommar): förklara mer eller lämna namnen?
- Säger Googles testsida på spanska "Convertirse en tester"?
