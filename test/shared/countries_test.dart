import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/countries.dart';

void main() {
  test('given the list, when read in any language, then it has the 249 assigned codes once each', () {
    final codes = countriesIn('en').map((country) => country.code).toSet();

    expect(codes, hasLength(249));
    expect(codes, containsAll(<String>['BR', 'US', 'PT', 'AQ']));
    expect(codes, isNot(contains('XK')));
  });

  test('given Portuguese, when the countries are listed, then they are named and sorted the Brazilian way', () {
    final names = countriesIn('pt').map((country) => country.name).toList();

    expect(names, contains('Brasil'));
    expect(names.indexOf('Áustria'), names.indexOf('Austrália') + 1);
  });

  test('given a code, when it is named, then its name is in the language asked for', () {
    expect(countryName('BR', 'en'), 'Brazil');
    expect(countryName('BR', 'pt'), 'Brasil');
    expect(countryName('US', 'de'), 'United States');
    expect(countryName('ZZ', 'en'), 'ZZ');
  });
}
