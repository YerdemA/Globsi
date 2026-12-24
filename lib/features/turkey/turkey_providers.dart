import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/geo_codec.dart';
import 'package:globsi/core/geo/globe_camera.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/features/globe/globe_paths.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';

const provincesAsset = 'assets/data/tr/provinces.json';
const turkeyGeoAsset = 'assets/geo/turkey.geo.bin';

/// The globe turned to Turkey and zoomed so that the whole country fits a
/// map of [size], with a little sea around it; it then looks flat.
GlobeCamera turkeyCameraFor(Size size) {
  // Half the width and height of Turkey on a globe of radius 1.
  const halfWidth = 0.132;
  const halfHeight = 0.058;
  if (size.isEmpty) return const GlobeCamera(centerLat: 39, centerLon: 35.3);
  final radius = min(
    size.width * 0.47 / halfWidth,
    size.height * 0.42 / halfHeight,
  );
  return GlobeCamera(
    centerLat: 39,
    centerLon: 35.3,
    zoom: (radius / GlobeLayout(size, 1).radius).clamp(
      GlobeCamera.minZoom,
      GlobeCamera.maxZoom,
    ),
  );
}

/// The 81 provinces in plate order.
final provincesProvider = FutureProvider<List<Province>>((ref) async {
  final json = jsonDecode(await rootBundle.loadString(provincesAsset));
  return [
    for (final p in (json as List<Object?>).cast<Map<String, Object?>>())
      Province.fromJson(p),
  ];
});

/// Province boundaries prepared for drawing, built off the UI isolate.
final turkeyGeometryProvider = FutureProvider<GlobeGeometry>((ref) async {
  final data = GeoCodec.decode(await rootBundle.load(turkeyGeoAsset));
  return await compute(GlobeGeometry.new, data);
});

const examAsset = 'assets/data/tr/exam.json';

/// Exam-prep topics, with the provinces as the first topic.
final examDataProvider = FutureProvider<ExamData>((ref) async {
  final provinces = await ref.watch(provincesProvider.future);
  final json = jsonDecode(await rootBundle.loadString(examAsset));
  return ExamData.fromJson(json as Map<String, Object?>, provinces);
});
