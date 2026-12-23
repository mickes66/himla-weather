// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get menuPlaces => 'Paikat';

  @override
  String get menuPlacesHint => 'Hae paikkaa tai tallenna koti, työ ja mökki';

  @override
  String get menuSettings => 'Asetukset';

  @override
  String get menuSettingsHint => 'Sijainti, teema, vinkit ja yksiköt';

  @override
  String get menuNotificationsHint => 'Sade, varoitukset ja päivän sää';

  @override
  String get notifyFollowOff =>
      'Ilmoitukset koskevat paikkaa, jossa avasit sovelluksen viimeksi. Jos haluat niiden seuraavan mukana, ota Seuraa taustalla käyttöön asetuksista.';

  @override
  String get notifyFollowOn =>
      'Ilmoitukset seuraavat mukana (Seuraa taustalla asetuksissa).';

  @override
  String get menuWidgets => 'Widgetit';

  @override
  String get menuWidgetsHint => 'Sää aloitusnäytöllä';

  @override
  String get menuFeedback => 'Palaute';

  @override
  String get menuFeedbackHint => 'Kerro mielipiteesi, virheet tai ideat';

  @override
  String get settingsLanguage => 'Kieli';

  @override
  String get settingsLanguageHint => 'Sovelluksen kieli';

  @override
  String get settingsLanguageSystem => 'Sama kuin puhelimessa';

  @override
  String get settingsLanguageTrial =>
      'Suomennos on vielä kokeiluvaiheessa: kerro valikon kohdassa Palaute, jos jokin kuulostaa oudolta.';

  @override
  String get cancel => 'Peruuta';

  @override
  String get notNow => 'Ei nyt';

  @override
  String get openSettings => 'Avaa asetukset';

  @override
  String get setIconDialogTitle => 'Vaihdetaanko sovelluksen kuvake?';

  @override
  String get setIconDialogText =>
      'Joissakin puhelimissa kuvake katoaa aloitusnäytöltä, kun se vaihdetaan. Se löytyy yhä sovellusluettelosta, ja sen voi lisätä takaisin. Sovellus voi myös sulkeutua kerran. Widgetteihin vaihto ei vaikuta.';

  @override
  String get setIconDialogChange => 'Vaihda';

  @override
  String get setExactDialogTitle => 'Ilmoitus minuutilleen?';

  @override
  String get setExactDialogText =>
      'Päivän sää tarvitsee luvan Hälytykset ja muistutukset (puhelimen asetuksissa), jotta ilmoitukset tulevat ajallaan. Ilman sitä ne tulevat tunnin sisällä asetetusta ajasta.';

  @override
  String get setNotificationsHeading => 'Ilmoitukset';

  @override
  String get setNotificationsAndroidOnly =>
      'Ilmoitukset toimivat toistaiseksi vain Androidissa.';

  @override
  String get setNotificationsOff => 'Sovelluksen ilmoitukset ovat pois päältä';

  @override
  String get setNotificationsOffHint =>
      'Napauta ja ota ne käyttöön puhelimen asetuksissa';

  @override
  String get setWarnings => 'Säävaroitukset';

  @override
  String get setWarningsHint =>
      'Kun sääpalvelu varoittaa sijainnissasi (Ruotsi, Norja, Suomi, Tanska): keltainen, oranssi tai punainen varoitus';

  @override
  String get setRain => 'Sadeilmoitus';

  @override
  String get setRainHint => 'Kun tutka näkee sadetta tulossa';

  @override
  String get setStop => 'Pian poutaa';

  @override
  String get setStopHint => 'Kun sade on lakkaamassa';

  @override
  String get setLead => 'Kuinka paljon etukäteen';

  @override
  String get setLeadHint =>
      'Suunnilleen näin kauan ennen kuin sade alkaa tai lakkaa';

  @override
  String get setLeadHour => '1 tunti';

  @override
  String get setSensitivity => 'Herkkyys';

  @override
  String get setSensitivityLight =>
      'Ilmoittaa myös heikosta sateesta ja tihkusta';

  @override
  String get setSensitivityRain => 'Ilmoittaa vain kunnon sateesta';

  @override
  String get setSensitivityLightOption => 'Myös tihku';

  @override
  String get setSensitivityRainOption => 'Vain sade';

  @override
  String get setDaily => 'Päivän sää';

  @override
  String get setDailyHint =>
      'Lyhyt ilmoitus, jossa on lämpötila, sää ja sääkuva. Hiljaisen yön aikana se tulee äänettömästi.';

  @override
  String get setDailyMorning => 'Aamupäivä';

  @override
  String get setDailyMorningHint => 'Aamupäivä ja sade myöhemmin päivällä';

  @override
  String get setDailyMidday => 'Iltapäivä';

  @override
  String get setDailyMiddayHint => 'Iltapäivä ja sade tänä iltana';

  @override
  String get setDailyEvening => 'Ilta';

  @override
  String get setDailyEveningHint => 'Ilta, yö ja huominen, kuu';

  @override
  String get setDailyEveningHintAurora =>
      'Ilta, yö ja huominen, kuu ja revontulet';

  @override
  String get setNotExact => 'Tulee tunnin sisällä asetetusta ajasta';

  @override
  String get setNotExactHint =>
      'Napauta, niin sovellus saa asettaa hälytykset minuutilleen';

  @override
  String get setBattery => 'Ilmoitukset voivat myöhästyä';

  @override
  String get setBatteryHint =>
      'Puhelin rajoittaa sovellusta säästääkseen akkua. Napauta ja valitse sovelluksen akun käytöksi Rajoittamaton';

  @override
  String get setTyres => 'Renkaanvaihto';

  @override
  String setTyresHint(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Viikkoa ennen: 9. huhtikuuta (nastarenkaat pois) ja 24. marraskuuta (talvirenkaat pakollisia)',
      'no': 'Viikkoa ennen: 25. lokakuuta (nastarenkaat sallittuja) ja toisena pääsiäispäivänä (nastarenkaat pois viikkoa myöhemmin)',
      'noNorth': 'Viikkoa ennen: 9. lokakuuta (nastarenkaat sallittuja) ja 24. huhtikuuta (nastarenkaat pois)',
      'dk': 'Viikkoa ennen: 25. lokakuuta (nastarenkaat sallittuja) ja 9. huhtikuuta (nastarenkaat pois)',
      'fi': 'Viikkoa ennen: 25. lokakuuta (talvirenkaat pakollisia) ja 25. maaliskuuta (nastarenkaat pois)',
      'other': 'Vain Ruotsissa, Norjassa, Tanskassa ja Suomessa',
    });
    return '$_temp0';
  }

  @override
  String get setStatusTemp => 'Lämpötila tilarivillä';

  @override
  String get setStatusTempHint =>
      'Lämpötila kellon vieressä hiljaisena ilmoituksena, joka pysyy näkyvissä';

  @override
  String get setHolidaysHeading => 'Juhlapäivät';

  @override
  String get setHolidaysHere => 'Maa, jossa olet';

  @override
  String setHolidaysHereHint(String country, String abroad, String name) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Ruotsi',
      'no': 'Norja',
      'dk': 'Tanska',
      'fi': 'Suomi',
      'newYear': '$name (uusivuosi)',
      'other': '$name (joulu, pääsiäinen ja uusivuosi)',
    });
    String _temp1 = intl.Intl.selectLogic(abroad, {
      'yes': ' (puhelimen alue, olet ulkomailla)',
      'other': '',
    });
    return 'Juhlapäivät vaihtuvat sen maan mukaan, jossa olet. Nyt: $_temp0$_temp1';
  }

  @override
  String get setHolidaysOtherCountry => 'muu maa';

  @override
  String get setHolidaysAlso => 'Myös';

  @override
  String get setHolidaysAlsoHint =>
      'Myös muiden maiden juhlapäivät, esimerkiksi kotimaan, jos asut muualla';

  @override
  String countryName(String country) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Ruotsi',
      'no': 'Norja',
      'dk': 'Tanska',
      'fi': 'Suomi',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get setThemeDays => 'Teemapäivät';

  @override
  String setThemeDaysHint(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'nordic': 'Ystävänpäivä, vohvelipäivä ja korvapuustipäivä',
      'other': 'Ystävänpäivä',
    });
    return '$_temp0';
  }

  @override
  String get setQuiet => 'Hiljainen yö';

  @override
  String setQuietOn(String from, String to) {
    return 'Ei ilmoituksia $from–$to';
  }

  @override
  String get setQuietOff => 'Ilmoituksia ympäri vuorokauden';

  @override
  String get setQuietFrom => 'Alkaa';

  @override
  String get setQuietTo => 'Päättyy';

  @override
  String get setDemo => 'Näytä esimerkki-ilmoitus';

  @override
  String get setNotificationsAbout =>
      'Puhelin tarkistaa sadetutkan noin 15 minuutin välein ja sateen aikana 10 minuutin välein.\n\nTutka ei ulotu Pohjoismaiden ulkopuolelle. Suuressa osassa Länsi- ja Keski-Eurooppaa (suunnilleen Irlannista, Englannista ja Madridista Puolaan ja Roomaan) käytetään sen sijaan ennustetta: vain kunnon sade, ja sadeilmoitus tulee puoli tuntia aikaisemmin, koska ennusteen ajoitus voi heittää. Kauempana sadeilmoituksia ei tule.';

  @override
  String get setLocationHeading => 'Sijainti';

  @override
  String get setFollow => 'Seuraa taustalla';

  @override
  String get setFollowOff =>
      'Widgetit ja ilmoitukset koskevat paikkaa, jossa avasit sovelluksen viimeksi';

  @override
  String get setFollowOn =>
      'Widgetit ja ilmoitukset koskevat paikkaa, jossa olet';

  @override
  String get setFollowInfo => 'Lisätietoa: Seuraa taustalla';

  @override
  String get setFollowText =>
      'Kun tämä on käytössä, sovellus lukee puhelimen sijainnin myös silloin, kun sovellus on suljettu, noin 15 minuutin välein ja aina, kun jokin muu sovellus on joka tapauksessa hakenut sen. Silloin widgetit, sadeilmoitus, säävaroitukset ja päivän sää koskevat paikkaa, jossa olet, eivätkä paikkaa, jossa avasit sovelluksen viimeksi.\n\nSijainti pyöristetään noin kilometrin tarkkuuteen ennen kuin se lähtee puhelimesta, ja sovellus vaihtaa paikkaa vasta, kun olet siirtynyt pari kilometriä. Ennuste haetaan suoraan Open-Meteolta, joka saa pyöristetyn sijainnin. Sadetutka, varoitukset ja paikannimet haetaan nimettömästi sovelluksen oman palvelimen kautta. Sovellus ei tallenna sijaintihistoriaa eikä käynnistä satelliittipaikannusta itse tätä varten.\n\nAndroid kysyy, saako sovellus käyttää sijaintia koko ajan. Voit poistaa tämän käytöstä täällä tai puhelimen asetuksissa milloin tahansa.';

  @override
  String get setFollowTurnOn => 'Ota käyttöön';

  @override
  String get setFollowNeedsAlways =>
      'Seuraa taustalla vaatii, että sovellus saa käyttää sijaintia koko ajan: Käyttöoikeudet → Sijainti puhelimen sovellusasetuksissa.';

  @override
  String get widgetFollowOff =>
      'Widgetit näyttävät sään paikassa, jossa avasit sovelluksen viimeksi. Jos haluat niiden seuraavan mukana, ota Seuraa taustalla käyttöön asetuksista.';

  @override
  String get widgetFollowOn =>
      'Widgetit seuraavat mukana (Seuraa taustalla asetuksissa).';

  @override
  String get setRoadsHeading => 'Tiet';

  @override
  String get setRoads => 'Tiesää';

  @override
  String get setRoadsHint =>
      'Varoittaa liukkaudesta ja huonosta ajokelistä lähistöllä Ruotsissa';

  @override
  String get setTipsHeading => 'Arjen vinkit';

  @override
  String get setTipCar => 'Auto';

  @override
  String get setTipCarHint => 'Kun on aika vaihtaa talvi- tai kesärenkaisiin';

  @override
  String get setTipGarden => 'Puutarha';

  @override
  String get setTipGardenHint => 'Omenapuiden leikkaus ja taimia uhkaava halla';

  @override
  String get setTipAurora => 'Revontulet';

  @override
  String get setTipAuroraHint =>
      'Kun taivas on selkeä ja yöllä voi nähdä revontulia';

  @override
  String get setTipMushroom => 'Sienisää';

  @override
  String get setTipMushroomHint =>
      'Sateen ja leudon sään jälkeen loppukesällä ja syksyllä';

  @override
  String get setLookHeading => 'Ulkoasu';

  @override
  String get setTheme => 'Teema';

  @override
  String get setThemeSkyHint => 'Vaalea päivällä, tumma yöllä';

  @override
  String get setThemeLightHint => 'Aina vaalea';

  @override
  String get setThemeDarkHint => 'Aina tumma';

  @override
  String get setThemeSky => 'Vuorokauden mukaan';

  @override
  String get setThemeLight => 'Vaalea';

  @override
  String get setThemeDark => 'Tumma';

  @override
  String get setMotion => 'Liikkuva taivas';

  @override
  String get setMotionOn => 'Pilvet, sade ja tähdet liikkuvat';

  @override
  String get setMotionOff => 'Taivas pysyy paikallaan (säästää vähän akkua)';

  @override
  String get setFigures => 'Vuodenaikojen kuvat';

  @override
  String get setFiguresHint =>
      'Syksyn lehdet, kevään linnut, kesäniitty ja lumiukko kinoksilla';

  @override
  String get setIcon => 'Sovelluksen kuvake';

  @override
  String get setIconDarkHint => 'Tumma taivas, sopii tummiin teemoihin';

  @override
  String get setIconLightHint => 'Vaalea taivas';

  @override
  String get setIconLight => 'Vaalea';

  @override
  String get setIconDark => 'Tumma';

  @override
  String get setUnitsHeading => 'Yksiköt';

  @override
  String get setWind => 'Tuuli';

  @override
  String get setWindHint => 'Tuulen nopeus ja puuskat';

  @override
  String aboutRights(String copyright) {
    return '$copyright. Kaikki oikeudet pidätetään.';
  }

  @override
  String aboutTitle(String app) {
    return 'Tietoja sovelluksesta $app';
  }

  @override
  String aboutVersion(String version) {
    return 'Versio $version';
  }

  @override
  String get aboutHeading => 'Tietoja sovelluksesta';

  @override
  String aboutText(String app) {
    return '$app yhdistää jopa 13 säämallia sen sijaan, että luottaisi yhteen, ja näyttää sadetutkan kahden seuraavan tunnin ajalta. Mallien yhdistämistapa perustuu omaan testiin SMHI:n mittauksia vastaan Eskilstunassa, Göteborgissa ja Tukholmassa.';
  }

  @override
  String get aboutFeaturesHeading => 'Tätä sovellus osaa';

  @override
  String get aboutRadar => 'Sadetutka.';

  @override
  String get aboutRadarText =>
      'Sade kahden seuraavan tunnin aikana: \"Heikkoa sadetta 15 min päästä\". Pohjoismaiden ulkopuolella sen sijaan ennuste vartin välein, ja useimmissa maissa EUMETNET:in tutkakuva kertoo, millainen sää on juuri nyt.';

  @override
  String get aboutWarnings => 'Säävaroitukset';

  @override
  String get aboutWarningsText =>
      'SMHI:ltä, MET Norwaylta, Ilmatieteen laitokselta ja DMI:ltä Pohjoismaissa ja muualla Euroopassa maiden sääpalveluilta (MeteoAlarmin kautta, Saksassa DWD:ltä) siellä, missä olet: keltainen, oranssi ja punainen, koko teksti yhden napautuksen päässä.';

  @override
  String get aboutNotifications => 'Ilmoitukset';

  @override
  String get aboutNotificationsText =>
      'säävaroituksista, kun sade on tulossa tai lakkaamassa ja kun on aika vaihtaa renkaat. Yöllä hiljaista.';

  @override
  String get aboutDaily => 'Päivän sää';

  @override
  String get aboutDailyText =>
      'ilmoituksena aamupäivälle, iltapäivälle ja illalle sääkuvan kanssa: lämpötila ja sää, halla ja liukkaus sekä illalla mahdollisuus nähdä revontulia.';

  @override
  String get aboutRoads => 'Tiesää';

  @override
  String get aboutRoadsText =>
      'Ruotsin liikenneviraston (Trafikverket), Suomessa Fintrafficin, Tanskassa Vejdirektoratetin ja Norjassa Statens vegvesenin asemilta: liukkaus ja huono ajokeli lähistöllä.';

  @override
  String get aboutTips => 'Arjen vinkit';

  @override
  String get aboutTipsText =>
      'jotka tulevat esiin silloin, kun ne sopivat: talvi- ja kesärenkaat, omenapuiden leikkaus, taimien peittäminen, revontulet ja sienisää.';

  @override
  String get aboutFavourites => 'Lempisää:';

  @override
  String get aboutFavouritesText =>
      'anna sydän säille, joista pidät, niin saat silloin tällöin etusivulle oman rivin, kun sellainen sää tulee.';

  @override
  String get aboutExtra => 'Päivän erikoiset';

  @override
  String get aboutExtraText =>
      'itse päivänä: juhlapäivät, täysikuu, tähdenlennot, pimennykset sekä vuoden ensimmäinen halla tai hellepäivä.';

  @override
  String get aboutTemperature => 'Lämpötila juuri nyt';

  @override
  String get aboutTemperatureText =>
      'korjattuna lähistön SMHI:n asemien mittauksilla, lisäksi siitepöly, ilmankosteus, tuntuu kuin sekä aurinko ja kuu, jossa on kalenteri päivä päivältä.';

  @override
  String get aboutWidgets => 'Widgetit';

  @override
  String get aboutWidgetsText =>
      'aloitusnäytöllä viitenä versiona: sää nyt, seuraava sade, tunnit ja päivät. Halutessasi myös lämpötila kellon vieressä tilarivillä.';

  @override
  String get aboutPlaces => 'Paikat:';

  @override
  String get aboutPlacesText => 'sijaintisi, tallennetut paikat ja paikkahaku.';

  @override
  String get aboutFeedback => 'Palaute:';

  @override
  String get aboutFeedbackText => 'kerro mielipiteesi suoraan valikosta.';

  @override
  String get aboutSettings => 'Asetukset:';

  @override
  String get aboutSettingsText =>
      'kaiken yllä olevan voi kytkeä pois tai muuttaa, samoin teeman, liikkuvan taivaan ja aloitusnäytön ruutujen järjestyksen.';

  @override
  String get aboutPrivacyHeading => 'Yksityisyys';

  @override
  String get aboutPrivacy =>
      'Sijainti pyöristetään puhelimessa noin kilometrin tarkkuuteen ennen lähettämistä, myös kun olet antanut sovellukselle tarkan sijainnin. Ei tiliä eikä seurantaa. Jos otat käyttöön Seuraa taustalla -asetuksen (oletuksena pois), sijainti luetaan myös sovelluksen ollessa suljettuna noin 15 minuutin välein ja aina, kun jokin muu sovellus on joka tapauksessa hakenut sen, pyöristettynä samalla tavalla. Sadetutka, säävaroitukset Ruotsin ulkopuolella, keli, pilvisyys juuri nyt ja paikannimet haetaan nimettömästi sovelluksen oman palvelimen kautta (api.himlaweather.com). Pohjoismaiden ulkopuolella puhelin hakee sadetutkan suoraan EUMETNET:iltä, joka näkee vain, mitä Euroopan osaa haku koskee (noin 1 000 kilometrin ruutu), ei sitä, missä olet. Lähettämäsi palaute välitetään sieltä sähköpostilla sovelluksen tekijälle.';

  @override
  String get aboutSourcesHeading => 'Lähteet';

  @override
  String get aboutSources =>
      'Ennusteet: Open-Meteo (CC BY 4.0), malleina ECMWF, DWD, NOAA, Météo-France, UK Met Office, MET Norway, DMI, KNMI, ECCC, JMA ja CMA. Mittaukset: SMHI (CC BY 4.0). Säävaroitukset: SMHI, MET Norway ja Ilmatieteen laitos (CC BY 4.0), DMI ja muu Eurooppa MeteoAlarmin kautta (EUMETNET, CC BY 4.0), Saksa DWD; varoitusalueet Eurostat GISCO, © EuroGeographics hallinnollisten rajojen osalta. Pilvisyys juuri nyt naapurimaissa: DMI, Ilmatieteen laitos ja MET Norway (CC BY 4.0). Pilvien satelliittikuva: sisältää muokattua EUMETSAT Meteosat -dataa 2026 (CC BY 4.0). Sadetutka: MET Norway (CC BY 4.0), Pohjoismaiden ulkopuolella EUMETNET OPERA (CC BY 4.0) sateelle juuri nyt ja Open-Meteon vartin välein tehty ennuste eteenpäin. Siitepöly: CAMS Open-Meteon kautta. Tiesää: Trafikverket (Ruotsin liikennevirasto), Suomessa Fintraffic / digitraffic.fi (CC BY 4.0), Tanskassa Vejdirektoratet (vd.dk, CC BY 4.0), Norjassa Statens vegvesen (NLOD). Revontulet: NOAA Space Weather Prediction Center. Pimennykset: USNO ja NASA. Paikannimet: puhelimen oma palvelu, muuten OpenStreetMap.';

  @override
  String get aboutNews => 'Uutta sovelluksessa';

  @override
  String get aboutNewsHint => 'Mitä kussakin versiossa on muuttunut';

  @override
  String get aboutLicenses => 'Lisenssit';

  @override
  String get aboutLicensesHint =>
      'Fontti ja avoimet paketit, joiden varaan sovellus on rakennettu';

  @override
  String footerText(String app) {
    return '$app yhdistää jopa 13 säämallia omalla kaavallaan lämpötilalle, tuulelle ja sateelle.';
  }

  @override
  String footerMore(String app) {
    return 'Lue lisää sovelluksesta $app';
  }

  @override
  String get moonNew => 'Uusikuu';

  @override
  String get moonWaxingCrescent => 'Kasvava sirppi';

  @override
  String get moonFirstQuarter => 'Ensimmäinen neljännes';

  @override
  String get moonWaxingGibbous => 'Kasvava kuu';

  @override
  String get moonFull => 'Täysikuu';

  @override
  String get moonWaningGibbous => 'Vähenevä kuu';

  @override
  String get moonLastQuarter => 'Viimeinen neljännes';

  @override
  String get moonWaningCrescent => 'Vähenevä sirppi';

  @override
  String get detPrecipitation => 'Sade';

  @override
  String get detDry => 'Poutaa';

  @override
  String detPrecipitationChance(int percent) {
    return 'seuraavan vuorokauden aikana, todennäköisyys enintään $percent %';
  }

  @override
  String get detNoRain => 'ei sadetta seuraavan vuorokauden aikana';

  @override
  String get detModels => 'Mallit';

  @override
  String get detModelsAgree => 'Samaa mieltä';

  @override
  String get detModelsMostlyAgree => 'Melko samaa mieltä';

  @override
  String get detModelsDisagree => 'Eri mieltä';

  @override
  String detModelsSay(int count, String temperature) {
    return '$count mallin mukaan nyt $temperature';
  }

  @override
  String get detHumidity => 'Ilmankosteus';

  @override
  String get detPullToRefresh => 'vedä alas päivittääksesi';

  @override
  String get detMuggy => 'tukalaa';

  @override
  String get detSlightlyMuggy => 'hieman tukalaa';

  @override
  String get detVeryHumid => 'hyvin kosteaa ilmaa';

  @override
  String get detHumid => 'kosteaa ilmaa';

  @override
  String get detPleasant => 'miellyttävää ilmaa';

  @override
  String get detDryAir => 'kuivaa ilmaa';

  @override
  String detDewPoint(String feel, int dew) {
    return '$feel, kastepiste $dew°';
  }

  @override
  String get detFeelsLike => 'Tuntuu kuin';

  @override
  String detFeelsColder(int degrees) {
    return 'tuuli saa sen tuntumaan $degrees° kylmemmältä';
  }

  @override
  String detFeelsWarmer(int degrees) {
    return 'kosteus saa sen tuntumaan $degrees° lämpimämmältä';
  }

  @override
  String get detFeelsSame => 'juuri kuten lämpömittari näyttää';

  @override
  String get uvLow => 'Heikko';

  @override
  String get uvModerate => 'Kohtalainen';

  @override
  String get uvHigh => 'Voimakas';

  @override
  String get uvVeryHigh => 'Hyvin voimakas';

  @override
  String get uvExtreme => 'Äärimmäinen';

  @override
  String get uvIndex => 'UV-indeksi';

  @override
  String get detCouldNotFetch => 'ei saatu haettua';

  @override
  String get uvNoSun => 'ei mainittavasti aurinkoa';

  @override
  String uvPeakNoProtection(String time, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'korkeimmillaan noin klo $time $_temp0, aurinkosuojaa ei tarvita';
  }

  @override
  String uvProtection(String from, String to, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'aurinkosuojaa suositellaan klo $from–$to $_temp0';
  }

  @override
  String get detWind => 'Tuuli';

  @override
  String detGusts(String speed) {
    return 'puuskissa jopa $speed';
  }

  @override
  String get detSunMoon => 'Aurinko ja kuu';

  @override
  String get detPolarNight => 'Kaamos';

  @override
  String get detMidnightSun => 'Keskiyön aurinko';

  @override
  String detDayLength(int hours, int minutes) {
    return 'päivän pituus $hours h $minutes min';
  }

  @override
  String get moonUpAllDay => 'Taivaalla koko vuorokauden';

  @override
  String moonSets(String time) {
    return 'Laskee $time';
  }

  @override
  String get moonNotToday => 'Ei näy tänään';

  @override
  String moonRises(String time) {
    return 'Nousee $time';
  }

  @override
  String moonFullest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days päivän päästä',
      one: 'huomenna',
      zero: 'tänä yönä',
    );
    return 'täysimmillään $_temp0';
  }

  @override
  String moonDarkest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days päivän päästä',
      one: 'huomenna',
      zero: 'tänä yönä',
    );
    return 'pimeimmillään $_temp0';
  }

  @override
  String moonNextFull(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days päivän päästä',
      one: 'huomenna',
      zero: 'tänä yönä',
    );
    return 'täysikuu $_temp0';
  }

  @override
  String moonNextNew(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days päivän päästä',
      one: 'huomenna',
      zero: 'tänä yönä',
    );
    return 'uusikuu $_temp0';
  }

  @override
  String get pollen => 'Siitepöly';

  @override
  String get pollenLow => 'Vähäisiä pitoisuuksia';

  @override
  String get pollenModerate => 'Kohtalaisia pitoisuuksia';

  @override
  String get pollenHigh => 'Runsaita pitoisuuksia';

  @override
  String get pollenVeryHigh => 'Erittäin runsaita pitoisuuksia';

  @override
  String get pollenMissing => 'Puuttuu';

  @override
  String get pollenCouldNotFetch => 'siitepölyennustetta ei saatu haettua';

  @override
  String get pollenNone => 'Ei siitepölyä';

  @override
  String get pollenNoneHint => 'ei mainittavia pitoisuuksia tänään';

  @override
  String get widgetSmall => 'Pieni';

  @override
  String get widgetSmallText =>
      'Sää nyt, päivän ylin ja alin lämpötila sekä seuraava sade.';

  @override
  String get widgetStrip => 'Kapea rivi';

  @override
  String get widgetStripText =>
      'Sama yhdellä rivillä tuulen kanssa. Vie vähiten tilaa.';

  @override
  String get widgetMedium => 'Keskikokoinen';

  @override
  String get widgetMediumText => 'Sää nyt ja viisi seuraavaa tuntia.';

  @override
  String get widgetDays => 'Keskikokoinen ja päivät';

  @override
  String get widgetDaysText =>
      'Kuten Suuri mutta tiiviimpi: nyt, tunnit ja kaksi päivää eteenpäin.';

  @override
  String get widgetLarge => 'Suuri';

  @override
  String get widgetLargeText => 'Nyt, tunnit ja kolme päivää eteenpäin.';

  @override
  String get widgetCannotAdd =>
      'Aloitusnäyttö ei voi ottaa vastaan widgettejä sovelluksesta. Lisää widget aloitusnäytöltä.';

  @override
  String get widgetIntro =>
      'Tuo sää aloitusnäytölle. Kaikkien viiden kokoa voi muuttaa, jolloin ne näyttävät enemmän tai vähemmän. Ne päivittyvät itsestään.';

  @override
  String get widgetLook => 'Ulkoasu';

  @override
  String get widgetBackground => 'Tausta';

  @override
  String get widgetSolidHint => 'Peittää kokonaan';

  @override
  String get widgetGlassHint => 'Taustakuva erottuu heikosti';

  @override
  String get widgetClearHint => 'Taustakuva näkyy läpi';

  @override
  String get widgetSolid => 'Peittävä';

  @override
  String get widgetGlass => 'Puolipeittävä';

  @override
  String get widgetClear => 'Läpinäkyvä';

  @override
  String get widgetNone => 'Ei taustaa';

  @override
  String get widgetNoneHint =>
      'Vain teksti ja kuvakkeet. Valitse Vaalea, jos haluat tumman tekstin';

  @override
  String widgetExample(String name) {
    return 'Esimerkki widgetistä $name';
  }

  @override
  String get widgetAdd => 'Lisää';

  @override
  String get widgetFromHome => 'Aloitusnäytöltä';

  @override
  String widgetFromHomeText(String app) {
    return 'Paina pitkään tyhjää kohtaa aloitusnäytöllä, valitse Widgetit ja etsi $app.';
  }

  @override
  String get save => 'Tallenna';

  @override
  String get undo => 'Kumoa';

  @override
  String get placesNameHint => 'Esimerkiksi Koti';

  @override
  String get placesNoPosition => 'Sijaintia ei löydy juuri nyt';

  @override
  String get placesSaveHere => 'Tallenna sijaintini';

  @override
  String get placesSaveHereHint => 'Esimerkiksi nimellä Koti tai Työ';

  @override
  String get placesSearch => 'Hae paikkaa';

  @override
  String get placesClear => 'Tyhjennä';

  @override
  String get placesNotFound => 'Sen nimistä paikkaa ei löytynyt.';

  @override
  String get placesSearchFailed =>
      'Haku ei onnistunut juuri nyt. Tarkista yhteys ja yritä uudelleen.';

  @override
  String get placesSearchRetry => 'Yritä uudelleen';

  @override
  String get placesMyPosition => 'Oma sijainti';

  @override
  String get placesMyPositionHint => 'Missä olet juuri nyt';

  @override
  String get placesSaved => 'Tallennetut paikat';

  @override
  String placesRemove(String name) {
    return 'Poista $name';
  }

  @override
  String placesRemoved(String name) {
    return '$name poistettu';
  }

  @override
  String get placesRename => 'Nimeä uudelleen';

  @override
  String get placesAbout =>
      'Napauta paikkaa nähdäksesi sen sään, paina pitkään nimetäksesi sen uudelleen. Ilmoitukset koskevat aina sijaintiasi, myös kun katsot tallennettua paikkaa.';

  @override
  String get now => 'Nyt';

  @override
  String get hourlyHint => 'näyttää tulevat tunnit';

  @override
  String get hourlyPullToRefresh => 'Vedä alas aloitussivulla päivittääksesi.';

  @override
  String get hourlyRainAbout =>
      'Seuraava vuorokausi. Pylväs näyttää sateen todennäköisyyden, luku sademäärän.';

  @override
  String get hourlyUvAbout =>
      'Seuraavan vuorokauden aurinkoiset tunnit. UV-indeksistä 3 alkaen aurinkosuojaa suositellaan.';

  @override
  String get hourlyAbout => 'Seuraava vuorokausi tunti tunnilta';

  @override
  String hourlyGusts(String speed) {
    return 'puuskat $speed';
  }

  @override
  String hourlyDewPoint(int dew) {
    return 'kp $dew°';
  }

  @override
  String hourlyFeelsColder(String span) {
    return 'Tuuli saa sen tuntumaan $span kylmemmältä kuin lämpömittari näyttää.';
  }

  @override
  String hourlyFeelsWarmer(String span) {
    return 'Kosteus saa sen tuntumaan $span lämpimämmältä.';
  }

  @override
  String get hourlyFeelsSame =>
      'Seuraavan vuorokauden aikana sää tuntuu siltä kuin lämpömittari näyttää.';

  @override
  String get hourlyLegendFeels => 'tuntuu kuin';

  @override
  String get hourlyLegendThermometer => 'lämpömittari';

  @override
  String get lookThunderShowers => 'Ukkoskuuroja';

  @override
  String get lookThunder => 'Ukkosta';

  @override
  String get lookFog => 'Sumua';

  @override
  String get lookStarry => 'Tähtikirkasta';

  @override
  String get lookSun => 'Aurinkoista';

  @override
  String get lookPartly => 'Puolipilvistä';

  @override
  String get lookMostlyCloudy => 'Melko pilvistä';

  @override
  String get lookOvercast => 'Pilvistä';

  @override
  String get lookLightShowers => 'Heikkoja kuuroja';

  @override
  String get lookDrizzle => 'Tihkusadetta';

  @override
  String get lookRainShowers => 'Sadekuuroja';

  @override
  String get lookRain => 'Sadetta';

  @override
  String get lookSleet => 'Räntää';

  @override
  String get lookSnowShowers => 'Lumikuuroja';

  @override
  String get lookSnow => 'Lumisadetta';

  @override
  String get windCalm => 'Tyyntä';

  @override
  String get windLight => 'Heikkoa tuulta';

  @override
  String get windModerate => 'Kohtalaista tuulta';

  @override
  String get windFresh => 'Navakkaa tuulta';

  @override
  String get windStrong => 'Kovaa tuulta';

  @override
  String get windStorm => 'Myrskyä';

  @override
  String get windHurricane => 'Hirmumyrskyä';

  @override
  String get menu => 'Valikko';

  @override
  String get menuAboutHint => 'Versio, lähteet, yksityisyys ja lisenssit';

  @override
  String homeChangePlace(String place) {
    return '$place, vaihda paikkaa';
  }

  @override
  String homeMaxMin(int high, int low) {
    return 'Ylin $high°, alin $low°';
  }

  @override
  String homeDayNight(int high, int low) {
    return 'Päivä $high°   Yö $low°';
  }

  @override
  String get homeComingDays => 'Tulevat päivät';

  @override
  String get homeRightNow => 'Juuri nyt';

  @override
  String get homeSummary => 'Yhteenveto';

  @override
  String get homeHourly => 'Tunti tunnilta';

  @override
  String get noThanks => 'Ei kiitos';

  @override
  String get dailyAskText =>
      'Lyhyt ilmoitus aamupäivän, iltapäivän ja illan säästä klo 6, 12 ja 18 (ajat voit muuttaa kohdassa Ilmoitukset).\n\nIlmoituksia varten sovellus tarvitsee luvan Hälytykset ja muistutukset, jotta ne tulevat ajallaan.';

  @override
  String get dailyAskYes => 'Kyllä, anna lupa';

  @override
  String get warningTapForMore => 'Napauta lukeaksesi lisää.';

  @override
  String get readMore => 'Lue lisää';

  @override
  String warningSource(String source) {
    return 'Lähde: $source';
  }

  @override
  String newsTitle(String app) {
    return 'Uutta sovelluksessa $app';
  }

  @override
  String get newsMore => 'Lue lisää';

  @override
  String newsInAbout(String app) {
    return 'Lisää jokaisesta muutoksesta: Tietoja sovelluksesta $app → Uutta sovelluksessa.';
  }

  @override
  String newsTitleVersion(String app, String version) {
    return 'Uutta: $app $version';
  }

  @override
  String get updateTitle => 'Uusi versio saatavilla';

  @override
  String updateText(String app, String version) {
    return '$app $version on ladattavissa. Lataa tiedosto ja avaa se päivittääksesi. Paikat ja asetukset säilyvät.';
  }

  @override
  String get testerThanksTitle => 'Kiitos testaamisesta!';

  @override
  String testerThanksText(String app) {
    return 'Suuri kiitos, että olet ollut mukana testaamassa sovellusta $app! Nyt sovellus on julkaistu kaikille GitHubissa ja sivulla himlaweather.com, ja pian se löytyy myös IzzyOnDroidista ja F-Droidista.\n\nGoogle Play -versio on tulossa. Jotta se hyväksytään sinne, sovellusta on ensin testattava jonkin aikaa Googlen omassa testissä, ja olisimme iloisia, jos haluat olla mukana. Lisätietoa tulee, kun on sen aika.\n\nSinun ei tarvitse tehdä nyt mitään. Sovelluksesi päivittyy tavalliseen tapaan.';
  }

  @override
  String get playTestTitle => 'Osallistu Google Play -testiin';

  @override
  String playTestText(String app) {
    return '$app on tulossa Google Playhin. Ennen kuin Google hyväksyy sovelluksen, vähintään 12 ihmisen täytyy testata sitä siellä 14 päivän ajan, ja olisimme todella iloisia, jos haluat olla yksi heistä.\n\n1. Liity testiryhmään sillä Google-tilillä, jota puhelimesi Play Kauppa käyttää.\n2. Avaa testisivu ja napauta Ryhdy testaajaksi.\n3. Play Kaupassa lukee Avaa, koska sovellus on jo puhelimessasi. Silloin olet valmis. Jos siinä lukee Asenna, napauta sitä: se korvaa nykyisen sovelluksesi, ja paikkasi ja asetuksesi säilyvät.\n\nPidä sovellus vähintään 14 päivää. Päivitykset tulevat sen jälkeen Playn kautta.\n\nKun liityt ryhmään, näemme sähköpostiosoitteesi, mutta muut ryhmän jäsenet eivät näe sitä.';
  }

  @override
  String get playTestGroup => '1. Liity testiryhmään';

  @override
  String get playTestJoin => '2. Ryhdy testaajaksi';

  @override
  String get menuPlayTest => 'Google Play -testi';

  @override
  String get menuPlayTestHint => 'Auta sovellusta pääsemään Google Playhin';

  @override
  String get later => 'Myöhemmin';

  @override
  String get download => 'Lataa';

  @override
  String get rainNoneTwoHours => 'Ei sadetta kahteen seuraavaan tuntiin';

  @override
  String get rainRadar => 'Sadetutka';

  @override
  String get rainForecastTitle => 'Sade lähituntien aikana';

  @override
  String rainRadarSource(String time) {
    return 'Tutka: MET Norway, $time';
  }

  @override
  String rainForecastSource(String time) {
    return 'Open-Meteon ennuste vartin välein, $time';
  }

  @override
  String rainObservedSource(String radar, String time) {
    return 'Tutka nyt: EUMETNET, $radar. Ennuste: Open-Meteo, $time';
  }

  @override
  String get rainLight => 'heikko';

  @override
  String get rainHeavy => 'voimakas';

  @override
  String homeError(String error) {
    return 'Säätä ei saatu haettua. Vedä alas yrittääksesi uudelleen.\n\n$error';
  }

  @override
  String homeNoPosition(String place) {
    return 'Ei sijaintia, näytetään $place';
  }

  @override
  String homeLocationOff(String place) {
    return 'Sijainti on pois päältä puhelimessa, näytetään $place';
  }

  @override
  String get homeLocationTurnOn =>
      'Napauta tästä ottaaksesi sijainnin käyttöön';

  @override
  String get homeLocationSettings => 'Avaa sijaintiasetukset';

  @override
  String get homeUpdating => 'Päivitetään…';

  @override
  String get homeFindingPlace => 'Haetaan sijaintiasi…';

  @override
  String homeUpdateFailed(String time) {
    return 'Päivitys ei onnistunut, tiedot klo $time';
  }

  @override
  String homeUpdated(String time) {
    return 'Päivitetty $time';
  }

  @override
  String homeClockThere(String time) {
    return 'Siellä kello on $time';
  }

  @override
  String get homeYourPlace => 'Sijaintisi';

  @override
  String get feedbackFailed =>
      'Lähetys ei onnistunut. Tarkista yhteys ja yritä uudelleen.';

  @override
  String get feedbackThanks => 'Kiitos palautteestasi!';

  @override
  String get feedbackPrivacy =>
      'Mukaan lähetetään sovelluksen versio, ei muuta.';

  @override
  String get feedbackSend => 'Lähetä';

  @override
  String get today => 'Tänään';

  @override
  String get tomorrow => 'Huomenna';

  @override
  String get night => 'Yö';

  @override
  String daySpoken(
    String day,
    String weather,
    String high,
    String low,
    int rain,
  ) {
    return '$day: $weather, ylin $high, alin $low, sateen todennäköisyys $rain prosenttia';
  }

  @override
  String partSpoken(String part, String weather, String temp, int rain) {
    return '$part: $weather, $temp, sateen todennäköisyys $rain prosenttia';
  }

  @override
  String get warningYellow => 'Keltainen varoitus';

  @override
  String get warningOrange => 'Oranssi varoitus';

  @override
  String get warningRed => 'Punainen varoitus';

  @override
  String get roadsSevere => 'Erittäin huono ajokeli';

  @override
  String get roadsSlippery => 'Tiet voivat olla liukkaita';

  @override
  String roadsSlipperySurface(String surface) {
    return 'Tiet voivat olla liukkaita: tienpinta $surface';
  }

  @override
  String roadsSurface(String surface, String station) {
    return 'Tienpinta $surface ($station)';
  }

  @override
  String roadsSurfaceAir(String surface, String air, String station) {
    return 'Tienpinta $surface, ilma $air ($station)';
  }

  @override
  String get pollenAlder => 'Leppä';

  @override
  String get pollenBirch => 'Koivu';

  @override
  String get pollenGrass => 'Heinä';

  @override
  String get pollenMugwort => 'Pujo';

  @override
  String get tipDismiss => 'Älä näytä tätä vinkkiä enää';

  @override
  String roadsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count tieosuutta lisää',
      one: '+ 1 tieosuus lisää',
    );
    return '$_temp0';
  }

  @override
  String get roadsSource => 'Lähde: Trafikverket (Ruotsin liikennevirasto)';

  @override
  String get roadsSourceFintraffic =>
      'Lähde: Fintraffic / digitraffic.fi, lisenssi CC BY 4.0';

  @override
  String get roadsSourceVejdirektoratet =>
      'Lähde: Vejdirektoratet (vd.dk), lisenssi CC BY 4.0';

  @override
  String get roadsSourceVegvesen => 'Lähde: Statens vegvesen, lisenssi NLOD';

  @override
  String roadsObserved(String state, String station) {
    return '$state tienpinnalla ($station)';
  }

  @override
  String get roadsRiskLine => 'Ajokeli voi olla huono';

  @override
  String get roadsVeryDifficultLine => 'Erittäin huono ajokeli';

  @override
  String roadsSince(String when, String time, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'today': 'klo $time alkaen',
      'yesterday': 'eilen klo $time alkaen',
      'other': '$day klo $time alkaen',
    });
    return '$_temp0';
  }

  @override
  String get kmhSpoken => 'kilometriä tunnissa';

  @override
  String get msSpoken => 'metriä sekunnissa';

  @override
  String hourSpoken(int hour, String temp, int rain, String wind) {
    return 'Kello $hour, $temp, sateen todennäköisyys $rain prosenttia, tuuli $wind';
  }

  @override
  String hourSpokenRain(
    int hour,
    String temp,
    String mm,
    int rain,
    String wind,
  ) {
    return 'Kello $hour, $temp, $mm millimetriä, sateen todennäköisyys $rain prosenttia, tuuli $wind';
  }

  @override
  String degreesSpoken(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value astetta',
      one: '$value aste',
    );
    return '$_temp0';
  }

  @override
  String get compassNorth => 'P';

  @override
  String get compassEast => 'I';

  @override
  String get compassSouth => 'E';

  @override
  String get compassWest => 'L';

  @override
  String get appName => 'Himla Sää';

  @override
  String get whenSoon => 'pian';

  @override
  String get whenNow => 'nyt';

  @override
  String get whenMidnight => 'keskiyön tienoilla';

  @override
  String whenNight(String time) {
    return 'yöllä noin klo $time';
  }

  @override
  String whenToday(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'aamulla',
      'morning': 'aamupäivällä',
      'afternoon': 'iltapäivällä',
      'other': 'illalla',
    });
    return '$_temp0 noin klo $time';
  }

  @override
  String whenTomorrow(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'aamulla',
      'morning': 'aamupäivällä',
      'afternoon': 'iltapäivällä',
      'other': 'illalla',
    });
    return 'huomenna $_temp0 noin klo $time';
  }

  @override
  String whenInDays(int days) {
    return '$days päivän päästä';
  }

  @override
  String get radarSoon => 'kohta';

  @override
  String radarInMinutes(int minutes) {
    return 'noin $minutes min päästä';
  }

  @override
  String radarAt(String time) {
    return 'noin klo $time';
  }

  @override
  String sumRestOfDay(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lumisateista',
      'other': 'Sateista',
    });
    return '$_temp0 loppuvuorokauden ajan.';
  }

  @override
  String sumNowUntil(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Nyt sataa lunta',
      'other': 'Nyt sataa',
    });
    return '$_temp0, mutta poutaa $when.';
  }

  @override
  String sumNowHours(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Nyt sataa lunta, ja lumisade',
      'other': 'Nyt sataa, ja sade',
    });
    return '$_temp0 jatkuu vielä pari tuntia.';
  }

  @override
  String sumComes(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lumisade',
      'other': 'Sade',
    });
    return '$_temp0 alkaa $when.';
  }

  @override
  String sumComesAmount(String kind, String when, int mm) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lumisade',
      'other': 'Sade',
    });
    return '$_temp0 alkaa $when, noin $mm mm.';
  }

  @override
  String sumDryThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lumisade',
      'other': 'sade',
    });
    return 'Poutaa lähitunteina, mutta $_temp0 alkaa $when.';
  }

  @override
  String sumDryDayThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lumisade',
      'other': 'sade',
    });
    return 'Poutaa koko päivän, mutta $_temp0 alkaa $when.';
  }

  @override
  String sumMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lunta',
      'other': 'sadetta',
    });
    return 'Hieman $_temp0 voi tulla $when.';
  }

  @override
  String sumDryMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lunta',
      'other': 'sadetta',
    });
    return 'Poutaa lähitunteina, mutta hieman $_temp0 voi tulla $when.';
  }

  @override
  String sumDryDayMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lunta',
      'other': 'sadetta',
    });
    return 'Poutaa koko päivän, mutta hieman $_temp0 voi tulla $when.';
  }

  @override
  String sumMoreMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lunta',
      'other': 'sadetta',
    });
    return 'Hieman lisää $_temp0 voi tulla $when.';
  }

  @override
  String sumMore(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lunta',
      'other': 'sadetta',
    });
    return 'Lisää $_temp0 $when.';
  }

  @override
  String get sumDryStarry => 'Poutaa ja tähtikirkasta.';

  @override
  String get sumDrySunny => 'Aurinkoista ja poutaa.';

  @override
  String get sumDryPartly => 'Puolipilvistä ja poutaa.';

  @override
  String sumJustWet(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lumisade',
      'other': 'Sade',
    });
    String _temp1 = intl.Intl.selectLogic(kind, {
      'snow': 'muutama hiutale',
      'other': 'muutama pisara',
    });
    return '$_temp0 on tauonnut, mutta $_temp1 voi vielä tulla.';
  }

  @override
  String sumFallingNear(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow':
          'Lähistöllä sataa heikosti lunta, muutama hiutale voi tulla tännekin',
      'sleet': 'Lähistöllä sataa heikosti räntää, sitä voi tulla tännekin',
      'other': 'Lähistöllä sataa heikosti, muutama pisara voi tulla tännekin',
    });
    return '$_temp0.';
  }

  @override
  String get sumDryGrey => 'Harmaata mutta poutaa.';

  @override
  String sumDryClearing(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'tähtikirkasta',
      'other': 'aurinkoista',
    });
    return 'Pilvistä nyt, mutta poutaa ja $_temp0 $when.';
  }

  @override
  String sumDryClouding(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'Tähtikirkasta',
      'other': 'Aurinkoista',
    });
    return '$_temp0 nyt, mutta pilvistyy $when.';
  }

  @override
  String get repeatWeather =>
      'sade|sate|sata;lumi|lunta|lume;kuuro;tihku;räntä';

  @override
  String get repeatTimes => 'illalla|iltana;yöllä|yönä;aamu;tänään';

  @override
  String get repeatAllDay => 'loppuvuorokauden';

  @override
  String get repeatPause => 'poutaa|lakkaa';

  @override
  String get tipCozy1 => 'Täydellinen ilta hyvälle elokuvalle.';

  @override
  String get tipCozy2 => 'Hyvä kirja sohvalla sopii tähän iltaan mainiosti.';

  @override
  String get tipCozy3 => 'Hyvä ilta pysyä sisällä, olisiko hetki lautapelille?';

  @override
  String get tipCozy4 =>
      'Hyvä ilta laittaa jotain herkullista, joka saa hautua pitkään.';

  @override
  String get tipCozy5 => 'Sohva ja elokuva popcornin kera, kenties?';

  @override
  String get tipGardenEvening =>
      'Puutarha saa vettä tänä iltana, joten voit ottaa rennosti.';

  @override
  String get tipSnowEvening1 =>
      'Täydellinen ilta kupilliselle kuumaa kaakaota.';

  @override
  String get tipSnowEvening2 =>
      'Sytytä tänä iltana kynttilä ja nauti näkymästä ikkunasta.';

  @override
  String get tipSnowEvening3 => 'Mukava ilta viltin ja hyvän sarjan kanssa.';

  @override
  String get tipSnowEvening4 =>
      'Sisällä kotoisaa ja ulkona kaunista tänä iltana.';

  @override
  String get tipSnowEvening5 => 'Lumiukon aika huomenna?';

  @override
  String get tipAdventEvening =>
      'Olisiko tänä iltana glögin ja piparkakkujen aika?';

  @override
  String get tipRainAgain1 => 'Taas sadetta tänä iltana.';

  @override
  String get tipRainAgain2 => 'Sade jatkuu tänä iltana.';

  @override
  String get tipSnowAgain1 => 'Taas lunta tänä iltana.';

  @override
  String get tipSnowAgain2 => 'Lisää lunta tänä iltana.';

  @override
  String get tipMittens => 'Lapaskeli tulossa.';

  @override
  String get tipBeanie => 'Lunta tulossa, pipo päähän.';

  @override
  String get tipMittens2 => 'Lunta tulossa, kaiva lapaset esiin.';

  @override
  String get tipMittens3 =>
      'Lumi on tulossa, kaulaliina ja lapaset ovat paikallaan.';

  @override
  String get tipMittens4 => 'Lapasten aika, lunta on tulossa.';

  @override
  String get tipBoots => 'Paljon lunta tulossa, kaiva talvikengät esiin.';

  @override
  String get tipMittensNow1 => 'Lapaskeli tänään.';

  @override
  String get tipMittensNow2 => 'Kaiva lapaset esiin tänään.';

  @override
  String get tipMittensNow3 => 'Kaulaliina ja lapaset ovat tänään paikallaan.';

  @override
  String get tipMittensNow4 => 'Lapasten aika.';

  @override
  String get tipBeanieNow => 'Pipo päähän tänään.';

  @override
  String tipCold1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Kylmää $_temp0, muista pipo!';
  }

  @override
  String tipCold2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Brrr, kaulahuivikeli $_temp0.';
  }

  @override
  String tipColdAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Taas kylmää $_temp0.';
  }

  @override
  String tipColdAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Kylmä sää jatkuu $_temp0.';
  }

  @override
  String tipHot1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Todella lämmintä $_temp0, muista vesipullo!';
  }

  @override
  String tipHot2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Hellettä $_temp0, sopisiko pulahdus?';
  }

  @override
  String tipHotAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Taas lämmintä $_temp0.';
  }

  @override
  String tipHotAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Helle jatkuu $_temp0.';
  }

  @override
  String tipSunnyAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Taas aurinkoista ja lämmintä $_temp0.';
  }

  @override
  String tipSunnyAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Ihana sää jatkuu $_temp0.';
  }

  @override
  String tipHeat(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Todella kuumaa $_temp0, jopa $temp°. Juo riittävästi ja hakeudu varjoon, kun aurinko paahtaa kovimmin.';
  }

  @override
  String tipHeatAgain(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'huomenna',
      'other': 'tänään',
    });
    return 'Kuuma sää jatkuu $_temp0, jopa $temp°.';
  }

  @override
  String get tipFrostMorning =>
      'Aamulla huurretta, joten jääraappa voi olla tarpeen.';

  @override
  String get tipFrostTonight =>
      'Yöllä pakkasta, joten jääraappa voi olla tarpeen huomenna aamulla.';

  @override
  String tipWindy(String when, String gusts) {
    return 'Tuulista $when, puuskissa jopa $gusts, pidä pipostasi kiinni.';
  }

  @override
  String tipWindyNight(String when, String gusts) {
    return 'Tuulista $when, puuskissa jopa $gusts, pidä pipostasi kiinni, jos olet silloin ulkona.';
  }

  @override
  String tipWindyAgain(String gusts) {
    return 'Taas tuulista, puuskissa jopa $gusts.';
  }

  @override
  String get tipUmbrellaToday => 'Sateenvarjo on tänään hyvä seuralainen.';

  @override
  String get tipUmbrellaTomorrow => 'Ota sateenvarjo esiin huomista varten.';

  @override
  String get tipUmbrellaMorning => 'Sateenvarjoa voi tarvita aamulla.';

  @override
  String get tipUmbrellaTomorrowMorning =>
      'Ota sateenvarjo esiin huomisaamua varten.';

  @override
  String get tipWhileYouSleep => 'Suurin osa sataa, kun nukut.';

  @override
  String tipLovely(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Ihana sää huomenna, nauti ulkoilusta!',
      'other': 'Ihana sää, nauti ulkoilusta!',
    });
    return '$_temp0';
  }

  @override
  String tipFreshAir(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Kirkas ja raikas ilma huomenna, mainio kävelysää.',
      'other': 'Kirkas ja raikas ilma, mainio kävelysää.',
    });
    return '$_temp0';
  }

  @override
  String get ncLightRain => 'Heikkoa sadetta';

  @override
  String get ncRain => 'Sadetta';

  @override
  String get ncHeavyRain => 'Voimakasta sadetta';

  @override
  String get ncLightSleet => 'Heikkoa räntäsadetta';

  @override
  String get ncSleet => 'Räntäsadetta';

  @override
  String get ncLightSnow => 'Heikkoa lumisadetta';

  @override
  String get ncSnow => 'Lumisadetta';

  @override
  String get ncHeavySnow => 'Runsasta lumisadetta';

  @override
  String ncNowLasting(String word) {
    return '$word nyt, näyttää jatkuvan';
  }

  @override
  String ncStopsSoon(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lumisade',
      'sleet': 'Räntäsade',
      'other': 'Sade',
    });
    return '$_temp0 lakkaa kohta';
  }

  @override
  String ncNowStops(String word, String at) {
    return '$word nyt, poutaa $at';
  }

  @override
  String ncMore(String text, String kind, String at) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'lumisadetta',
      'other': 'sadetta',
    });
    return '$text, mutta uutta $_temp0 $at';
  }

  @override
  String ncLasting(String word, String when) {
    return '$word $when, näyttää jatkuvan pitkään';
  }

  @override
  String ncShower(String kind, String when, int minutes) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Lyhyt lumikuuro',
      'sleet': 'Lyhyt räntäkuuro',
      'other': 'Lyhyt sadekuuro',
    });
    return '$_temp0 $when, kestää noin $minutes min';
  }

  @override
  String ncLasts(String word, String when, int minutes) {
    return '$word $when, kestää noin $minutes min';
  }

  @override
  String ncLastsUntil(String word, String when, String time) {
    return '$word $when, kestää noin klo $time asti';
  }

  @override
  String get ncSoon => 'kohta';

  @override
  String ncInMinutes(int minutes) {
    return '$minutes min päästä';
  }

  @override
  String ncAround(String time) {
    return 'noin klo $time';
  }

  @override
  String clockHour(int hour) {
    return '$hour';
  }

  @override
  String get dayToday => 'tänään';

  @override
  String get dayTomorrow => 'huomenna';

  @override
  String weekdayInSentence(String day) {
    return '$day';
  }

  @override
  String get warnUntilFurther => 'Voimassa toistaiseksi';

  @override
  String warnNowUntil(String time) {
    return 'Voimassa nyt $time asti';
  }

  @override
  String warnFrom(String from) {
    return '$from alkaen';
  }

  @override
  String warnDayTime(String day, String time) {
    return '$day klo $time';
  }

  @override
  String warnRangeSameDay(String from, String to) {
    return '$from–$to';
  }

  @override
  String warnAgain(String time) {
    return 'Uudelleen $time';
  }

  @override
  String warnRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String tipWhen(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'tonight': 'tänä yönä',
      'thisEvening': 'tänä iltana',
      'today': 'tänään',
      'tomorrowMorning': 'huomenna aamulla',
      'tomorrowEvening': 'huomenna illalla',
      'tomorrow': 'huomenna',
      'morning': '$day aamulla',
      'evening': '$day illalla',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String tipWinterTyres(String what, String when) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'snow': 'Lunta',
      'risk': 'Mahdollisesti pakkasta',
      'other': 'Pakkasta',
    });
    return '$_temp0 $when, olisiko aika vaihtaa talvirenkaat?';
  }

  @override
  String get tipSummerTyres =>
      'Ei hallaöitä näköpiirissä, olisiko aika vaihtaa kesärenkaat?';

  @override
  String tipTyreRulesWinter(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Nastarenkaat ovat sallittuja 1. lokakuuta alkaen, ja talvirenkaat ovat pakollisia 1. joulukuuta–31. maaliskuuta talvikelillä.',
      'no': 'Nastarenkaat ovat sallittuja 1. marraskuuta alkaen, ja renkaissa on oltava vähintään 3 mm urasyvyys.',
      'noNorth': 'Nastarenkaat ovat sallittuja 16. lokakuuta alkaen, ja renkaissa on oltava vähintään 3 mm urasyvyys.',
      'dk': 'Nastarenkaat ovat sallittuja 1. marraskuuta alkaen. Talvirenkaat eivät ole pakollisia, mutta renkaat eivät saa olla selvästi kelille sopimattomat.',
      'fi': 'Talvirenkaat ovat pakollisia 1. marraskuuta alkaen, jos sää tai keli sitä edellyttää, ja nastarenkaat ovat sallittuja.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tipTyreRulesSummer(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Nastarenkaat on otettava pois 16. huhtikuuta alkaen, ellei ole talvikeli.',
      'no': 'Nastarenkaat on otettava pois toista pääsiäispäivää seuraavasta maanantaista alkaen, ellei keli niitä edellytä.',
      'noNorth': 'Nastarenkaat on otettava pois 1. toukokuuta alkaen, ellei keli niitä edellytä.',
      'dk': 'Nastarenkaat on otettava pois 16. huhtikuuta alkaen.',
      'fi': 'Nastarenkaat on otettava pois 1. huhtikuuta alkaen, ellei sää tai keli niitä edellytä.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tipPruneSpring =>
      'Hyvä päivä leikata omenapuut: poutaa eikä kovaa pakkasta. Kevättalvi sopii nuorille puille, joita muotoillaan.';

  @override
  String get tipPruneSummer =>
      'Hyvä päivä omenapuiden kesäleikkaukselle: poutasää. Heinä–syyskuussa leikkaus hillitsee vanhempien puiden kasvua.';

  @override
  String tipFrostPlants(String temp) {
    return 'Hallan vaara tänä yönä, jopa $temp: peitä herkät taimet tai tuo ne sisään.';
  }

  @override
  String tipAurora(int kp) {
    return 'Mahdollisuus nähdä revontulia tänä yönä: selkeää ja vilkas revontulitoiminta (Kp $kp). Katso pohjoiseen, pois katuvaloista.';
  }

  @override
  String tipMushrooms(int mm) {
    return 'Hyvä sienisää: $mm mm sadetta viime päivinä ja leutoa tiedossa. Sieniä tulee yleensä muutama päivä sateen jälkeen.';
  }

  @override
  String get calChristmasEve => 'Hyvää joulua!';

  @override
  String get calChristmasDay => 'Hyvää joulua! Tänään on joulupäivä';

  @override
  String get calNewYearsEve => 'Uudenvuodenaatto, hyvää uutta vuotta!';

  @override
  String get calNewYear => 'Hyvää uutta vuotta!';

  @override
  String get calLucia => 'Hyvää Lucian päivää!';

  @override
  String calAdvent(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Ensimmäinen',
      '2': 'Toinen',
      '3': 'Kolmas',
      'other': 'Neljäs',
    });
    return '$_temp0 adventtisunnuntai';
  }

  @override
  String get calEaster => 'Hyvää pääsiäistä!';

  @override
  String calShroveTuesday(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Laskiaistiistai, laskiaispullan aika!',
      'other': 'Laskiaistiistai Ruotsissa ja Suomessa, laskiaispullan aika!',
    });
    return '$_temp0';
  }

  @override
  String calMidsummer(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Hyvää juhannusta!',
      'other': 'Juhannusaatto Ruotsissa ja Suomessa',
    });
    return '$_temp0';
  }

  @override
  String calNationalDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Ruotsin kansallispäivä',
      'other': 'Ruotsin kansallispäivä',
    });
    return '$_temp0';
  }

  @override
  String calWalpurgis(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Vappuaatto, kevätkokot sytytetään tänä iltana',
      'other': 'Vappuaatto Ruotsissa, kevätkokot sytytetään tänä iltana',
    });
    return '$_temp0';
  }

  @override
  String get calValentine => 'Ystävänpäivä';

  @override
  String calWaffle(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Vohvelipäivä',
      'other': 'Vohvelipäivä Ruotsissa ja Norjassa',
    });
    return '$_temp0';
  }

  @override
  String calCinnamonBun(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Korvapuustipäivä',
      'other': 'Korvapuustipäivä Ruotsissa ja Suomessa',
    });
    return '$_temp0';
  }

  @override
  String calMothersDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Äitienpäivä',
      'other': 'Äitienpäivä Ruotsissa',
    });
    return '$_temp0';
  }

  @override
  String calFathersDay(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Isänpäivä',
      'other': 'Isänpäivä Ruotsissa, Norjassa ja Suomessa',
    });
    return '$_temp0';
  }

  @override
  String calAllSaints(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Pyhäinpäivä',
      'other': 'Pyhäinpäivä Ruotsissa ja Suomessa',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Norjan kansallispäivä',
      'other': 'Norjan kansallispäivä',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Perustuslain päivä ja isänpäivä',
      'other': 'Perustuslain päivä ja isänpäivä Tanskassa',
    });
    return '$_temp0';
  }

  @override
  String calIndependenceDayFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Hyvää itsenäisyyspäivää!',
      'other': 'Suomen itsenäisyyspäivä',
    });
    return '$_temp0';
  }

  @override
  String calFastelavn(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Laskiaissunnuntai, laskiaispullan aika!',
      'other': 'Laskiaissunnuntai Norjassa ja Tanskassa',
    });
    return '$_temp0';
  }

  @override
  String calStHans(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Juhannusaatto, kokot sytytetään tänä iltana',
      'other': 'Juhannusaatto Norjassa ja Tanskassa',
    });
    return '$_temp0';
  }

  @override
  String calVappuEve(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Vappuaatto, hauskaa vappua!',
      'other': 'Vappuaatto Suomessa',
    });
    return '$_temp0';
  }

  @override
  String calVappu(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Hauskaa vappua!',
      'other': 'Vappu Suomessa',
    });
    return '$_temp0';
  }

  @override
  String calRuneberg(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Runebergin päivä, runebergintortun aika!',
      'other': 'Runebergin päivä Suomessa, runebergintortun aika!',
    });
    return '$_temp0';
  }

  @override
  String calMortensaften(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Martinpäivän aatto, paistetun ankan aika!',
      'other': 'Martinpäivän aatto Tanskassa, paistetun ankan aika!',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Äitienpäivä',
      'other': 'Äitienpäivä Norjassa',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayDkFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Äitienpäivä',
      'other': 'Äitienpäivä Tanskassa ja Suomessa',
    });
    return '$_temp0';
  }

  @override
  String calAllSaintsNoDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Pyhäinpäivä',
      'other': 'Pyhäinpäivä Norjassa ja Tanskassa',
    });
    return '$_temp0';
  }

  @override
  String get calSummerTime =>
      'Kesäaika alkaa tänä yönä, kelloja siirretään tunti eteenpäin';

  @override
  String get calWinterTime =>
      'Talviaika alkaa tänä yönä, kelloja siirretään tunti taaksepäin';

  @override
  String skyLunarEclipse(String kind, String when, String time) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'total': 'Täydellinen kuunpimennys',
      'other': 'Osittainen kuunpimennys',
    });
    String _temp1 = intl.Intl.selectLogic(when, {
      'evening': 'tänä iltana',
      'day': 'tänään',
      'other': 'tänä yönä',
    });
    return '$_temp0 $_temp1, syvimmillään klo $time';
  }

  @override
  String skySolarEclipse(int percent, String time) {
    return 'Auringonpimennys tänään: $percent % auringosta peittyy, suurimmillaan klo $time';
  }

  @override
  String skyMeteors(String name, String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': ', ja taivas on selkeä',
      'some': ', vähän pilviä',
      'cloudy': ', mutta näyttää pilviseltä',
      'other': '',
    });
    return '$name tänä yönä: tähdenlentoja$_temp0';
  }

  @override
  String get meteorQuadrantids => 'Kvadrantidit';

  @override
  String get meteorLyrids => 'Lyridit';

  @override
  String get meteorPerseids => 'Perseidit';

  @override
  String get meteorOrionids => 'Orionidit';

  @override
  String get meteorLeonids => 'Leonidit';

  @override
  String get meteorGeminids => 'Geminidit';

  @override
  String get skySpringEquinox =>
      'Kevätpäiväntasaus, päivä ja yö ovat yhtä pitkiä';

  @override
  String get skyAutumnEquinox =>
      'Syyspäiväntasaus, päivä ja yö ovat yhtä pitkiä';

  @override
  String get skyWinterSolstice =>
      'Talvipäivänseisaus, nyt päivät alkavat pidentyä';

  @override
  String get skySummerSolstice => 'Kesäpäivänseisaus, vuoden pisin päivä';

  @override
  String get moonFullToday => 'Täysikuu tänään';

  @override
  String get moonNewToday => 'Uusikuu tänään';

  @override
  String get moonSuperToday =>
      'Superkuu tänään, täysikuu on tavallista lähempänä';

  @override
  String recFirstHotDay(String temp) {
    return 'Vuoden ensimmäinen yli 30 asteen päivä, jopa $temp';
  }

  @override
  String recFirstSummerDay(String temp) {
    return 'Vuoden ensimmäinen hellepäivä, jopa $temp';
  }

  @override
  String recWarmestDay(String temp) {
    return 'Vuoden lämpimin päivä tähän mennessä, jopa $temp';
  }

  @override
  String get recTropicalNight => 'Trooppinen yö tänä yönä, yli 20° koko yön';

  @override
  String get recFirstFrost => 'Syksyn ensimmäinen yöpakkanen tänä yönä';

  @override
  String recFirstMinus10(String temp) {
    return 'Kauden ensimmäinen −10 asteen yö, jopa $temp';
  }

  @override
  String recColdestNight(String temp) {
    return 'Talven kylmin yö tähän mennessä, jopa $temp';
  }

  @override
  String get recFirstIceDay =>
      'Talven ensimmäinen jääpäivä, pakkasta koko päivän';

  @override
  String get recFirstSnow => 'Kauden ensimmäinen lumi!';

  @override
  String errForecastStatus(int code) {
    return 'Open-Meteo vastasi $code';
  }

  @override
  String get errForecastBad => 'Odottamaton vastaus Open-Meteolta';

  @override
  String get settingsClock => 'Kello';

  @override
  String get settingsClockHint => '24 tai 12 tuntia';

  @override
  String get settingsClock24 => '24 h';

  @override
  String get settingsClock12 => '12 h';

  @override
  String get roadNormal => 'Normaali';

  @override
  String get roadDifficultRisk => 'Mahdollisesti huono';

  @override
  String get roadDifficult => 'Huono';

  @override
  String get roadVeryDifficult => 'Erittäin huono';

  @override
  String get roadIceSnow => 'Jäinen ja luminen tie';

  @override
  String get roadSlipperyRisk => 'Liukkauden vaara';

  @override
  String get roadSlippery => 'Liukasta';

  @override
  String get roadFallingTemp => 'Laskeva lämpötila';

  @override
  String get roadFrost => 'Huurretta';

  @override
  String get roadHoarFrost => 'Kuuraa';

  @override
  String get roadSnowfall => 'Lumisadetta';

  @override
  String get roadFreezingRain => 'Jäätävää sadetta';

  @override
  String get roadDriftingSnow => 'Lumen pöllyämistä';

  @override
  String get roadSlush => 'Sohjoa';

  @override
  String get roadIce => 'Jäätä';

  @override
  String get roadSnow => 'Lunta';

  @override
  String get roadRain => 'Sadetta';

  @override
  String get mphSpoken => 'mailia tunnissa';

  @override
  String get roadSlipperySurface => 'Liukas tienpinta';

  @override
  String get roadFog => 'Sumua';

  @override
  String get roadMeltwater => 'Sulamisvettä';

  @override
  String get roadStrongWinds => 'Kovaa tuulta';

  @override
  String get roadSnowSmoke => 'Lumipölyä';

  @override
  String get roadPartlyIcy => 'Paikoin jäätä';

  @override
  String get pollenAbout =>
      'Vuorokauden korkein pitoisuus lajeittain Euroopan siitepölyennusteen (CAMS) mukaan';

  @override
  String get pollenHint => 'näyttää tulevat päivät';

  @override
  String welcomeTitle(String app) {
    return 'Tervetuloa $app -sovellukseen';
  }

  @override
  String get welcomeText =>
      'Ennuste yhdistää 13 säämallia sen sijaan, että luottaisi yhteen, ja ne painotetaan sen mukaan, miten hyvin ne osuvat Ruotsissa. Tämä on testiversio: kerro mielipiteesi valikon kohdassa Palaute. Suomennos on vielä kokeiluvaiheessa, joten palaute siitäkin on tervetullutta.';

  @override
  String get welcomeUseTitle => 'Vedä ja napauta';

  @override
  String get welcomeUseText =>
      'Vedä aloitussivulla alas saadaksesi uusimmat tiedot. Napauta tietoruutuja nähdäksesi lisää: tunti tunnilta, tulevat päivät, sade ja siitepöly. Valikon kohdassa Paikat voit vaihtaa paikkaa tai tallentaa lisää.';

  @override
  String get welcomeAskTitle => 'Sijainti ja ilmoitukset';

  @override
  String get welcomeAskText =>
      'Kohta puhelin pyytää lupaa sijaintiin ja ilmoituksiin. Valitse mieluiten tarkka sijainti, niin sovellus pysyy mukana esimerkiksi autolla ajaessa. Tarkka sijainti pysyy puhelimessa. Yksityisyytesi suojaamiseksi se pyöristetään noin kilometrin tarkkuuteen ennen kuin mitään lähetetään, joten palvelimet saavat vain likimääräisen ja nimettömän sijainnin eivätkä tallenna sinusta mitään.\n\nIlmoitukset kertovat, kun sade on tulossa, säävaroituksista ja kun on aika vaihtaa renkaat, ja kertovat päivän sään aamulla, keskipäivällä ja illalla. Kaiken voi muuttaa valikon kohdassa Ilmoitukset.';

  @override
  String get welcomeSkip => 'Ohita';

  @override
  String get welcomeNext => 'Seuraava';

  @override
  String get welcomeStart => 'Aloita';

  @override
  String get welcomeClose => 'Sulje';

  @override
  String get aboutWelcome => 'Tervetulosivut';

  @override
  String get aboutWelcomeHint =>
      'sivut, jotka näytettiin ensimmäisellä kerralla';

  @override
  String get welcomeTextPublic =>
      'Ennuste yhdistää 13 säämallia sen sijaan, että luottaisi yhteen, ja ne painotetaan sen mukaan, miten hyvin ne osuvat Ruotsissa.';

  @override
  String get settingsLanguageTrialPublic =>
      'Suomennos on vielä kokeiluvaiheessa: kerro valikon kohdan Ohjeet ja tuki kautta, jos jokin kuulostaa oudolta.';

  @override
  String get menuHelp => 'Ohjeet ja tuki';

  @override
  String get menuHelpHint => 'Usein kysyttyä ja yhteystiedot';

  @override
  String get aboutLinksHeading => 'Linkit';

  @override
  String get aboutRate => 'Arvioi sovellus';

  @override
  String get aboutRateHint => 'Kirjoita mielellään arvostelu Google Playhin';

  @override
  String get menuShare => 'Jaa sovellus';

  @override
  String get menuShareHint => 'Lähetä linkki ystävälle';

  @override
  String shareText(Object app, Object url) {
    return '$app, ilmainen sääsovellus ilman mainoksia: sadetutka, säävaroitukset ja widgetit: $url';
  }

  @override
  String get aboutWebsite => 'Kotisivu';

  @override
  String get aboutPrivacyLink => 'Tietosuojaseloste';

  @override
  String get aboutPrivacyLinkHint => 'Koko seloste kotisivulla';

  @override
  String get aboutSourceCode => 'Lähdekoodi';

  @override
  String get aboutSourceCodeHint => 'Avoin lähdekoodi GitHubissa (LGPL-3.0)';

  @override
  String get aboutCoffee => 'Tarjoa kahvit';

  @override
  String get aboutCoffeeHint => 'Tue sovellusta Buy Me a Coffeen kautta';

  @override
  String get aboutPrivacyPublic =>
      'Sijainti pyöristetään puhelimessa noin kilometrin tarkkuuteen ennen lähettämistä, myös kun olet antanut sovellukselle tarkan sijainnin. Ei tiliä eikä seurantaa. Jos otat käyttöön Seuraa taustalla -asetuksen (oletuksena pois), sijainti luetaan myös sovelluksen ollessa suljettuna noin 15 minuutin välein ja aina, kun jokin muu sovellus on joka tapauksessa hakenut sen, pyöristettynä samalla tavalla. Sadetutka, säävaroitukset Ruotsin ulkopuolella, keli, pilvisyys juuri nyt ja paikannimet haetaan nimettömästi sovelluksen oman palvelimen kautta (api.himlaweather.com). Pohjoismaiden ulkopuolella puhelin hakee sadetutkan suoraan EUMETNET:iltä, joka näkee vain, mitä Euroopan osaa haku koskee (noin 1 000 kilometrin ruutu), ei sitä, missä olet.';

  @override
  String placeNorth(String city) {
    return 'Pohjois-$city';
  }

  @override
  String placeSouth(String city) {
    return 'Etelä-$city';
  }

  @override
  String placeEast(String city) {
    return 'Itä-$city';
  }

  @override
  String placeWest(String city) {
    return 'Länsi-$city';
  }

  @override
  String placeNorthEast(String city) {
    return 'Koillis-$city';
  }

  @override
  String placeNorthWest(String city) {
    return 'Luoteis-$city';
  }

  @override
  String placeSouthEast(String city) {
    return 'Kaakkois-$city';
  }

  @override
  String placeSouthWest(String city) {
    return 'Lounais-$city';
  }

  @override
  String placeCentre(String city) {
    return '$city, keskusta';
  }

  @override
  String get setHomeTiles => 'Etusivu';

  @override
  String get setHomeTilesHint => 'Ruutujen järjestys ja mitkä niistä näytetään';

  @override
  String get homeTilesIntro =>
      'Siirrä ruutua vetämällä kahvasta, ja näytä tai piilota se napauttamalla silmää. Ruudut asettuvat itse kaksi rinnakkain. Säävaroitukset, sadetutka ja ajokeli näkyvät ylimpänä, kun niitä tarvitaan. Pitkä painallus etusivun ruudussa tuo sinut tänne.';

  @override
  String get homeTilesReset => 'Palauta';

  @override
  String homeTilesShow(String tile) {
    return 'Näytä: $tile';
  }

  @override
  String homeTilesHide(String tile) {
    return 'Piilota: $tile';
  }

  @override
  String get homeTilesHidden => 'Piilotettu';

  @override
  String get homeTilesPollenNote => 'Näkyy siellä, missä siitepölyä mitataan';

  @override
  String get sunCalHint => 'näyttää auringonnousun ja -laskun päivä päivältä';

  @override
  String get sunCalAbout =>
      'Auringonnousu ja -lasku päivä päivältä, päivän pituus ja kuun vaiheet. Palaa tähän päivään kaksoisnapauttamalla.';

  @override
  String sunCalLength(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String sunCalChange(String change) {
    return '$change min';
  }

  @override
  String sunCalEvent(String event, String time) {
    return '$event $time';
  }

  @override
  String sunCalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get sunCalSpringEquinox => 'Kevätpäiväntasaus';

  @override
  String get sunCalSummerSolstice => 'Kesäpäivänseisaus';

  @override
  String get sunCalAutumnEquinox => 'Syyspäiväntasaus';

  @override
  String get sunCalWinterSolstice => 'Talvipäivänseisaus';

  @override
  String get favTitle => 'Lempisää';

  @override
  String get favRow => 'Säät, joista pidät';

  @override
  String get favRowNone =>
      'Valitse yksi tai useampi, niin saat silloin tällöin oman rivin etusivulle';

  @override
  String get favIntro =>
      'Napauta sydäntä säissä, joista pidät, yhdessä tai useammassa. Kun sellainen sää todella tulee, saat silloin tällöin oman rivin etusivulle.';

  @override
  String get favExample => 'Tältä se voi näyttää';

  @override
  String get favPrivacy =>
      'Valintasi pysyvät puhelimessa, eikä niitä lähetetä minnekään.';

  @override
  String favNames(String weather) {
    String _temp0 = intl.Intl.selectLogic(weather, {
      'sun': 'Aurinko',
      'warmth': 'Lämpö',
      'cold': 'Pakkanen',
      'snow': 'Lumisade',
      'rain': 'Sade',
      'wind': 'Tuuli',
      'other': 'Ukkonen',
    });
    return '$_temp0';
  }

  @override
  String get favSun1 => 'Lempisääsi tänään, ulos nauttimaan auringosta!';

  @override
  String get favSun2 => 'Juuri sinun päiväsi: aurinko paistaa aamusta iltaan.';

  @override
  String get favSun3 =>
      'Tänään saat juuri sitä, mistä pidät: aurinkoa koko päivän!';

  @override
  String get favSun4 => 'Aurinko paistaa tänään koko päivän, nauti valosta!';

  @override
  String favWarmth1(int degrees) {
    return 'Ihanan lämmintä tänään, jopa $degrees°!';
  }

  @override
  String get favWarmth2 =>
      'Oikea kesäpäivä tänään. Jäätelö maistuu nyt täydelliseltä!';

  @override
  String get favWarmth3 =>
      'Lämmintä ja ihanaa koko päivän, täydellinen uimapäivä!';

  @override
  String get favCold1 =>
      'Raikasta ilmaa ja kunnon pakkasta tänään, juuri niin kuin tykkäät!';

  @override
  String favCold2(int degrees) {
    return 'Kunnon pakkaspäivä, jopa $degrees astetta pakkasta. Ulos nauttimaan raikkaasta ilmasta!';
  }

  @override
  String get favCold3 => 'Vihdoin kunnon pakkasta! Pipo päähän ja kävelylle.';

  @override
  String get favCold4 =>
      'Oikea talvipakkanen tänään. Ulkoilun jälkeen kuppi teetä maistuu erityisen hyvältä!';

  @override
  String get favSunCold1 => 'Pakkasta ja aurinkoa tänään, ihana talvipäivä!';

  @override
  String get favSunCold2 =>
      'Aurinkoa ja raikasta pakkasta koko päivän, kaksi suosikkia kerralla!';

  @override
  String favSunCold3(int degrees) {
    return 'Aurinko paistaa ja pakkasta on jopa $degrees astetta. Pukeudu lämpimästi ja nauti!';
  }

  @override
  String get favSunWarmth1 => 'Ihanaa, aurinkoa ja lämpöä koko päivän!';

  @override
  String get favSunWarmth2 =>
      'Lämmintä ja aurinkoista tänään, ihana kesäpäivä!';

  @override
  String favSunWarmth3(int degrees) {
    return 'Aurinkoa aamusta iltaan ja jopa $degrees°, kaksi suosikkia kerralla!';
  }

  @override
  String get favSnow1 =>
      'Vihdoin paljon lunta, täydellistä lumienkeleille ja pulkkailuun!';

  @override
  String favSnow2(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'Illalla sataa lunta, joten huomenna heräät ihanaan talven ihmemaahan!',
      'night':
          'Yöllä sataa lunta, joten huomenna heräät ihanaan talven ihmemaahan!',
      'both': 'Illalla ja yöllä sataa lunta, joten huomenna heräät ihanaan talven ihmemaahan!',
      'other': 'Huomenna heräät ihanaan talven ihmemaahan!',
    });
    return '$_temp0';
  }

  @override
  String get favSnow3 => 'Lapaset käteen, tänään tulee kunnolla lunta.';

  @override
  String get favRain1 => 'Lempisääsi tänään, sadetta koko päivän!';

  @override
  String get favRain2 => 'Ihanaa, kunnon sadepäivä tänään!';

  @override
  String get favRain3 =>
      'Sade ropisee ikkunaan koko päivän, juuri niin kuin tykkäät.';

  @override
  String get favRain4 =>
      'Kumisaappaat esiin, tänään on ihania lätäköitä, joissa hyppiä!';

  @override
  String get favWind1 => 'Vihdoin tuulee tänään täysillä!';

  @override
  String get favWind2 => 'Nyt tuuli yltyy kunnolla, juuri niin kuin tykkäät!';

  @override
  String get favWind3 =>
      'Pidä piposta kiinni, tänään tuuli vihdoin ulvoo nurkissa!';

  @override
  String get favWind4 =>
      'Mikä tuuli tänään! Siitä nauttii parhaiten sisältä käsin.';

  @override
  String favThunder1(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'tänä iltana',
      'other': 'tänään',
    });
    return 'Jyrinää ja salamoita, upea näytelmä $_temp0!';
  }

  @override
  String get favThunder2 =>
      'Ukkosta illalla! Istu ikkunan ääreen ja nauti valonäytöksestä.';

  @override
  String get favThunder3 => 'Ukkonen on nousemassa, juuri niin kuin tykkäät.';

  @override
  String get favThunder4 =>
      'Salamoita ja jyrinää tänään. Paras paikka on sisällä ikkunan ääressä.';
}
