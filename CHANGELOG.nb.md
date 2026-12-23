# Endringer

<!-- Norsk versjon av CHANGELOG.md, vist i appens «Nytt i» når appen er på
     norsk. Begynner med versjonen der norsk kom. Hver ny versjon går inn i
     alle språkfilene; app/test/changelog_test.dart sjekker det. -->

## 2.1.1 (2026-12-23)

**Nytt**

- **Himla Vær er nå på Google Play! 🎉** Nå kan alle hente appen der.

- **Tusen takk til alle som har testet!** Dere har funnet feil, kommet med
  ideer og gjort appen så mye bedre. Har du testet på Google Play, får du
  nå appen derfra som vanlig, uten å gjøre noe.

- **Vurder appen:** i versjonen fra Google Play finner du den på Om-siden,
  hvis du vil skrive en anmeldelse. Tilbakemelding i menyen var der for
  testen og er borte i den versjonen. Hjelp og brukerstøtte er fortsatt i
  menyen.

**Rettet**

- **Paraplyen bare når den trengs:** appen kunne tipse om paraplyen til i
  morgen på grunn av noen dråper som knapt var sannsynlige. Nå må regnet
  være sannsynlig eller merkes ordentlig.

- **"Kan komme" når regnet er usikkert:** når sjansen er liten og det bare
  gjelder noen dråper, sier sammendraget nå at litt regn eller snø kan
  komme, ikke at det kommer.

## 2.1.0 (2026-12-20)

**Nytt**

- **Favorittvær:** liker du snø, sol, regn eller kanskje torden? Under
  Innstillinger → Favorittvær kan du sette hjerte på været du liker. Når
  været ditt kommer, får du av og til en egen linje på startsiden, med en
  liten figur, for eksempel "På med vottene, i dag blir det skikkelig med
  snø." Det er sju slags vær å velge mellom. Linjen kommer alltid første
  gang på lenge og deretter sjeldnere, og aldri ved oransje eller rødt
  varsel. Valgene dine blir på telefonen og sendes aldri noe sted.

- **Del appen:** med Del appen i menyen kan du sende en kort tekst og
  nettsidens adresse til den personen du velger.

**Rettet**

- **Dagens siste timer til venstre:** når bare noen få timer av dagen er
  igjen, begynner de ikke lenger midt i ruten.

- **Den siste raden synes igjen:** med de tre knappene nederst på
  telefonen kunne den siste raden havne bak dem, for eksempel i vinden
  time for time. Nå slutter alle ruter og sider over knappene.

## 2.0.7 (2026-12-15)

**Nytt**

- **Veivær i Finland, Danmark og Norge:** føret og værstasjonene langs
  veien finnes nå også i Finland (Fintraffic), Danmark (Vejdirektoratet)
  og Norge (Statens vegvesen). I Danmark og Norge sier noen stasjoner selv
  om det er is, snø eller sørpe på veien, og da står det i ruten. Ruten
  viser kilden nederst. Posisjonen avrundes som før og sendes bare til
  appens egen server. Veimyndighetene får aldri vite hvor du er.

- **Snø, ikke regn:** når radaren så snø som prognosen ikke hadde, ble
  den noen ganger regnet som regn, og appen kunne tipse om paraplyen i
  minusgrader. Nå avgjør temperaturen. Sammendraget sier også når snøen
  eller regnet kommer tilbake etter et kort opphold, og temperaturen i
  statuslinjen viser snøfallet radaren ser. Radarruten og regnvarselet sier
  også når det kommer mer etter oppholdet.

- **Flere vintertips:** når det snør, varierer tipsene fra dag til dag,
  med skjerf og votter når snøen varer i flere timer. Ventes det rundt en
  desimeter snø eller mer i kulda, minner appen deg på vinterstøvlene.

- **Moduler uten bakgrunn:** under Moduler → Bakgrunn finnes nå Ingen,
  bare tekst og ikoner rett på bakgrunnsbildet. Teksten er lys, eller
  mørk med temaet Lyst. Valgene heter nå Tett, Halvtett, Gjennomsiktig og
  Ingen, fra mest til minst dekkende.

**Rettet**

- **Samme farevarsel én gang:** når en værtjeneste deler opp et farevarsel
  per døgn, slik FMI gjør i Finland, blir det nå én rute og ett varsel.
  Ruten sier når det gjelder og når det kommer igjen etter et opphold, og
  Les mer viser hvert døgn med sitt område.

- **Modulen Middels med døgn får plass:** på noen telefoner ble det andre
  døgnet kuttet nederst, og på andre forsvant timene selv om de ville fått
  plass. Nå viser widgeten det som får plass helt. Blir det trangt, blir
  ikonene mindre, og så vises timene og morgendagen.

- **Stor modul viser flere døgn:** widgeten regnet med mer plass per døgn
  enn den trenger, så det ble tomt over og under innholdet. Nå måles
  høyden i telefonens tekststørrelse, og flere døgn får plass på samme
  flate.

- **Liten modul kutter ikke timene:** på noen telefoner ble temperaturene
  under timene kuttet nederst. Nå vises timene bare når de får plass helt,
  med mindre ikoner når det er trangt. Den store temperaturen krymper i
  stedet for å bli kuttet, så en tosifret minusgrad alltid vises hel.

- **Statuslinjen som appen:** når radaren ikke så noe falle, kunne
  temperaturen i statuslinjen likevel si Duskregn fra prognosen mens appen
  sa Overskyet. Nå følger den radaren begge veier, som appen. Halve grader
  avrundes også som i appen, så statuslinjen, widgetene og dagens varsel
  sier −5° og ikke −4° når det er −4,5°.

- **Statuslinjen og kulden:** ikonene i statuslinjen kunne bli mørke over
  en mørk himmel etter Steder-siden, og ved tosifrede minusgrader havnet
  gradtegnet på en egen linje i dagslisten. Begge er rettet.

- **Menyknappen:** uskarpheten bak menyknappen forsvant et øyeblikk når
  listen spratt mot toppen. Nå blir den liggende hele tiden.

## 2.0.6 (2026-12-11)

- **Ordne forsiden slik du vil:** under Innstillinger → Forsiden kan du
  flytte rutene under Kommende dager (vind, UV, sol og måne, nedbør …) og
  skjule dem du ikke vil se. Et langt trykk på en rute tar deg dit. Rutene
  ordner seg selv to og to, og farevarsler, regnradaren og føret dukker
  som før opp øverst når det trengs.

- **Kalender for sol og måne:** trykk på ruten Sol og måne for å se
  soloppgang og solnedgang dag for dag, med dagens lengde og månens
  faser. Dobbelttrykk for å komme tilbake til i dag.

- **Temperaturen i statusfeltet:** under Varsler kan du slå på
  temperaturen ved siden av klokken. Den vises som et stille varsel som
  blir liggende og oppdateres hver time. Den er slått av fra start.

- **Snømann om vinteren:** om vinteren står en snømann med svart hatt og
  skjerf på snøfonna nederst. Den blunker av og til, og skjerfet blafrer
  i vinden. Den vises når Årstidsfigurer er slått på i innstillingene.

- **Rettet for steder langt nord:** den dagen mørketiden eller
  midnattssolen begynner, klarte ikke appen å regne ut solens tider noen
  steder, for eksempel i Kiruna 11. desember. Da ble forsiden en grå flate
  i stedet for været. Nå regnes den dagen som første dag med mørketid
  eller midnattssol.

## 2.0.5 (2026-12-09)

- **Spansk (på prøve):** appen finnes nå på spansk, med værordene slik
  Spanias værtjeneste AEMET skriver dem. Ingen med spansk som morsmål har
  gått gjennom den ennå, så si gjerne fra hvis noe høres feil ut.

## 2.0.4 (2026-12-06)

- **Tilbakemelding for testerne i Google Play:** under Googles test har
  også versjonen fra Google Play Tilbakemelding i menyen, så du kan si hva
  du synes, feil du har funnet eller ideer rett i appen. Teksten og appens versjonsnummer sendes som
  e-post via appens server til den som lager appen. Ingenting annet sendes
  med, verken posisjon eller navn.

## 2.0.3 (2026-12-04)

- **Lukkes ikke lenger når posisjon er avslått:** hadde du sagt nei til
  posisjon, spurte appen etter den igjen og igjen, og på noen telefoner,
  for eksempel Samsung, ble appen lukket etter noen sekunder. Nå spør den
  høyst én gang hver gang den starter, og den første starten viser ikke
  lenger spørsmålet to ganger. Vil du gi appen posisjonen din senere, gjør
  du det i telefonens innstillinger for appen.

## 2.0.2 (2026-12-03)

- **Tydeligere når posisjon er slått av:** under "Posisjon er slått av
  på telefonen" står det nå "Trykk her for å slå på posisjon", så det
  synes at linjen kan trykkes på.

## 2.0.1 (2026-12-02)

- **Sier fra når posisjon er slått av:** er Posisjon slått av på
  telefonen, står det nå "Posisjon er slått av på telefonen" i stedet for
  "Ingen posisjon", og et trykk på linjen åpner posisjonsinnstillingene
  på telefonen.

- **Det siste stedet ditt i stedet for Eskilstuna:** etter en omstart,
  eller når telefonen ikke finner noen posisjon (for eksempel med bare
  GPS innendørs), byttet appen til Eskilstuna. Nå viser den stedet der den
  sist fant deg, med "Ingen posisjon, viser …", og bytter så snart
  telefonen gir en ny. Det er det samme avrundede stedet (omtrent en
  kilometer) som appen allerede lagrer på telefonen for varslene; ikke
  noe nytt forlater telefonen.

- **Henger ikke når posisjonen svikter:** ga telefonens
  posisjonstjeneste en feil, kunne appen bli stående på "Finner
  posisjonen din…" eller lukkes rett etter spørsmålet om posisjon. Nå blir
  det som når ingen posisjon finnes.

- **Dagens vær rydder etter seg:** formiddagsvarselet ble liggende ved
  siden av ettermiddags- og kveldsvarselet til man fjernet det. Nå
  erstatter det nye de tidligere, og ingen blir liggende mer enn tolv
  timer.

- **Været på låseskjermen:** regnvarselet, farevarslene og Dagens vær
  vises i sin helhet på låseskjermen, også når telefonen skjuler
  sensitivt innhold. Vil du ikke ha varsler på låseskjermen i det hele
  tatt, slår du dem av i innstillingene på telefonen.

- **Varslene rett etter en omstart:** regnvarselet og Dagens vær kom i
  gang først en stund etter at telefonen ble startet på nytt, på noen
  telefoner ikke før appen ble åpnet. Nå settes de så snart telefonen er
  låst opp.

- **Kortere boks med nyheter:** etter en oppdatering viser boksen bare
  overskriftene. Les mer viser hele teksten, og alt finnes fortsatt under
  Om Himla Vær → Nytt i appen.

## 2.0.0 (2026-12-01)

Den første offentlige versjonen. Nytt siden 1.9.5-alpha:

- **Paraplytipset følger regnradaren:** det kunne stå at det var grått og
  tørt og likevel "Paraplyen er en god følgesvenn i dag." når bare
  modellene hadde litt nedbør de nærmeste timene og radaren (utenfor
  Norden kvartersprognosen) var tørr. Nå regner tipset med de samme
  timene som timeraden.

- **Tidene når du blar mellom steder:** blar du fra et sted i en annen
  tidssone (London, New York) til for eksempel München, kunne
  farevarselet og regnradaren der få det forrige stedets tid. Nå husker
  appen stedenes tidssone og bytter klokke med en gang, og det som
  likevel ble hentet med feil klokke, regnes om.

- **Nedbøren i riktig time:** lenger frem i timeraden og i delene av
  døgnet kom regn, snø, torden og vindkast en time for sent. Open-Meteo
  oppgir dem for timen som nettopp er slutt, men appen viste dem for timen
  som begynner. Nå står de i timen de hører til, også i widgetene og i
  Dagens vær.

- **Regnradar i store deler av Europa:** utenfor Norden viste appen bare
  prognosens nedbør akkurat nå. Nå leser den også EUMETNETs radarbilde
  OPERA, i landene der det traff oftere enn prognosen i en sammenligning
  med 528 flyplasser over to uker i november (blant andre Storbritannia,
  Tyskland, Frankrike, Spania og Polen). Viser radaren nedbør, står det
  nedbør; ser den ingenting og det er varmere enn +2 °C, står det
  opphold; ellers gjelder prognosen som før. Telefonen henter radarbildet
  direkte fra EUMETNET, som bare ser hvilken del av Europa det gjelder (en
  rute på omtrent 1000 km), ikke hvor du er.

- **Riktig sted når nettverksposisjonen ikke svarer:** på telefoner der
  posisjon er slått på men ikke gir noen posisjon (for eksempel uten
  SIM-kort), viste appen det sist kjente stedet, som kunne være flere
  timer gammelt. Nå spør appen GPS-en etter en stund, mens været
  allerede vises. Posisjonen blir på telefonen som før.

- **Setningen under været når himmelen skifter:** sto det "Overskyet",
  men skulle klarne om et par timer, kunne setningen si "Tørt og
  stjerneklart.". Nå sier den begge deler, for eksempel "Overskyet nå,
  men tørt og stjerneklart i kveld rundt kl. 22." (og omvendt når det
  blir overskyet).

- **Sol på klare vinterettermiddager:** i døgnene lenger fram, delt i
  formiddag, ettermiddag, kveld og natt, fikk ettermiddagen en måne når
  sola gikk ned før kl. 15, selv om det var lyst halve ettermiddagen. Nå
  får formiddag og ettermiddag sol hvis sola er oppe en gang i løpet av
  dem. Kvelden har sol som før bare hvis sola er oppe til kl. 21.

- **Menyen på lave skjermer:** på en sammenleggbar telefon som Pixel
  Fold, eller en telefon på tvers, fikk ikke menyen plass, og de siste
  radene (for eksempel Om Himla Vær) kunne ikke nås. Nå tar menyen den
  høyden den trenger, og den kan rulles når skjermen likevel er for lav.

- **Den største tekststørrelsen:** med telefonens tekst på 200 % på en
  mindre telefon fløt timestripen over, dagenes laveste temperatur ble
  kuttet, og ord ble delt midt i. Nå vokser timestripen og dagene opp til
  130 % og gjør plass til teksten, rutene på startsiden står under
  hverandre i stedet for to og to, vindskiven vokser med teksten, og et
  ord som ikke får plass, krymper litt i stedet for å deles. Velkomstkortet
  toner ut nederst når det er mer å rulle til.

- **Første oppstart leter etter posisjonen din:** uten lagret værvarsel
  viste appen været i Eskilstuna til telefonen hadde funnet seg selv, også
  for den som var i Umeå eller London. Nå står det «Finner posisjonen
  din…» til posisjonen er der; bare hvis telefonen ikke gir noen i det
  hele tatt, vises Eskilstuna som før. Posisjonen blir på telefonen som
  før.

- **Stedssøket sier fra når det ikke kom fram:** uten nett, eller når
  tjenesten ikke svarte, sto det «Finner ikke noe sted som heter det», som
  om stedet ikke fantes. Nå står det at søket ikke gikk, med en knapp for
  å prøve igjen.

- **Mindre ting:** «Aarhus fjernet / Angre» forsvinner etter noen
  sekunder og blir ikke med til andre sider, og synes bedre i mørk modus.
  Skjermleseren sier samme regnrisiko som står på skjermen (før 86 prosent
  der det sto 90 %). Vinden time for time viser enheten. Valgene i
  Innstillinger og Varsler, stedsnavnet øverst og knappene nederst er
  lettere å treffe (minst 48 dp), og bryterne for dagens vær har navn for
  skjermleseren.

- **Mørketid og flere småting fra testrunden:** i mørketiden (for
  eksempel Tromsø i desember) fikk dagene i listen sol som ikon og
  UV-ruten et toppunkt selv om solen ikke står opp; nå måne og «ingen sol
  å snakke om». Bytter du til et lagret sted langt unna, vises ikke
  lenger været for det forrige stedet under det nye navnet mens det nye
  hentes. Skjermleseren sier «1 grad» i stedet for «1 grader».

## 1.9.5-alpha (2026-11-26)

- **Skyene akkurat nå med satellitt:** skymåleren på SMHI-stasjonen ser
  ikke et tykt skydekke høyt oppe, så appen kunne si delvis skyet under
  en helt grå himmel. Nå ser appen også på satellittens varmebilde
  (EUMETSAT, én gang i timen): er skytoppene iskalde, kan ikke hullene
  stasjonen ser gjøre himmelen klarere enn prognosen. Appens server spør
  for en rute på omtrent en mil, så EUMETSAT får bare en grov rute, ikke
  posisjonen din.
- **Varsler har et eget valg i menyen:** innstillingene var blitt
  lange, så alt om varslene ligger nå under Varsler, mellom Steder og
  Innstillinger.
- **Følg med hopper ikke til et gammelt sted:** fikk telefonen en
  posisjon underveis men ikke nett, kunne modulen flytte dit først
  timer senere, når du allerede var hjemme. Nå flytter modulen bare
  til et sted som er høyst to timer gammelt; ellers blir den stående
  til telefonen vet hvor den er. Appen lagrer bare når posisjonen ble
  tatt, på telefonen, og sender ikke mer enn før.

## 1.9.4-alpha (2026-11-25)

- **Mer treffsikker sjanse for regn og snø:** prosenten er regnet om
  etter to års målinger fra SMHI, slik at den stemmer med hvor ofte det
  faktisk regner eller snør. Tallene blir ofte lavere enn før: når appen sier 30 %,
  regner eller snør det omtrent hver tredje gang. I vår sammenligning over en måned
  traff sjansen bedre enn både SMHIs og Yrs.
- **Regnvarselet i tide også når telefonen ligger i ro:** Android setter
  appens kontroller på pause når telefonen har ligget urørt en stund,
  noen ganger i over en time, så varselet kunne komme for sent. Nå
  vekker appen telefonen hvert 10.–15. minutt for å se på radaren (ikke
  under Stille om natten, og bare når Regnvarsel eller Snart opphold er
  på). Ser radaren regn på vei, ser appen hver gang, selv om prognosen
  sier tørt.
- **Modulene følger etter raskere på reise:** med Følg med i
  bakgrunnen leser vekkingen over også posisjonen, og når du har flyttet
  deg et par kilometer, får modulene prognosen og stedsnavnet for det nye
  stedet med en gang, i stedet for når Android slipper til appens
  kontroll. Alarmen går da selv om varslene er av. Posisjonen forlater
  telefonen akkurat som før: avrundet til omtrent en kilometer, og bare
  når du har flyttet deg.
- **Posisjonen fra andre apper:** med Følg med i bakgrunnen får appen
  også posisjonene en annen app likevel har hentet, for eksempel kartet
  eller en annen værapps modul. Det koster ingen ekstra energi og kommer
  uten å vente på appens egne kontroller (Android slipper dem til noen
  ganger i timen). Samme avrunding gjelder, og ingenting forlater
  telefonen før du har flyttet deg et par kilometer.
- **Modulene blir ikke lenger tomme:** stoppet telefonen appen mens den
  lagret været, for eksempel med lite batteri igjen, kunne modulene bli
  stående på "Åpne appen" til appen ble åpnet. Nå ligger det gamle
  været helt igjen til det nye er lagret, og mangler det likevel, henter
  modulene en ny prognose selv. Posisjonen lagres bare på telefonen,
  som før.
- **Lett snø som radaren går glipp av:** når det faller litt snø eller
  regn fra lave skyer ser radaren det ofte ikke, og appen sa «Grått, men
  tørt». Nå ser appen også på værkoden fra nærmeste SMHI-stasjon (innen
  15 km): sier den at noe faller, viser appen rundt 30 % for denne og
  neste time og skriver for eksempel «Lett snøfall i nærheten». Appen
  henter kodene for alle stasjonene på én gang og velger den nærmeste på
  telefonen, så posisjonen din sendes ikke til SMHI. Bare i Sverige.

## 1.9.3-alpha (2026-11-23)

- **Følg med i bakgrunnen** (Innstillinger → Sted, av som standard):
  modulene, regnvarselet, farevarslene og dagens vær gjelder der du er,
  også når appen er lukket. Appen leser da posisjonen omtrent hvert 15.
  minutt, avrundet til omtrent én kilometer, og bytter sted først når du
  har flyttet deg et par kilometer. Android spør om appen får bruke
  posisjonen hele tiden; (i)-knappen ved siden av forteller hva som
  forlater telefonen.
- **Farevarsler i hele Europa:** utenfor Norden viser appen nå
  farevarslene fra landets værtjeneste der du er (via MeteoAlarm, i
  Tyskland fra DWD), med typen på ditt språk og værtjenestens egen tekst,
  oftest på engelsk. Varsler for sjøfarten tas ikke med. Tsjekkia kommer
  senere.
- **Vinterens første isdøgn** og de andre «første» (frostnatten, snøen,
  sommerdagen …) kommer bare én gang per sesong, også når prognosen og
  målingen i etterkant ikke er enige om dagen.
- **Vind om natten:** blåser det bare midt på natten, sier tipset «hold
  på lua hvis du er ute da», siden de fleste sover. Blåser det også når
  folk er våkne, gjelder tipset det tidspunktet.
- **I morgen tidlig:** klokkeslett fra 6 til 8 heter nå «i morgen tidlig
  rundt kl. 7» i stedet for «i morgen formiddag».
- **Velkomstsiden** forklarer hvorfor appen ber om nøyaktig posisjon:
  den blir på telefonen og rundes av til omtrent én kilometer av hensyn
  til personvernet ditt, så serverne får bare en omtrentlig og anonym
  posisjon.

## 1.9.2-alpha (2026-11-22)

- **Henger med på turen:** appen ber nå om nøyaktig posisjon, slik at
  den henger med når du for eksempel kjører bil, og viser stedene du
  passerer. Den nøyaktige posisjonen brukes bare inne i telefonen. Den
  rundes straks av til omtrent én kilometer av hensyn til brukerens
  personvern, og det som sendes til serverne er fortsatt en omtrentlig
  og anonym posisjon, akkurat som før. Mens appen er åpen, sjekker den
  hvor du er annethvert minutt. Beholder du omtrentlig posisjon, gir
  Android bare en ny posisjon hvert tiende minutt, og da kan stedsnavnet
  henge etter i bilen.

## 1.9.1-alpha (2026-11-20)

- **Stedsnavnet:** appen viser ikke lenger små bydeler som ofte ble
  nabobydelen (telefonens posisjon er omtrentlig, på et par kilometer).
  I Göteborg, Stockholm og Malmö står byområdet, for eksempel Hisingen,
  Södermalm eller Malmö nord, ellers byen eller bygda. Navnene kommer nå
  fra OpenStreetMap på alle telefoner.
- **Snø rundt null:** våt snø gir ikke lenger paraplytipset. Ved mild
  snø kommer i stedet tipset om lua.
- **Opphold etter regn eller snø:** når nærmeste SMHI-stasjon nettopp
  har målt nedbør, men radaren er tørr, sier appen ikke lenger at det er
  tørt. Den sier at det er opphold, men at noen dråper eller fnugg kan
  komme.

## 1.9.0-alpha (2026-11-16)

- **Skyene akkurat nå:** når nærmeste værstasjon sier overskyet, men
  prognosene sier klart, teller stasjonen nå mindre. Et år med
  satellittdata viste at sola ofte skinte da, så appen viser sjeldnere
  Overskyet i solskinn.
- **Høytider etter land:** høytidene følger nå landet du er i, ikke
  språket. Norge, Danmark og Finland får sine egne dager (17. mai,
  grunnlovsdag, Finlands uavhengighetsdag, vappu, sankthans med flere)
  og riktige datoer for morsdag og farsdag. I andre land vises jul, påske
  og nyttår, og sommer- og vintertid følger stedets tidssone. Under
  Høytider i
  Innstillinger kan du legge til flere land og slå av temadagene.
- **Dekkregler etter land:** dekkpåminnelsen og dekktipsene følger
  reglene der du er: Sverige, Norge (Nord-Norge for seg), Danmark og
  Finland. I andre land kommer dekktipset ved frost uten regler.
- **Skyene akkurat nå i tide:** SMHIs nye måling hentes så snart den
  kommer, og setningen øverst regner med de samme skyene som ruten.
  Før kunne det stå Stjerneklart under en overskyet himmel.
- **Nederst på startskjermen:** Les mer om Himla Vær og Spander en kaffe,
  for deg som vil støtte appen.
- **Farevarsler:** Danmark (DMI) er nå med i tekstene om varslene.

## 1.8.3-alpha (2026-11-14)

- **Dagens vær kommer fram også når telefonen sparer batteri:** på noen
  telefoner (blant annet Sony med batterisparing på) kunne varselet
  komme timer for sent eller ikke i det hele tatt. Nå henter appen været
  med en gang når det er tid. Svarer ikke nettet, prøver den igjen etter
  ti minutter, og til slutt vises varselet fra den sist hentede
  prognosen.
- **Varslene kan komme for sent:** sparer telefonen batteri på appen,
  vises den linjen øverst under Varsler i Innstillinger. Trykk på den og
  sett appens batteribruk til Ubegrenset, så kommer varslene i tide.
- **Ikke noe ekstra varsel etter en kort byge:** har regnvarselet
  allerede sagt hvor lenge regnet varer («varer ca. 25 min»), kommer det
  ikke noe varsel om at det snart slutter. Trekker regnet ut, kommer det
  likevel.
- **Sammendraget om morgenen:** kommer regnet først om kvelden eller
  natten, står det nå for eksempel «Opphold hele dagen, men regnet kommer
  i natt rundt kl. 5.» i stedet for «Opphold de nærmeste timene». Tipset
  om paraplyen til i morgen kommer først om kvelden.

## 1.8.2-alpha (2026-11-10)

- **Widgetene tegnes riktig når de endrer størrelse:** på noen telefoner
  (blant annet Sony) kunne timeraden og vinden forsvinne fra Middels med
  døgn, og andre widgeter bli kuttet nederst, etter at widgeten endret
  størrelse eller ble lagt til på nytt. Det er rettet. Liten viser bare
  timer når den er høy nok, raden med millimeter under timene vises bare
  når det regner, og Smal rad er én rad høy også i Sonys widgetliste.
  Er Middels for lav for timeraden (som i Sonys tettere rutenett 5×8),
  vises den tettere uten vindlinjen, eller uten timene, i stedet for at
  temperaturene kuttes.
- **Widgetene blir mørke ved solnedgang** (og lyse ved soloppgang) med
  temaet Følger døgnet. Før kom byttet først ved neste oppdatering, opptil
  en time senere.
- **Smale widgeter:** døgnradene i Middels med døgn og Stor får plass
  også når widgeten er smal (laveste og høyeste temperatur ble presset
  sammen), og Liten krymper temperaturen så gradetegnet vises.
- **Stedsnavnet på telefoner uten Google** (for eksempel LineageOS med
  microG): appen kunne bli stående på «Ditt sted». Nå henter den navnet
  fra OpenStreetMap når telefonens egen tjeneste ikke svarer.

## 1.8.1-alpha (2026-11-09)

- **Farevarsler i Norge og Finland:** farevarslene fra Meteorologisk
  institutt (MET Norway) og det finske meteorologiske instituttet (FMI)
  vises nå på samme måte som SMHIs, i boksen og som varsel. Teksten er på
  norsk når værtjenesten har den, ellers på engelsk; overskriften er alltid
  på norsk. Kilden står under farevarselet.
- **Varslene uteblir ikke lenger:** på nyere Android (15 og 16) kunne regn-
  og farevarsler utebli i flere timer, fordi sjekken i bakgrunnen ikke fikk
  nett. Det er rettet.
- **Sparsommere i bakgrunnen:** når prognosen er tørr, ser appen på
  regnradaren én gang i timen i stedet for hvert 15. minutt, og om natten
  (00–05) hvert 90. minutt. Det sparer batteri og data. Når det regner,
  eller regn er på vei, sjekker den som før.
- **Påminnelsen om en ny versjon** kommer nå hver gang du åpner appen til
  du har oppdatert, ikke bare én gang i døgnet (men ikke igjen innen en
  halvtime hvis du trykket Senere).

## 1.8.0-alpha (2026-11-08)

- **Finsk (på prøve):** appen finnes nå på finsk, med værordene slik
  Meteorologisk institutt i Finland (FMI) skriver dem. Ingen med finsk
  som morsmål har sett over den ennå, så si gjerne fra under
  Tilbakemelding hvis noe høres feil ut.
- **Tydeligere vindpil:** pilen på vindskiven har fått et kort skaft og
  samme form som pilene i timeraden, så det er lettere å se hvilken vei
  vinden blåser.
- **Dato med punktum:** «13.11.» i listen over dagene og «8. november» i
  Nytt i appen.
- **Widgetbildene på ditt språk:** eksempelbildene under Moduler og i
  telefonens liste over moduler var på svensk på alle språk. Nå følger de
  språket.
- **Ukedagen får plass i Stor:** med større tekst på telefonen, eller et
  langt navn som «Keskiviikko», blir kolonnen bredere i stedet for at
  navnet kuttes.
- **Værordet kuttes ikke:** ord som «Halvskyet» på døgnradene i Stor og
  Middels med døgn kunne bli kuttet med «…». Nå blir temperaturstolpen
  litt kortere slik at hele ordet får plass, og hvis det likevel ikke får
  plass, vises ikke ordet.
- **Temperaturene vises i widgeten:** får ikke værordet og dagens høyeste
  og laveste plass på samme linje i Middels og Stor, vises bare
  temperaturene. Før ble linjen kuttet slik at temperaturene forsvant.
- **Større tekst får plass:** med større tekst på telefonen ble noen
  overskrifter (som «Luftfuktighet») og overskriften på Om-siden kuttet.
  Nå krymper de litt i stedet, og velkomstsidene kan rulles.
- **Varslene bytter språk med en gang:** i telefonens varslingsinnstillinger
  følger appens varsler nå appens språk så snart du bytter, ikke først
  etter neste varsel.
- **Test gjerne widgetene:** legg dem på startskjermen og si fra under
  Tilbakemelding hvis en tekst ikke får plass eller ser rar ut på ditt
  språk.

## 1.7.0-alpha (2026-11-08)

- **Skyene akkurat nå stemmer bedre:** en overskyet dag kunne appen si
  «Delvis skyet» med sol, fordi værmodellene ofte bommer på lave skyer.
  Nå veies målingen fra nærmeste værstasjon innen 5 mil inn: SMHI i
  Sverige, DMI i Danmark, FMI i Finland og MET i Norge (der bare nær
  Oslo, Bergen og Andøya). Gjelder timen nå, i appen og i widgetene.
- **Norsk og dansk:** appen finnes nå på norsk (bokmål) og dansk, med
  værordene slik Yr og DMI skriver dem. Første gang velges språket etter
  telefonen; siden bytter du under Innstillinger → Språk (valget «Som
  telefonen» er fjernet).
- **Ferskere vær når du åpner appen:** prognosen hentes i bakgrunnen
  omtrent én gang i timen (hvis du har brukt appen den siste uken), og
  *Oppdaterer…* vises med en gang appen åpnes. Før kunne vær som var
  flere timer gammelt, bli stående en stund. Hvis hentingen mislykkes,
  prøver appen igjen etter 15 sekunder.
- **Kortere linjer om føret:** svenske Trafikverkets «Vanskelig (fare
  for)» står ikke lenger foran årsaken på hver strekning («Fare for
  glatte veier · siden 19:20»). Uten årsak står det «Fare for vanskelig
  føre», og svært vanskelig føre vises alltid.
- **Ingen stjerne i månen:** stjernene bak månen lyste gjennom den mørke
  delen av den.
- **Sikrere regnvarsler:** når telefonen nettopp har våknet og nettet
  ikke helt er oppe, prøver bakgrunnssjekken igjen etter 8 sekunder og
  så innen et minutt eller to, i stedet for å gå glipp av regnradaren den
  gangen.
