import 'dart:math';

/// Center of a set of points on the sphere: the direction of the mean of
/// their unit vectors, as `(lat, lon)` degrees. Works across the
/// antimeridian. Returns `null` for no points or points that cancel out.
({double lat, double lon})? meanDirection(
  Iterable<({double lat, double lon})> points,
) {
  var x = 0.0;
  var y = 0.0;
  var z = 0.0;
  for (final p in points) {
    final lat = p.lat * pi / 180;
    final lon = p.lon * pi / 180;
    x += cos(lat) * cos(lon);
    y += cos(lat) * sin(lon);
    z += sin(lat);
  }
  final length = sqrt(x * x + y * y + z * z);
  if (length < 1e-9) return null;
  return (lat: asin(z / length) * 180 / pi, lon: atan2(y, x) * 180 / pi);
}
