import 'package:globsi/app/country_facts.dart';
import 'package:globsi/app/localized_names.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom card with a country's flag, name, capital and continent; more
/// facts (population, area, currency, languages) unfold on request so the
/// card does not hide the globe.
class CountryInfoCard extends StatefulWidget {
  const new({required this.country, required this.onClose, super.key});

  final Country country;
  final VoidCallback onClose;

  @override
  State<CountryInfoCard> createState() => _CountryInfoCardState();
}

class _CountryInfoCardState extends State<CountryInfoCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final country = widget.country;
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final status = country.status.label(l10n);

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: FlagImage(country: country, width: 72, height: 54),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    country.name.resolve(language),
                    style: theme.textTheme.titleLarge,
                  ),
                  if (status != null)
                    Text(
                      status,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.tertiary,
                      ),
                    ),
                  _InfoRow(
                    label: l10n.infoCapital,
                    value: country.capital.resolve(language),
                  ),
                  _InfoRow(
                    label: l10n.infoContinent,
                    value: country.continent.label(l10n),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.topCenter,
                    child: _expanded
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              for (final (label, value) in [
                                (
                                  l10n.infoPopulation,
                                  country.populationText(l10n),
                                ),
                                (l10n.infoArea, country.areaText(l10n)),
                                (
                                  l10n.infoCurrency(country.currencies.length),
                                  country.currenciesText(language),
                                ),
                                (
                                  l10n.infoLanguages(country.languages.length),
                                  country.languagesText(language),
                                ),
                              ])
                                if (value != null)
                                  _InfoRow(label: label, value: value),
                            ],
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 48),
                      ),
                      icon: Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      label: Text(_expanded ? l10n.infoLess : l10n.infoMore),
                      onPressed: () => setState(() => _expanded = !_expanded),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.close,
              onPressed: widget.onClose,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          TextSpan(text: value),
        ],
      ),
      style: theme.textTheme.bodyLarge,
    );
  }
}
