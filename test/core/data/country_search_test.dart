import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/country_search.dart';

void main() {
  final countries = [
    for (final c in (jsonDecode(
      File('assets/data/countries.json').readAsStringSync(),
    ) as List).cast<Map<String, Object?>>())
      Country.fromJson(c),
  ];

  List<String> ids(String query, [String language = 'tr']) => [
    for (final c in searchCountries(countries, query, language)) c.id,
  ];

  test('folds case, accents and Turkish letters', () {
    expect(foldForSearch('İsviçre'), 'isvicre');
    expect(foldForSearch('IĞDIR'), 'igdir');
    expect(foldForSearch("Côte d'Ivoire"), "cote d'ivoire");
  });

  test('finds countries without typing special letters', () {
    expect(ids('isvic'), contains('CH'));
    expect(ids('turkiye').first, 'TR');
    expect(ids('cote', 'en'), contains('CI'));
  });

  test('name prefixes rank before other matches', () {
    // "Gine" and "Gine-Bissau" start with the query; in "Papua Yeni Gine"
    // only a later word does.
    final results = ids('gine');
    expect(results.first, 'GN');
    expect(results.indexOf('PG'), greaterThan(results.indexOf('GW')));
  });

  test('matches the other language and capitals', () {
    expect(ids('germany'), contains('DE'));
    expect(ids('ankara'), ['TR']);
  });

  test('an empty query finds nothing', () {
    expect(ids('   '), isEmpty);
  });
}
