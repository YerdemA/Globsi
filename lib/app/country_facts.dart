import 'package:globsi/core/data/country.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Display text for a country's population, area, currencies and languages.
extension CountryFacts on Country {
  /// "85,4 milyon (2024)", or `null` when unknown.
  String? populationText(AppLocalizations l10n) {
    final value = population;
    if (value == null) return null;
    final number = NumberFormat.compactLong(locale: l10n.localeName)
        .format(value);
    final year = populationYear;
    return year == null ? number : l10n.infoPopulationValue(number, '$year');
  }

  /// "783.562 km²", or `null` when unknown.
  String? areaText(AppLocalizations l10n) {
    final value = areaKm2;
    if (value == null) return null;
    return l10n.infoAreaValue(
      NumberFormat.decimalPattern(l10n.localeName).format(value),
    );
  }

  String? currenciesText(String languageCode) => currencies.isEmpty
      ? null
      : currencies.map((c) => c.name.resolve(languageCode)).join(', ');

  /// The first three languages; "…" when there are more.
  String? languagesText(String languageCode) {
    if (languages.isEmpty) return null;
    final shown = languages.take(3).map((l) => l.resolve(languageCode));
    return '${shown.join(', ')}${languages.length > 3 ? ' …' : ''}';
  }
}
