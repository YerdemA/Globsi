import 'package:globsi/app/localized_names.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/country_search.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen country search; closes with the picked country's id.
class CountrySearchDelegate extends SearchDelegate<String?> {
  new({required this.countries, required AppLocalizations l10n})
    : _l10n = l10n,
      super(searchFieldLabel: l10n.searchCountries);

  final List<Country> countries;
  final AppLocalizations _l10n;

  @override
  List<Widget> buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        icon: const Icon(Icons.clear),
        tooltip: _l10n.searchClear,
        onPressed: () => query = '',
      ),
  ];

  @override
  Widget buildLeading(BuildContext context) => const BackButton();

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    if (query.trim().isEmpty) return const SizedBox.shrink();
    final language = Localizations.localeOf(context).languageCode;
    final matches = searchCountries(countries, query, language);
    if (matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_l10n.searchNoResults, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (context, i) {
        final c = matches[i];
        return ListTile(
          minVerticalPadding: 12,
          leading: FlagImage(country: c, width: 40, height: 30),
          title: Text(c.name.resolve(language)),
          subtitle: Text(
            '${c.capital.resolve(language)} · ${c.continent.label(_l10n)}',
          ),
          onTap: () => close(context, c.id),
        );
      },
    );
  }
}
