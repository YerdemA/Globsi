// Renders the Play Store graphics into docs/store/:
//   icon-512.png             512×512 app icon (full square; Play masks it)
//   feature-graphic.png      1024×500 feature graphic (Turkish listing)
//   feature-graphic-en.png   1024×500 feature graphic (English listing)
//
// Run with: flutter test tool/store/render_store_assets_test.dart
// Then remove the alpha channel Play refuses on the feature graphics:
//   dart run tool/store/strip_png_alpha.dart
@Tags(['store'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/ui/app_logo.dart';
import 'package:material_ui/material_ui.dart';

/// Test fonts draw boxes; load Roboto from the Flutter SDK instead.
Future<void> _loadRoboto() async {
  final flutterRoot = File(Platform.resolvedExecutable)
      .parent
      .parent
      .parent
      .parent
      .parent
      .parent
      .path;
  final dir = '$flutterRoot/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final name in ['roboto-regular.ttf', 'roboto-bold.ttf']) {
    final file = File('$dir/$name');
    if (file.existsSync()) {
      loader.addFont(
        Future.syncValue(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
  }
  await loader.load();
}

Future<void> _render(
  WidgetTester tester,
  Widget child,
  Size size,
  String path,
) async {
  final key = GlobalKey();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto'),
      home: RepaintBoundary(
        key: key,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
  );
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadRoboto);

  testWidgets('icon 512', (tester) async {
    await _render(
      tester,
      const CustomPaint(
        size: Size.square(512),
        painter: AppLogoPainter(zoom: 1.45),
      ),
      const Size(512, 512),
      'docs/store/icon-512.png',
    );
  });

  // Web app (PWA) icons and favicon. Maskable icons keep the adaptive-icon
  // padding, since browsers crop them to a circle or rounded square.
  for (final (name, size, zoom) in [
    ('web/icons/Icon-192.png', 192.0, 1.45),
    ('web/icons/Icon-512.png', 512.0, 1.45),
    ('web/icons/Icon-maskable-192.png', 192.0, 1.0),
    ('web/icons/Icon-maskable-512.png', 512.0, 1.0),
    ('web/favicon.png', 32.0, 1.45),
  ]) {
    testWidgets('web icon $name', (tester) async {
      await _render(
        tester,
        CustomPaint(
          size: Size.square(size),
          painter: AppLogoPainter(zoom: zoom),
        ),
        Size.square(size),
        name,
      );
    });
  }

  testWidgets('feature graphic 1024×500', (tester) async {
    await _render(
      tester,
      const _FeatureGraphic(tagline: 'Küreyi keşfet, bayrakları öğren'),
      const Size(1024, 500),
      'docs/store/feature-graphic.png',
    );
  });

  testWidgets('feature graphic 1024×500 (English)', (tester) async {
    await _render(
      tester,
      const _FeatureGraphic(tagline: 'Explore the globe, learn the flags'),
      const Size(1024, 500),
      'docs/store/feature-graphic-en.png',
    );
  });
}

class _FeatureGraphic extends StatelessWidget {
  const new({required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14194A), Color(0xFF0F2F4F)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 72),
        child: Row(
          spacing: 48,
          children: [
            const SizedBox.square(
              dimension: 300,
              child: CustomPaint(
                painter: AppLogoPainter(background: false, zoom: 1.6),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  const Text(
                    'Globsi',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 96,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  Text(
                    tagline,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 34,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
