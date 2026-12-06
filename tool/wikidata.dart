// Shared Wikidata helpers for the data tools (CC0 data, public endpoint).
import 'dart:convert';
import 'dart:io';

const _endpoint = 'https://query.wikidata.org/sparql';

/// Countries whose Wikidata item is not found by ISO 3166-1 alpha-2 code, or
/// where the code points to a different item. The first item is used; later
/// ones fill in missing facts.
const countryItems = <String, List<String>>{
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

/// Wikidata items of our countries (several for some, best first).
Future<Map<String, List<String>>> resolveCountryItems(
  HttpClient client,
  List<Map<String, Object?>> countries,
) async {
  final codes = [
    for (final c in countries)
      if (!countryItems.containsKey(c['id'])) '"${c['id']}"',
  ];
  final rows = await query(client, '''
SELECT ?item ?iso ?sovereign WHERE {
  VALUES ?iso { ${codes.join(' ')} }
  ?item wdt:P297 ?iso .
  BIND(EXISTS { ?item wdt:P31 wd:Q3624078 } AS ?sovereign)
}''');
  final byIso = <String, List<(String, bool)>>{};
  for (final r in rows) {
    byIso.putIfAbsent(r['iso']!, () => []).add((
      qid(r['item']!),
      r['sovereign'] == 'true',
    ));
  }
  final result = <String, List<String>>{...countryItems};
  for (final c in countries) {
    final id = c['id']! as String;
    if (countryItems.containsKey(id)) continue;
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

String qid(String uri) => uri.substring(uri.lastIndexOf('/') + 1);

/// Runs [sparql], waiting and retrying when Wikidata asks us to slow down.
Future<List<Map<String, String>>> query(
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
      stderr.writeln('Wikidata busy, waiting ${e.seconds} s');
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
  // Busy or timed-out servers: try again a little later.
  if (const {500, 502, 503, 504}.contains(response.statusCode)) {
    throw const _TooManyRequests(30);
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
String formatJson(Object json) {
  final pretty = const JsonEncoder.withIndent('  ').convert(json);
  final inlined = pretty.replaceAllMapped(
    RegExp(r'\[([^\[\]{}]*)\]'),
    (m) => '[${m[1]!.trim().replaceAll(RegExp(r',\s+'), ', ')}]',
  );
  return '$inlined\n';
}
