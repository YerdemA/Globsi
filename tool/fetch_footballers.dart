// Builds assets/data/footballers.json for Football mode from Wikidata (CC0).
//
//   dart run tool/fetch_footballers.dart
//
// A player belongs to the country whose national team they represent
// (Wikidata "country for sport", P1532), not where they were born. Per
// country the best-known players are kept, fame measured by the number of
// Wikipedia language editions (sitelinks). Only names are stored: no
// photos, no club or federation logos.
//
// Hand corrections: tool/footballers_overrides.json
//   { "exclude": ["Q123"], "excludeCountries": ["GB"],
//     "add": [{ "id": "Q1", "name": "…", "country": "TR" }] }
import 'dart:convert';
import 'dart:io';

import 'wikidata.dart';

const _countriesPath = 'assets/data/countries.json';
const _outPath = 'assets/data/footballers.json';
const _overridesPath = 'tool/footballers_overrides.json';

/// Players kept per country, and the least a country needs to be asked.
const _perCountry = 8;
const _minPerCountry = 3;

/// Players known in fewer Wikipedia editions than [_minSitelinks] are only
/// used to fill a country up to [_minPerCountry]; below [_floorSitelinks]
/// they are not used at all.
const _minSitelinks = 15;
const _floorSitelinks = 8;

/// Sporting country items not found by ISO code (the code resolves to the
/// Kingdom of the Netherlands, players use the Netherlands).
const _extraItems = {'Q55': 'NL'};

/// Names must be in Latin script (no vandalised or untransliterated
/// labels).
final _latinName = RegExp(r"^[A-Za-z\u00C0-\u024F\u1E00-\u1EFF' .\-’]+$");

Future<void> main() async {
  final countries = (jsonDecode(
    File(_countriesPath).readAsStringSync(),
  ) as List).cast<Map<String, Object?>>();
  final overrides = File(_overridesPath).existsSync()
      ? jsonDecode(File(_overridesPath).readAsStringSync())
            as Map<String, Object?>
      : const <String, Object?>{};
  final excluded = {...?(overrides['exclude'] as List?)?.cast<String>()};
  final excludedCountries = {
    ...?(overrides['excludeCountries'] as List?)?.cast<String>(),
  };

  final client = HttpClient();
  final List<Map<String, String>> rows;
  final Map<String, List<String>> items;
  final Map<String, String> labels;
  try {
    items = await resolveCountryItems(client, countries);
    final values = {
      for (final list in items.values) ...list,
      ..._extraItems.keys,
    }.map((q) => 'wd:$q').join(' ');
    rows = await query(client, '''
SELECT ?player ?country ?links WHERE {
  VALUES ?country { $values }
  ?player wdt:P1532 ?country ;
          wdt:P106 wd:Q937857 ;
          wdt:P31 wd:Q5 ;
          wikibase:sitelinks ?links .
  FILTER(?links >= $_floorSitelinks)
  # Wrongly tagged American football players.
  FILTER NOT EXISTS { ?player wdt:P106 wd:Q19204627 }
}''');
    labels = await _englishLabels(client, {
      for (final r in rows) qid(r['player']!),
    });
  } finally {
    client.close();
  }

  final countryOf = <String, String>{
    for (final MapEntry(:key, :value) in items.entries)
      for (final q in value) q: key,
    ..._extraItems,
  };

  // Players with more than one sporting country are left out: the answer
  // would be ambiguous.
  final countriesOfPlayer = <String, Set<String>>{};
  final best = <String, ({String name, int links})>{};
  for (final r in rows) {
    final player = qid(r['player']!);
    countriesOfPlayer.putIfAbsent(player, () => {}).add(qid(r['country']!));
    final name = labels[player];
    if (name == null || !_latinName.hasMatch(name)) continue;
    best[player] = (name: name, links: int.parse(r['links']!));
  }

  final byCountry = <String, List<({String id, String name, int links})>>{};
  for (final MapEntry(key: player, value: sporting)
      in countriesOfPlayer.entries) {
    if (sporting.length != 1 || excluded.contains(player)) continue;
    if (!best.containsKey(player)) continue;
    final country = countryOf[sporting.single];
    if (country == null || excludedCountries.contains(country)) continue;
    final info = best[player]!;
    byCountry.putIfAbsent(country, () => []).add((
      id: player,
      name: info.name,
      links: info.links,
    ));
  }

  final names = <String>{};
  final out = <Map<String, Object?>>[];
  for (final c in countries) {
    final id = c['id']! as String;
    final players = [...?byCountry[id]]
      ..sort((a, b) => b.links.compareTo(a.links));
    final kept = <Map<String, Object?>>[];
    for (final p in players) {
      if (kept.length >= _perCountry) break;
      // Lesser-known players only make up the minimum.
      if (p.links < _minSitelinks && kept.length >= _minPerCountry) break;
      // A name shared by two players would make an option ambiguous.
      if (!names.add(p.name)) continue;
      kept.add({'id': p.id, 'name': p.name, 'country': id});
    }
    if (kept.length >= _minPerCountry) {
      out.addAll(kept);
    } else {
      names.removeAll(kept.map((p) => p['name']));
      stderr.writeln('$id: only ${kept.length} players, left out');
    }
  }
  out.addAll(
    (overrides['add'] as List? ?? const []).cast<Map<String, Object?>>(),
  );

  File(_outPath).writeAsStringSync(formatJson(out));
  final countryCount = out.map((p) => p['country']).toSet().length;
  stdout.writeln('Wrote ${out.length} players for $countryCount countries');
}

/// English labels (Latin script) of [ids], fetched in batches.
Future<Map<String, String>> _englishLabels(
  HttpClient client,
  Set<String> ids,
) async {
  final result = <String, String>{};
  final list = ids.toList();
  for (var i = 0; i < list.length; i += 200) {
    final batch = list.skip(i).take(200).map((q) => 'wd:$q').join(' ');
    final rows = await query(client, '''
SELECT ?item ?name WHERE {
  VALUES ?item { $batch }
  ?item rdfs:label ?name .
  FILTER(LANG(?name) = "en")
}''');
    result.addAll({for (final r in rows) qid(r['item']!): r['name']!});
  }
  return result;
}
