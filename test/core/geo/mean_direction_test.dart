import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/geo/mean_direction.dart';

void main() {
  test('empty and cancelling inputs give null', () {
    expect(meanDirection(const []), isNull);
    expect(meanDirection(const [(lat: 0, lon: 0), (lat: 0, lon: 180)]), isNull);
  });

  test('mean of symmetric points is their middle', () {
    final c = meanDirection(const [(lat: 10, lon: 20), (lat: -10, lon: 40)])!;
    expect(c.lat, closeTo(0, 1e-9));
    expect(c.lon, closeTo(30, 1e-9));
  });

  test('works across the antimeridian', () {
    final c = meanDirection(const [(lat: 0, lon: 170), (lat: 0, lon: -170)])!;
    expect(c.lon.abs(), closeTo(180, 1e-9));
  });
}
