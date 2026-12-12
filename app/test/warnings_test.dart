import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:vader/data/language.dart';
import 'package:vader/data/place_time.dart';
import 'package:vader/data/warnings.dart';
import 'package:vader/ui/warning_now.dart';

void main() {
  // SMHI:s svar 2026-10-27: gul varning för vind i södra Jämtlandsfjällen,
  // kuling till sjöss och risk för vattenbrist i Södermanland (meddelande).
  final raw = File('test/fixtures/smhi_varningar.json').readAsStringSync();
  final now = DateTime.utc(2026, 10, 27, 10).toLocal();

  setUpAll(() => initializeDateFormatting());

  test('varningen i fjällen gäller där', () {
    final w = parseWarnings(raw, 62.943, 12.723, now);
    expect(w, hasLength(1));
    expect(w.first.level, WarningLevel.yellow);
    expect(w.first.event, 'Vind på kalfjället');
    expect(w.first.area, 'Södra Jämtlands-fjällen');
    expect(w.first.summary, startsWith('Tisdag förmiddag'));
    expect(warningTime(w.first, now), 'Gäller nu till 18:00');
  });

  test('meddelanden och sjövarningar visas inte', () {
    expect(parseWarnings(raw, 59.37, 16.51, now), isEmpty); // Eskilstuna
    expect(parseWarnings(raw, 57.5, 11.6, now), isEmpty); // Kattegatt
  });

  test('en varning som är över visas inte', () {
    final later = DateTime.utc(2026, 10, 27, 18).toLocal();
    expect(parseWarnings(raw, 62.943, 12.723, later), isEmpty);
  });

  test('tiden för en varning som börjar senare', () {
    final earlier = DateTime.utc(2026, 10, 26, 18).toLocal();
    final w = parseWarnings(raw, 62.943, 12.723, earlier).first;
    expect(warningTime(w, earlier), 'Imorgon 09:00–18:00');
  });

  test('veckodagen när varningen börjar senare än imorgon', () {
    final before = DateTime.utc(2026, 10, 25, 16).toLocal();
    final w = parseWarnings(raw, 62.943, 12.723, before).first;
    expect(warningTime(w, before), 'Tisdag 09:00–18:00');
  });

  // Samma fall som WarningCheckTest.kt (notisen), på engelska.
  test('engelska', () {
    Language.force('en');
    addTearDown(() => Language.force('sv'));
    final w = parseWarnings(raw, 62.943, 12.723, now).first;
    expect(warningTime(w, now), 'In effect now until 18:00');
    // SMHI:s egna engelska texter.
    expect(w.event, 'Wind in the alpine region');
    expect(w.area, 'Southern Jämtland mountains');
    expect(w.summary, startsWith('Tuesday morning'));
    expect(w.sections.first.$2, 'What happens?');
    final earlier = DateTime.utc(2026, 10, 26, 18).toLocal();
    expect(
      warningTime(parseWarnings(raw, 62.943, 12.723, earlier).first, earlier),
      'Tomorrow 09:00–18:00',
    );
    final before = DateTime.utc(2026, 10, 25, 16).toLocal();
    expect(
      warningTime(parseWarnings(raw, 62.943, 12.723, before).first, before),
      'Tuesday\u00A009:00–18:00',
    );
  });

  // Finskan: klockslag med punkt utan nolla först och veckodagen böjd
  // ("tiistaina", på tisdag). Samma som WarningCheckTest.kt.
  test('finska', () {
    Language.force('fi');
    addTearDown(() => Language.force('sv'));
    final w = parseWarnings(raw, 62.943, 12.723, now).first;
    expect(warningTime(w, now), 'Voimassa nyt 18.00 asti');
    final earlier = DateTime.utc(2026, 10, 26, 18).toLocal();
    expect(
      warningTime(parseWarnings(raw, 62.943, 12.723, earlier).first, earlier),
      'Huomenna klo 9.00–18.00',
    );
    final before = DateTime.utc(2026, 10, 25, 16).toLocal();
    expect(
      warningTime(parseWarnings(raw, 62.943, 12.723, before).first, before),
      'Tiistaina klo 9.00–18.00',
    );
  });

  group('Norge och Finland (Workern)', () {
    // Workerns svar (/v1/warnings): redan bara punktens varningar, på
    // appens språk, med källan.
    const worker = """
{"warnings": [
  {"id": "fi-635", "source": "FMI", "level": "yellow", "event": "Kraftig vind",
   "area": "Norra Lappland", "start": "2026-11-09T14:44:05+02:00",
   "end": "2026-11-09T23:00:00+02:00",
   "sections": [
     {"code": "HAPPENS", "title": "Vad händer?", "text": " Västlig vind, i byarna 20 m/s. "},
     {"code": "AFFECT", "title": "Vad kan det leda till?", "text": ""}]},
  {"id": "no-wind-x", "source": "MET Norway", "level": "orange", "event": "Kraftig vind",
   "area": "Deler av Finnmark", "start": "2026-11-09T08:00:00+00:00", "end": null,
   "sections": []},
  {"id": "no-old", "source": "MET Norway", "level": "red", "event": "Gammal",
   "area": "-", "start": "2026-11-08T08:00:00+00:00", "end": "2026-11-08T10:00:00+00:00",
   "sections": []},
  {"id": "no-x", "source": "MET Norway", "level": "green", "event": "Grön",
   "area": "-", "start": null, "end": null, "sections": []}
]}""";
    final at = DateTime.utc(2026, 11, 9, 13).toLocal();

    test('nivån, källan och texterna; utgångna och gröna bort', () {
      final w = parseWorkerWarnings(worker, at);
      expect(w.map((x) => x.id), ['no-wind-x', 'fi-635']); // orange först
      expect(w.first.source, 'MET Norway');
      expect(w.first.end, isNull);
      final fi = w.last;
      expect(fi.source, 'FMI');
      expect(fi.level, WarningLevel.yellow);
      expect(fi.area, 'Norra Lappland');
      expect(fi.summary, 'Västlig vind, i byarna 20 m/s.');
      expect(fi.sections.length, 1); // den tomma texten hoppas över
    });

    test('SMHI:s varningar har SMHI som källa och id som text', () {
      final w = parseWarnings(raw, 62.943, 12.723, now).first;
      expect(w.source, 'SMHI');
      expect(w.id, isA<String>());
    });

    test(
      'Workern frågas överallt utom i Sverige (2.0.0), skärgårdarna räknas',
      () {
        const places = {
          'Stockholm': (59.33, 18.07, false),
          'Sandhamn': (59.29, 18.91, false), // ytterskärgården
          'Visby': (57.64, 18.30, false),
          'Göteborg': (57.71, 11.97, false),
          'Smögen': (58.36, 11.22, false),
          'Malmö': (55.60, 13.00, false),
          'Ystad': (55.43, 13.82, false),
          'Kiruna': (67.86, 20.23, false),
          'Luleå': (65.58, 22.15, false),
          'Strömstad': (58.94, 11.17, true), // nära Norge
          'Haparanda': (65.83, 24.14, true), // nära Finland
          'Oslo': (59.91, 10.75, true),
          'Berlin': (52.52, 13.40, true),
          'Paris': (48.86, 2.35, true),
          'Tallinn': (59.44, 24.75, true),
          'Mitt i Östersjön': (56.5, 19.0, true), // Workern svarar tomt
        };
        for (final MapEntry(key: name, value: (lat, lon, want))
            in places.entries) {
          expect(askWorker(lat, lon), want, reason: name);
        }
      },
    );

    test('Workern frågas i och nära Norge och Finland, inte mitt i Sverige', () {
      const places = {
        'Stockholm': (59.33, 18.07, <String>[]),
        'Eskilstuna': (59.37, 16.51, <String>[]),
        'Kiruna': (67.86, 20.23, <String>[]),
        'Umeå': (63.83, 20.26, <String>[]),
        'Strömstad': (58.94, 11.17, ['no']),
        'Storlien': (63.32, 12.10, ['no']),
        'Riksgränsen': (68.43, 18.12, ['no']),
        'Haparanda': (65.83, 24.14, ['fi']),
        'Oslo': (59.91, 10.75, ['no']),
        'Tromsø': (69.65, 18.96, ['no']),
        'Helsingfors': (60.17, 24.94, ['fi']),
        'Mariehamn': (60.10, 19.94, ['fi']),
        'Kilpisjärvi': (69.05, 20.79, ['no', 'fi']),
        'Köpenhamn': (55.68, 12.57, ['dk']),
        // Malmö ligger just utanför 30 km från den förenklade kusten (rätt:
        // en dansk varning gäller aldrig Sverige); Helsingborg frågar i onödan.
        'Malmö': (55.60, 13.00, <String>[]),
        'Helsingborg': (56.05, 12.69, ['dk']),
        'Rønne': (55.10, 14.70, ['dk']), // Bornholm
        'Göteborg': (57.71, 11.97, <String>[]),
        'Växjö': (56.88, 14.81, <String>[]),
      };
      for (final MapEntry(key: name, value: (lat, lon, want))
          in places.entries) {
        expect(warningCountriesAt(lat, lon), want, reason: name);
      }
    });
  });

  // Varningen hämtades medan appens klocka stod på en annan plats (bläddrat
  // från London eller New York till München): tiderna ska ändå bli
  // Münchens när rutan ritas (2026-11-30).
  test('varningens tider räknas om när de visas, inte när de hämtas', () {
    const raw =
        '{"warnings":[{"id":"x","source":"Deutscher Wetterdienst",'
        '"level":"yellow","event":"Frost","area":"München",'
        '"start":"2026-11-30T19:00:00.000Z","end":"2026-12-01T10:00:00.000Z",'
        '"sections":[]}]}';
    for (final other in [
      'Europe/London',
      'America/New_York',
      'Europe/Berlin',
    ]) {
      PlaceTime.use(other);
      final fetched = PlaceTime.of(DateTime.utc(2026, 11, 30, 13, 30));
      final w = parseWorkerWarnings(raw, fetched).single;
      PlaceTime.use('Europe/Berlin');
      final now = PlaceTime.of(DateTime.utc(2026, 11, 30, 13, 33));
      expect(warningTime(w, now), 'Idag 20:00 – imorgon 11:00', reason: other);
    }
    PlaceTime.use(null);
  });

  // FMI 2026-12-12 i Helsingfors: "Dåligt körväder" i fyra dygnsdelar med
  // olika områden och ett uppehåll på måndagen, och "Halt för
  // fotgängare". Fem rutor blev två.
  group('samma varning en gång', () {
    final fmi = File('test/fixtures/fmi_varningar_dygn.json')
        .readAsStringSync();

    test('blir en ruta, med uppehållet i tiden', () {
      // Helsingfors klocka, som i appen när platsen är där.
      addTearDown(() => PlaceTime.use(null));
      PlaceTime.use('Europe/Helsinki');
      final at = PlaceTime.of(DateTime.utc(2026, 12, 12, 13, 8));
      final w = joinWarnings(parseWorkerWarnings(fmi, at));
      expect(w.map((x) => (x.event, x.parts.length)), [
        ('Dåligt körväder', 4),
        ('Halt för fotgängare', 0),
      ]);
      final first = w.first;
      expect(first.area, 'Lokalt i hela landet');
      expect(first.summary, startsWith('Väglaget är dåligt till en början'));
      expect(first.start, PlaceTime.of(DateTime.utc(2026, 12, 12, 12, 53, 17)));
      // Rutans tid är det första sträcket, till måndag 00:00 i Helsingfors.
      expect(first.end, PlaceTime.of(DateTime.utc(2026, 12, 13, 22)));
      expect(first.spans, [
        (first.start, PlaceTime.of(DateTime.utc(2026, 12, 13, 22))),
        (
          PlaceTime.of(DateTime.utc(2026, 12, 14, 22)),
          PlaceTime.of(DateTime.utc(2026, 12, 16, 22)),
        ),
      ]);
      // Hårt mellanslag: "måndag 00:00" bryts aldrig isär på två rader.
      expect(warningTime(first, at), 'Gäller nu till måndag 00:00');
      expect(warningAgain(first, at), 'Igen tisdag 00:00 – torsdag 00:00');
      expect(warningAgain(w.last, at), isNull);
    });

    Warning one(String id, WarningLevel level, int from, int? to) => Warning(
      id: id,
      source: 'FMI',
      level: level,
      event: 'Dåligt körväder',
      area: id,
      start: DateTime(2026, 12, 12, from),
      end: to == null ? null : DateTime(2026, 12, 12, to),
      sections: const [],
    );

    test('olika nivåer och andra källor får egna rutor', () {
      final w = joinWarnings([
        one('a', WarningLevel.yellow, 10, 12),
        one('b', WarningLevel.orange, 12, 14),
        one('c', WarningLevel.yellow, 19, 22),
      ]);
      expect(w.map((x) => x.id), ['b', 'a+c']);
      expect(w.last.end, DateTime(2026, 12, 12, 12));
      expect(
        warningAgain(w.last, DateTime(2026, 12, 12, 11)),
        'Igen idag 19:00–22:00',
      );
      final smhi = Warning(
        id: 's',
        level: WarningLevel.yellow,
        event: 'Dåligt körväder',
        area: 's',
        start: DateTime(2026, 12, 12, 12),
        end: DateTime(2026, 12, 12, 14),
        sections: const [],
      );
      expect(
        joinWarnings([one('a', WarningLevel.yellow, 10, 12), smhi]),
        hasLength(2),
      );
    });

    test('tills vidare och överlapp', () {
      final w = joinWarnings([
        one('a', WarningLevel.yellow, 10, null),
        one('b', WarningLevel.yellow, 20, 23),
        one('c', WarningLevel.yellow, 12, 15),
      ]).single;
      expect(w.id, 'a+c+b');
      expect(w.end, isNull);
      expect(w.spans, hasLength(1));
      final overlap = joinWarnings([
        one('a', WarningLevel.yellow, 10, 16),
        one('b', WarningLevel.yellow, 12, 14),
        one('c', WarningLevel.yellow, 15, 20),
        one('d', WarningLevel.yellow, 21, null),
      ]).single;
      expect(overlap.end, DateTime(2026, 12, 12, 20));
      expect(
        warningAgain(overlap, DateTime(2026, 12, 12, 11)),
        'Igen idag 21:00',
      );
    });
  });
}
