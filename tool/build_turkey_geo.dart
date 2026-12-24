// Converts Turkey's provinces from Natural Earth 1:10m admin-1 GeoJSON, and
// the lakes and reservoirs inside Turkey from the 1:10m lakes layer, into
// assets/geo/turkey.geo.bin, and refreshes the province label points in
// assets/data/tr/provinces.json. Lakes are non-selectable features with ids
// starting with `~` (drawn as water).
//
// Usage: dart run tool/build_turkey_geo.dart [--raw=tool/raw]
//        [--tolerance=0.004]
// See README.md for downloading the raw file.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:globsi/core/geo/geo_codec.dart';
import 'package:globsi/core/geo/geo_data.dart';

import 'src/geometry.dart';
import 'src/topology.dart';

const _provincesPath = 'assets/data/tr/provinces.json';
const _outputPath = 'assets/geo/turkey.geo.bin';

Future<void> main(List<String> args) async {
  final options = {
    for (final a in args)
      if (a.startsWith('--') && a.contains('='))
        a.substring(2, a.indexOf('=')): a.substring(a.indexOf('=') + 1),
  };
  final rawDir = options['raw'] ?? 'tool/raw';
  final tolerance = double.parse(options['tolerance'] ?? '0.004');

  final raw = [
    for (final f in readGeoJson(
      '$rawDir/ne_10m_admin_1_states_provinces.geojson',
    ))
      if (f.properties['adm0_a3'] == 'TUR') f,
  ];
  final provinces = (jsonDecode(
    File(_provincesPath).readAsStringSync(),
  ) as List).cast<Map<String, Object?>>();

  // Plate number from the ISO 3166-2 code (TR-34 → 34).
  final byPlate = <String, RawFeature>{};
  for (final f in raw) {
    final iso = f.properties['iso_3166_2']! as String;
    final plate = iso.substring(3).padLeft(2, '0');
    if (byPlate.containsKey(plate)) {
      throw StateError('Duplicate province $iso');
    }
    byPlate[plate] = f;
  }
  final ids = [for (final p in provinces) p['id']! as String];
  final missing = ids.where((id) => !byPlate.containsKey(id));
  if (missing.isNotEmpty || byPlate.length != ids.length) {
    stderr.writeln(
      'Province mismatch. Missing: ${missing.join(', ')}; '
      'extra: ${byPlate.keys.where((k) => !ids.contains(k)).join(', ')}',
    );
    exitCode = 1;
    return;
  }

  // Lakes whose inside lies in a province (some cross a border).
  final lakes = <RawFeature>[
    for (final f in readGeoJson('$rawDir/ne_10m_lakes.geojson'))
      if (byPlate.values.any(
        (p) => containsPoint(p.polygons, interiorPoint(f.polygons)),
      ))
        f,
  ];
  // Ids must be ASCII; the names are printed below.
  final lakeIds = [for (var i = 0; i < lakes.length; i++) '~$i'];

  final snapped = snapVertices([
    for (final id in ids) byPlate[id]!.polygons,
    for (final f in lakes) f.polygons,
  ]);
  final topology = Topology.build(snapped)
    ..simplify(tolerance)
    ..densify(1);

  final features = <GeoFeature>[
    for (final (i, id) in ids.indexed)
      GeoFeature(
        id: id,
        isCountry: true,
        polygons: [
          for (final polygon in topology.polygonsOf(i))
            GeoPolygon([for (final ring in polygon) _toFloat32(ring)]),
        ],
      ),
    for (final (j, id) in lakeIds.indexed)
      GeoFeature(
        id: id,
        isCountry: false,
        polygons: [
          for (final polygon in topology.polygonsOf(ids.length + j))
            GeoPolygon([for (final ring in polygon) _toFloat32(ring)]),
        ],
      ),
  ];
  final borders = <GeoBorder>[];
  for (final arc in topology.arcs) {
    final owners = arc.owners.toSet();
    if (owners.length == 1 && arc.owners.length > 1) continue;
    final b = owners.length > 1 ? owners.elementAt(1) : null;
    final points = arc.isLoop
        ? [...arc.simplified, arc.simplified.first]
        : arc.simplified;
    if (points.length < 2) continue;
    borders.add(
      GeoBorder(
        // Province edges that are not coast are land borders; the edge of
        // Turkey towards its neighbours also has a single owner, so it is
        // drawn as a "coast" line, which suits the map.
        kind: b == null ? BorderKind.coast : BorderKind.land,
        featureA: owners.first,
        featureB: b,
        points: _toFloat32(points),
      ),
    );
  }
  final bytes = GeoCodec.encode(
    GeoDataset(features: features, borders: borders),
  );
  File(_outputPath).writeAsBytesSync(bytes);

  for (final (i, province) in provinces.indexed) {
    final f = byPlate[province['id']]!;
    final polygons = topology.polygonsOf(i);
    var lat = (f.properties['latitude']! as num).toDouble();
    var lon = (f.properties['longitude']! as num).toDouble();
    final label = ((lon * coordScale).round(), (lat * coordScale).round());
    if (!containsPoint(polygons, label)) {
      final (x, y) = interiorPoint(polygons);
      (lat, lon) = (y / coordScale, x / coordScale);
      stdout.writeln('note: ${province['name']} label point moved inside');
    }
    province['centroid'] = [_round(lat), _round(lon)];
  }
  File(_provincesPath).writeAsStringSync(_formatJson(provinces));

  final points = features
      .expand((f) => f.polygons)
      .expand((p) => p.rings)
      .fold(0, (n, r) => n + r.length ~/ 2);
  stdout
    ..writeln('provinces: ${ids.length}, borders: ${borders.length}')
    ..writeln(
      'lakes: ${lakes.map((f) => f.properties['name'] ?? '?').join(', ')}',
    )
    ..writeln('fill points: $points, tolerance: $tolerance°')
    ..writeln(
      'wrote $_outputPath (${(bytes.length / 1024).toStringAsFixed(0)} KB)',
    );
}

double _round(double v) => (v * 1000).round() / 1000;

Float32List _toFloat32(List<Pt> points) {
  final out = Float32List(points.length * 2);
  for (final (i, (x, y)) in points.indexed) {
    out[i * 2] = x / coordScale;
    out[i * 2 + 1] = y / coordScale;
  }
  return out;
}

/// Pretty JSON with short arrays kept on one line.
String _formatJson(Object json) {
  final pretty = const JsonEncoder.withIndent('  ').convert(json);
  final inlined = pretty.replaceAllMapped(
    RegExp(r'\[([^\[\]{}]*)\]'),
    (m) => '[${m[1]!.trim().replaceAll(RegExp(r',\s+'), ', ')}]',
  );
  return '$inlined\n';
}
