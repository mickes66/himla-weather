import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/country.dart';

void main() {
  test('landskoderna', () {
    expect(countryFromCode('SE'), Country.se);
    expect(countryFromCode('no'), Country.no);
    expect(countryFromCode('SJ'), Country.no); // Svalbard
    expect(countryFromCode('dk'), Country.dk);
    expect(countryFromCode('AX'), Country.fi); // Åland
    expect(countryFromCode('de'), isNull);
    expect(countryFromCode(null), isNull);
  });

  test('landet där man är: positionen, annars telefonens region', () {
    expect(const HomeCountry(code: 'fi', region: 'SE').country, Country.fi);
    // En resa utanför Norden: telefonens region.
    const spain = HomeCountry(code: 'es', region: 'SE');
    expect(spain.country, Country.se);
    expect(spain.fromPosition, isFalse);
    expect(const HomeCountry(region: 'DK').country, Country.dk);
    expect(const HomeCountry(region: 'US').country, isNull);
    expect(const HomeCountry().country, isNull);
  });

  test('kalendern utanför Norden', () {
    expect(generalCalendar('de'), GeneralCalendar.western);
    expect(generalCalendar('US'), GeneralCalendar.western);
    expect(generalCalendar('gr'), GeneralCalendar.orthodox);
    expect(generalCalendar('ua'), GeneralCalendar.orthodox);
    expect(generalCalendar('jp'), GeneralCalendar.newYear);
    expect(generalCalendar('ru'), GeneralCalendar.newYear); // jul 7 januari
    expect(generalCalendar(null), GeneralCalendar.western);
    expect(
      const HomeCountry(code: 'de', region: 'DE').general,
      GeneralCalendar.western,
    );
    // En svensk i Spanien: de svenska högtiderna, inte de allmänna …
    const spain = HomeCountry(code: 'es', lat: 40.4, region: 'SE');
    expect(spain.general, isNull);
    // … men inte de svenska däckreglerna, och inställningarna säger det.
    expect(spain.tyres, isNull);
    expect(spain.abroad, isTrue);
    expect(const HomeCountry(code: 'se', region: 'SE').abroad, isFalse);
    expect(const HomeCountry(code: 'nl', region: 'NL').abroad, isFalse);
    expect(const HomeCountry(region: 'SE').abroad, isFalse);
  });

  test('däckreglerna: norra Norge från 65° N', () {
    expect(const HomeCountry(code: 'no', lat: 59.9).tyres, TyreRegion.no);
    expect(const HomeCountry(code: 'no', lat: 69.6).tyres, TyreRegion.noNorth);
    expect(const HomeCountry(code: 'se', lat: 67.8).tyres, TyreRegion.se);
    // Bara telefonens region: breddgraden är inte känd.
    expect(const HomeCountry(region: 'NO').tyres, TyreRegion.no);
    expect(const HomeCountry(code: 'ax', lat: 60.1).tyres, TyreRegion.fi);
    expect(const HomeCountry(code: 'de', lat: 52.5).tyres, isNull);
  });
}
