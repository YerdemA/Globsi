import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/geo_codec.dart';
import 'package:globsi/core/geo/globe_camera.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';

const provincesAsset = 'assets/data/tr/provinces.json';
const turkeyGeoAsset = 'assets/geo/turkey.geo.bin';

/// Turkey framed on a phone held upright (the map is a globe turned to
/// Turkey and zoomed in, so it looks flat).
const turkeyCamera = GlobeCamera(centerLat: 39, centerLon: 35.3, zoom: 8);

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
