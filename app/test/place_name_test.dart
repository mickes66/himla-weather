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

  test('avståndet mellan två positioner', () {
    const arla = Position(59.27, 16.68), eskilstuna = Position(59.37, 16.51);
    const goteborg = Position(57.71, 11.97);
    expect(kmBetween(arla, eskilstuna), closeTo(14.5, 1));
    expect(kmBetween(eskilstuna, goteborg), closeTo(310, 10));
    expect(kmBetween(eskilstuna, eskilstuna), 0);
  });
}
