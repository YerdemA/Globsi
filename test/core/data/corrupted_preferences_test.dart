import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/ads/ad_history.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/stats/review_service.dart';
import 'package:globsi/core/stats/stats_service.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/home/home_screen.dart';
import 'package:globsi/features/practice/daily_screen.dart';
import 'package:globsi/features/practice/daily_service.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/neighbor_practice_screen.dart';
import 'package:globsi/features/practice/practice_screen.dart';
import 'package:globsi/features/practice/practice_variants_screen.dart';
import 'package:globsi/features/settings/locale_provider.dart';
import 'package:globsi/features/settings/theme_mode_provider.dart';
import 'package:globsi/features/stats/stats_screen.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A hand-edited or corrupted preferences file must never crash the app
/// (ROADMAP stage 14): bad values read as missing.
void main() {
  /// Every key the app uses, with a value of the wrong type.
  final wrongTypes = <String, Object>{
    'stats': 42,
    'review': true,
    'daily': 3.5,
    'locale': 7,
    'themeMode': false,
    'ads.session': 'many',
    'ads.lastAt': 'yesterday',
    'ads.lastRounds': <String>['x'],
    for (final mode in PracticeMode.values) 'practiceFilter.${mode.name}': 1,
    'practiceType.flag': 2,
    'practiceType.neighbors': 2,
  };

  /// Every key with a value of the right type but nonsense inside.
  final nonsense = <String, Object>{
    'stats':
        '{"version":1,"answers":{"flag":{"FR":"x","ZZ":[-1]}},'
        '"best":{"k":[11,"y"]},"rounds":"many"}',
    'review': '{"version":1,"boxes":{"flag":{"FR":[99,-5],"TR":"?"}}}',
    'daily': '{"version":1,"scores":{"not-a-date":10,"2026-02-30":"x"}}',
    'locale': 'xx',
    'themeMode': 'purple',
    'ads.session': -3,
    'ads.lastAt': -1,
    'ads.lastRounds': 1 << 40,
    for (final mode in PracticeMode.values)
      'practiceFilter.${mode.name}': 'c=mars,venus;d=99;s=maybe',
    'practiceType.flag': 'football',
    'practiceType.neighbors': '',
  };

  /// Truncated JSON, as from a write cut short.
  final truncated = <String, Object>{
    'stats': '{"version":1,"answers":{"fl',
    'review': '[',
    'daily': '{"version":',
  };

  for (final (name, values) in [
    ('wrong types', wrongTypes),
    ('nonsense values', nonsense),
    ('truncated JSON', truncated),
  ]) {
    group(name, () {
      late SharedPreferences prefs;
      late ProviderContainer container;

      setUp(() async {
        SharedPreferences.setMockInitialValues(values);
        prefs = await SharedPreferences.getInstance();
        container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);
      });

      test('services start empty and can save again', () async {
        final stats = container.read(statsProvider);
        container
          ..read(reviewProvider)
          ..read(dailyProvider)
          ..read(localeProvider)
          ..read(themeModeProvider);
        final history = AdHistory(prefs)
          ..lastAdAt
          ..roundsAtLastAd;
        await history.startSession();
        await container
            .read(statsProvider.notifier)
            .recordRound(
              mode: 'flag',
              filterKey: 'k',
              results: const [(countryId: 'FR', correct: true)],
            );
        expect(
          container.read(statsProvider).roundsCompleted,
          stats.roundsCompleted + 1,
        );
      });
    });
  }

  group('screens open with bad values', () {
    late CountryCatalog catalog;
    late GlobeGeometry geometry;

    setUpAll(() async {
      final repository = CountryRepository(rootBundle);
      catalog = await repository.loadCatalog();
      geometry = GlobeGeometry(await repository.loadGeo());
    });

    final screens = <String, Widget Function()>{
      'home': () => const HomeScreen(),
      'stats': () => const StatsScreen(),
      'daily': () => const DailyScreen(),
      'flag practice': () =>
          PracticeVariantsScreen(initial: PracticeMode.flag, random: Random(1)),
      'neighbor practice': () => NeighborPracticeScreen(random: Random(1)),
      for (final mode in [PracticeMode.map, PracticeMode.capital])
        '${mode.name} practice': () =>
            PracticeScreen(mode: mode, random: Random(1)),
    };

    for (final values in [wrongTypes, nonsense, truncated]) {
      for (final MapEntry(key: name, value: screen) in screens.entries) {
        testWidgets('$name (${values['locale'] ?? 'truncated'})', (
          tester,
        ) async {
          SharedPreferences.setMockInitialValues(values);
          final prefs = await SharedPreferences.getInstance();
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                countryCatalogProvider.overrideWith((ref) => catalog),
                globeGeometryProvider.overrideWith((ref) => geometry),
              ],
              child: MaterialApp(
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: screen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
