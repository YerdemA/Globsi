import 'package:globsi/core/data/province.dart';
import 'package:globsi/l10n/app_localizations.dart';

extension RegionName on Region {
  String label(AppLocalizations l10n) => switch (this) {
    Region.marmara => l10n.regionMarmara,
    Region.ege => l10n.regionAegean,
    Region.akdeniz => l10n.regionMediterranean,
    Region.icAnadolu => l10n.regionCentralAnatolia,
    Region.karadeniz => l10n.regionBlackSea,
    Region.dogu => l10n.regionEasternAnatolia,
    Region.guneydogu => l10n.regionSoutheasternAnatolia,
  };
}
