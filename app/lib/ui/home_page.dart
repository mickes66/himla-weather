import 'dart:async';

import 'package:flutter/material.dart';

import '../data/place.dart';
import '../data/places.dart';
import '../data/pollen.dart';
import '../data/blend.dart' show Hour;
import '../data/app_settings.dart';
import '../data/country.dart';
import '../data/moon.dart';
import '../data/nowcast.dart';
import '../data/highlights.dart';
import '../data/history.dart';
import '../data/observed.dart';
import '../data/obs_check.dart';
import '../data/sky_events.dart';
import '../data/repository.dart';
import '../data/aurora.dart';
import '../data/roads.dart';
import '../data/tips.dart';
import '../data/warnings.dart';
import '../data/sun.dart';
import 'home_widgets.dart';
import 'layouts.dart';
import 'look.dart';
import 'obs_sheet.dart';
import 'sky_scene.dart';
import 'whats_new.dart';
import '../data/place_time.dart';
import '../data/language.dart';
import '../data/place_zones.dart';

Clock get _clock => const Clock();

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.layout = Layout.bentoGlass,
    this.preview,
    this.previewPlace,
    this.previewNow,
    this.previewPollen,
    this.previewNowcast,
    this.previewCorrection,
    this.previewRoads,
    this.previewWarnings,
    this.previewSkyTime,
    this.previewLook,
    this.previewSeason,
    this.openDay,
  });

  /// Vilket gränssnitt (layouts.dart).
  final Layout layout;

  /// Visa den här prognosen utan att hämta något (bilder och tester).
  final Forecast? preview;
  final String? previewPlace;

  /// Låtsad klocka för bilderna (annars nu).
  final DateTime? previewNow;
  final Pollen? previewPollen;
  final Nowcast? previewNowcast;

  /// Stationsrättningen i bilderna.
  final double? previewCorrection;
  final RoadReport? previewRoads;
  final List<Warning>? previewWarnings;

  /// Himlens tid i bilderna (sekunder), för att rita rörelsen bild för bild.
  final double? previewSkyTime;

  /// Låtsat väder och årstid i bilderna (för väder testdatan saknar).
  final Look? previewLook;
  final Season? previewSeason;

  /// Dygn som är utfällt från början (bilder).
  final int? openDay;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  Forecast? _forecast;
  String? _place;
  Pollen? _pollen;
  Nowcast? _nowcast;

  /// Historiken (rekord, första frosten) och dagens solförmörkelse.
  History? _history;
  String? _solarEclipse;

  /// Rättning av temperaturen just nu med SMHI:s stationer (°C).
  double? _correction;
  DateTime? _correctionFetched;

  /// Närmaste SMHI-station med molnmängd (molnen just nu), eller null.
  Station? _cloudStation;

  /// Satellitens värmebild vid platsen (fetchSatellite), eller null: kalla
  /// molntoppar hindrar stationen från att säga luckor.
  SatTop? _satTop;

  /// Närmaste SMHI-station med timnederbörd (fetchPrecipStation), eller
  /// null: har den mätt nederbörd säger appen inte "torrt" fast radarn är
  /// torr.
  Station? _precipStation;

  /// Närmaste SMHI-station med väderkod (fetchWeatherStation), eller null:
  /// säger den att det faller något nu blir det inte 0 % fast radarn är torr.
  Station? _weatherStation;

  /// Radarn med stationens nyss uppmätta nederbörd och väderkod.
  Nowcast? get _radarNow => _nowcast
      ?.withWetBefore(wetBefore(_precipStation))
      .withFallingNear(fallingNow(_weatherStation));
  RoadReport? _roads;
  List<Warning> _warnings = const [];
  DateTime? _warningsFetched;
  AuroraForecast? _aurora;
  DateTime? _roadsFetched;
  DateTime? _nowcastFetched;

  /// Ett svar (regnet, pollenet) kastades för att appens klocka bytte plats
  /// medan det hämtades; det hämtas igen när prognosen kommit.
  bool _zoneDropped = false;
  Position? _position;

  /// När appen senast frågade telefonen efter en ny position (_checkMoved).
  DateTime? _located;
  String? _error;
  bool _fallback = false;

  /// Reservplatsen visas för att telefonens platstjänst är avstängd: raden
  /// under ortnamnet säger det och öppnar platsinställningarna.
  bool _locationOff = false;
  bool _loading = false;

  /// Första start utan sparat väder: appen letar efter positionen och
  /// visar "Hittar din plats…" i stället för Eskilstunas väder, som
  /// förvirrade i London och Umeå (AI-testrundan 2026-11-29).
  bool _finding = false;
  // Per datum OCH plats: annars fick man förra platsens solnedgång efter
  // en resa (Eskilstuna 16:12 i Göteborg, där solen går ner 16:36).
  final _suns = <(DateTime, double, double), SunTimes>{};

  /// Ritar om vid nästa minut medan platsens klocka visas.
  Timer? _minute;

  /// Kollar positionen medan appen syns, så att den följer med i bilen
  /// (_checkMoved; förut bara vid start och när appen öppnades igen).
  Timer? _follow;

  bool get _preview => widget.preview != null;

  @override
  void initState() {
    super.initState();
    _forecast = widget.preview;
    _place = widget.previewPlace;
    _pollen = widget.previewPollen;
    _nowcast = widget.previewNowcast;
    _roads = widget.previewRoads;
    _warnings = widget.previewWarnings ?? const [];
    if (!_preview) {
      WidgetsBinding.instance.addObserver(this);
      _start();
      _follow = Timer.periodic(_locateEvery, (_) {
        if (!mounted || _loading) return;
        if (WidgetsBinding.instance.lifecycleState !=
            AppLifecycleState.resumed) {
          return;
        }
        _checkMoved();
      });
      // Nytt sedan sist eller en nyare version att hämta.
      WidgetsBinding.instance.addPostFrameCallback((_) => announce(context));
      obsEnable();
      WidgetsBinding.instance.addPostFrameCallback((_) => _askObs());
    }
    AppSettings.notifier.addListener(_settingsChanged);
    HomeCountry.notifier.addListener(_settingsChanged);
    Places.notifier.addListener(_placeChanged);
    TipDismissals.notifier.addListener(_settingsChanged);
  }

  /// Platsen som visas (index bland de sparade, null = min position).
  int? _shown = Places.now.selected;

  // ------------------------------------------------ väderkontrollen

  Palette? _obsPalette;
  String? _obsSays;

  /// Det hemskärmen visar just nu, för väderkontrollens svar (obs_check.dart).
  void _obsRemember(
    Look look,
    Hour h0,
    double modelCloud,
    double? radar,
    DateTime now,
    SunTimes sunNow,
    DateTime fetched,
  ) {
    final p = _position;
    final st = _cloudStation;
    _obsSays = '${look.text}, ${h0.temperature.round()}°';
    _obsPalette = Palette.sky(look, now, sunNow);
    obsShown = {
      'tid': now.toIso8601String(),
      'hamtad': fetched.toIso8601String(),
      'plats': _place,
      'lat': ?p?.lat,
      'lon': ?p?.lon,
      'visar': look.text,
      'tacke': look.cover.name,
      'faller': look.fall.name,
      'dimma': look.fog,
      'temp': double.parse(h0.temperature.toStringAsFixed(1)),
      'molnModeller': modelCloud.round(),
      'molnNu': h0.cloud.round(),
      'nederbord': h0.precipitation,
      'radar': ?radar,
      if (_precipStation case final ps?) ...{
        'nbStation': ps.id,
        'nbStationMm': ps.value,
        'nbStationTid': ps.time.toIso8601String(),
      },
      if (_satTop case final sat?) ...{
        'satTopp': sat.temp,
        'satTid': sat.time.toIso8601String(),
      },
      if (_weatherStation case final ws?) ...{
        'kodStation': ws.id,
        'vaderkod': ws.value.round(),
        'kodTid': ws.time.toIso8601String(),
      },
      if (st != null) ...{
        'station': st.id,
        'stationMoln': st.value.round(),
        'stationTid': st.time.toIso8601String(),
        if (p != null)
          'stationKm': double.parse(
            distanceKm(p.lat, p.lon, st.lat, st.lon).toStringAsFixed(1),
          ),
      },
    };
  }

  /// Notisen trycktes: frågan när vädret och stationen hunnit hämtas.
  Future<void> _askObs() async {
    if (_preview || !await obsPending()) return;
    for (var i = 0; i < 30 && (_loading || _obsSays == null); i++) {
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    // Stationens mätning kommer efter prognosen.
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted || _obsSays == null) return;
    setState(() {});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    showObsSheet(context, _obsPalette!, _obsSays!);
  }

  /// En annan plats vald (sidan Platser): hämta vädret där.
  List<Hour> _radar(List<Hour> hours, DateTime now) =>
      _radarNow?.over(hours, now) ?? hours;

  void _placeChanged() {
    if (_preview || Places.now.selected == _shown) return;
    _shown = Places.now.selected;
    setState(() {
      _nowcast = null;
      _precipStation = null;
      _weatherStation = null;
      _pollen = null;
      _roads = null;
      _warnings = const [];
    });
    _target().then((p) {
      if (!mounted) return;
      // En annan ort: inte den förra ortens väder under det nya namnet medan
      // det nya hämtas (Berlins väder under "München", AI-testrundan
      // 2026-11-29). Laddningen visas i stället.
      final f = _forecast;
      if (f != null && kmBetween(Position(f.lat, f.lon), p) > 5) {
        setState(() => _forecast = null);
      }
      _update(p);
    });
  }

  /// Var vädret ska gälla: den valda sparade platsen, annars telefonens
  /// position ([fresh]: en ny, annars den senast kända direkt).
  Future<Position> _target({bool fresh = false}) async {
    final place = Places.now.current;
    if (place != null) return Position(place.lat, place.lon);
    return fresh ? currentPosition() : lastPosition();
  }

  void _settingsChanged() {
    if (!mounted) return;
    // Vägvädret slogs på: hämta det direkt.
    final p = _position;
    if (AppSettings.current.roads && _roads == null && p != null && !_preview) {
      _fetchRoads(p);
    }
    setState(() {});
  }

  @override
  void dispose() {
    Places.notifier.removeListener(_placeChanged);
    TipDismissals.notifier.removeListener(_settingsChanged);
    AppSettings.notifier.removeListener(_settingsChanged);
    HomeCountry.notifier.removeListener(_settingsChanged);
    WidgetsBinding.instance.removeObserver(this);
    _minute?.cancel();
    _follow?.cancel();
    _retry?.cancel();
    super.dispose();
  }

  /// Hämtar på nytt när appen kommer tillbaka från bakgrunden och prognosen
  /// är äldre än en timme (annars visas bara klockan om).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _preview) return;
    // En nyare version att hämta: rutan igen tills appen är uppdaterad.
    announceUpdate(context);
    _askObs();
    final fetched = _forecast?.fetched;
    // Prognoser sparade innan fukten hämtades räknas också som gamla.
    final stale =
        fetched == null ||
        DateTime.now().difference(fetched) > _forecastAge ||
        !_forecast!.hours.any((h) => h.humidity != null);
    if (stale && !_loading) {
      _refreshStale();
    } else {
      _checkMoved();
      // Radarn ändras fort: hämta den på nytt efter fem minuter.
      final radar = _nowcastFetched;
      final p = _position;
      if (p != null &&
          (radar == null ||
              DateTime.now().difference(radar) > const Duration(minutes: 5))) {
        _fetchNowcast(p);
      }
      // SMHI:s stationer mäter varje timme; fetchSmhiLatest frågar SMHI
      // först när nästa mätning bör finnas, så det här kan ske ofta.
      final corr = _correctionFetched;
      if (p != null &&
          (corr == null ||
              DateTime.now().difference(corr) > const Duration(minutes: 5))) {
        _fetchCorrection(p);
      }
      // SMHI:s varningar: högst var 15:e minut.
      final warned = _warningsFetched;
      if (p != null &&
          (warned == null ||
              DateTime.now().difference(warned) >
                  const Duration(minutes: 15))) {
        _fetchWarnings(p);
      }
      // Väglaget och stationerna uppdateras var 15:e–30:e minut.
      final roads = _roadsFetched;
      if (p != null &&
          (roads == null ||
              DateTime.now().difference(roads) > const Duration(minutes: 15))) {
        _fetchRoads(p);
      }
      setState(() {});
    }
  }

  /// En gammal prognos vid återkomst: hämtar direkt för den senast kända
  /// positionen, så att "Uppdaterar…" syns med en gång, och frågar sedan
  /// telefonen efter en ny (den kan ta tio sekunder; senast kända kan vara
  /// dagar gammal, Ärla-testaren i Göteborg 2026-11-03). Förut väntade
  /// appen in den nya positionen först, och under tiden stod den gamla
  /// tiden kvar som om inget hände.
  Future<void> _refreshStale() async {
    await _useBackground();
    final p = await _target();
    if (!mounted) return;
    await _update(p);
    _located = null;
    await _checkMoved();
  }

  /// Prognosen som bakgrundskollen hämtat medan appen låg i bakgrunden
  /// (AppForecast.kt, en gång i timmen): visas direkt om den är nyare än
  /// den som visas och gäller samma plats. Är den yngre än en timme hoppar
  /// _update sedan över hämtningen.
  Future<void> _useBackground() async {
    final shown = _forecast;
    if (shown == null) return;
    final cached = await Cache.load(reload: true);
    if (!mounted || cached == null) return;
    if (!cached.fetched.isAfter(shown.fetched) ||
        (cached.lat - shown.lat).abs() > 0.02 ||
        (cached.lon - shown.lon).abs() > 0.02) {
      return;
    }
    setState(() => _forecast = cached);
  }

  /// Ett nytt försök efter en misslyckad hämtning (nätet är ofta inte uppe
  /// direkt när telefonen vaknar), annars stod den gamla prognosen kvar
  /// tills appen öppnades nästa gång.
  Timer? _retry;
  static const _retryAfter = Duration(seconds: 15);

  void _retryLater(Position p) {
    _retry?.cancel();
    _retry = Timer(_retryAfter, () {
      _retry = null;
      // Bara samma plats, och bara medan appen syns.
      if (!mounted || _loading || !identical(_position, p)) return;
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      _update(p, retry: true);
    });
  }

  /// Cachen först (syns direkt), sedan senast kända position och en ny
  /// hämtning.
  Future<void> _start() async {
    final cached = await Cache.load();
    final pollen = await cachedPollen();
    // En sparad plats visas: cachen bara om den gäller samma plats.
    final place = Places.now.current;
    final usable =
        place == null ||
        (cached != null &&
            (cached.lat - place.lat).abs() < 0.02 &&
            (cached.lon - place.lon).abs() < 0.02);
    if (mounted) {
      setState(() {
        if (usable) _forecast = cached ?? _forecast;
        _pollen = usable ? pollen : null;
      });
    }
    if (place == null && _forecast == null && !_preview) {
      setState(() => _finding = true);
      // Den senast kända direkt, annars en ny (med GPS upp till en minut);
      // först när ingen finns alls: Eskilstuna.
      final last = await lastKnownPosition();
      final found = last ?? await newPosition();
      if (!mounted) return;
      setState(() => _finding = false);
      // En ny position: _checkMoved behöver inte fråga igen direkt (den
      // senast kända kan vara gammal, då frågar den).
      if (last == null && found != null) _located = DateTime.now();
      await _update(found ?? noPosition);
    } else {
      await _update(await _target());
    }
    await _checkMoved();
  }

  /// Min position: frågar telefonen efter en ny (högst var [_locateEvery],
  /// och lika ofta medan appen syns, _follow) och hämtar vädret på nytt om
  /// den flyttat sig mer än [_moved]. Den
  /// senast kända positionen, som appen visar först för att vara snabb, är
  /// bara så ny som när någon app senast frågade efter den: en testare i
  /// Ärla fick Ärlas väder i Göteborg (2026-11-03).
  Future<void> _checkMoved() async {
    if (_preview || Places.now.current != null) return;
    final last = _located;
    // Reservplatsen visas: fråga varje gång (till exempel direkt när man
    // kommer tillbaka efter att ha slagit på platsen).
    final waiting = _position?.fallback ?? false;
    if (!waiting &&
        last != null &&
        DateTime.now().difference(last) < _locateEvery) {
      return;
    }
    _located = DateTime.now();
    final now = await newPosition();
    final shown = _position;
    if (!mounted || now == null || Places.now.current != null) return;
    if (shown == null || shown.fallback || kmBetween(now, shown) > _moved) {
      await _update(now);
    }
  }

  /// Två minuter: i 90 km/h knappt tre km, ungefär [_moved]. Var tionde
  /// minut förut, men då stod appen kvar på Hallerna ända till Kungälv
  /// (2026-11-22). Med bara ungefärlig plats ger Android ändå högst en ny
  /// position var tionde minut.
  static const _locateEvery = Duration(minutes: 2);

  /// Så långt telefonen ska ha flyttat sig (km) för ett nytt väder: mer än
  /// den grova positionens noggrannhet (Android ger ungefär 2–3 km).
  static const _moved = 3.0;

  /// Så gammal prognos som duger: modellerna körs om var 1–6:e timme, och
  /// varje hämtning väger 13 anrop i Open-Meteos kvot.
  static const _forecastAge = Duration(hours: 1);

  /// Sant om prognosen som visas gäller [p] (inom ungefär en km), är
  /// yngre än [_forecastAge] och har fukten.
  bool _fresh(Position p) {
    final f = _forecast;
    return f != null &&
        (f.lat - p.lat).abs() < 0.01 &&
        (f.lon - p.lon).abs() < 0.02 &&
        DateTime.now().difference(f.fetched) < _forecastAge &&
        f.hours.any((h) => h.humidity != null);
  }

  /// Hämtar allt för [p]; prognosen bara om den som visas inte duger
  /// ([force]: ändå, när användaren drar för att uppdatera; [retry]: det
  /// nya försöket efter ett fel, som inte får ett eget).
  Future<void> _update(
    Position p, {
    bool force = false,
    bool retry = false,
  }) async {
    _retry?.cancel();
    _retry = null;
    setState(() {
      _loading = true;
      _fallback = p.fallback;
      if (!p.fallback) _locationOff = false;
    });
    if (p.fallback) {
      locationOn().then((on) {
        if (mounted && _fallback) setState(() => _locationOff = !on);
      });
    }
    final saved = Places.now.current;
    if (saved != null) {
      _place = saved.name;
    } else if (p.fallback && !p.saved) {
      _place = 'Eskilstuna';
    } else {
      placeName(p.lat, p.lon).then((name) async {
        // Bara om min position fortfarande visas.
        if (mounted && name != null && Places.now.current == null) {
          setState(() => _place = name);
        }
        // Landet där telefonen är: högtiderna och däckreglerna. Efter
        // ortnamnet, som oftast redan har slagit upp det.
        final code = await placeCountry(p.lat, p.lon);
        if (code != null) await HomeCountry.update(code, p.lat);
      });
    }
    _position = p;
    _correction = null;
    _cloudStation = null;
    _satTop = null;
    // Platsens klocka direkt (känd sedan platsen visades förra gången), så
    // att regnet och pollenet nedan räknas om med rätt tid. Okänd: prognosen
    // byter klockan, och då hämtas de en gång till (nedan).
    PlaceZones.useFor(p.lat, p.lon);
    final zone = PlaceTime.zoneName;
    _fetchCorrection(p);
    _fetchExtras(p);
    _fetchNowcast(p);
    _fetchRoads(p);
    _fetchWarnings(p);
    _fetchAurora();
    _fetchPollen(p);
    if (!force && _fresh(p)) {
      setState(() => _loading = false);
      return;
    }
    try {
      final f = await refresh(p);
      if (mounted) {
        setState(() {
          _forecast = f;
          _error = null;
        });
        // Prognosen bytte klockan (en plats i en annan tidszon som appen
        // inte visat förut), eller ett svar kastades för att klockan bytte
        // under hämtningen: regnet och pollenet räknas om (ur minnet).
        if (PlaceTime.zoneName != zone || _zoneDropped) {
          _zoneDropped = false;
          _fetchNowcast(p);
          _fetchPollen(p);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
      if (!retry) _retryLater(p);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Norrskensprognosen (om tipset är på; sparas i tre timmar).
  void _fetchAurora() {
    if (!AppSettings.current.tips.contains(TipKind.aurora)) return;
    fetchAurora().then((a) {
      if (mounted && a != null) setState(() => _aurora = a);
    });
  }

  /// Vägvädret (om inställningen är på).
  void _fetchRoads(Position p) {
    if (!AppSettings.current.roads) return;
    fetchRoads(p.lat, p.lon).then((r) {
      if (!mounted) return;
      setState(() {
        _roads = r;
        _roadsFetched = DateTime.now();
      });
    });
  }

  /// SMHI:s varningar för platsen (den förra listan står kvar om det inte
  /// går att hämta).
  void _fetchWarnings(Position p) {
    fetchWarnings(p.lat, p.lon).then((w) {
      if (!mounted || w == null) return;
      setState(() {
        _warnings = w;
        _warningsFetched = DateTime.now();
      });
    });
  }

  /// Historiken och solförmörkelsen (båda sparas, hämtas högst en gång per
  /// dygn respektive år).
  void _fetchExtras(Position p) {
    final now = PlaceTime.now();
    fetchHistory(p.lat, p.lon, now).then((h) {
      if (mounted && h != null) setState(() => _history = h);
    });
    fetchSolarEclipseText(now, p.lat, p.lon).then((t) {
      if (mounted) setState(() => _solarEclipse = t);
    });
  }

  /// Temperaturen och molnen just nu rättade med stationerna i närheten.
  void _fetchCorrection(Position p) {
    fetchTemperatureCorrection(p.lat, p.lon).then((c) {
      if (!mounted) return;
      setState(() {
        _correction = c;
        _correctionFetched = DateTime.now();
      });
    });
    fetchCloudStation(p.lat, p.lon).then((s) {
      if (mounted) setState(() => _cloudStation = s);
    });
    fetchSatellite(p.lat, p.lon).then((s) {
      if (mounted) setState(() => _satTop = s);
    });
    fetchPrecipStation(p.lat, p.lon).then((s) {
      if (mounted) setState(() => _precipStation = s);
    });
    fetchWeatherStation(p.lat, p.lon).then((s) {
      if (mounted) setState(() => _weatherStation = s);
    });
  }

  void _fetchNowcast(Position p) {
    final zone = PlaceTime.zoneName;
    fetchRainAhead(p.lat, p.lon).then((n) {
      // Klockan bytte medan regnet hämtades (en ny plats i en annan
      // tidszon): stegen kan ha fått fel tid; hämtas igen med prognosen.
      if (!mounted) return;
      if (PlaceTime.zoneName != zone) {
        _zoneDropped = true;
        return;
      }
      setState(() {
        _nowcast = n;
        _nowcastFetched = DateTime.now();
      });
    });
  }

  /// Pollen och UV överallt (pollenrutan visas ändå bara i Europa); timmarna
  /// på platsens klocka, så som regnet ovan.
  void _fetchPollen(Position p) {
    final zone = PlaceTime.zoneName;
    fetchPollen(p.lat, p.lon).then((pollen) {
      if (!mounted) return;
      if (PlaceTime.zoneName != zone) {
        _zoneDropped = true;
        return;
      }
      if (pollen != null) setState(() => _pollen = pollen);
    });
  }

  SunTimes _sun(Forecast f, DateTime t) => _suns.putIfAbsent((
    DateTime(t.year, t.month, t.day),
    f.lat,
    f.lon,
  ), () => sunTimes(t, f.lat, f.lon));

  @override
  Widget build(BuildContext context) {
    final f = _forecast;
    if (f == null) {
      const p = Palette(
        skyTop: Color(0xFF79B7E4),
        skyBottom: Color(0xFFF4E2D1),
        dark: false,
      );
      return Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(
              child: SkyBackground(
                palette: p,
                look: Look(Cover.partly, Fall.none),
              ),
            ),
            Center(
              child: _error == null && _finding
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 20),
                        Text(
                          tr.homeFindingPlace,
                          style: textStyle(p, 18, FontWeight.w700),
                        ),
                      ],
                    )
                  : _error == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        tr.homeError('$_error'),
                        style: textStyle(p, 16, FontWeight.w600),
                      ),
                    ),
            ),
          ],
        ),
      );
    }
    // Platsens klocka (London visas i London-tid).
    PlaceTime.use(f.zone);
    final now = widget.previewNow ?? PlaceTime.now();
    final start = DateTime(now.year, now.month, now.day, now.hour);
    // Timmarna radarn ser får radarns regn (samma som meningen säger).
    final upcoming = _radar(
      f.hours.where((h) => !h.time.isBefore(start)).toList(),
      now,
    );
    var h0 = upcoming.isNotEmpty ? upcoming.first : f.hours.last;
    // Temperaturen just nu rättad med stationerna (bara timmen nu).
    final corr = _preview ? widget.previewCorrection : _correction;
    if (corr != null) {
      h0 = h0.withTemperature(h0.temperature + corr);
      if (upcoming.isNotEmpty) upcoming[0] = h0;
    }
    final modelCloud = h0.cloud;
    // Molnen just nu med närmaste stationens mätning (bara timmen nu).
    if (!_preview && _cloudStation != null) {
      h0 = h0.withCloud(
        cloudNow(h0.cloud, _cloudStation, DateTime.now(), sat: _satTop),
      );
      if (upcoming.isNotEmpty) upcoming[0] = h0;
    }
    final sunNow = _sun(f, now);
    final modelLook = Look.hour(h0, night: sunNow.isNight(now));
    // Bara radarn får säga hur det är nu; prognosen gör det inte bättre än
    // timmens.
    final radar = (_nowcast?.radarNow(now) ?? false)
        ? _nowcast!.rateNow(now)
        : null;
    final look =
        widget.previewLook ??
        (radar == null
            ? modelLook
            : modelLook.withRadar(
                radar,
                snow: _nowcast!.kind == Precip.snow,
                sleet: _nowcast!.kind == Precip.sleet,
              ));
    if (obsCheck && !_preview) {
      _obsRemember(look, h0, modelCloud, radar, now, sunNow, f.fetched);
    }
    final today = DateTime(now.year, now.month, now.day);
    final days = [
      for (final d in f.days.where((d) => !d.date.isBefore(today)).take(10))
        d.date == today ? d.rest(now).withHours(_radar(d.hours, now)) : d,
    ];
    // Reservplatsen: Eskilstuna, eller appens sparade position (dess ort).
    final shownPlace = _position?.saved ?? false
        ? _place ?? tr.homeYourPlace
        : 'Eskilstuna';
    final status = _fallback
        ? (_locationOff
              ? tr.homeLocationOff(shownPlace)
              : tr.homeNoPosition(shownPlace))
        : _loading
        ? tr.homeUpdating
        : _error != null
        ? tr.homeUpdateFailed(_clock.format(PlaceTime.of(f.fetched)))
        : tr.homeUpdated(_clock.format(PlaceTime.of(f.fetched)));
    // Platsens klocka under ortnamnet när den går annorlunda än telefonens.
    final clock = !_preview && PlaceTime.differsFromPhone
        ? tr.homeClockThere(_clock.format(now))
        : null;
    if (clock != null) {
      _minute ??= Timer(Duration(seconds: 60 - DateTime.now().second), () {
        _minute = null;
        if (mounted) setState(() {});
      });
    }
    final view = ScreenData(
      forecast: f,
      now: now,
      h0: h0,
      look: look,
      sky: Palette.sky(look, now, sunNow),
      days: days,
      today: days.isNotEmpty && days.first.date == today ? days.first : null,
      upcoming: upcoming,
      sunNow: sunNow,
      sunFor: (t) => _sun(f, t),
      place: _place ?? tr.homeYourPlace,
      status: status,
      onStatus: _fallback && _locationOff ? openLocationSettings : null,
      clock: clock,
      animate: !_preview,
      openDay: widget.openDay,
      pollen: _pollen,
      nowcast: _radarNow,
      roads: _roads,
      warnings: _warnings,
      tips: [
        for (final tip in dailyTips(
          hours: f.hours,
          days: f.days,
          now: now,
          lat: f.lat,
          sunFor: (t) => _sun(f, t),
          enabled: AppSettings.current.tips,
          aurora: _aurora,
          tyres: HomeCountry.current.tyres,
        ))
          if (!TipDismissals.hidden(tip, now)) tip,
      ],
      highlights: highlights(
        now: now,
        lat: f.lat,
        lon: f.lon,
        hours: f.hours,
        sunFor: (t) => _sun(f, t),
        history: _history,
        solarEclipse: _solarEclipse,
        countries: AppSettings.current.calendarCountries(HomeCountry.current),
        home: HomeCountry.current.country,
        general: AppSettings.current.holidaysHere
            ? HomeCountry.current.general
            : null,
        themes: AppSettings.current.themeDays,
        shownFirsts: _preview ? const {} : SeasonFirsts.shown,
        announceFirst: _preview ? null : SeasonFirsts.remember,
      ),
      skyTime: widget.previewSkyTime,
      season: widget.previewSeason,
    );
    if (!_preview) {
      updateHomeWidgets(
        forecast: f,
        place: view.place,
        now: now,
        sunFor: view.sunFor,
        warnings: _warnings,
        correction: corr,
        cloudNow: _cloudStation == null ? null : h0.cloud,
      );
    }
    return buildLayout(
      widget.layout,
      view,
      () async => _update(await _target(fresh: true), force: true),
    );
  }
}
