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
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/geo_codec.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/features/globe/globe_paths.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/globe/globe_view.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';
import 'package:globsi/features/turkey/exam_screen.dart';
import 'package:globsi/features/turkey/exam_stats.dart';
import 'package:globsi/features/turkey/turkey_explore_screen.dart';
import 'package:globsi/features/turkey/turkey_providers.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/sound/recording_sound_player.dart';

void main() {
  late GlobeGeometry world;
  late GlobeGeometry turkey;
  late List<Province> provinces;
  late ProviderContainer container;
  late RecordingSoundPlayer sounds;

  setUpAll(() async {
    world = GlobeGeometry(await CountryRepository(rootBundle).loadGeo());
    turkey = GlobeGeometry(
      GeoCodec.decode(
        ByteData.sublistView(
          File('assets/geo/turkey.geo.bin').readAsBytesSync(),
        ),
      ),
    );
    provinces = [
      for (final p in (jsonDecode(
        File('assets/data/tr/provinces.json').readAsStringSync(),
      ) as List).cast<Map<String, Object?>>())
        Province.fromJson(p),
    ];
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sounds = RecordingSoundPlayer();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundPlayerProvider.overrideWithValue(sounds),
        globeGeometryProvider.overrideWith((ref) => world),
        turkeyGeometryProvider.overrideWith((ref) => turkey),
        provincesProvider.overrideWith((ref) => provinces),
        examDataProvider.overrideWith(
          (ref) => ExamData.fromJson(
            jsonDecode(File('assets/data/tr/exam.json').readAsStringSync())
                as Map<String, Object?>,
            provinces,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the map names a tapped province and its region', (tester) async {
    await pump(tester, const TurkeyExploreScreen());
    expect(find.byType(GlobeView), findsOneWidget);
    tester.widget<GlobeView>(find.byType(GlobeView)).onCountryTap!('06');
    await tester.pumpAndSettle();
    expect(find.text('Ankara'), findsOneWidget);
    expect(find.text('Plaka 6 · İç Anadolu Bölgesi'), findsOneWidget);
    final view = tester.widget<GlobeView>(find.byType(GlobeView));
    expect(view.selectedId, '06');
    expect(view.relatedIds, contains('42'));
    expect(view.relatedIds, isNot(contains('34')));
    expect(view.backdrop, isNotNull);
  });

  testWidgets('a round goes from topics through 10 questions to the summary', (
    tester,
  ) async {
    await pump(tester, ExamScreen(random: Random(5)));
    expect(find.text('Konular'), findsOneWidget);
    expect(find.widgetWithText(CheckboxListTile, 'Göller'), findsOneWidget);

    expect(find.text('Henüz sorulmadı'), findsWidgets);

    // Clearing every topic disables the start button.
    await tester.tap(find.text('Temizle'));
    await tester.pumpAndSettle();
    expect(find.text('En az bir konu seç'), findsOneWidget);
    await tester.tap(find.text('Tümünü seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 10; i++) {
      expect(find.text('Soru ${i + 1} / 10'), findsOneWidget);
      final options = find.byType(OptionButton);
      if (options.evaluate().isNotEmpty) {
        expect(options, findsNWidgets(4));
        await tester.tap(options.first);
      } else {
        // A find question: tap a province, which is not named, then confirm.
        tester.widget<GlobeView>(find.byType(GlobeView)).onCountryTap!('34');
        await tester.pumpAndSettle();
        expect(find.textContaining('İl seçildi'), findsOneWidget);
        await tester.tap(find.text('Onayla'));
      }
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp('^(Doğru!|Doğru cevap: )')),
        findsOneWidget,
      );
      expect(sounds.played.last, anyOf(Sfx.correct.asset, Sfx.wrong.asset));
      await tester.tap(find.text(i == 9 ? 'Sonuçları gör' : 'Devam'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining(RegExp(r'^\d+ / 10$')), findsOneWidget);
    // Every answer is counted under its topic.
    final counted = container.read(examStatsProvider).values;
    expect(counted.fold(0, (sum, c) => sum + c.total), 10);
    expect(sounds.played.last, Sfx.roundEnd.asset);
    await tester.tap(find.text('Tekrar oyna'));
    await tester.pumpAndSettle();
    expect(find.text('Soru 1 / 10'), findsOneWidget);
  });

  test('the map frames all of Turkey at any shape', () {
    for (final size in const [
      Size(380, 620),
      Size(380, 230),
      Size(320, 320),
      Size(700, 360),
      Size(1200, 700),
    ]) {
      final camera = turkeyCameraFor(size);
      final layout = GlobeLayout(size, camera.zoom);
      var used = Rect.zero;
      for (final (lat, lon) in const [
        (40.2, 25.67), // Gökçeada
        (36.8, 27.4),
        (42.1, 34.9), // Sinop
        (40.0, 44.8), // Iğdır
        (37.0, 44.8), // Hakkari
        (35.81, 36.1), // Hatay
      ]) {
        final (x, y, _) = camera.projection.project(lat, lon);
        final p = layout.toScreen(x, y);
        expect((Offset.zero & size).contains(p), isTrue, reason: '$size $lat');
        used = used == Rect.zero
            ? Rect.fromCircle(center: p, radius: 0)
            : used.expandToInclude(Rect.fromCircle(center: p, radius: 0));
      }
      expect(
        max(used.width / size.width, used.height / size.height),
        greaterThan(0.75),
        reason: '$size',
      );
    }
  });
}
