import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/app/theme.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/geo_codec.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/features/flags_learn/flags_learn_screen.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/globe/globe_screen.dart';
import 'package:globsi/features/globe/globe_view.dart';
import 'package:globsi/features/home/home_screen.dart';
import 'package:globsi/features/party/party_questions.dart';
import 'package:globsi/features/party/party_screen.dart';
import 'package:globsi/features/party/party_views.dart';
import 'package:globsi/features/practice/daily_screen.dart';
import 'package:globsi/features/practice/daily_service.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/football_data.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/features/practice/practice_screen.dart';
import 'package:globsi/features/practice/practice_variants_screen.dart';
import 'package:globsi/features/settings/settings_screen.dart';
import 'package:globsi/features/stats/stats_screen.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';
import 'package:globsi/features/turkey/exam_screen.dart';
import 'package:globsi/features/turkey/turkey_explore_screen.dart';
import 'package:globsi/features/turkey/turkey_providers.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Accessibility checks (ROADMAP stage 13): touch targets, labels and text
/// contrast in light and dark themes, and no overflow at 200 % text size.
///
/// With [contrast], only the contrast of every screen is checked.
void accessibilityTests({required bool contrast}) {
  late CountryCatalog catalog;
  late GlobeGeometry geometry;
  late GlobeGeometry turkey;
  late List<Province> provinces;
  late ExamData exam;

  setUpAll(() async {
    final repository = CountryRepository(rootBundle);
    catalog = await repository.loadCatalog();
    geometry = GlobeGeometry(await repository.loadGeo());
    turkey = GlobeGeometry(
      GeoCodec.decode(await rootBundle.load(turkeyGeoAsset)),
    );
    provinces = [
      for (final p in (jsonDecode(
        File('assets/data/tr/provinces.json').readAsStringSync(),
      ) as List).cast<Map<String, Object?>>())
        Province.fromJson(p),
    ];
    exam = ExamData.fromJson(
      jsonDecode(File('assets/data/tr/exam.json').readAsStringSync())
          as Map<String, Object?>,
      provinces,
    );
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    required bool dark,
    double textScale = 1,
    Size size = const Size(412, 892),
  }) async {
    tester.view.physicalSize = size * 2.625;
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'stats':
          '{"version":1,"answers":{"flag":{"FR":[3,1],"TD":[0,2]}},'
          '"best":{"flag|c=;d=0;s=1":[8,10]},"rounds":4}',
      'examStats': '{"lakes":[7,3],"crops":[4,6]}',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          countryCatalogProvider.overrideWith((ref) => catalog),
          globeGeometryProvider.overrideWith((ref) => geometry),
          turkeyGeometryProvider.overrideWith((ref) => turkey),
          provincesProvider.overrideWith((ref) => provinces),
          examDataProvider.overrideWith((ref) => exam),
          todayProvider.overrideWithValue(() => DateTime(2026, 12, 6)),
          footballersProvider.overrideWith(
            (ref) => parseFootballers(
              File('assets/data/footballers.json').readAsStringSync(),
            ),
          ),
          partyQuestionsProvider.overrideWith(
            (ref) => const [LocalizedText(tr: 'Soru?', en: 'Question?')],
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          locale: const Locale('tr'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> checkGuidelines(WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    if (contrast) {
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } else {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    handle.dispose();
  }

  /// Large text makes pages scroll: bring the target into view first.
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  /// Screens and how to reach an interesting state on them.
  final screens = <String, (Widget, Future<void> Function(WidgetTester))>{
    'home': (const HomeScreen(), (_) async {}),
    'flag list': (const FlagsLearnScreen(), (_) async {}),
    'flip cards': (
      const FlagsLearnScreen(),
      (tester) async {
        await tapVisible(tester, find.text('Kartlar'));
        await tester.pumpAndSettle();
      },
    ),
    'stats': (const StatsScreen(), (_) async {}),
    'settings': (const SettingsScreen(), (_) async {}),
    'daily intro': (const DailyScreen(), (_) async {}),
    'party question': (
      Scaffold(
        body: PartyQuestionView(
          number: 3,
          question: 'Bu ülkenin en ünlü yemeği nedir?',
          remaining: const [0, 1, 3],
          onNext: () {},
        ),
      ),
      (_) async {},
    ),
    'party vote': (
      Scaffold(
        body: PartyVoteView(
          remaining: const [0, 1, 3],
          onEliminate: (_) {},
          onPass: () {},
        ),
      ),
      (_) async {},
    ),
    'party setup': (const PartyScreen(), (_) async {}),
    'flag setup': (
      PracticeVariantsScreen(initial: PracticeMode.flag, random: Random(1)),
      (_) async {},
    ),
    for (final mode in [
      PracticeMode.flag,
      PracticeMode.capital,
      PracticeMode.flagPick,
      PracticeMode.oddNeighbor,
      PracticeMode.football,
    ])
      'answered ${mode.name}': (
        PracticeScreen(mode: mode, random: Random(1)),
        (tester) async {
          await tapVisible(tester, find.text('Başla'));
          await tester.pumpAndSettle();
          if (mode == PracticeMode.flagPick) {
            await tapVisible(tester, find.bySemanticsLabel('1. bayrak'));
          } else {
            await tapVisible(tester, find.byType(OptionButton).first);
          }
          await tester.pumpAndSettle();
        },
      ),
    'answered map': (
      PracticeScreen(mode: PracticeMode.map, random: Random(1)),
      (tester) async {
        await tapVisible(tester, find.text('Başla'));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.byType(OptionButton).first);
        await tester.pumpAndSettle();
      },
    ),
    'answered find': (
      PracticeScreen(mode: PracticeMode.find, random: Random(1)),
      (tester) async {
        await tapVisible(tester, find.text('Başla'));
        await tester.pumpAndSettle();
        tester.widget<GlobeView>(find.byType(GlobeView)).onCountryTap!('FR');
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text('Onayla'));
        await tester.pumpAndSettle();
      },
    ),
    'answered neighbors': (
      PracticeVariantsScreen(
        initial: PracticeMode.neighbors,
        random: Random(1),
      ),
      (tester) async {
        await tapVisible(tester, find.text('Başla'));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.byType(FilterChip).first);
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text('Onayla'));
        await tester.pumpAndSettle();
      },
    ),
    'summary': (
      PracticeScreen(mode: PracticeMode.flag, random: Random(1)),
      (tester) async {
        await tapVisible(tester, find.text('Başla'));
        await tester.pumpAndSettle();
        for (var i = 0; i < 10; i++) {
          await tapVisible(tester, find.byType(OptionButton).first);
          await tester.pumpAndSettle();
          await tapVisible(
            tester,
            find.text(i == 9 ? 'Sonuçları gör' : 'Devam'),
          );
          await tester.pumpAndSettle();
        }
      },
    ),
    'daily question': (
      const DailyScreen(),
      (tester) async {
        await tapVisible(tester, find.text('Başla'));
        await tester.pumpAndSettle();
      },
    ),
    'party role': (
      PartyScreen(random: Random(1)),
      (tester) async {
        await tapVisible(tester, find.text('Devam'));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text('Başla'));
        await tester.pump();
        // Past the double-tap lock of the Next button and its color change.
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
      },
    ),
    'turkey map': (
      const TurkeyExploreScreen(),
      (tester) async {
        tester.widget<GlobeView>(find.byType(GlobeView)).onCountryTap!('34');
        await tester.pumpAndSettle();
      },
    ),
    'exam setup': (ExamScreen(random: Random(1)), (_) async {}),
    'answered exam': (
      ExamScreen(random: Random(1)),
      (tester) async {
        await tapVisible(tester, find.text('Başla'));
        await tester.pumpAndSettle();
        if (find.byType(OptionButton).evaluate().isEmpty) {
          tester.widget<GlobeView>(find.byType(GlobeView)).onCountryTap!('06');
          await tester.pumpAndSettle();
          await tapVisible(tester, find.text('Onayla'));
        } else {
          await tapVisible(tester, find.byType(OptionButton).first);
        }
        await tester.pumpAndSettle();
      },
    ),
    'globe': (const GlobeScreen(), (_) async {}),
    'globe with info card': (const GlobeScreen(focusId: 'FR'), (_) async {}),
  };

  for (final dark in [false, true]) {
    for (final MapEntry(key: name, value: (screen, prepare))
        in screens.entries) {
      testWidgets('$name meets guidelines (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await pump(tester, screen, dark: dark);
        await prepare(tester);
        await checkGuidelines(tester);
      });
    }
  }

  if (contrast) return;

  for (final mode in [PracticeMode.flag, PracticeMode.flagPick]) {
    testWidgets('a ${mode.name} round can be played with a screen reader', (
      tester,
    ) async {
      await pump(
        tester,
        PracticeScreen(mode: mode, random: Random(2)),
        dark: false,
      );
      final handle = tester.ensureSemantics();
      Future<void> activate(String label) async {
        tester.semantics.tap(find.semantics.byLabel(label));
        await tester.pumpAndSettle();
      }

      await activate('Başla');
      for (var i = 0; i < 10; i++) {
        expect(find.semantics.byLabel('Soru ${i + 1} / 10'), findsOne);
        if (mode == PracticeMode.flagPick) {
          await activate('${i % 4 + 1}. bayrak');
        } else {
          final first = tester.widget<OptionButton>(
            find.byType(OptionButton).first,
          );
          await activate(first.label);
        }
        await activate(i == 9 ? 'Sonuçları gör' : 'Devam');
      }
      expect(find.semantics.byLabel('Ana menü'), findsOne);
      handle.dispose();
    });
  }

  for (final (label, size) in [
    ('landscape phone', const Size(892, 412)),
    ('tablet', const Size(1280, 800)),
  ]) {
    for (final MapEntry(key: name, value: (screen, prepare))
        in screens.entries) {
      testWidgets('$name has no overflow on a $label', (tester) async {
        await pump(tester, screen, dark: false, size: size);
        await prepare(tester);
      });
    }
  }

  for (final MapEntry(key: name, value: (screen, prepare)) in screens.entries) {
    testWidgets('$name has no overflow at 200 % text', (tester) async {
      await pump(tester, screen, dark: false, textScale: 2);
      // Overflow errors fail the test on their own, with details.
      await prepare(tester);
    });
  }
}
