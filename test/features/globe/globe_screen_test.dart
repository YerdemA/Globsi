import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/globe/globe_screen.dart';
import 'package:globsi/features/globe/globe_view.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late CountryCatalog catalog;
  late GlobeGeometry geometry;

  setUpAll(() async {
    final repository = CountryRepository(rootBundle);
    catalog = await repository.loadCatalog();
    geometry = GlobeGeometry(await repository.loadGeo());
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          countryCatalogProvider.overrideWith((ref) => catalog),
          globeGeometryProvider.overrideWith((ref) => geometry),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: GlobeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tapping the country in the center opens its info card', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.byType(CustomPaint), findsWidgets);

    // The initial camera looks at Türkiye.
    final globe = tester.getRect(find.byType(GlobeScreen));
    await tester.tapAt(globe.center + const Offset(0, 28));
    await tester.pumpAndSettle();

    expect(find.text('Türkiye'), findsOneWidget);
    expect(find.textContaining('Ankara', findRichText: true), findsOneWidget);
    expect(find.textContaining('Avrupa', findRichText: true), findsOneWidget);

    // More facts unfold on request.
    expect(
      find.textContaining('Türk lirası', findRichText: true),
      findsNothing,
    );
    await tester.tap(find.text('Daha fazla bilgi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('milyon', findRichText: true), findsOneWidget);
    expect(find.textContaining('km²', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('Türk lirası', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('Türkçe', findRichText: true), findsOneWidget);

    await tester.tap(find.byTooltip('Kapat'));
    await tester.pumpAndSettle();
    expect(find.text('Türkiye'), findsNothing);
  });

  testWidgets('dragging rotates the globe away from the start', (tester) async {
    await pumpScreen(tester);
    final center = tester.getCenter(find.byType(GlobeScreen));
    await tester.dragFrom(center, const Offset(-200, 0));
    await tester.pumpAndSettle();

    await tester.tapAt(center + const Offset(0, 28));
    await tester.pumpAndSettle();
    expect(find.text('Türkiye'), findsNothing);
  });

  testWidgets('the mouse wheel zooms the globe', (tester) async {
    await pumpScreen(tester);
    final controller = tester
        .widget<GlobeView>(find.byType(GlobeView))
        .controller;
    final before = controller.camera.zoom;
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    final center = tester.getCenter(find.byType(GlobeView));
    await tester.sendEventToBinding(pointer.hover(center));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -300)));
    await tester.pump();
    expect(controller.camera.zoom, closeTo(before * 2, 1e-9));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 300)));
    await tester.pump();
    expect(controller.camera.zoom, closeTo(before, 1e-9));
  });

  testWidgets('searching a country selects it on the globe', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.byTooltip('Ülke ara'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'isvic');
    await tester.pumpAndSettle();
    expect(find.text('İsviçre'), findsOneWidget);

    await tester.tap(find.text('İsviçre'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('İsviçre'), findsOneWidget);
    expect(find.textContaining('Bern', findRichText: true), findsOneWidget);
  });
}
