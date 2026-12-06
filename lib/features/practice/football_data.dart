import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const footballersAsset = 'assets/data/footballers.json';

/// Footballer names by the country whose national team they played for
/// (Wikidata, CC0; built by `tool/fetch_footballers.dart`). Names only.
final footballersProvider = FutureProvider<Map<String, List<String>>>((
  ref,
) async {
  return parseFootballers(await rootBundle.loadString(footballersAsset));
});

/// Reads `footballers.json`: `[{"id", "name", "country"}, …]`.
Map<String, List<String>> parseFootballers(String json) {
  final byCountry = <String, List<String>>{};
  for (final p in (jsonDecode(json) as List).cast<Map<String, Object?>>()) {
    byCountry
        .putIfAbsent(p['country']! as String, () => [])
        .add(p['name']! as String);
  }
  return byCountry;
}
