import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/geo/globe_geometry.dart';

/// Boundary data prepared for drawing; built once, off the UI isolate
/// (~100 ms), and shared by the globe screens. The web has no isolates, so
/// there `compute` runs it right away.
final globeGeometryProvider = FutureProvider<GlobeGeometry>((ref) async {
  final data = await ref.watch(geoDatasetProvider.future);
  return await compute(GlobeGeometry.new, data);
});
