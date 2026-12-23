# Muutokset

<!-- Suomenkielinen versio CHANGELOG.md:stä, näytetään sovelluksen
     "Uutta"-ikkunassa, kun sovellus on suomeksi. Alkaa versiosta 1.7.0,
     jotta suomenkieliset testaajat näkevät kaiken uuden version 1.6.1
     jälkeen. Jokainen uusi versio kirjoitetaan kaikkiin kielitiedostoihin;
     app/test/changelog_test.dart tarkistaa sen. -->

## 2.1.1 (2026-12-23)

**Uutta**

- **Himla Sää on nyt Google Playssa! 🎉** Nyt kaikki voivat ladata
  sovelluksen sieltä.

- **Suuri kiitos kaikille testaajille!** Olette löytäneet virheitä,
  antaneet ideoita ja tehneet sovelluksesta paljon paremman. Jos olet
  testannut Google Playssa, saat sovelluksen nyt sieltä tavalliseen tapaan
  ilman, että sinun tarvitsee tehdä mitään.

- **Arvioi sovellus:** Google Playn versiossa se on Tietoja-sivulla, jos
  haluat kirjoittaa arvostelun. Valikon Palaute oli testiä varten, ja se
  on poistunut siitä versiosta. Ohjeet ja tuki on yhä valikossa.

**Korjattu**

- **Sateenvarjo vain tarpeeseen:** sovellus saattoi ehdottaa sateenvarjoa
  huomiseksi muutaman pisaran takia, vaikka sade oli epätodennäköinen. Nyt
  sateen pitää olla todennäköinen tai selvästi tuntuva.

- **"Voi tulla", kun sade on epävarma:** kun todennäköisyys on pieni ja
  kyse on vain muutamasta pisarasta, yhteenveto kertoo nyt, että hieman
  sadetta tai lunta voi tulla, eikä että sade alkaa.

## 2.1.0 (2026-12-20)

**Uutta**

- **Lempisää:** pidätkö lumesta, auringosta, sateesta tai ehkä ukkosesta?
  Kohdassa Asetukset → Lempisää voit antaa sydämen säille, joista pidät.
  Kun sinun sääsi tulee, saat silloin tällöin etusivulle oman rivin ja
  pienen piirroksen, esimerkiksi "Lapaset käteen, tänään tulee kunnolla
  lunta." Valittavana on seitsemän säätä. Rivi näkyy aina ensimmäisellä
  kerralla pitkään aikaan ja sen jälkeen harvemmin, eikä koskaan oranssin
  tai punaisen varoituksen aikana. Valintasi pysyvät puhelimessa, eikä
  niitä lähetetä minnekään.

- **Jaa sovellus:** valikon kohdasta Jaa sovellus voit lähettää lyhyen
  tekstin ja kotisivun osoitteen valitsemallesi henkilölle.

**Korjattu**

- **Päivän viimeiset tunnit vasemmalla:** kun päivästä on jäljellä vain
  muutama tunti, ne eivät enää ala keskeltä luetteloa.

- **Viimeinen rivi näkyy taas:** kun puhelimen alareunassa on kolme
  painiketta, viimeinen rivi saattoi jäädä niiden taakse, esimerkiksi
  tuulessa tunti tunnilta. Nyt kaikki ruudut ja sivut päättyvät
  painikkeiden yläpuolelle.

## 2.0.7 (2026-12-15)

**Uutta**

- **Tiesää Suomessa, Tanskassa ja Norjassa:** ajokeli ja tiesääasemat ovat
  nyt mukana myös Suomessa (Fintraffic), Tanskassa (Vejdirektoratet) ja
  Norjassa (Statens vegvesen). Tanskassa ja Norjassa osa asemista kertoo
  itse, onko tiellä jäätä, lunta tai sohjoa, ja silloin se näkyy ruudussa.
  Ruudun alareunassa näkyy lähde. Sijainti pyöristetään kuten ennenkin ja
  lähetetään vain sovelluksen omalle palvelimelle. Tieviranomaiset eivät
  koskaan saa tietää, missä olet.

- **Lunta, ei sadetta:** kun tutka näki lunta, jota ennusteessa ei
  ollut, se laskettiin joskus vesisateeksi, ja sovellus saattoi
  suositella sateenvarjoa pakkasella. Nyt lämpötila ratkaisee. Yhteenveto
  kertoo myös, milloin lumi tai sade palaa lyhyen tauon jälkeen, ja
  tilarivin lämpötila näyttää tutkan näkemän lumisateen. Tutkaruutu ja
  sadeilmoitus kertovat myös, milloin tauon jälkeen tulee lisää.

- **Lisää talvivinkkejä:** lumisateella vinkit vaihtuvat päivittäin,
  ja kaulaliina ja lapaset mainitaan, kun lunta sataa useita tunteja. Kun
  pakkasella odotetaan noin kymmenen senttiä lunta tai enemmän, sovellus
  muistuttaa talvikengistä.

- **Widgetit ilman taustaa:** kohdassa Widgetit → Tausta on nyt Ei
  taustaa, pelkkä teksti ja kuvakkeet suoraan taustakuvan päällä. Teksti
  on vaalea, tai tumma Vaalea-teemalla. Vaihtoehdot ovat nyt Peittävä,
  Puolipeittävä, Läpinäkyvä ja Ei taustaa, eniten peittävästä vähiten
  peittävään.

**Korjattu**

- **Sama varoitus kerran:** kun sääpalvelu jakaa varoituksen
  vuorokausittain, kuten Ilmatieteen laitos tekee, se näkyy nyt yhtenä
  ruutuna ja yhtenä ilmoituksena. Ruutu kertoo, milloin varoitus on
  voimassa ja milloin se palaa tauon jälkeen, ja Lue lisää näyttää
  jokaisen vuorokauden alueineen.

- **Keskikokoinen ja päivät -widget mahtuu:** joissakin puhelimissa toinen
  päivä leikkautui alareunasta, ja toisissa tunnit katosivat, vaikka ne
  olisivat mahtuneet. Nyt widget näyttää sen, mikä mahtuu kokonaan. Jos
  tilaa on vähän, kuvakkeet pienenevät, ja sitten näytetään tunnit ja
  huominen.

- **Suuri widget näyttää useampia päiviä:** widget varasi jokaiselle
  päivälle enemmän tilaa kuin se tarvitsee, joten sisällön ylä- ja
  alapuolelle jäi tyhjää. Nyt korkeus mitataan puhelimen tekstikoossa, ja
  samaan tilaan mahtuu useampia päiviä.

- **Pieni widget ei leikkaa tunteja:** joissakin puhelimissa tuntien alla
  olevat lämpötilat leikkautuivat alareunasta. Nyt tunnit näytetään vain,
  kun ne mahtuvat kokonaan, ja ahtaassa tilassa kuvakkeet ovat pienempiä.
  Iso lämpötila pienenee eikä leikkaudu, joten kaksinumeroinen
  pakkaslukema näkyy aina kokonaan.

- **Tilarivi kuten sovellus:** kun tutka ei nähnyt mitään sadetta,
  tilarivin lämpötila saattoi silti sanoa ennusteen mukaan Tihkusadetta,
  vaikka sovellus sanoi Pilvistä. Nyt se seuraa tutkaa molempiin suuntiin
  kuten sovellus. Myös puolikkaat asteet pyöristetään kuten sovelluksessa,
  joten tilarivi, widgetit ja päivän ilmoitus sanovat −5° eikä −4°, kun on
  −4,5°.

- **Tilarivi ja pakkanen:** tilarivin kuvakkeet saattoivat muuttua
  tummiksi tumman taivaan päällä Paikat-sivun jälkeen, ja
  kaksinumeroisilla pakkaslukemilla asteen merkki siirtyi päivälistassa
  omalle rivilleen. Molemmat on korjattu.

- **Valikkopainike:** valikkopainikkeen takana oleva sumennus katosi
  hetkeksi, kun lista pomppasi yläreunaan. Nyt se pysyy.

## 2.0.6 (2026-12-11)

- **Järjestä etusivu mieleiseksesi:** kohdassa Asetukset → Etusivu voit
  siirtää Tulevat päivät -osion alla olevia ruutuja (tuuli, UV, aurinko ja
  kuu, sade …) ja piilottaa ne, joita et halua nähdä. Pitkä painallus
  ruudussa vie sinut sinne. Ruudut asettuvat itse kaksi rinnakkain, ja
  säävaroitukset, sadetutka ja ajokeli näkyvät edelleen ylimpänä, kun
  niitä tarvitaan.

- **Auringon ja kuun kalenteri:** napauta Aurinko ja kuu -ruutua, niin
  näet auringonnousun ja -laskun päivä päivältä, päivän pituuden ja kuun
  vaiheet. Kaksoisnapautus palaa tähän päivään.

- **Lämpötila tilarivillä:** Ilmoitukset-kohdasta voit laittaa
  lämpötilan näkyviin kellon viereen. Se näkyy äänettömänä ilmoituksena,
  joka pysyy paikallaan ja päivittyy kerran tunnissa. Se on aluksi pois
  päältä.

- **Lumiukko talvella:** talvella alareunan kinoksella seisoo lumiukko,
  jolla on musta hattu ja kaulaliina. Se räpäyttää silmiään silloin
  tällöin, ja kaulaliina lepattaa tuulessa. Se näkyy, kun Vuodenaikojen
  kuvat on päällä asetuksissa.

- **Korjattu pohjoisen paikkakunnille:** päivänä, jona kaamos tai
  keskiyön aurinko alkaa, sovellus ei osannut laskea auringon aikoja
  joillakin paikkakunnilla, esimerkiksi Kiirunassa 11. joulukuuta.
  Etusivu muuttui silloin harmaaksi alueeksi sään sijaan. Nyt se päivä
  lasketaan kaamoksen tai keskiyön auringon ensimmäiseksi päiväksi.

## 2.0.5 (2026-12-09)

- **Espanja (kokeiluvaiheessa):** sovellus on nyt saatavilla espanjaksi,
  ja sääsanat ovat samat kuin Espanjan ilmatieteen laitoksella AEMETilla.
  Kukaan espanjaa äidinkielenään puhuva ei ole vielä tarkistanut
  käännöstä, joten kerro meille, jos jokin kuulostaa oudolta.

## 2.0.4 (2026-12-06)

- **Palaute Google Playn testaajille:** Googlen testin aikana myös Google
  Playn versiossa on Palaute valikossa, joten voit kertoa mielipiteesi,
  löytämäsi virheet tai ideat suoraan sovelluksessa. Teksti ja sovelluksen versionumero
  lähetetään sähköpostina sovelluksen palvelimen kautta sovelluksen
  tekijälle. Mitään muuta ei lähetetä, ei sijaintia eikä nimeä.

## 2.0.3 (2026-12-04)

- **Ei enää sulkeudu, kun sijainti on estetty:** jos olit kieltänyt
  sijainnin, sovellus kysyi sitä yhä uudelleen, ja joissakin puhelimissa,
  kuten Samsungissa, se sulkeutui muutaman sekunnin kuluttua. Nyt se
  kysyy enintään kerran aina käynnistyessään, eikä ensimmäinen
  käynnistys enää näytä kysymystä kahdesti. Jos haluat antaa
  sovellukselle sijaintisi myöhemmin, voit tehdä sen puhelimen
  sovellusasetuksista.

## 2.0.2 (2026-12-03)

- **Selkeämpi, kun sijainti on pois päältä:** tekstin "Sijainti on pois
  päältä puhelimessa" alla lukee nyt "Napauta tästä ottaaksesi sijainnin
  käyttöön", joten näkee, että riviä voi napauttaa.

## 2.0.1 (2026-12-02)

- **Kertoo, kun sijainti on pois päältä:** kun Sijainti on pois päältä
  puhelimessa, sovellus sanoo nyt "Sijainti on pois päältä puhelimessa"
  eikä "Ei sijaintia", ja rivin napauttaminen avaa puhelimen
  sijaintiasetukset.

- **Viimeisin paikkasi Eskilstunan sijaan:** uudelleenkäynnistyksen
  jälkeen tai kun puhelin ei löydä sijaintia (esimerkiksi pelkällä GPS:llä
  sisätiloissa), sovellus vaihtoi Eskilstunaan. Nyt se näyttää paikan,
  josta se viimeksi löysi sinut, tekstillä "Ei sijaintia, näytetään …", ja
  vaihtaa heti, kun puhelin antaa uuden. Se on sama pyöristetty paikka
  (noin kilometrin tarkkuudella), jonka sovellus jo tallentaa puhelimeen
  ilmoituksia varten; mitään uutta ei lähde puhelimesta.

- **Ei jää jumiin, kun sijainti temppuilee:** jos puhelimen
  sijaintipalvelu antoi virheen, sovellus saattoi jäädä tilaan "Haetaan
  sijaintiasi…" tai sulkeutua heti sijaintikysymyksen jälkeen. Nyt käy
  kuten silloin, kun sijaintia ei ole.

- **Päivän sää siivoaa jälkensä:** aamupäivän ilmoitus jäi iltapäivän ja
  illan ilmoitusten viereen, kunnes sen poisti itse. Nyt uusi korvaa
  aiemmat, eikä mikään jää näkyviin kahtatoista tuntia pidempään.

- **Sää lukitusnäytöllä:** sadeilmoitus, säävaroitukset ja Päivän sää
  näkyvät kokonaan lukitusnäytöllä, myös kun puhelin piilottaa
  arkaluonteisen sisällön. Jos et halua ilmoituksia lukitusnäytölle
  lainkaan, poista ne käytöstä puhelimen asetuksista.

- **Ilmoitukset heti uudelleenkäynnistyksen jälkeen:** sadeilmoitus ja
  Päivän sää käynnistyivät vasta jonkin ajan kuluttua puhelimen
  uudelleenkäynnistyksestä, joissakin puhelimissa vasta kun sovellus
  avattiin. Nyt ne asetetaan heti, kun puhelimen lukitus avataan.

- **Lyhyempi uutisikkuna:** päivityksen jälkeen ikkuna näyttää vain
  otsikot. Lue lisää näyttää koko tekstin, ja kaikki löytyy edelleen
  kohdasta Tietoja sovelluksesta Himla Sää → Uutta sovelluksessa.

## 2.0.0 (2026-12-01)

Ensimmäinen julkinen versio. Uutta version 1.9.5-alpha jälkeen:

- **Sateenvarjovinkki seuraa sadetutkaa:** yhteenveto saattoi sanoa
  harmaata mutta poutaa ja silti "Sateenvarjo on tänään hyvä
  seuralainen.", kun vain malleissa oli vähän sadetta lähitunteina ja
  tutka (Pohjoismaiden ulkopuolella vartin välein tehty ennuste) oli
  kuiva. Nyt vinkki laskee samoilla tunneilla kuin tuntirivi.

- **Ajat paikasta toiseen selatessa:** kun selasi toisella
  aikavyöhykkeellä olevasta paikasta (Lontoo, New York) esimerkiksi
  Müncheniin, varoitus ja sadetutkaruutu saattoivat saada edellisen paikan
  ajan. Nyt sovellus muistaa paikkojen aikavyöhykkeet ja vaihtaa kellon
  heti, ja väärällä kellolla jo haettu lasketaan uudelleen.

- **Sade oikealla tunnilla:** tuntirivillä ja vuorokauden osissa
  kauempana sade, lumi, ukkonen ja puuskat näkyivät tuntia liian
  myöhään. Open-Meteo ilmoittaa ne juuri päättyneelle tunnille, mutta
  sovellus näytti ne alkavalle tunnille. Nyt ne näkyvät sillä tunnilla,
  jolle ne kuuluvat, myös widgeteissä ja Päivän sää -ilmoituksessa.

- **Sadetutka suuressa osassa Eurooppaa:** Pohjoismaiden ulkopuolella
  sovellus näytti sateen juuri nyt vain ennusteesta. Nyt se lukee myös
  EUMETNET:in OPERA-tutkakuvaa niissä maissa, joissa se osui oikeaan
  useammin kuin ennuste, kun sitä verrattiin marraskuussa kahden viikon
  ajan 528 lentoaseman havaintoihin (muun muassa Iso-Britannia, Saksa,
  Ranska, Espanja ja Puola). Kun tutka näyttää sadetta, sovellus kertoo
  sateesta; kun se ei näe mitään ja on lämpimämpää kuin +2 °C, poutaa;
  muuten ratkaisee ennuste kuten ennenkin. Puhelin hakee tutkakuvan
  suoraan EUMETNET:iltä, joka näkee vain, mitä Euroopan osaa haku koskee
  (noin 1 000 kilometrin ruutu), ei sitä, missä olet.

- **Oikea paikka, kun verkkosijainti ei vastaa:** puhelimissa, joissa
  sijainti on päällä mutta se ei anna sijaintia (esimerkiksi ilman
  SIM-korttia), sovellus näytti viimeksi tunnetun paikan, joka saattoi
  olla tunteja vanha. Nyt sovellus kysyy GPS:ltä hetken kuluttua, kun
  sää jo näkyy. Sijainti pysyy puhelimessa kuten ennenkin.

- **Sään alla oleva lause, kun taivas muuttuu:** kun näkymässä luki
  "Pilvistä", mutta taivas selkenisi parin tunnin päästä, lause saattoi
  sanoa "Poutaa ja tähtikirkasta.". Nyt se kertoo molemmat, esimerkiksi
  "Pilvistä nyt, mutta poutaa ja tähtikirkasta illalla noin klo 22." (ja
  päinvastoin, kun pilvistyy).

- **Aurinko kirkkaina talvi-iltapäivinä:** tulevissa vuorokausissa,
  jotka on jaettu aamupäivään, iltapäivään, iltaan ja yöhön, iltapäivä
  sai kuun, kun aurinko laski ennen klo 15, vaikka puolet iltapäivästä
  oli valoisaa. Nyt aamupäivä ja iltapäivä saavat auringon, jos aurinko
  on ylhäällä jossain vaiheessa niiden aikana. Ilta saa auringon
  edelleen vain, jos aurinko on ylhäällä klo 21 asti.

- **Valikko matalilla näytöillä:** taittuvassa puhelimessa, kuten Pixel
  Foldissa, tai vaakasuuntaisessa puhelimessa valikko ei mahtunut
  näytölle, eikä viimeisiin riveihin (esimerkiksi Tietoja sovelluksesta)
  päässyt. Nyt valikko saa tarvitsemansa korkeuden ja sitä voi vierittää,
  jos näyttö on silti liian matala.

- **Suurin tekstikoko:** kun puhelimen teksti oli 200 % pienessä
  puhelimessa, tuntinauha valui yli, päivien alin lämpötila leikkautui ja
  sanat katkesivat keskeltä. Nyt tuntinauha ja päivät kasvavat 130 %:iin
  asti ja tekevät tilaa tekstille, aloitusnäytön ruudut ovat allekkain
  eivätkä kaksittain, tuulikiekko kasvaa tekstin mukana, ja sana, joka ei
  mahdu, pienenee hieman katkeamisen sijaan. Tervetulokortti häivyttyy
  alareunasta, kun vieritettävää on lisää.

- **Ensimmäinen käynnistys etsii sijaintisi:** ilman tallennettua
  ennustetta sovellus näytti Eskilstunan sään, kunnes puhelin löysi
  sijaintinsa, myös Uumajassa tai Lontoossa olevalle. Nyt siinä lukee
  "Haetaan sijaintiasi…", kunnes sijainti on selvillä; vain jos puhelin ei
  anna sijaintia lainkaan, näytetään Eskilstuna kuten ennen. Sijainti
  pysyy puhelimessa kuten ennenkin.

- **Paikkahaku kertoo, kun yhteys ei toiminut:** ilman verkkoa tai kun
  palvelu ei vastannut, siinä luki "Sen nimistä paikkaa ei löytynyt",
  ikään kuin paikkaa ei olisi. Nyt siinä lukee, että haku ei onnistunut,
  ja painike uutta yritystä varten.

- **Pienempiä asioita:** "Tampere poistettu / Kumoa" katoaa muutaman
  sekunnin päästä eikä seuraa muille sivuille, ja näkyy paremmin tummassa
  tilassa. Ruudunlukija sanoo saman sadetodennäköisyyden kuin näytöllä
  (ennen 86 prosenttia, kun näytöllä luki 90 %). Tuuli tunneittain näyttää
  yksikön. Asetusten ja Ilmoitusten valinnat, paikan nimi ylhäällä ja
  painikkeet alhaalla on helpompi osua (vähintään 48 dp), ja päivän sään
  kytkimillä on nimet ruudunlukijalle.

- **Kaamos ja muita pieniä asioita testikierrokselta:** kaamoksessa
  (esimerkiksi Tromssassa joulukuussa) päivien listassa oli aurinko ja
  UV-ruudussa huippuhetki, vaikka aurinko ei nouse; nyt kuu ja "ei
  mainittavasti aurinkoa". Kun vaihdat kauas tallennettuun paikkaan,
  edellisen paikan säätä ei enää näytetä uuden nimen alla, kun uutta
  haetaan. Ruudunlukija sanoo "1 aste" eikä "1 astetta".

## 1.9.5-alpha (2026-11-26)

- **Pilvisyys juuri nyt satelliitin avulla:** SMHI:n aseman pilvimittari
  ei näe paksua pilvikerrosta korkealla, joten sovellus saattoi sanoa
  puolipilvistä täysin harmaan taivaan alla. Nyt sovellus katsoo myös
  satelliitin lämpökuvaa (EUMETSAT, kerran tunnissa): jos pilvien huiput
  ovat jääkylmiä, aseman näkemät aukot eivät voi tehdä taivaasta
  ennustetta selkeämpää. Sovelluksen palvelin kysyy noin 10 km:n
  ruudulle, joten EUMETSAT saa vain karkean ruudun, ei sijaintiasi.
- **Ilmoituksilla on oma kohta valikossa:** asetuksista oli tullut
  pitkät, joten kaikki ilmoituksiin liittyvä on nyt kohdassa Ilmoitukset,
  Paikkojen ja Asetusten välissä.
- **Seuraa ei hyppää vanhaan paikkaan:** jos puhelin sai sijainnin
  matkalla mutta ei verkkoa, widget saattoi siirtyä sinne vasta tunteja
  myöhemmin, kun olit jo kotona. Nyt widget siirtyy vain paikkaan, joka
  on enintään kaksi tuntia vanha; muuten se pysyy paikallaan, kunnes
  puhelin tietää, missä se on. Sovellus tallentaa vain sijainnin
  ottoajan, puhelimeen, eikä lähetä mitään entistä enempää.

## 1.9.4-alpha (2026-11-25)

- **Tarkempi sateen ja lumisateen todennäköisyys:** prosenttiluku on
  laskettu uudelleen SMHI:n kahden vuoden mittausten perusteella, joten
  se vastaa sitä, kuinka usein todella sataa vettä tai lunta. Luvut ovat usein aiempaa pienempiä:
  kun sovellus sanoo 30 %, sataa vettä tai lunta suunnilleen joka kolmas kerta.
  Kuukauden mittaisessa vertailussamme todennäköisyys osui
  paremmin kuin sekä SMHI:n että Yr:n.
- **Sadeilmoitus ajoissa myös, kun puhelin on paikallaan:** Android
  keskeyttää sovelluksen tarkistukset, kun puhelin on ollut koskematta
  jonkin aikaa, joskus yli tunnin, joten ilmoitus saattoi tulla liian
  myöhään. Nyt sovellus herättää puhelimen 10–15 minuutin välein
  katsomaan sadetutkaa (ei Hiljaisen yön aikana, ja vain kun
  Sadeilmoitus tai Pian poutaa on päällä). Jos tutka näkee sateen
  olevan tulossa, sovellus katsoo joka kerta, vaikka ennuste lupaisi
  poutaa.
- **Widgetit pysyvät nopeammin mukana matkalla:** kun Seuraa taustalla
  on päällä, yllä mainittu herätys lukee myös sijainnin, ja kun olet
  siirtynyt pari kilometriä, widgetit saavat uuden paikan ennusteen ja
  paikannimen heti, eikä vasta kun Android päästää sovelluksen
  tarkistuksen käyntiin. Herätys toimii silloin, vaikka ilmoitukset
  olisivat pois päältä. Sijainti lähtee puhelimesta aivan kuten ennenkin:
  noin kilometrin tarkkuuteen pyöristettynä ja vain, kun olet siirtynyt.
- **Sijainti muista sovelluksista:** kun Seuraa taustalla on päällä,
  sovellus saa myös sijainnit, jotka jokin muu sovellus on joka
  tapauksessa hakenut, esimerkiksi kartta tai toisen sääsovelluksen
  widget. Se ei kuluta lisää virtaa eikä odota sovelluksen omia
  tarkistuksia (Android päästää niitä läpi muutaman kerran tunnissa).
  Pyöristys on sama, eikä mitään lähde puhelimesta ennen kuin olet
  siirtynyt pari kilometriä.
- **Widgetit eivät enää jää tyhjiksi:** jos puhelin pysäytti sovelluksen
  kesken sään tallennuksen, esimerkiksi akun ollessa vähissä, widgetit
  saattoivat jäädä näyttämään "Avaa sovellus", kunnes sovellus avattiin.
  Nyt vanha sää säilyy ehjänä, kunnes uusi on tallennettu, ja jos se
  silti puuttuu, widgetit hakevat uuden ennusteen itse. Sijainti
  tallennetaan vain puhelimeen, kuten ennenkin.
- **Kevyt lumisade, jota tutka ei näe:** kun matalista pilvistä sataa
  vähän lunta tai vettä, tutka ei usein näe sitä, ja sovellus sanoi
  ”Harmaata mutta poutaa”. Nyt sovellus katsoo myös lähimmän SMHI-aseman
  sääkoodia (15 km:n säteellä): jos sen mukaan jotain sataa, sovellus
  näyttää noin 30 % tälle ja seuraavalle tunnille ja kirjoittaa
  esimerkiksi ”Lähistöllä sataa heikosti lunta”. Sovellus hakee kaikkien
  asemien koodit kerralla ja valitsee lähimmän puhelimessa, joten
  sijaintiasi ei lähetetä SMHI:lle. Vain Ruotsissa.

## 1.9.3-alpha (2026-11-23)

- **Seuraa taustalla** (Asetukset → Sijainti, oletuksena pois):
  widgetit, sadeilmoitus, säävaroitukset ja päivän sää koskevat paikkaa,
  jossa olet, myös kun sovellus on suljettu. Sovellus lukee silloin
  sijainnin noin 15 minuutin välein, noin kilometrin tarkkuuteen
  pyöristettynä, ja vaihtaa paikkaa vasta, kun olet siirtynyt pari
  kilometriä. Android kysyy, saako sovellus käyttää sijaintia koko ajan;
  vieressä oleva (i)-painike kertoo, mitä puhelimesta lähtee.
- **Säävaroitukset koko Euroopassa:** Pohjoismaiden ulkopuolella
  sovellus näyttää nyt maan sääpalvelun varoitukset siellä, missä olet
  (MeteoAlarmin kautta, Saksassa DWD:ltä), varoituksen tyypin omalla
  kielelläsi ja sääpalvelun oman tekstin, useimmiten englanniksi.
  Merenkulun varoituksia ei oteta mukaan. Tšekki tulee myöhemmin.
- **Talven ensimmäinen jääpäivä** ja muut "ensimmäiset" (hallayö, lumi,
  kesäpäivä …) tulevat vain kerran kaudessa, vaikka ennuste ja jälkikäteen
  tehty mittaus eivät olisi samaa mieltä päivästä.
- **Tuuli yöllä:** jos tuulee vain keskellä yötä, vinkki sanoo "pidä
  pipostasi kiinni, jos olet silloin ulkona", koska useimmat nukkuvat.
  Jos tuulee myös silloin, kun ihmiset ovat hereillä, vinkki koskee sitä
  aikaa.
- **Huomenna aamulla:** kellonajat kuudesta kahdeksaan ovat nyt
  "huomenna aamulla noin klo 7" eivätkä "huomenna aamupäivällä".
- **Tervetulosivu** kertoo, miksi sovellus pyytää tarkkaa sijaintia: se
  pysyy puhelimessa ja pyöristetään yksityisyytesi suojaamiseksi noin
  kilometrin tarkkuuteen, joten palvelimille lähtee vain likimääräinen
  ja nimetön sijainti.

## 1.9.2-alpha (2026-11-22)

- **Pysyy mukana matkalla:** sovellus pyytää nyt tarkkaa sijaintia,
  jotta se pysyy mukana esimerkiksi autolla ajaessa ja näyttää paikat,
  joiden ohi kuljet. Tarkkaa sijaintia käytetään vain puhelimen sisällä.
  Se pyöristetään käyttäjän yksityisyyden suojaamiseksi heti noin
  kilometrin tarkkuuteen, ja palvelimille lähetetään edelleen
  likimääräinen ja nimetön sijainti, aivan kuten ennenkin. Kun sovellus
  on auki, se tarkistaa sijaintisi kahden minuutin välein. Jos pidät
  likimääräisen sijainnin, Android antaa uuden sijainnin vain kymmenen
  minuutin välein, ja paikannimi voi jäädä autossa jälkeen.

## 1.9.1-alpha (2026-11-20)

- **Paikan nimi:** sovellus ei enää näytä pieniä kaupunginosia, jotka
  osuivat usein viereiseen kaupunginosaan (puhelimen sijainti on
  likimääräinen, parin kilometrin tarkkuudella). Göteborgissa,
  Tukholmassa ja Malmössä näkyy suurempi alue, esimerkiksi Hisingen,
  Södermalm tai Pohjois-Malmö, muualla kaupunki tai kylä. Nimet tulevat
  nyt OpenStreetMapista kaikissa puhelimissa.
- **Lumisade nollan tienoilla:** märkä lumi ei enää anna
  sateenvarjovinkkiä. Leudossa lumisateessa tulee sen sijaan pipovinkki.
- **Tauko sateen tai lumisateen jälkeen:** kun lähin SMHI:n asema on
  juuri mitannut sadetta mutta tutka on kuiva, sovellus ei enää sano,
  että on kuivaa. Se kertoo, että sade on tauonnut, mutta muutama pisara
  tai hiutale voi vielä tulla.

## 1.9.0-alpha (2026-11-16)

- **Pilvisyys juuri nyt:** kun lähin sääasema ilmoittaa pilvistä mutta
  ennusteet selkeää, asema painaa nyt vähemmän. Vuoden satelliittiaineisto
  osoitti, että aurinko paistoi silloin usein, joten sovellus näyttää
  harvemmin Pilvistä auringonpaisteessa.
- **Juhlapäivät maan mukaan:** juhlapäivät seuraavat nyt maata, jossa
  olet, eivätkä kieltä. Norja, Tanska ja Suomi saavat omat päivänsä
  (Norjan kansallispäivä, Tanskan perustuslain päivä, itsenäisyyspäivä,
  vappu, juhannus ym.) ja oikeat päivämäärät äitienpäivälle ja
  isänpäivälle. Muissa maissa näytetään joulu, pääsiäinen ja uusivuosi,
  ja kesä- ja talviaika seuraavat paikan aikavyöhykettä. Asetusten
  kohdassa Juhlapäivät voit lisätä muita maita ja
  poistaa teemapäivät käytöstä.
- **Rengassäännöt maan mukaan:** rengasmuistutus ja rengasvinkit
  noudattavat sen maan sääntöjä, jossa olet: Ruotsi, Norja (Pohjois-Norja
  erikseen), Tanska ja Suomi. Muissa maissa rengasvinkki tulee pakkasella
  ilman sääntöjä.
- **Pilvisyys juuri nyt ajallaan:** SMHI:n uusi mittaus haetaan heti
  kun se tulee, ja ylhäällä oleva lause käyttää samaa pilvisyyttä kuin
  ruutu. Aiemmin saattoi lukea Tähtikirkasta pilvisen taivaan alla.
- **Aloitusnäytön alalaidassa:** Lue lisää sovelluksesta Himla Sää ja
  Tarjoa kahvit, jos haluat tukea sovellusta.
- **Säävaroitukset:** Tanska (DMI) on nyt mukana varoituksia koskevissa
  teksteissä.

## 1.8.3-alpha (2026-11-14)

- **Päivän sää tulee perille, vaikka puhelin säästää akkua:** joissakin
  puhelimissa (muun muassa Sonyssa, kun akunsäästö on päällä) ilmoitus
  saattoi myöhästyä tunteja tai jäädä kokonaan tulematta. Nyt sovellus
  hakee sään heti, kun on aika. Jos verkko ei vastaa, se yrittää
  uudelleen kymmenen minuutin päästä, ja lopulta ilmoitus tehdään
  viimeksi haetusta ennusteesta.
- **Ilmoitukset voivat myöhästyä:** jos puhelin säästää akkua
  sovelluksen kohdalla, tämä rivi näkyy Asetusten Ilmoitukset-osion
  ylimpänä. Napauta sitä ja valitse sovelluksen akun käytöksi
  Rajoittamaton, niin ilmoitukset tulevat ajallaan.
- **Ei ylimääräistä ilmoitusta lyhyen kuuron jälkeen:** jos
  sadeilmoitus on jo kertonut, kuinka kauan sade kestää ("kestää noin
  25 min"), ilmoitusta sateen pian loppumisesta ei enää tule. Jos sade
  pitkittyy, se tulee silti.
- **Aamun yhteenveto:** kun sade alkaa vasta illalla tai yöllä, siinä
  lukee nyt esimerkiksi "Poutaa koko päivän, mutta sade alkaa yöllä noin
  klo 5." eikä "Poutaa lähitunteina". Vinkki sateenvarjosta
  huomiseksi näkyy vasta illalla.

## 1.8.2-alpha (2026-11-10)

- **Pienoissovellukset piirtyvät oikein, kun niiden koko muuttuu:**
  joissakin puhelimissa (muun muassa Sony) tuntirivi ja tuuli saattoivat
  kadota Keskikokoinen ja päivät -pienoissovelluksesta, ja muut
  pienoissovellukset leikkautua alareunasta, kun kokoa muutettiin tai
  pienoissovellus lisättiin uudelleen. Tämä on korjattu. Pieni näyttää
  tunnit vain, kun se on tarpeeksi korkea, millimetririvi tuntien alla
  näkyy vain sateella, ja Kapea rivi on yhden rivin korkuinen myös Sonyn
  pienoissovelluslistassa. Jos Keskikokoinen on liian matala tuntiriville
  (kuten Sonyn tiheämmässä 5×8-ruudukossa), se näytetään tiiviimpänä
  ilman tuuliriviä tai ilman tunteja, eikä lämpötiloja leikata.
- **Pienoissovellukset tummuvat auringonlaskun aikaan** (ja vaalenevat
  auringonnousun aikaan) Vuorokauden mukaan -teemalla. Ennen vaihto
  tapahtui vasta seuraavassa päivityksessä, jopa tuntia myöhemmin.
- **Kapeat pienoissovellukset:** Keskikokoinen ja päivät- sekä Suuri-
  pienoissovelluksen päivärivit mahtuvat myös kapeina (alin ja ylin
  lämpötila painuivat yhteen), ja Pieni pienentää lämpötilaa, jotta
  asteen merkki näkyy.
- **Paikan nimi puhelimissa ilman Googlea** (esimerkiksi LineageOS ja
  microG): sovellus saattoi jäädä näyttämään "Sijaintisi". Nyt se hakee
  nimen OpenStreetMapista, kun puhelimen oma palvelu ei vastaa.

## 1.8.1-alpha (2026-11-09)

- **Säävaroitukset Norjassa ja Suomessa:** Norjan ilmatieteen laitoksen
  (MET Norway) ja Ilmatieteen laitoksen varoitukset näkyvät nyt samalla
  tavalla kuin SMHI:n, ruudussa ja ilmoituksena. Teksti on suomeksi, kun
  sääpalvelulla on se suomeksi, muuten englanniksi; otsikko on aina
  suomeksi. Lähde näkyy varoituksen alla.
- **Ilmoitukset eivät enää jää tulematta:** uudemmissa Android-versioissa
  (15 ja 16) sade- ja varoitusilmoitukset saattoivat jäädä tulematta
  tunneiksi, koska taustatarkistus ei saanut verkkoyhteyttä. Tämä on
  korjattu.
- **Säästeliäämpi taustalla:** kun ennuste on poutainen, sovellus katsoo
  sadetutkaa kerran tunnissa eikä 15 minuutin välein, ja yöllä (klo 0–5)
  90 minuutin välein. Tämä säästää akkua ja dataa. Kun sataa tai sade on
  tulossa, se tarkistaa kuten ennenkin.
- **Muistutus uudesta versiosta** tulee nyt joka kerta, kun avaat
  sovelluksen, kunnes olet päivittänyt, eikä vain kerran vuorokaudessa
  (ei kuitenkaan uudelleen puolen tunnin sisällä, jos painoit Myöhemmin).

## 1.8.0-alpha (2026-11-08)

- **Suomi (kokeiluvaiheessa):** sovellus on nyt saatavilla suomeksi, ja
  sääsanat ovat samat kuin Ilmatieteen laitoksella. Kukaan äidinkielenään
  suomea puhuva ei ole vielä tarkistanut käännöstä, joten kerro valikon
  kohdassa Palaute, jos jokin kuulostaa oudolta.
- **Selkeämpi tuulinuoli:** tuulikiekon nuolessa on nyt lyhyt varsi ja
  sama muoto kuin tuntirivin nuolissa, joten tuulen suunnan näkee
  helpommin.
- **Päivämäärät pisteellä:** "13.11." eikä "13/11", ja kellonajat
  muodossa "15.20".
- **Widgettien esimerkkikuvat omalla kielelläsi:** kohdan Widgetit ja
  puhelimen widgettiluettelon kuvat olivat ruotsiksi kaikilla kielillä.
  Nyt ne seuraavat kieltä.
- **Viikonpäivä mahtuu Suuri-widgettiin:** kun puhelimessa on suurempi
  teksti tai pitkä nimi kuten "Keskiviikko", sarake levenee eikä nimi
  katkea.
- **Sääsana näkyy kokonaan:** widgettien päiväriveillä sanoja kuten
  "Puolipilvistä" saatettiin lyhentää kolmella pisteellä (…). Nyt
  lämpötilapalkki lyhenee hieman, jotta koko sana mahtuu. Jos se ei silti
  mahdu, sanaa ei näytetä.
- **Lämpötilat näkyvät widgetissä:** jos sääsana sekä päivän ylin ja alin
  lämpötila eivät mahdu samalle riville Keskikokoinen- ja
  Suuri-widgetissä, näytetään vain lämpötilat. Aiemmin rivi katkesi niin,
  että lämpötilat jäivät pois.
- **Suurempi teksti mahtuu:** kun puhelimessa oli suurempi teksti, osa
  otsikoista (kuten "Ilmankosteus") ja Tietoja-sivun otsikko katkesivat.
  Nyt ne pienenevät hieman, ja tervetulosivuja voi vierittää.
- **Ilmoitukset vaihtavat kieltä heti:** puhelimen ilmoitusasetuksissa
  sovelluksen ilmoitukset seuraavat nyt sovelluksen kieltä heti, kun
  vaihdat sen, eikä vasta seuraavan ilmoituksen jälkeen.
- **Kokeile widgettejä:** lisää ne aloitusnäytölle ja kerro kohdassa
  Palaute, jos jokin teksti ei mahdu tai näyttää oudolta.

## 1.7.0-alpha (2026-11-08)

- **Pilvisyys juuri nyt osuu paremmin:** pilvisenä päivänä sovellus
  saattoi näyttää "Puolipilvistä" ja aurinkoa, koska säämallit eivät
  usein huomaa matalia pilviä. Nyt mukaan painotetaan lähimmän sääaseman
  mittaus 50 kilometrin säteellä: SMHI Ruotsissa, DMI Tanskassa, FMI
  Suomessa ja MET Norjassa (siellä vain Oslon, Bergenin ja Andøyan
  lähellä). Koskee kuluvaa tuntia sovelluksessa ja widgeteissä.
- **Norja ja tanska:** sovellus on nyt saatavilla norjaksi (bokmål) ja
  tanskaksi, ja sääsanat ovat kuten Yr:llä ja DMI:llä. Ensimmäisellä
  kerralla kieli valitaan puhelimen mukaan; sen jälkeen kielen voi vaihtaa
  kohdassa Asetukset → Kieli (valinta "Sama kuin puhelimessa" on
  poistettu).
- **Tuoreempi sää, kun avaat sovelluksen:** ennuste haetaan taustalla
  noin kerran tunnissa (jos olet käyttänyt sovellusta viimeisen viikon
  aikana), ja *Päivitetään…* näkyy heti, kun sovellus avataan. Aiemmin
  useita tunteja vanha sää saattoi jäädä hetkeksi näkyviin. Jos haku
  epäonnistuu, sovellus yrittää uudelleen 15 sekunnin kuluttua.
- **Lyhyemmät ajokelirivit:** Trafikverketin "Mahdollisesti huono" ei
  enää näy jokaisen tieosuuden syyn edessä ("Liukkauden vaara · klo 19.20
  alkaen"). Ilman syytä rivillä lukee "Ajokeli voi olla huono", ja
  erittäin huono ajokeli näkyy aina.
- **Ei tähteä kuussa:** kuun takana olevat tähdet loistivat sen pimeän
  osan läpi.
- **Varmemmat sadeilmoitukset:** kun puhelin on juuri herännyt eikä
  verkko ole vielä kunnolla käytössä, taustatarkistus yrittää uudelleen
  8 sekunnin kuluttua ja sitten minuutin sisällä, sen sijaan että
  sadetutka jäisi sillä kertaa tarkistamatta.
