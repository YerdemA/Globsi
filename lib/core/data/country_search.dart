import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/name_collation.dart';

/// Countries whose name (in either language) or capital matches [query],
/// best matches first.
///
/// Matching ignores case, accents and Turkish letters, so "isvic" finds
/// "İsviçre" and "cote" finds "Côte d'Ivoire". Ranking: the name in
/// [languageCode] starts with the query, then a word of it does, then any
/// other match; ties are alphabetical in [languageCode].
List<Country> searchCountries(
  Iterable<Country> countries,
  String query,
  String languageCode,
) {
  final q = foldForSearch(query.trim());
  if (q.isEmpty) return const [];
  final ranked = <(int, Country)>[];
  for (final c in countries) {
    final name = foldForSearch(c.name.resolve(languageCode));
    final int rank;
    if (name.startsWith(q)) {
      rank = 0;
    } else if (_wordStarts(name, q)) {
      rank = 1;
    } else if (name.contains(q) ||
        foldForSearch(c.name.tr).contains(q) ||
        foldForSearch(c.name.en).contains(q) ||
        foldForSearch(c.capital.tr).contains(q) ||
        foldForSearch(c.capital.en).contains(q)) {
      rank = 2;
    } else {
      continue;
    }
    ranked.add((rank, c));
  }
  ranked.sort((a, b) {
    if (a.$1 != b.$1) return a.$1 - b.$1;
    return compareNames(
      a.$2.name.resolve(languageCode),
      b.$2.name.resolve(languageCode),
      languageCode,
    );
  });
  return [for (final (_, c) in ranked) c];
}

bool _wordStarts(String text, String q) =>
    text.split(RegExp(r"[\s\-'’]+")).any((w) => w.startsWith(q));

/// Lower case, without accents or Turkish letters ("İsviçre" → "isvicre").
String foldForSearch(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final c = String.fromCharCode(rune);
    final lower = switch (c) {
      'I' || 'İ' || 'ı' => 'i',
      _ => c.toLowerCase(),
    };
    out.write(_searchFold[lower] ?? lower);
  }
  return out.toString();
}

const _searchFold = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ā': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ø': 'o', 'ö': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ñ': 'n', 'ý': 'y', 'ÿ': 'y', 'ç': 'c', 'ğ': 'g', 'ş': 's',
};
