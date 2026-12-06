// Fetches population, area, currencies and official languages from Wikidata
// (CC0) and writes them into assets/data/countries.json.
//
//   dart run tool/fetch_country_facts.dart
//
// Hand corrections live in tool/country_facts_overrides.json and win over
// Wikidata: they replace whole fields, e.g. to put the main languages first,
// drop historical currencies or fix a Turkish label. The script prints values
// that look suspicious (missing Turkish labels, many languages) so they can be
// checked and overridden.
import 'dart:convert';
import 'dart:io';

const _countriesPath = 'assets/data/countries.json';
const _overridesPath = 'tool/country_facts_overrides.json';
const _endpoint = 'https://query.wikidata.org/sparql';

/// Countries whose Wikidata item is not found by ISO 3166-1 alpha-2 code, or
/// where the code points to a different item. The first item is used; later
/// ones fill in missing facts.
const _items = <String, List<String>>{
  'XK': ['Q1246'],
  'TW': ['Q865'],
  'NCY': ['Q23681'],
  'SML': ['Q34754'],
  'ABH': ['Q23334'],
  'OST': ['Q23427'],
  // Our entry is the SADR; the territory item has the better statistics.
  'EH': ['Q40362', 'Q6250'],
  'PS': ['Q219060'],
};

Future<void> main() async {
  final countries = (jsonDecode(
    File(_countriesPath).readAsStringSync(),
  ) as List).cast<Map<String, Object?>>();
  final overrides = File(_overridesPath).existsSync()
      ? (jsonDecode(
          File(_overridesPath).readAsStringSync(),
        ) as Map<String, Object?>).cast<String, Map<String, Object?>>()
      : <String, Map<String, Object?>>{};

  final client = HttpClient();
  try {
    final qids = await _resolveItems(client, countries);
    final all = {for (final list in qids.values) ...list};
    final values = all.map((q) => 'wd:$q').join(' ');
    final population = await _population(client, values);
    final area = await _area(client, values);
    final currencies = await _labelled(client, values, 'P38', withCode: true);
    final languages = await _labelled(client, values, 'P37');

    for (final c in countries) {
      final id = c['id']! as String;
      T? first<T>(Map<String, T> facts) {
        for (final q in qids[id] ?? const <String>[]) {
          if (facts[q] case final v?) return v;
        }
        return null;
      }

      final pop = first(population);
      c['population'] = pop?.$1;
      c['populationYear'] = pop?.$2;
      c['areaKm2'] = first(area);
      c['currencies'] = first(currencies) ?? const <Object>[];
      c['languages'] = first(languages) ?? const <Object>[];
      final override = overrides[id];
      if (override != null) c.addAll(override);
      _report(id, c);
    }
  } finally {
    client.close();
  }

  File(_countriesPath).writeAsStringSync(_formatJson(countries));
  stdout.writeln('Updated $_countriesPath');
}

Future<Map<String, List<String>>> _resolveItems(
  HttpClient client,
  List<Map<String, Object?>> countries,
) async {
  final codes = [
    for (final c in countries)
      if (!_items.containsKey(c['id'])) '"${c['id']}"',
  ];
  final rows = await _query(client, '''
SELECT ?item ?iso ?sovereign WHERE {
  VALUES ?iso { ${codes.join(' ')} }
  ?item wdt:P297 ?iso .
  BIND(EXISTS { ?item wdt:P31 wd:Q3624078 } AS ?sovereign)
}''');
  final byIso = <String, List<(String, bool)>>{};
  for (final r in rows) {
    byIso.putIfAbsent(r['iso']!, () => []).add((
      _qid(r['item']!),
      r['sovereign'] == 'true',
    ));
  }
  final result = <String, List<String>>{..._items};
  for (final c in countries) {
    final id = c['id']! as String;
    if (_items.containsKey(id)) continue;
    final candidates = byIso[id] ?? const [];
    if (candidates.isEmpty) {
      stderr.writeln('$id: no Wikidata item');
      continue;
    }
    // Prefer the sovereign state when a code has several items.
    candidates.sort((a, b) => (b.$2 ? 1 : 0) - (a.$2 ? 1 : 0));
    if (candidates.length > 1) {
      stderr.writeln(
        '$id: several items ${candidates.map((c) => c.$1)}, '
        'using ${candidates.first.$1}',
      );
    }
    result[id] = [candidates.first.$1];
  }
  return result;
}

/// Latest non-deprecated population per item, with its year (`null` when
/// Wikidata gives no date).
Future<Map<String, (int, int?)>> _population(
  HttpClient client,
  String values,
) async {
  final rows = await _query(client, '''
SELECT ?item ?pop ?date ?rank WHERE {
  VALUES ?item { $values }
  ?item p:P1082 ?s .
  ?s ps:P1082 ?pop ; wikibase:rank ?rank .
  OPTIONAL { ?s pq:P585 ?date }
  FILTER(?rank != wikibase:DeprecatedRank)
}''');
  final best = <String, (String, bool, int)>{};
  for (final r in rows) {
    final q = _qid(r['item']!);
    final date = r['date'] ?? '';
    final preferred = r['rank']!.endsWith('PreferredRank');
    final pop = double.parse(r['pop']!).round();
    final current = best[q];
    if (current == null ||
        date.compareTo(current.$1) > 0 ||
        (date == current.$1 && preferred && !current.$2)) {
      best[q] = (date, preferred, pop);
    }
  }
  return {
    for (final MapEntry(:key, :value) in best.entries)
      key: (value.$3, int.tryParse(value.$1.split('-').first)),
  };
}

/// Area in km², preferring preferred-rank statements. Whole numbers, except
/// below 100 km² (Vatican, Monaco), where two decimals are kept.
Future<Map<String, num>> _area(HttpClient client, String values) async {
  final rows = await _query(client, '''
SELECT ?item ?m2 ?rank WHERE {
  VALUES ?item { $values }
  ?item p:P2046 ?s .
  ?s psn:P2046/wikibase:quantityAmount ?m2 ; wikibase:rank ?rank .
  FILTER(?rank != wikibase:DeprecatedRank)
}''');
  final best = <String, (bool, num)>{};
  for (final r in rows) {
    final q = _qid(r['item']!);
    final preferred = r['rank']!.endsWith('PreferredRank');
    final exact = double.parse(r['m2']!) / 1e6;
    final km2 = exact < 100 ? (exact * 100).round() / 100 : exact.round();
    final current = best[q];
    if (current == null || (preferred && !current.$1)) {
      best[q] = (preferred, km2);
    }
  }
  return {for (final MapEntry(:key, :value) in best.entries) key: value.$2};
}

/// Current (no end date) values of [property] with Turkish and English
/// labels; currencies also carry their ISO 4217 code.
Future<Map<String, List<Map<String, Object?>>>> _labelled(
  HttpClient client,
  String values,
  String property, {
  bool withCode = false,
}) async {
  final rows = await _query(client, '''
SELECT ?item ?v ?code ?tr ?en ?rank WHERE {
  VALUES ?item { $values }
  ?item p:$property ?s .
  ?s ps:$property ?v ; wikibase:rank ?rank .
  FILTER(?rank != wikibase:DeprecatedRank)
  FILTER NOT EXISTS { ?s pq:P582 ?end }
  ${withCode ? '?v wdt:P498 ?code .' : ''}
  OPTIONAL { ?v rdfs:label ?tr FILTER(LANG(?tr) = "tr") }
  OPTIONAL { ?v rdfs:label ?en FILTER(LANG(?en) = "en") }
}''');
  final result = <String, List<Map<String, Object?>>>{};
  final seen = <String, Set<String>>{};
  for (final r in rows) {
    final q = _qid(r['item']!);
    final v = _qid(r['v']!);
    // Skip numeric ISO 4217 codes ("203"); the letter code comes in its own
    // row.
    if (withCode && !RegExp(r'^[A-Z]{3}$').hasMatch(r['code']!)) continue;
    if (!seen.putIfAbsent(q, () => {}).add(v)) continue;
    final en = r['en'] ?? v;
    final name = {'tr': _capitalizeTr(r['tr'] ?? en), 'en': en};
    result
        .putIfAbsent(q, () => [])
        .add(withCode ? {'code': r['code'], 'name': name} : name);
  }
  return result;
}

void _report(String id, Map<String, Object?> c) {
  final problems = <String>[
    if (c['population'] == null) 'no population',
    if (c['areaKm2'] == null) 'no area',
    if ((c['currencies']! as List).isEmpty) 'no currency',
    if ((c['languages']! as List).isEmpty) 'no language',
    if ((c['languages']! as List).length > 4)
      '${(c['languages']! as List).length} languages',
    for (final l in [
      ...(c['languages']! as List).cast<Map<String, Object?>>(),
      for (final cur in (c['currencies']! as List).cast<Map<String, Object?>>())
        cur['name']! as Map<String, Object?>,
    ])
      if (l['tr'] == l['en'] && RegExp('^[A-Z]').hasMatch('${l['en']}'))
        'check tr label "${l['tr']}"',
  ];
  if (problems.isNotEmpty) stdout.writeln('$id: ${problems.join(', ')}');
}

/// Language names are capitalized in Turkish ("laponca" → "Laponca").
String _capitalizeTr(String s) {
  if (s.isEmpty) return s;
  final first = switch (s[0]) {
    'i' => 'İ',
    'ı' => 'I',
    final c => c.toUpperCase(),
  };
  return '$first${s.substring(1)}';
}

String _qid(String uri) => uri.substring(uri.lastIndexOf('/') + 1);

/// Runs [sparql], waiting and retrying when Wikidata asks us to slow down.
Future<List<Map<String, String>>> _query(
  HttpClient client,
  String sparql,
) async {
  for (var attempt = 0; ; attempt++) {
    // Be polite to the public endpoint.
    await Future<void>.delayed(const Duration(seconds: 2));
    try {
      return await _queryOnce(client, sparql);
    } on _TooManyRequests catch (e) {
      if (attempt >= 5) rethrow;
      stderr.writeln('Wikidata asked to wait ${e.seconds} s');
      await Future<void>.delayed(Duration(seconds: e.seconds));
    }
  }
}

class _TooManyRequests implements Exception {
  const new(this.seconds);
  final int seconds;
}

Future<List<Map<String, String>>> _queryOnce(
  HttpClient client,
  String sparql,
) async {
  final uri = Uri.parse(_endpoint).replace(queryParameters: {'query': sparql});
  final request = await client.getUrl(uri);
  request.headers
    ..set(HttpHeaders.acceptHeader, 'application/sparql-results+json')
    ..set(
      HttpHeaders.userAgentHeader,
      'GlobsiDataTool/1.0 (offline geography app build script)',
    );
  final response = await request.close();
  final body = await response.transform(utf8.decoder).join();
  if (response.statusCode == 429) {
    final retry = response.headers.value(HttpHeaders.retryAfterHeader);
    throw _TooManyRequests(int.tryParse(retry ?? '') ?? 30);
  }
  if (response.statusCode != 200) {
    throw HttpException('Wikidata ${response.statusCode}: $body');
  }
  final bindings =
      ((jsonDecode(body) as Map<String, Object?>)['results']!
              as Map<String, Object?>)['bindings']!
          as List<Object?>;
  return [
    for (final b in bindings.cast<Map<String, Object?>>())
      {
        for (final MapEntry(:key, :value) in b.entries)
          key: (value! as Map<String, Object?>)['value']! as String,
      },
  ];
}

/// Pretty JSON with short arrays kept on one line (as build_geo_data.dart).
String _formatJson(Object json) {
  final pretty = const JsonEncoder.withIndent('  ').convert(json);
  final inlined = pretty.replaceAllMapped(
    RegExp(r'\[([^\[\]{}]*)\]'),
    (m) => '[${m[1]!.trim().replaceAll(RegExp(r',\s+'), ', ')}]',
  );
  return '$inlined\n';
}
