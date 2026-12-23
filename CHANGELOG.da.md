# Ændringer

<!-- Dansk version af CHANGELOG.md, vist i appens »Nyt i«, når appen er på
     dansk. Begynder med versionen, hvor dansk kom. Hver ny version skrives
     i alle sprogfilerne; app/test/changelog_test.dart tjekker det. -->

## 2.1.1 (2026-12-23)

**Nyt**

- **Himla Vejr er nu på Google Play! 🎉** Nu kan alle hente appen der.

- **Tusind tak til alle, der har testet!** I har fundet fejl, kommet med
  idéer og gjort appen så meget bedre. Har du testet på Google Play, får
  du nu appen derfra som normalt, uden at gøre noget.

- **Bedøm appen:** i versionen fra Google Play finder du den på Om-siden,
  hvis du vil skrive en anmeldelse. Feedback i menuen var der til testen
  og er væk i den version. Hjælp og support er stadig i menuen.

**Rettet**

- **Paraplyen kun når den er nødvendig:** appen kunne foreslå paraplyen
  til i morgen på grund af et par dråber, der knap nok var sandsynlige. Nu
  skal regnen være sandsynlig eller kunne mærkes ordentligt.

- **"Kan komme", når regnen er usikker:** når risikoen er lille, og det kun
  gælder et par dråber, siger opsummeringen nu, at lidt regn eller sne kan
  komme, ikke at det kommer.

## 2.1.0 (2026-12-20)

**Nyt**

- **Yndlingsvejr:** kan du lide sne, sol, regn eller måske torden? Under
  Indstillinger → Yndlingsvejr kan du sætte hjerte ved det vejr, du kan
  lide. Når dit vejr kommer, får du en gang imellem en personlig linje på
  startsiden med en lille figur, for eksempel "Vanterne på, i dag kommer
  der rigtig meget sne." Der er syv slags vejr at vælge imellem. Linjen
  kommer altid første gang i lang tid og derefter sjældnere, og aldrig ved
  orange eller rødt varsel. Dine valg bliver på telefonen og sendes aldrig
  nogen steder.

- **Del appen:** med Del appen i menuen kan du sende en kort tekst og
  hjemmesidens adresse til den person, du vælger.

**Rettet**

- **Dagens sidste timer til venstre:** når der kun er få timer tilbage af
  dagen, begynder de ikke længere midt i feltet.

- **Den sidste række kan ses igen:** med de tre knapper nederst på
  telefonen kunne den sidste række havne bag dem, for eksempel i vinden
  time for time. Nu slutter alle felter og sider over knapperne.

## 2.0.7 (2026-12-15)

**Nyt**

- **Vejvejr i Finland, Danmark og Norge:** føret og vejens vejrstationer
  findes nu også i Finland (Fintraffic), Danmark (Vejdirektoratet) og
  Norge (Statens vegvesen). I Danmark og Norge siger nogle stationer selv,
  om der er is, sne eller sjap på vejen, og så står det i feltet. Feltet
  viser kilden nederst. Positionen afrundes som før og sendes kun til
  appens egen server. Vejmyndighederne får aldrig at vide, hvor du er.

- **Sne, ikke regn:** når radaren så sne, som prognosen ikke havde, blev
  den nogle gange regnet som regn, og appen kunne foreslå paraplyen i
  frostvejr. Nu afgør temperaturen. Opsummeringen siger også, hvornår
  sneen eller regnen kommer igen efter et kort ophold, og temperaturen i
  statuslinjen viser det snefald, radaren ser. Radarfeltet og
  regnnotifikationen siger også, hvornår der kommer mere efter tørvejret.

- **Flere vintertips:** når det sner, skifter tipsene fra dag til dag,
  med halstørklæde og vanter, når sneen varer i flere timer. Ventes der
  omkring ti centimeter sne eller mere i frostvejr, minder appen dig om
  vinterstøvlerne.

- **Widgets uden baggrund:** under Widgets → Baggrund findes nu Ingen,
  kun tekst og ikoner direkte på baggrundsbilledet. Teksten er lys, eller
  mørk med temaet Lyst. Valgene hedder nu Tæt, Halvtæt, Gennemsigtig og
  Ingen, fra mest til mindst dækkende.

**Rettet**

- **Samme varsel én gang:** når en vejrtjeneste deler et varsel op per
  døgn, som FMI gør i Finland, bliver det nu ét felt og én notifikation.
  Feltet siger, hvornår det gælder, og hvornår det kommer igen efter en
  pause, og Læs mere viser hvert døgn med sit område.

- **Der er plads til widgetten Mellem med døgn:** på nogle telefoner blev
  det andet døgn skåret af nederst, og på andre forsvandt timerne, selvom
  der var plads til dem. Nu viser widgetten det, der er plads til. Bliver
  der trangt, bliver ikonerne mindre, og så vises timerne og i morgen.

- **Stor widget viser flere døgn:** widgetten regnede med mere plads per
  døgn, end den har brug for, så der blev tomt over og under indholdet. Nu
  måles højden i telefonens tekststørrelse, og der er plads til flere døgn
  på samme flade.

- **Lille widget skærer ikke timerne af:** på nogle telefoner blev
  temperaturerne under timerne skåret af nederst. Nu vises timerne kun,
  når der er plads til dem, med mindre ikoner, når der er trangt. Den
  store temperatur bliver mindre i stedet for at blive skåret af, så en
  tocifret minusgrad altid vises hel.

- **Statuslinjen som appen:** når radaren ikke så noget falde, kunne
  temperaturen i statuslinjen alligevel sige Støvregn fra prognosen, mens
  appen sagde Overskyet. Nu følger den radaren begge veje, som appen. Halve
  grader afrundes også som i appen, så statuslinjen, widgetterne og dagens
  notifikation siger −5° og ikke −4°, når det er −4,5°.

- **Statuslinjen og kulden:** ikonerne i statuslinjen kunne blive mørke
  over en mørk himmel efter siden Steder, og ved tocifrede minusgrader
  endte gradtegnet på sin egen linje i dagslisten. Begge dele er rettet.

- **Menuknappen:** sløringen bag menuknappen forsvandt et øjeblik, når
  listen sprang mod toppen. Nu bliver den hele tiden.

## 2.0.6 (2026-12-11)

- **Indret forsiden, som du vil:** under Indstillinger → Forsiden kan du
  flytte felterne under De kommende dage (vind, UV, sol og måne, nedbør …)
  og skjule dem, du ikke vil se. Et langt tryk på et felt bringer dig
  derhen. Felterne ordner sig selv to og to, og vejrvarsler, regnradaren
  og føret dukker som før op øverst, når der er brug for dem.

- **Kalender for sol og måne:** tryk på feltet Sol og måne for at se
  solopgang og solnedgang dag for dag, med dagens længde og månens
  faser. Dobbelttryk for at komme tilbage til i dag.

- **Temperaturen i statuslinjen:** under Notifikationer kan du slå
  temperaturen ved siden af uret til. Den vises som en lydløs
  notifikation, der bliver liggende og opdateres hver time. Den er slået
  fra fra start.

- **Snemand om vinteren:** om vinteren står en snemand med sort hat og
  halstørklæde på snedriven nederst. Den blinker indimellem, og
  halstørklædet blafrer i vinden. Den vises, når Årstidsfigurer er slået
  til i indstillingerne.

- **Rettet for steder langt mod nord:** den dag, hvor mørketiden eller
  midnatssolen begynder, kunne appen ikke regne solens tider ud nogle
  steder, for eksempel i Kiruna den 11. december. Så blev forsiden en grå
  flade i stedet for vejret. Nu regnes den dag som første dag med mørketid
  eller midnatssol.

## 2.0.5 (2026-12-09)

- **Spansk (på prøve):** appen findes nu på spansk, med vejrordene, som
  Spaniens vejrtjeneste AEMET skriver dem. Ingen med spansk som modersmål
  har gennemgået den endnu, så sig gerne til, hvis noget lyder forkert.

## 2.0.4 (2026-12-06)

- **Feedback for testerne i Google Play:** under Googles test har også
  versionen fra Google Play Feedback i menuen, så du kan sige din mening,
  fejl du har fundet eller idéer direkte i appen. Teksten og appens versionsnummer sendes som mail
  via appens server til den, der laver appen. Intet andet sendes med,
  hverken placering eller navn.

## 2.0.3 (2026-12-04)

- **Lukker ikke længere, når placering er afvist:** havde du sagt nej til
  placering, spurgte appen efter den igen og igen, og på nogle telefoner,
  for eksempel Samsung, lukkede appen efter få sekunder. Nu spørger den
  højst én gang, hver gang den starter, og første start viser ikke længere
  spørgsmålet to gange. Vil du give appen din placering senere, gør du det
  i telefonens indstillinger for appen.

## 2.0.2 (2026-12-03)

- **Tydeligere, når placering er slået fra:** under "Placering er slået
  fra på telefonen" står der nu "Tryk her for at slå placering til", så
  man kan se, at linjen kan trykkes på.

## 2.0.1 (2026-12-02)

- **Siger til, når placering er slået fra:** er Placering slået fra på
  telefonen, står der nu "Placering er slået fra på telefonen" i stedet
  for "Ingen position", og et tryk på linjen åbner telefonens
  placeringsindstillinger.

- **Dit seneste sted i stedet for Eskilstuna:** efter en genstart, eller
  når telefonen ikke finder nogen position (for eksempel med kun GPS
  indendørs), skiftede appen til Eskilstuna. Nu viser den stedet, hvor den
  sidst fandt dig, med "Ingen position, viser …", og skifter, så snart
  telefonen giver en ny. Det er det samme afrundede sted (omkring en
  kilometer), som appen allerede gemmer på telefonen til
  notifikationerne; intet nyt forlader telefonen.

- **Hænger ikke, når placeringen svigter:** gav telefonens
  placeringstjeneste en fejl, kunne appen blive stående på "Finder din
  position…" eller lukke lige efter spørgsmålet om placering. Nu bliver
  det som når der ingen position er.

- **Dagens vejr rydder op efter sig:** formiddagens notifikation blev
  liggende ved siden af eftermiddagens og aftenens, indtil man fjernede
  den. Nu erstatter den nye de tidligere, og ingen bliver liggende i mere
  end tolv timer.

- **Vejret på låseskærmen:** regnvarslet, vejrvarslerne og Dagens vejr
  vises helt på låseskærmen, også når telefonen skjuler følsomt indhold.
  Vil du slet ikke have notifikationer på låseskærmen, slår du dem fra i
  telefonens indstillinger.

- **Notifikationerne lige efter en genstart:** regnvarslet og Dagens
  vejr kom først i gang et stykke tid efter, at telefonen blev
  genstartet, på nogle telefoner ikke før appen blev åbnet. Nu sættes de,
  så snart telefonen er låst op.

- **Kortere boks med nyheder:** efter en opdatering viser boksen kun
  overskrifterne. Læs mere viser hele teksten, og alt findes stadig under
  Om Himla Vejr → Nyt i appen.

## 2.0.0 (2026-12-01)

Den første offentlige version. Nyt siden 1.9.5-alpha:

- **Paraplytippet følger regnradaren:** der kunne stå, at det var gråt og
  tørt, og alligevel "Paraplyen er en god følgesvend i dag.", når kun
  modellerne havde lidt nedbør de næste timer, og radaren (uden for Norden
  kvartersprognosen) var tør. Nu regner tippet med de samme timer som
  timerækken.

- **Tiderne, når du bladrer mellem steder:** bladrede du fra et sted i en
  anden tidszone (London, New York) til for eksempel München, kunne
  varslet og regnradaren der få det forrige steds tid. Nu husker appen
  stedernes tidszone og skifter ur med det samme, og det, der alligevel
  blev hentet med forkert ur, regnes om.

- **Nedbøren i den rigtige time:** længere fremme i timerækken og i
  dagens dele kom regn, sne, torden og vindstød en time for sent.
  Open-Meteo angiver dem for den time, der lige er slut, men appen viste
  dem for den time, der begynder. Nu står de i den time, de hører til, også
  i widgets og i Dagens vejr.

- **Regnradar i store dele af Europa:** uden for Norden viste appen kun
  prognosens nedbør lige nu. Nu læser den også EUMETNETs radarbillede
  OPERA i de lande, hvor det ramte rigtigt oftere end prognosen i en
  sammenligning med 528 lufthavne over to uger i november (blandt andre
  Storbritannien, Tyskland, Frankrig, Spanien og Polen). Viser radaren
  nedbør, står der nedbør; ser den intet, og er det varmere end +2 °C,
  står der opholdsvejr; ellers gælder prognosen som før. Telefonen henter
  radarbilledet direkte fra EUMETNET, som kun ser, hvilken del af Europa
  det gælder (et felt på omkring 1000 km), ikke hvor du er.

- **Det rigtige sted, når netværksplaceringen ikke svarer:** på
  telefoner, hvor placering er slået til men ikke giver nogen position
  (for eksempel uden SIM-kort), viste appen det senest kendte sted, som
  kunne være flere timer gammelt. Nu spørger appen GPS'en efter et
  stykke tid, mens vejret allerede vises. Positionen bliver på
  telefonen som før.

- **Sætningen under vejret, når himlen skifter:** stod der "Overskyet",
  men skulle det klare op om et par timer, kunne sætningen sige "Tørt og
  stjerneklart.". Nu siger den begge dele, for eksempel "Overskyet nu,
  men tørt og stjerneklart i aften omkring kl. 22." (og omvendt, når det
  bliver overskyet).

- **Sol på klare vintereftermiddage:** i døgnene længere fremme, delt i
  formiddag, eftermiddag, aften og nat, fik eftermiddagen en måne, når
  solen gik ned før kl. 15, selv om det var lyst halvdelen af
  eftermiddagen. Nu får formiddag og eftermiddag sol, hvis solen er oppe
  på et tidspunkt i løbet af dem. Aftenen har som før kun sol, hvis
  solen er oppe til kl. 21.

- **Menuen på lave skærme:** på en foldbar telefon som Pixel Fold, eller
  en telefon på tværs, var der ikke plads til menuen, og de sidste
  rækker (for eksempel Om Himla Vejr) kunne ikke nås. Nu tager menuen
  den højde, den har brug for, og kan rulles, når skærmen stadig er for
  lav.

- **Den største tekststørrelse:** med telefonens tekst på 200 % på en
  mindre telefon løb timestriben over, dagenes laveste temperatur blev
  skåret af, og ord blev delt midt i. Nu vokser timestriben og dagene op
  til 130 % og gør plads til teksten, felterne på startskærmen står under
  hinanden i stedet for to og to, vindskiven vokser med teksten, og et
  ord, der ikke er plads til, krymper lidt i stedet for at blive delt.
  Velkomstkortet toner ud forneden, når der er mere at rulle til.

- **Første start leder efter din position:** uden gemt vejrudsigt viste
  appen vejret i Eskilstuna, indtil telefonen havde fundet sig selv, også
  for den, der var i Umeå eller London. Nu står der »Finder din
  position…«, indtil positionen er der; kun hvis telefonen slet ikke giver
  nogen, vises Eskilstuna som før. Positionen bliver på telefonen som før.

- **Stedsøgningen siger til, når den ikke kom igennem:** uden net, eller
  når tjenesten ikke svarede, stod der »Kan ikke finde et sted, der hedder
  sådan«, som om stedet ikke fandtes. Nu står der, at søgningen ikke
  lykkedes, med en knap til at prøve igen.

- **Mindre ting:** »Aarhus fjernet / Fortryd« forsvinder efter nogle
  sekunder og følger ikke med til andre sider, og ses bedre i mørk
  tilstand. Skærmlæseren siger samme regnrisiko, som står på skærmen (før
  86 procent, hvor der stod 90 %). Vinden time for time viser enheden.
  Valgene i Indstillinger og Notifikationer, stednavnet øverst og
  knapperne nederst er lettere at ramme (mindst 48 dp), og kontakterne
  til dagens vejr har navne til skærmlæseren.

- **Mørketid og flere småting fra testrunden:** i polarnatten (for
  eksempel Tromsø i december) fik dagene i listen sol som ikon og
  UV-feltet et toppunkt, selvom solen ikke står op; nu måne og »ingen sol
  at tale om«. Skifter du til et gemt sted langt væk, vises vejret for
  det forrige sted ikke længere under det nye navn, mens det nye hentes.
  Skærmlæseren siger »1 grad« i stedet for »1 grader«.

## 1.9.5-alpha (2026-11-26)

- **Skyerne lige nu med satellit:** skymåleren på SMHI-stationen ser
  ikke et tykt skydække højt oppe, så appen kunne sige delvis skyet
  under en helt grå himmel. Nu ser appen også på satellittens
  varmebillede (EUMETSAT, én gang i timen): er skytoppene iskolde, kan
  stationens huller ikke gøre himlen klarere end prognosen. Appens
  server spørger for et felt på omkring 10 km, så EUMETSAT får kun et
  groft felt, ikke din placering.
- **Notifikationer har deres eget punkt i menuen:** indstillingerne var
  blevet lange, så alt om notifikationerne ligger nu under
  Notifikationer, mellem Steder og Indstillinger.
- **Følg med hopper ikke til et gammelt sted:** fik telefonen en
  position undervejs men intet net, kunne widgetten flytte dertil
  først timer senere, når du allerede var hjemme. Nu flytter widgetten
  kun til et sted, der højst er to timer gammelt; ellers bliver den,
  hvor den er, indtil telefonen ved, hvor den er. Appen gemmer kun,
  hvornår positionen blev taget, på telefonen, og sender ikke mere end
  før.

## 1.9.4-alpha (2026-11-25)

- **Mere præcis risiko for regn og sne:** procenten er regnet om ud
  fra to års målinger fra SMHI, så den passer med, hvor ofte det faktisk
  regner eller sner. Tallene bliver ofte lavere end før: når appen siger 30 %,
  regner eller sner det omtrent hver tredje gang. I vores sammenligning over en
  måned ramte risikoen bedre end både SMHI's og Yr's.
- **Regnvarslet til tiden, også når telefonen ligger stille:** Android
  sætter appens tjek på pause, når telefonen har ligget urørt et stykke
  tid, nogle gange i over en time, så varslet kunne komme for sent. Nu
  vækker appen telefonen hvert 10.–15. minut for at kigge på radaren
  (ikke under Lydløs om natten, og kun når Regnvarsel eller Snart
  tørvejr er slået til). Ser radaren regn på vej, kigger appen hver
  gang, også selvom prognosen siger tørvejr.
- **Widgets følger hurtigere med på rejsen:** med Følg med i
  baggrunden læser vækningen ovenfor også positionen, og når du har
  flyttet dig et par kilometer, får dine widgets prognosen og stednavnet
  for det nye sted med det samme, i stedet for når Android lader appens
  tjek køre. Alarmen går så, også selvom notifikationerne er slået fra.
  Positionen forlader telefonen præcis som før: afrundet til omkring en
  kilometer, og kun når du har flyttet dig.
- **Positionen fra andre apps:** med Følg med i baggrunden får appen
  også de positioner, en anden app alligevel har hentet, for eksempel
  kortet eller en anden vejrapps widget. Det koster ingen ekstra energi
  og kommer uden at vente på appens egne tjek (Android lukker dem
  igennem nogle gange i timen). Samme afrunding gælder, og intet forlader
  telefonen, før du har flyttet dig et par kilometer.
- **Dine widgets bliver ikke længere tomme:** stoppede telefonen appen,
  mens den gemte vejret, for eksempel med lidt batteri tilbage, kunne
  dine widgets hænge fast på "Åbn appen", til appen blev åbnet. Nu
  ligger det gamle vejr helt tilbage, til det nye er gemt, og mangler
  det alligevel, henter dine widgets selv en ny prognose. Positionen
  gemmes kun på telefonen, som før.
- **Let sne, som radaren overser:** når der falder lidt sne eller regn
  fra lave skyer, ser radaren det ofte ikke, og appen sagde »Gråt, men
  tørt«. Nu ser appen også på vejrkoden fra den nærmeste SMHI-station
  (inden for 15 km): siger den, at der falder noget, viser appen omkring
  30 % for denne og næste time og skriver for eksempel »Let sne i
  nærheden«. Appen henter alle stationers koder på én gang og vælger den
  nærmeste på telefonen, så din placering sendes ikke til SMHI. Kun i
  Sverige.

## 1.9.3-alpha (2026-11-23)

- **Følg med i baggrunden** (Indstillinger → Sted, fra som standard):
  widgets, regnvarslet, vejrvarslerne og dagens vejr gælder der, hvor du
  er, også når appen er lukket. Appen læser så positionen omtrent hvert
  15. minut, afrundet til omkring en kilometer, og skifter først sted, når
  du har flyttet dig et par kilometer. Android spørger, om appen må bruge
  positionen hele tiden; (i)-knappen ved siden af fortæller, hvad der
  forlader telefonen.
- **Vejrvarsler i hele Europa:** uden for Norden viser appen nu
  varslerne fra landets vejrtjeneste, hvor du er (via MeteoAlarm, i
  Tyskland fra DWD), med typen på dit sprog og vejrtjenestens egen tekst,
  oftest på engelsk. Varsler for skibsfarten tages ikke med. Tjekkiet
  kommer senere.
- **Vinterens første isdøgn** og de andre »første« (frostnatten, sneen,
  sommerdagen …) kommer kun én gang per sæson, også når prognosen og
  målingen bagefter ikke er enige om dagen.
- **Blæst om natten:** blæser det kun midt om natten, siger tippet »hold
  fast i huen, hvis du er ude da«, da de fleste sover. Blæser det også,
  mens folk er vågne, gælder tippet det tidspunkt.
- **I morgen tidlig:** klokkeslæt fra 6 til 8 hedder nu »i morgen tidlig
  omkring kl. 7« i stedet for »i morgen formiddag«.
- **Velkomstsiden** forklarer, hvorfor appen beder om præcis position:
  den bliver på telefonen og rundes af til omkring en kilometer af
  hensyn til dit privatliv, så serverne kun får en omtrentlig og anonym
  position.

## 1.9.2-alpha (2026-11-22)

- **Følger med på turen:** appen beder nu om præcis position, så den
  følger med, når du for eksempel kører bil, og viser de steder, du
  passerer. Den præcise position bruges kun inde i telefonen. Den rundes
  straks af til omkring en kilometer af hensyn til brugerens privatliv,
  og det, der sendes til serverne, er stadig en omtrentlig og anonym
  position, præcis som før. Mens appen er åben, tjekker den, hvor du er,
  hvert andet minut. Beholder du omtrentlig position, giver Android kun
  en ny position hvert tiende minut, og så kan stednavnet halte bagefter
  i bilen.

## 1.9.1-alpha (2026-11-20)

- **Stednavnet:** appen viser ikke længere små bydele, som tit blev
  nabobydelen (telefonens position er omtrentlig, på et par kilometer).
  I Göteborg, Stockholm og Malmø står byområdet, for eksempel Hisingen,
  Södermalm eller Malmø nord, ellers byen eller landsbyen. Navnene
  kommer nu fra OpenStreetMap på alle telefoner.
- **Sne omkring nul:** våd sne giver ikke længere paraplytippet. Ved
  mild sne kommer i stedet tippet om huen.
- **Ophold efter regn eller sne:** når den nærmeste SMHI-station lige
  har målt nedbør, men radaren er tør, siger appen ikke længere, at det
  er tørt. Den siger, at det er ophold, men at et par dråber eller fnug
  kan komme.

## 1.9.0-alpha (2026-11-16)

- **Skyerne lige nu:** når den nærmeste vejrstation siger overskyet, men
  prognoserne siger klart, tæller stationen nu mindre. Et år med
  satellitdata viste, at solen ofte skinnede på de tidspunkter, så
  appen sjældnere viser Overskyet i solskin.
- **Højtider efter land:** højtiderne følger nu landet, du er i, ikke
  sproget. Norge, Danmark og Finland får deres egne dage (17. maj,
  grundlovsdag, Finlands uafhængighedsdag, vappu, sankthans m.fl.) og de
  rigtige datoer for mors dag og fars dag. I andre lande vises jul, påske
  og nytår, og sommer- og vintertid følger stedets tidszone. Under
  Højtider i Indstillinger
  kan du tilføje flere lande og slå temadagene fra.
- **Dækregler efter land:** dækpåmindelsen og dæktipsene følger
  reglerne der, hvor du er: Sverige, Norge (Nordnorge for sig), Danmark
  og Finland. I andre lande kommer dæktippet ved frost uden regler.
- **Skyerne lige nu til tiden:** SMHI's nye måling hentes, så snart den
  kommer, og sætningen øverst regner med de samme skyer som feltet.
  Før kunne der stå Stjerneklart under en overskyet himmel.
- **Nederst på startskærmen:** Læs mere om Himla Vejr og Giv en kop kaffe,
  til dig, der vil støtte appen.
- **Vejrvarsler:** Danmark (DMI) er nu med i teksterne om varslerne.

## 1.8.3-alpha (2026-11-14)

- **Dagens vejr kommer frem, også når telefonen sparer på batteriet:** på
  nogle telefoner (blandt andet Sony med batterisparing slået til) kunne
  notifikationen komme timer for sent eller slet ikke. Nu henter appen
  vejret med det samme, når det er tid. Svarer nettet ikke, prøver den
  igen efter ti minutter, og til sidst vises notifikationen ud fra den
  senest hentede prognose.
- **Notifikationerne kan komme for sent:** sparer telefonen på batteriet
  for appen, vises den linje øverst under Notifikationer i Indstillinger.
  Tryk på den, og sæt appens batteriforbrug til Ubegrænset, så kommer
  notifikationerne til tiden.
- **Ingen ekstra notifikation efter en kort byge:** har regnvarslet
  allerede sagt, hvor længe regnen varer (»varer ca. 25 min«), kommer der
  ingen notifikation om, at den snart holder op. Trækker regnen ud, kommer
  den alligevel.
- **Opsummeringen om morgenen:** kommer regnen først om aftenen eller
  natten, står der nu for eksempel »Tørvejr hele dagen, men regnen kommer
  i nat omkring kl. 5.« i stedet for »Tørvejr de næste timer«. Tippet om
  paraplyen til i morgen kommer først om aftenen.

## 1.8.2-alpha (2026-11-10)

- **Widgetterne tegnes rigtigt, når de skifter størrelse:** på nogle
  telefoner (blandt andet Sony) kunne timerækken og vinden forsvinde fra
  Mellem med døgn, og andre widgets blive klippet nederst, efter at
  widgetten skiftede størrelse eller blev tilføjet igen. Det er rettet.
  Lille viser kun timer, når den er høj nok, rækken med millimeter under
  timerne vises kun, når det regner, og Smal række er én række høj også
  i Sonys widgetliste. Er Mellem for lav til timerækken (som i Sonys
  tættere gitter 5×8), vises den tættere uden vindlinjen, eller uden
  timerne, i stedet for at temperaturerne klippes.
- **Widgetterne bliver mørke ved solnedgang** (og lyse ved solopgang)
  med temaet Følger døgnet. Før kom skiftet først ved næste opdatering, op
  til en time senere.
- **Smalle widgets:** døgnrækkerne i Mellem med døgn og Stor er der plads
  til, også når widgetten er smal (laveste og højeste temperatur blev
  trykket sammen), og Lille gør temperaturen mindre, så gradtegnet ses.
- **Stednavnet på telefoner uden Google** (for eksempel LineageOS med
  microG): appen kunne hænge fast i »Dit sted«. Nu henter den navnet
  fra OpenStreetMap, når telefonens egen tjeneste ikke svarer.

## 1.8.1-alpha (2026-11-09)

- **Vejrvarsler i Norge og Finland:** varslerne fra det norske
  meteorologiske institut (MET Norway) og det finske meteorologiske
  institut (FMI) vises nu ligesom SMHI's, i boksen og som notifikation.
  Teksten er på dansk, når vejrtjenesten har den, ellers på engelsk;
  overskriften er altid på dansk. Kilden står under varslet.
- **Notifikationerne udebliver ikke længere:** på nyere Android (15 og 16)
  kunne regn- og varselsnotifikationer udeblive i flere timer, fordi
  tjekket i baggrunden ikke fik netforbindelse. Det er rettet.
- **Mere sparsom i baggrunden:** når prognosen er tør, kigger appen på
  regnradaren én gang i timen i stedet for hvert 15. minut, og om natten
  (00–05) hvert 90. minut. Det sparer batteri og data. Når det regner,
  eller regn er på vej, tjekker den som før.
- **Påmindelsen om en ny version** kommer nu, hver gang du åbner appen,
  indtil du har opdateret, ikke kun én gang i døgnet (men ikke igen inden
  for en halv time, hvis du trykkede Senere).

## 1.8.0-alpha (2026-11-08)

- **Finsk (på prøve):** appen findes nu på finsk, med vejrordene som
  Finlands Meteorologiske Institut (FMI) skriver dem. Ingen med finsk som
  modersmål har læst den igennem endnu, så sig gerne til under Feedback,
  hvis noget lyder forkert.
- **Tydeligere vindpil:** pilen på vindskiven har fået et kort skaft og
  samme form som pilene i timerækken, så det er nemmere at se, hvilken
  vej vinden blæser.
- **Dato med punktum:** »8. november« i Nyt i appen.
- **Widgetbillederne på dit sprog:** eksempelbillederne under Widgets og i
  telefonens liste over widgets var på svensk på alle sprog. Nu følger de
  sproget.
- **Plads til ugedagen i Stor:** med større tekst på telefonen, eller
  et langt navn som »Keskiviikko«, bliver kolonnen bredere, i stedet for at
  navnet bliver skåret af.
- **Vejrordet bliver ikke skåret af:** ord som »Delvis skyet« på
  døgnrækkerne i Stor og Mellem med døgn kunne blive skåret af med »…«. Nu
  bliver temperaturbjælken lidt kortere, så hele ordet kan være der, og
  kan det stadig ikke være der, vises der intet ord.
- **Temperaturerne vises i widgetten:** kan vejrordet og dagens højeste og
  laveste ikke være på samme linje i Mellem og Stor, vises kun
  temperaturerne. Før blev linjen skåret af, så temperaturerne forsvandt.
- **Større tekst kan være der:** med større tekst på telefonen blev nogle
  overskrifter (som »Luftfugtighed«) og overskriften på Om-siden skåret
  af. Nu bliver de lidt mindre i stedet, og velkomstsiderne kan rulles.
- **Notifikationerne skifter sprog med det samme:** i telefonens
  notifikationsindstillinger følger appens notifikationer nu appens sprog,
  så snart du skifter, ikke først efter næste notifikation.
- **Prøv gerne widgetterne:** læg dem på startskærmen, og sig til under
  Feedback, hvis en tekst ikke kan være der eller ser mærkelig ud på dit
  sprog.

## 1.7.0-alpha (2026-11-08)

- **Skyerne lige nu passer bedre:** en overskyet dag kunne appen sige
  »Halvskyet« med sol, fordi vejrmodellerne ofte overser lave skyer. Nu
  vægtes målingen fra nærmeste vejrstation inden for 50 km ind: SMHI i
  Sverige, DMI i Danmark, FMI i Finland og MET i Norge (der kun nær Oslo,
  Bergen og Andøya). Gælder timen nu, i appen og i widgetterne.
- **Norsk og dansk:** appen findes nu på norsk (bokmål) og dansk, med
  vejrordene, som Yr og DMI skriver dem. Første gang vælges sproget efter
  telefonen; derefter skifter du under Indstillinger → Sprog (valget »Som
  telefonen« er fjernet).
- **Friskere vejr, når du åbner appen:** prognosen hentes i baggrunden
  omtrent én gang i timen (hvis du har brugt appen inden for den seneste
  uge), og *Opdaterer…* vises, så snart appen åbnes. Før kunne vejr, der
  var flere timer gammelt, blive stående et stykke tid. Hvis hentningen
  mislykkes, prøver appen igen efter 15 sekunder.
- **Kortere linjer om føret:** svenske Trafikverkets »Vanskeligt
  (risiko for)« står ikke længere foran årsagen på hver strækning
  (»Risiko for glatte veje · siden 19:20«). Uden årsag står der »Risiko
  for vanskeligt føre«, og meget vanskeligt føre vises altid.
- **Ingen stjerne i månen:** stjernerne bag månen lyste igennem dens
  mørke del.
- **Mere pålidelige regnnotifikationer:** når telefonen lige er vågnet,
  og nettet ikke helt er oppe, prøver baggrundstjekket igen efter 8
  sekunder og så inden for et minut eller to i stedet for at gå glip af
  regnradaren den gang.
