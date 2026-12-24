import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/mode_colors.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/geo/globe_camera.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/ui/app_logo.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/features/globe/globe_paths.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/turkey/turkey_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The drawing of a practice mode, on its menu card and its setup page.
/// Every drawing uses the app's own maps and flags, no icons or images.
class PracticeArt extends StatelessWidget {
  const new(this.mode, {super.key});

  final PracticeMode mode;

  @override
  Widget build(BuildContext context) {
    final colors = ModeColors.practice(Theme.of(context).brightness);
    return switch (mode) {
      // Italy among its surroundings.
      PracticeMode.map => MapArt(
        colors: colors,
        camera: const GlobeCamera(centerLat: 43, centerLon: 12, zoom: 4.6),
        viewport: _right,
        selectedId: 'IT',
      ),
      // A target over Madagascar.
      PracticeMode.find => MapArt(
        colors: colors,
        camera: const GlobeCamera(centerLat: -19, centerLon: 44, zoom: 3),
        viewport: _bottom,
        target: (lat: -19.4, lon: 46.7),
      ),
      // Bolivia and its five neighbours.
      PracticeMode.neighbors || PracticeMode.oddNeighbor => MapArt(
        colors: colors,
        camera: const GlobeCamera(centerLat: -17, centerLon: -60, zoom: 1.5),
        viewport: _bottom,
        selectedId: 'BO',
        relatedIds: const {'AR', 'BR', 'CL', 'PY', 'PE'},
      ),
      PracticeMode.flag || PracticeMode.flagPick => const FlagsArt([
        'BR',
        'JP',
        'SC',
        'ZA',
        'GR',
        'JM',
        'NP',
        'KZ',
        'CU',
      ]),
      PracticeMode.capital => CustomPaint(
        painter: _CapitalPainter(colors),
        size: Size.infinite,
      ),
      PracticeMode.football => CustomPaint(
        painter: _PitchPainter(colors),
        size: Size.infinite,
      ),
    };
  }

  static Rect _right(Size size) =>
      Rect.fromLTWH(size.width * 0.18, 0, size.width, size.height);

  static Rect _bottom(Size size) =>
      Rect.fromLTWH(0, size.height * 0.2, size.width, size.height);
}

/// Part of the world (or Turkey's provinces) as flat shapes. Fades in when
/// the map data is ready; empty until then.
class MapArt extends ConsumerWidget {
  const new({
    required this.colors,
    required this.camera,
    required this.viewport,
    this.turkey = false,
    this.selectedId,
    this.relatedIds = const {},
    this.ocean,
    this.target,
    super.key,
  });

  final ModeColors colors;
  final GlobeCamera camera;

  /// Where the globe view sits for a card size; it may reach past the card,
  /// which clips it.
  final Rect Function(Size size) viewport;
  final bool turkey;
  final String? selectedId;
  final Set<String> relatedIds;

  /// Fills the globe's disk; left out when the card itself is the sea.
  final Color? ocean;

  /// A point marked with target rings.
  final ({double lat, double lon})? target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final geometry = ref
        .watch(turkey ? turkeyGeometryProvider : globeGeometryProvider)
        .value;
    return AnimatedOpacity(
      opacity: geometry == null ? 0 : 1,
      duration: const Duration(milliseconds: 300),
      child: geometry == null
          ? const SizedBox.expand()
          : RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: _MapArtPainter(geometry, this),
              ),
            ),
    );
  }
}

class _MapArtPainter extends CustomPainter {
  new(this.geometry, this.art);

  final GlobeGeometry geometry;
  final MapArt art;
  final _cache = GlobePathCache();

  @override
  void paint(Canvas canvas, Size size) {
    final view = art.viewport(size);
    final colors = art.colors;
    final frame = _cache.frameFor(
      geometry,
      art.camera,
      view.size,
      art.selectedId,
      relatedIds: art.relatedIds,
    );
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(view.left, view.top);
    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1
      ..color = colors.line;
    if (art.ocean case final ocean?) {
      canvas.drawCircle(
        frame.layout.center,
        frame.layout.radius,
        fill..color = ocean,
      );
    }
    for (final (i, path) in frame.fills.indexed) {
      canvas.drawPath(
        path,
        fill..color = i.isEven ? colors.shape : colors.shape2 ?? colors.shape,
      );
    }
    canvas.drawPath(frame.otherLand, fill..color = colors.shape);
    if (frame.related case final related?) {
      canvas.drawPath(related, fill..color = colors.accent2 ?? colors.shape);
    }
    canvas.drawPath(frame.landBorders, stroke);
    if (frame.selected case final selected?) {
      canvas
        ..drawPath(selected, fill..color = colors.accent)
        ..drawPath(selected, stroke);
    }
    if (frame.water case final water?) {
      canvas.drawPath(water, fill..color = colors.accent2 ?? colors.field);
    }
    if (art.target case final target?) {
      final (x, y, _) = art.camera.projection.project(target.lat, target.lon);
      final at = frame.layout.toScreen(x, y);
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = colors.accent;
      canvas
        ..drawCircle(at, 24, ring)
        ..drawCircle(at, 6, fill..color = colors.accent);
      for (var i = 0; i < 4; i++) {
        final d = Offset.fromDirection(i * pi / 2);
        canvas.drawLine(at + d * 18, at + d * 32, ring);
      }
    }
  }

  @override
  bool shouldRepaint(_MapArtPainter old) =>
      old.geometry != geometry ||
      old.art.colors != art.colors ||
      old.art.camera != art.camera ||
      old.art.selectedId != art.selectedId;
}

/// Turkey with one region picked out and its lakes, for the exam mode.
class ExamArt extends StatelessWidget {
  const new({required this.colors, super.key});

  final ModeColors colors;

  @override
  Widget build(BuildContext context) => MapArt(
    colors: colors,
    turkey: true,
    camera: const GlobeCamera(centerLat: 39, centerLon: 35.3, zoom: 7.4),
    selectedId: '42',
    relatedIds: const {'06', '26', '03', '32', '07', '33', '70', '51', '68'},
    viewport: (size) {
      // Turkey is about 2.3 times as wide as it is high.
      final d = min(size.width * 1.02, size.height * 1.5);
      return Rect.fromLTWH(size.width - d, size.height - d * 0.73, d, d);
    },
  );
}

/// Real flags in two rows under the title, running off the right and
/// bottom edges.
class FlagsArt extends ConsumerWidget {
  const new(this.ids, {this.flagWidth = 74, this.top = 74, super.key});

  final List<String> ids;
  final double flagWidth;

  /// Where the first row starts, below the title.
  final double top;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(countryCatalogProvider).value;
    if (catalog == null) return const SizedBox.expand();
    final flags = [
      for (final id in ids)
        if (catalog[id] case final country?)
          FlagImage(
            country: country,
            width: flagWidth,
            height: flagWidth * 0.75,
          ),
    ];
    if (flags.isEmpty) return const SizedBox.expand();
    return LayoutBuilder(
      builder: (context, constraints) {
        // Enough columns to run off the right edge.
        final columns = (constraints.maxWidth - 16) ~/ (flagWidth + 6) + 1;
        return Stack(
          children: [
            for (var i = 0; i < columns * 2; i++)
              Positioned(
                left: 16 + (i % columns) * (flagWidth + 6),
                top: top + (i ~/ columns) * (flagWidth * 0.75 + 6),
                child: flags[i % flags.length],
              ),
          ],
        );
      },
    );
  }
}

/// The map symbol of a capital, a ringed star, with roads leading to it.
class _CapitalPainter extends CustomPainter {
  const new(this.colors);

  final ModeColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final at = Offset(size.width - 36, size.height - 32);
    final road = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5
      ..color = colors.shape;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawPath(
        Path()
          ..moveTo(at.dx, at.dy)
          ..relativeCubicTo(-40, -6, -50, 26, -110, 14)
          ..moveTo(at.dx, at.dy)
          ..relativeCubicTo(10, -30, 22, -26, 60, -52)
          ..moveTo(at.dx, at.dy)
          ..relativeQuadraticBezierTo(12, 30, 6, 60),
        road,
      )
      ..drawCircle(at, 25, Paint()..color = colors.accent)
      ..drawCircle(at, 20, Paint()..color = colors.field)
      ..drawPath(
        AppLogoPainter.starPath(at, 14),
        Paint()..color = colors.accent,
      );
    final town = Paint()..color = colors.accent2 ?? colors.shape;
    canvas.drawCircle(at + const Offset(-74, 15), 6, town);
  }

  @override
  bool shouldRepaint(_CapitalPainter old) => old.colors != colors;
}

/// A corner of a football pitch: half-way line, centre circle, ball.
class _PitchPainter extends CustomPainter {
  const new(this.colors);

  final ModeColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = colors.accent2 ?? colors.shape;
    final center = Offset(size.width - 34, size.height - 18);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(
        Rect.fromLTRB(0, size.height * 0.5, size.width, size.height),
        Paint()..color = colors.shape,
      )
      ..drawLine(
        Offset(0, size.height * 0.5),
        Offset(size.width, size.height * 0.5),
        line,
      )
      ..drawLine(
        Offset(center.dx, size.height * 0.5),
        Offset(center.dx, size.height),
        line,
      )
      ..save()
      ..clipRect(Rect.fromLTRB(0, size.height * 0.5, size.width, size.height))
      ..drawCircle(center, 46, line)
      ..restore()
      ..drawCircle(center, 9, Paint()..color = colors.accent);
  }

  @override
  bool shouldRepaint(_PitchPainter old) => old.colors != colors;
}

/// Players in a row; one of them gives nothing away.
class TeamArt extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _TeamPainter(), size: Size.infinite);
}

class _TeamPainter extends CustomPainter {
  const new();

  static const ModeColors _colors = ModeColors.team;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    const step = 46.0;
    // From the right edge; the third one is the Agent.
    for (var i = 5; i >= 0; i--) {
      final agent = i == 2;
      final x = size.width - 26 - i * step;
      if (x < size.width * 0.34) continue;
      final paint = Paint()..color = agent ? _colors.accent : _colors.shape;
      final head = Offset(x, size.height - 62);
      canvas
        ..drawCircle(head, 15, paint)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 21, size.height - 42, 42, 80),
            const Radius.circular(20),
          ),
          paint,
        );
      if (agent) {
        // Hat brim and crown.
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: head - const Offset(0, 9),
                width: 48,
                height: 7,
              ),
              const Radius.circular(4),
            ),
            paint,
          )
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 14, head.dy - 28, 28, 20),
              const Radius.circular(6),
            ),
            paint,
          )
          ..drawLine(
            head + const Offset(-9, 1),
            head + const Offset(9, 1),
            Paint()
              ..color = _colors.field
              ..strokeWidth = 4
              ..strokeCap = StrokeCap.round,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_TeamPainter old) => false;
}
