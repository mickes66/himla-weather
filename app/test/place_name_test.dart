import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/place.dart';
import 'package:vader/data/repository.dart';

void main() {
  test('kommun och stad tas bort', () {
    expect(shortPlaceName('Eskilstuna kommun'), 'Eskilstuna');
    expect(shortPlaceName('Stockholms kommun'), 'Stockholm');
    expect(shortPlaceName('Göteborgs Stad'), 'Göteborg');
    expect(shortPlaceName('Västerås stad'), 'Västerås');
    expect(shortPlaceName('Borås stad'), 'Borås');
    expect(shortPlaceName('Kramfors kommun'), 'Kramfors');
    expect(shortPlaceName('Falu kommun'), 'Falun');
    expect(shortPlaceName('Eskilstuna'), 'Eskilstuna');
    expect(shortPlaceName('Torshälla'), 'Torshälla');
    // Engelska svar: "Municipality" bort, inget genitiv-s att ta hänsyn till.
    expect(shortPlaceName('Eskilstuna Municipality'), 'Eskilstuna');
    expect(shortPlaceName('Västerås Municipality'), 'Västerås');
  });

  // En testare i Eskilstuna fick "Södermanlands län" (2026-11-03).
  test('län och regioner är inga orter', () {
    expect(isRegion('Södermanlands län'), isTrue);
    expect(isRegion('Västra Götaland County'), isTrue);
    expect(isRegion('Region Skåne'), isTrue);
    expect(isRegion('Eskilstuna'), isFalse);
    expect(isRegion('Ärla'), isFalse);
  });

  // En testare vid Hisings Backa fick "Tuve" och vid AstraZeneca i Mölndal
  // "Solhem" från Googles tjänst (2026-11-20): nu stadsområdet, där det
  // finns. Adresserna är Nominatims svar på zoom 14 den dagen.
  test('stadsområdet i de stora städerna, annars orten', () {
    Map<String, dynamic> se(Map<String, dynamic> a) => {
      ...a,
      'country_code': 'se',
    };
    expect(
      osmPlaceName(
        se({
          'suburb': 'Skälltorp',
          'city_district': 'Hisingen',
          'city': 'Göteborg',
          'municipality': 'Göteborgs Stad',
        }),
      ),
      'Hisingen',
    );
    expect(
      osmPlaceName(
        se({
          'suburb': 'Majorna',
          'city_district': 'Centrum',
          'city': 'Göteborg',
        }),
      ),
      'Göteborg centrum',
    );
    expect(
      osmPlaceName(
        se({'suburb': 'Ängås', 'city_district': 'Sydväst', 'city': 'Göteborg'}),
      ),
      'Sydvästra Göteborg',
    );
    expect(
      osmPlaceName(
        se({
          'suburb': 'Västra Hamnen',
          'city_district': 'Norr',
          'city': 'Malmö',
        }),
      ),
      'Norra Malmö',
    );
    expect(
      osmPlaceName(se({'city_district': 'Innerstaden', 'city': 'Malmö'})),
      'Malmö centrum',
    );
    expect(
      osmPlaceName(
        se({
          'suburb': 'Södermalm',
          'city_district': 'Södermalms stadsdelsområde',
          'city': 'Stockholm',
        }),
      ),
      'Södermalm',
    );
    expect(
      osmPlaceName(
        se({
          'suburb': 'Husby',
          'city_district': 'Järva stadsdelsområde',
          'city': 'Stockholm',
        }),
      ),
      'Järva',
    );
    expect(
      osmPlaceName(
        se({
          'city_district': 'Enskede-Årsta-Vantörs stadsdelsområde',
          'city': 'Stockholm',
        }),
      ),
      'Enskede-Årsta-Vantör',
    );
    // Engelska: staden heter Gothenburg, stadsområdet som på svenska.
    expect(
      osmPlaceName(se({'city_district': 'Hisingen', 'city': 'Gothenburg'})),
      'Hisingen',
    );
    // Utan stadsområden: staden eller byn, aldrig den lilla stadsdelen.
    expect(
      osmPlaceName(
        se({
          'neighbourhood': 'Ryet',
          'suburb': 'Glasberget',
          'town': 'Mölndal',
          'municipality': 'Mölndals kommun',
        }),
      ),
      'Mölndal',
    );
    expect(
      osmPlaceName(se({'suburb': 'Söder', 'city': 'Eskilstuna'})),
      'Eskilstuna',
    );
    expect(
      osmPlaceName(
        se({'village': 'Ärla', 'municipality': 'Eskilstuna kommun'}),
      ),
      'Ärla',
    );
    // Andra städers city_district är inga stadsområden.
    expect(
      osmPlaceName(
        se({
          'suburb': 'Vasastaden',
          'city_district': 'Linköpings domkyrkodistrikt',
          'city': 'Linköping',
        }),
      ),
      'Linköping',
    );
    expect(
      osmPlaceName(se({'city_district': 'Centrala stan', 'city': 'Umeå'})),
      'Umeå',
    );
    // Utanför Sverige som förut.
    expect(
      osmPlaceName({
        'city_district': 'Frogner',
        'city': 'Oslo',
        'country_code': 'no',
      }),
      'Oslo',
    );
    expect(osmPlaceName({}, fallback: 'Gotska Sandön'), 'Gotska Sandön');
  });

  test('avståndet mellan två positioner', () {
    const arla = Position(59.27, 16.68), eskilstuna = Position(59.37, 16.51);
    const goteborg = Position(57.71, 11.97);
    expect(kmBetween(arla, eskilstuna), closeTo(14.5, 1));
    expect(kmBetween(eskilstuna, goteborg), closeTo(310, 10));
    expect(kmBetween(eskilstuna, eskilstuna), 0);
  });
}
